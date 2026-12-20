package api

// Minimal client of Groq's OpenAI-compatible chat completions API. It never
// logs the API key or any prompt/answer content: only model, latency, token
// usage and status.

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"log/slog"
	"net/http"
	"strings"
	"sync/atomic"
	"time"
)

const (
	DefaultGroqModel   = "openai/gpt-oss-120b"
	DefaultGroqBaseURL = "https://api.groq.com/openai/v1"
	groqTimeout        = 60 * time.Second
	groqMaxResponse    = 4 << 20
)

// GroqConfig configures the client. An empty APIKey means "disabled" and no client is built.
type GroqConfig struct {
	APIKey  string
	Model   string
	BaseURL string
	// HTTP overrides the transport (tests); its Timeout defaults to 60 s.
	HTTP *http.Client
	Log  *slog.Logger
}

// Groq calls the chat completions endpoint.
type Groq struct {
	key, model, base string
	http             *http.Client
	log              *slog.Logger
	// jsonObjectOnly is set once Groq rejected json_schema for this model.
	jsonObjectOnly atomic.Bool
}

func NewGroq(cfg GroqConfig) *Groq {
	if cfg.APIKey == "" {
		return nil
	}
	g := &Groq{key: cfg.APIKey, model: cfg.Model, base: strings.TrimRight(cfg.BaseURL, "/"), http: cfg.HTTP, log: cfg.Log}
	if g.model == "" {
		g.model = DefaultGroqModel
	}
	if g.base == "" {
		g.base = DefaultGroqBaseURL
	}
	if g.http == nil {
		g.http = &http.Client{Timeout: groqTimeout}
	}
	if g.log == nil {
		g.log = slog.New(slog.DiscardHandler)
	}
	return g
}

// Model is the model id requests are sent with.
func (g *Groq) Model() string { return g.model }

// groqRequest is one structured-output call.
type groqRequest struct {
	System string
	User   string
	// SchemaName and Schema describe the expected JSON answer.
	SchemaName string
	Schema     map[string]any
	MaxTokens  int
	// Reasoning is the effort of gpt-oss models: "low" (default), "medium" or "high".
	Reasoning string
	// Attempts is how many answers aiGenerate may ask for (default 2).
	Attempts int
}

// errGroq is any failure to obtain an answer from Groq (transport, status, empty or truncated output).
var errGroq = errors.New("groq unavailable")

// errGroqTransport is a request that got no response at all.
var errGroqTransport = fmt.Errorf("%w: no response", errGroq)

type groqStatusError struct {
	Status int
	// Detail is Groq's error message; it is only used to detect an unsupported response_format.
	Detail string
}

func (e *groqStatusError) Error() string { return fmt.Sprintf("groq status %d", e.Status) }
func (e *groqStatusError) Unwrap() error { return errGroq }

type chatBody struct {
	Model               string         `json:"model"`
	Messages            []chatMessage  `json:"messages"`
	MaxCompletionTokens int            `json:"max_completion_tokens"`
	Temperature         float64        `json:"temperature"`
	ResponseFormat      map[string]any `json:"response_format"`
	ReasoningEffort     string         `json:"reasoning_effort,omitempty"`
}

type chatMessage struct {
	Role    string `json:"role"`
	Content string `json:"content"`
}

type chatResponse struct {
	Choices []struct {
		FinishReason string `json:"finish_reason"`
		Message      struct {
			Content string `json:"content"`
		} `json:"message"`
	} `json:"choices"`
	Usage struct {
		PromptTokens     int `json:"prompt_tokens"`
		CompletionTokens int `json:"completion_tokens"`
		TotalTokens      int `json:"total_tokens"`
	} `json:"usage"`
}

// JSON asks the model for a JSON answer and returns the raw content string. It
// uses constrained decoding (json_schema) and falls back to json_object, with
// the schema spelled out in the prompt, when the model does not support it.
// Callers must still validate what they get.
func (g *Groq) JSON(ctx context.Context, req groqRequest) (string, error) {
	if !g.jsonObjectOnly.Load() {
		out, err := g.call(ctx, req, false)
		var se *groqStatusError
		if err == nil || !errors.As(err, &se) || !unsupportedFormat(se) {
			return out, err
		}
		g.jsonObjectOnly.Store(true)
		g.log.Info("groq json_schema unsupported, using json_object", "model", g.model)
	}
	return g.call(ctx, req, true)
}

func unsupportedFormat(e *groqStatusError) bool {
	if e.Status != http.StatusBadRequest {
		return false
	}
	d := strings.ToLower(e.Detail)
	return strings.Contains(d, "response_format") || strings.Contains(d, "json_schema")
}

func (g *Groq) call(ctx context.Context, req groqRequest, jsonObject bool) (string, error) {
	body := chatBody{Model: g.model, MaxCompletionTokens: req.MaxTokens, Temperature: 0.4}
	system, user := req.System, req.User
	if jsonObject {
		schema, _ := json.Marshal(req.Schema)
		system += "\n\nReply with one JSON object only (no text around it) that follows this JSON schema exactly:\n" + string(schema)
		body.ResponseFormat = map[string]any{"type": "json_object"}
	} else {
		body.ResponseFormat = map[string]any{"type": "json_schema", "json_schema": map[string]any{
			"name": req.SchemaName, "strict": true, "schema": req.Schema}}
	}
	body.Messages = []chatMessage{{"system", system}, {"user", user}}
	if strings.HasPrefix(g.model, "openai/gpt-oss") {
		if body.ReasoningEffort = req.Reasoning; body.ReasoningEffort == "" {
			body.ReasoningEffort = "low"
		}
	}
	raw, err := json.Marshal(body)
	if err != nil {
		return "", err
	}
	httpReq, err := http.NewRequestWithContext(ctx, http.MethodPost, g.base+"/chat/completions", bytes.NewReader(raw))
	if err != nil {
		return "", err
	}
	httpReq.Header.Set("Authorization", "Bearer "+g.key)
	httpReq.Header.Set("Content-Type", "application/json")
	start := time.Now()
	resp, err := g.http.Do(httpReq)
	if err != nil {
		g.log.Warn("groq request failed", "model", g.model, "latency_ms", time.Since(start).Milliseconds(), "err", scrub(err, g.key))
		// Do not reuse a connection that may be broken.
		g.http.CloseIdleConnections()
		return "", fmt.Errorf("%w: %s", errGroqTransport, scrub(err, g.key))
	}
	defer resp.Body.Close()
	data, err := io.ReadAll(io.LimitReader(resp.Body, groqMaxResponse))
	latency := time.Since(start).Milliseconds()
	if err != nil {
		g.log.Warn("groq response unreadable", "model", g.model, "latency_ms", latency, "status", resp.StatusCode)
		return "", fmt.Errorf("%w: %s", errGroq, scrub(err, g.key))
	}
	if resp.StatusCode != http.StatusOK {
		var eb struct {
			Error struct {
				Message string `json:"message"`
				// FailedGeneration is the answer Groq refused for not matching the schema.
				FailedGeneration string `json:"failed_generation"`
			} `json:"error"`
		}
		_ = json.Unmarshal(data, &eb)
		g.log.Warn("groq error", "model", g.model, "latency_ms", latency, "status", resp.StatusCode,
			"detail", cutText(strings.ReplaceAll(eb.Error.Message, g.key, "***"), 300))
		// Usually only an empty field is missing, which decodes to its zero value: hand the
		// answer over, since callers validate it anyway.
		if f := eb.Error.FailedGeneration; resp.StatusCode == http.StatusBadRequest && json.Valid([]byte(jsonObjectText(f))) {
			return f, nil
		}
		return "", &groqStatusError{Status: resp.StatusCode, Detail: eb.Error.Message}
	}
	var out chatResponse
	if err := json.Unmarshal(data, &out); err != nil || len(out.Choices) == 0 {
		g.log.Warn("groq response malformed", "model", g.model, "latency_ms", latency, "status", resp.StatusCode)
		return "", fmt.Errorf("%w: malformed response", errGroq)
	}
	g.log.Info("groq call", "model", g.model, "latency_ms", latency, "status", resp.StatusCode,
		"prompt_tokens", out.Usage.PromptTokens, "completion_tokens", out.Usage.CompletionTokens,
		"total_tokens", out.Usage.TotalTokens, "json_object", jsonObject)
	c := out.Choices[0]
	if c.FinishReason == "length" {
		return "", fmt.Errorf("%w: answer was cut off", errGroq)
	}
	if strings.TrimSpace(c.Message.Content) == "" {
		return "", fmt.Errorf("%w: empty answer", errGroq)
	}
	return c.Message.Content, nil
}

// scrub removes the API key from an error text (net/http errors carry the URL, not headers, but be safe).
func scrub(err error, key string) string {
	return strings.ReplaceAll(err.Error(), key, "***")
}
