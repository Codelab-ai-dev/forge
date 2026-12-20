package api

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"net/http/httptest"
	"strings"
	"sync/atomic"
	"testing"
	"time"
)

func chatOK(content string) string {
	b, _ := json.Marshal(map[string]any{
		"choices": []any{map[string]any{"finish_reason": "stop", "message": map[string]any{"content": content}}},
		"usage":   map[string]any{"prompt_tokens": 1, "completion_tokens": 2, "total_tokens": 3},
	})
	return string(b)
}

var testReq = groqRequest{System: "sys", User: "usr", SchemaName: "report",
	Schema: map[string]any{"type": "object"}, MaxTokens: 100}

func TestGroqSuccess(t *testing.T) {
	var got map[string]any
	var auth string
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		auth = r.Header.Get("Authorization")
		if r.URL.Path != "/chat/completions" {
			t.Errorf("path %s", r.URL.Path)
		}
		_ = json.NewDecoder(r.Body).Decode(&got)
		_, _ = w.Write([]byte(chatOK(`{"ok":true}`)))
	}))
	defer srv.Close()
	g := NewGroq(GroqConfig{APIKey: "k", BaseURL: srv.URL + "/"})
	out, err := g.JSON(context.Background(), testReq)
	if err != nil || out != `{"ok":true}` {
		t.Fatalf("out=%q err=%v", out, err)
	}
	if auth != "Bearer k" || got["model"] != DefaultGroqModel || got["reasoning_effort"] != "low" {
		t.Errorf("auth=%q body=%v", auth, got)
	}
	if got["max_completion_tokens"] != float64(100) || got["max_tokens"] != nil {
		t.Errorf("tokens: %v", got)
	}
	rf := got["response_format"].(map[string]any)
	js := rf["json_schema"].(map[string]any)
	if rf["type"] != "json_schema" || js["name"] != "report" || js["strict"] != true {
		t.Errorf("response_format: %v", rf)
	}
}

func TestGroqNoReasoningEffortForOtherModels(t *testing.T) {
	var got map[string]any
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_ = json.NewDecoder(r.Body).Decode(&got)
		_, _ = w.Write([]byte(chatOK(`{}`)))
	}))
	defer srv.Close()
	g := NewGroq(GroqConfig{APIKey: "k", Model: "llama-3.3-70b-versatile", BaseURL: srv.URL})
	if _, err := g.JSON(context.Background(), testReq); err != nil {
		t.Fatal(err)
	}
	if _, ok := got["reasoning_effort"]; ok {
		t.Errorf("reasoning_effort sent: %v", got)
	}
}

func TestGroqFallsBackToJSONObject(t *testing.T) {
	var calls atomic.Int32
	var formats []string
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		calls.Add(1)
		var body struct {
			ResponseFormat struct{ Type string } `json:"response_format"`
			Messages       []chatMessage         `json:"messages"`
		}
		_ = json.NewDecoder(r.Body).Decode(&body)
		formats = append(formats, body.ResponseFormat.Type)
		if body.ResponseFormat.Type == "json_schema" {
			w.WriteHeader(400)
			_, _ = w.Write([]byte(`{"error":{"message":"response_format json_schema is not supported with this model"}}`))
			return
		}
		if !strings.Contains(body.Messages[0].Content, `"type":"object"`) {
			t.Errorf("schema missing from the prompt: %s", body.Messages[0].Content)
		}
		_, _ = w.Write([]byte(chatOK(`{"a":1}`)))
	}))
	defer srv.Close()
	g := NewGroq(GroqConfig{APIKey: "k", BaseURL: srv.URL})
	for i := 0; i < 2; i++ {
		if out, err := g.JSON(context.Background(), testReq); err != nil || out != `{"a":1}` {
			t.Fatalf("out=%q err=%v", out, err)
		}
	}
	// First call: schema then object; the second goes straight to json_object.
	if got := strings.Join(formats, ","); got != "json_schema,json_object,json_object" {
		t.Errorf("formats %s", got)
	}
}

func TestGroqOtherBadRequestIsNotRetried(t *testing.T) {
	var calls atomic.Int32
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		calls.Add(1)
		w.WriteHeader(400)
		_, _ = w.Write([]byte(`{"error":{"message":"bad model"}}`))
	}))
	defer srv.Close()
	g := NewGroq(GroqConfig{APIKey: "k", BaseURL: srv.URL})
	_, err := g.JSON(context.Background(), testReq)
	if !errors.Is(err, errGroq) || calls.Load() != 1 {
		t.Errorf("err=%v calls=%d", err, calls.Load())
	}
}

func TestGroqServerError(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) { w.WriteHeader(503) }))
	defer srv.Close()
	g := NewGroq(GroqConfig{APIKey: "k", BaseURL: srv.URL})
	_, err := g.JSON(context.Background(), testReq)
	var se *groqStatusError
	if !errors.Is(err, errGroq) || !errors.As(err, &se) || se.Status != 503 {
		t.Errorf("err=%v", err)
	}
}

func TestGroqTruncatedOrEmptyAnswer(t *testing.T) {
	for name, body := range map[string]string{
		"length": `{"choices":[{"finish_reason":"length","message":{"content":"{"}}]}`,
		"empty":  chatOK("  "),
		"none":   `{"choices":[]}`,
	} {
		srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) { _, _ = w.Write([]byte(body)) }))
		g := NewGroq(GroqConfig{APIKey: "k", BaseURL: srv.URL})
		if _, err := g.JSON(context.Background(), testReq); !errors.Is(err, errGroq) {
			t.Errorf("%s: err=%v", name, err)
		}
		srv.Close()
	}
}

func TestGroqContextTimeout(t *testing.T) {
	release := make(chan struct{})
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		select {
		case <-release:
		case <-r.Context().Done():
		}
	}))
	defer srv.Close()
	defer close(release)
	g := NewGroq(GroqConfig{APIKey: "k", BaseURL: srv.URL})
	ctx, cancel := context.WithTimeout(context.Background(), 50*time.Millisecond)
	defer cancel()
	start := time.Now()
	_, err := g.JSON(ctx, testReq)
	if !errors.Is(err, errGroq) || time.Since(start) > 3*time.Second {
		t.Errorf("err=%v after %v", err, time.Since(start))
	}
}

func TestGroqDisabledWithoutKey(t *testing.T) {
	if NewGroq(GroqConfig{}) != nil {
		t.Error("client built without a key")
	}
}

// Groq refuses answers with a missing field, but returns them: they are used when they parse.
func TestGroqFailedGenerationIsHandedOver(t *testing.T) {
	answer := `{"headline":"h","summary":"s","recommendations":["r"]}`
	var calls atomic.Int32
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		calls.Add(1)
		w.WriteHeader(http.StatusBadRequest)
		_ = json.NewEncoder(w).Encode(map[string]any{"error": map[string]any{
			"message": "Generated JSON does not match the expected schema", "code": "json_validate_failed", "failed_generation": answer}})
	}))
	defer srv.Close()
	g := NewGroq(GroqConfig{APIKey: "k", BaseURL: srv.URL})
	rep, err := aiGenerate(context.Background(), g, testReq, parseReport)
	if err != nil || rep.Headline != "h" || calls.Load() != 1 {
		t.Errorf("rep=%+v err=%v calls=%d", rep, err, calls.Load())
	}
}

func TestAIGenerateRetriesDroppedConnection(t *testing.T) {
	var calls atomic.Int32
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if calls.Add(1) == 1 {
			panic(http.ErrAbortHandler)
		}
		_, _ = w.Write([]byte(chatOK(`{"headline":"h","summary":"s","recommendations":["r"]}`)))
	}))
	defer srv.Close()
	g := NewGroq(GroqConfig{APIKey: "k", BaseURL: srv.URL})
	if rep, err := aiGenerate(context.Background(), g, testReq, parseReport); err != nil || rep.Headline != "h" {
		t.Errorf("rep=%+v err=%v calls=%d", rep, err, calls.Load())
	}
}
