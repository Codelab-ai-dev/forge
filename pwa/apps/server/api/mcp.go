package api

// MCP endpoint (/mcp, Streamable HTTP, stateless): lets assistants read the
// athlete's training data and create program drafts, which the athlete reviews
// in the app's preview before starting them. Read tools call the JSON API
// internally as the token's user, so they follow the same rules as the app.

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"net/http/httptest"
	"net/url"
	"slices"
	"strconv"
	"time"

	"forge/server/domain"

	"github.com/jackc/pgx/v5"
	"github.com/modelcontextprotocol/go-sdk/auth"
	"github.com/modelcontextprotocol/go-sdk/mcp"
)

const mcpInstructions = `FORGE is a strength training app. These tools read the signed-in athlete's profile, programs, schedule, training history, progress and recovery check-ins, and can create a program as a draft.
- Dates are yyyy-MM-dd in the athlete's calendar; weekdays are ISO (1 = Monday). Loads are in the athlete's unit (profile.preferredUnit).
- Programs: weeks hold the sets, reps and RIR of primary lifts; secondary and accessory exercises keep their own reps. Mobility work is not periodized.
- To propose a program, call list_exercises first and use only its ids, then create_program_draft. The athlete must review the draft in the app (previewUrl) and start it there; you cannot start, edit or delete programs, or log training.
- This is training guidance, not medical advice.`

type mcpCtxKey struct{}

// serveMCP authenticates the bearer token and hands the request to the MCP server.
func (s *Server) serveMCP(w http.ResponseWriter, req *http.Request) {
	verify := func(ctx context.Context, token string, _ *http.Request) (*auth.TokenInfo, error) {
		b, err := s.resolveBearer(ctx, token)
		if err != nil {
			return nil, err
		}
		if b == nil {
			return nil, fmt.Errorf("%w: unknown, expired or revoked token", auth.ErrInvalidToken)
		}
		return &auth.TokenInfo{UserID: b.UserID, Scopes: b.Scopes, Expiration: b.Expires}, nil
	}
	mw := auth.RequireBearerToken(verify, &auth.RequireBearerTokenOptions{ResourceMetadataURL: s.resourceMetadataURL(req), Scopes: []string{scopeRead}})
	mw(http.HandlerFunc(func(w http.ResponseWriter, req *http.Request) {
		if ti := auth.TokenInfoFromContext(req.Context()); ti != nil && s.cfg.RateLimit && !s.mcpCalls.allow(ti.UserID) {
			writeJSON(w, http.StatusTooManyRequests, errorBody{Error: "rate_limited", Message: "Too many requests, slow down."})
			return
		}
		ctx := context.WithValue(req.Context(), mcpCtxKey{}, s.origin(req))
		s.mcpHandler.ServeHTTP(w, req.WithContext(ctx))
	})).ServeHTTP(w, req)
}

func (s *Server) newMCPHandler() http.Handler {
	srv := mcp.NewServer(&mcp.Implementation{Name: "forge", Title: "FORGE", Version: "1.0.0"}, &mcp.ServerOptions{Instructions: mcpInstructions})
	s.addMCPTools(srv)
	return mcp.NewStreamableHTTPHandler(func(*http.Request) *mcp.Server { return srv }, &mcp.StreamableHTTPOptions{Stateless: true, JSONResponse: true,
		// Every request needs a bearer token, so DNS rebinding gains nothing; tunnels to a local server keep working.
		DisableLocalhostProtection: true})
}

// mcpUser is the user of the call's token.
func mcpUser(req *mcp.CallToolRequest) (string, []string, error) {
	if req.Extra == nil || req.Extra.TokenInfo == nil || req.Extra.TokenInfo.UserID == "" {
		return "", nil, errors.New("not authenticated")
	}
	return req.Extra.TokenInfo.UserID, req.Extra.TokenInfo.Scopes, nil
}

// internal calls the JSON API as the user and returns its body; API errors become tool errors.
func (s *Server) internal(ctx context.Context, userID, method, path string) (json.RawMessage, error) {
	var u user
	err := s.db.QueryRow(ctx, `select id, email, email_verified_at is not null, is_coach from users where id = $1`, userID).
		Scan(&u.ID, &u.Email, &u.EmailVerified, &u.IsCoach)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, errors.New("the account no longer exists")
	}
	if err != nil {
		return nil, err
	}
	req := httptest.NewRequestWithContext(context.WithValue(ctx, ctxKey{}, &u), method, path, http.NoBody)
	rec := httptest.NewRecorder()
	s.mux.ServeHTTP(rec, req)
	if rec.Code >= 400 {
		var eb errorBody
		_ = json.Unmarshal(rec.Body.Bytes(), &eb)
		if eb.Error == "onboarding_required" {
			return nil, errors.New("the athlete has not created a profile in FORGE yet")
		}
		return nil, fmt.Errorf("%s (%s)", eb.Message, eb.Error)
	}
	return bytes.Clone(rec.Body.Bytes()), nil
}

func jsonResult(v any) (*mcp.CallToolResult, any, error) {
	b, err := json.Marshal(v)
	if err != nil {
		return nil, nil, err
	}
	return &mcp.CallToolResult{Content: []mcp.Content{&mcp.TextContent{Text: string(b)}}}, nil, nil
}

func readOnly(title string) *mcp.ToolAnnotations {
	f := false
	return &mcp.ToolAnnotations{Title: title, ReadOnlyHint: true, OpenWorldHint: &f}
}

func validDate(name, v string) error {
	if v != "" && !domain.IsDate(v) {
		return fmt.Errorf("%s must be a yyyy-MM-dd date", name)
	}
	return nil
}

type (
	noArgs    struct{}
	rangeArgs struct {
		From string `json:"from,omitempty" jsonschema:"first date, yyyy-MM-dd"`
		To   string `json:"to,omitempty" jsonschema:"last date, yyyy-MM-dd"`
	}
	idArgs struct {
		ID string `json:"id" jsonschema:"the id"`
	}
	historyArgs struct {
		Limit    int    `json:"limit,omitempty" jsonschema:"sessions to return, 1-50 (default 20)"`
		BeforeID string `json:"beforeId,omitempty" jsonschema:"for the next page: the id of the last session already read"`
	}
	weeklyArgs struct {
		Weeks int `json:"weeks,omitempty" jsonschema:"number of weeks up to this one, 1-52 (default 8)"`
	}
	exerciseArgs struct {
		ExerciseID string `json:"exerciseId,omitempty" jsonschema:"an exercise id for its full history; omit for a summary of every exercise trained"`
	}
	draftArgs struct {
		Program domain.ProgramDocument `json:"program" jsonschema:"the program; template ids must be null and exercise ids must come from list_exercises"`
	}
)

func (s *Server) addMCPTools(srv *mcp.Server) {
	get := func(name, title, description, path string) {
		mcp.AddTool(srv, &mcp.Tool{Name: name, Description: description, Annotations: readOnly(title)},
			func(ctx context.Context, req *mcp.CallToolRequest, _ noArgs) (*mcp.CallToolResult, any, error) {
				uid, _, err := mcpUser(req)
				if err != nil {
					return nil, nil, err
				}
				raw, err := s.internal(ctx, uid, http.MethodGet, path)
				if err != nil {
					return nil, nil, err
				}
				return jsonResult(raw)
			})
	}

	mcp.AddTool(srv, &mcp.Tool{Name: "get_profile", Description: "The athlete's profile (experience, goals, gym days, injuries, preferred unit) and today's date.", Annotations: readOnly("Athlete profile")},
		func(ctx context.Context, req *mcp.CallToolRequest, _ noArgs) (*mcp.CallToolResult, any, error) {
			uid, _, err := mcpUser(req)
			if err != nil {
				return nil, nil, err
			}
			raw, err := s.internal(ctx, uid, http.MethodGet, "/api/auth/me")
			if err != nil {
				return nil, nil, err
			}
			var me struct {
				Athlete json.RawMessage `json:"athlete"`
			}
			if err := json.Unmarshal(raw, &me); err != nil {
				return nil, nil, err
			}
			return jsonResult(map[string]any{"athlete": me.Athlete, "serverDate": domain.FormatDate(now())})
		})

	mcp.AddTool(srv, &mcp.Tool{Name: "get_current_program",
		Description: "The active program with its phases and week rules, and its scheduled workouts between from and to (default: the last 7 days to 28 days ahead). Each workout has an id for get_workout_plan.",
		Annotations: readOnly("Current program and schedule")},
		func(ctx context.Context, req *mcp.CallToolRequest, in rangeArgs) (*mcp.CallToolResult, any, error) {
			uid, _, err := mcpUser(req)
			if err != nil {
				return nil, nil, err
			}
			if err := errors.Join(validDate("from", in.From), validDate("to", in.To)); err != nil {
				return nil, nil, err
			}
			today := domain.FormatDate(now())
			if in.From == "" {
				in.From = domain.AddDays(today, -7)
			}
			if in.To == "" {
				in.To = domain.AddDays(today, 28)
			}
			raw, err := s.internal(ctx, uid, http.MethodGet, "/api/programs/active")
			if err != nil {
				return nil, nil, err
			}
			var active map[string]json.RawMessage
			if err := json.Unmarshal(raw, &active); err != nil || active == nil {
				return jsonResult(map[string]any{"program": nil, "message": "The athlete has no active program."})
			}
			var schedule []map[string]any
			_ = json.Unmarshal(active["schedule"], &schedule)
			kept := []map[string]any{}
			for _, w := range schedule {
				if d, _ := w["scheduledDate"].(string); d >= in.From && d <= in.To {
					kept = append(kept, w)
				}
			}
			out := map[string]any{"from": in.From, "to": in.To, "schedule": kept}
			for k, v := range active {
				if k != "schedule" {
					out[k] = v
				}
			}
			return jsonResult(out)
		})

	get("list_programs", "Programs", "Every program of the athlete with its status (draft, active, paused, completed, archived).", "/api/programs")

	mcp.AddTool(srv, &mcp.Tool{Name: "get_program", Description: "A program's full document: phases, week rules and the sessions of each weekday with their exercises (with names).", Annotations: readOnly("Program detail")},
		func(ctx context.Context, req *mcp.CallToolRequest, in idArgs) (*mcp.CallToolResult, any, error) {
			uid, _, err := mcpUser(req)
			if err != nil {
				return nil, nil, err
			}
			if !isUUID(in.ID) {
				return nil, nil, errors.New("id must be a program id from list_programs")
			}
			raw, err := s.internal(ctx, uid, http.MethodGet, "/api/programs/"+in.ID+"/document")
			if err != nil {
				return nil, nil, err
			}
			names, err := s.exerciseNames(ctx, uid)
			if err != nil {
				return nil, nil, err
			}
			return jsonResult(map[string]any{"program": json.RawMessage(raw), "exerciseNames": names})
		})

	mcp.AddTool(srv, &mcp.Tool{Name: "get_workout_plan", Description: "What a scheduled workout asks for: each exercise with its sets, reps, RIR and rest for that week, and the previous performance.", Annotations: readOnly("Workout plan")},
		func(ctx context.Context, req *mcp.CallToolRequest, in idArgs) (*mcp.CallToolResult, any, error) {
			uid, _, err := mcpUser(req)
			if err != nil {
				return nil, nil, err
			}
			if !isUUID(in.ID) {
				return nil, nil, errors.New("id must be a scheduled workout id from get_current_program")
			}
			raw, err := s.internal(ctx, uid, http.MethodGet, "/api/scheduled/"+in.ID+"/plan")
			if err != nil {
				return nil, nil, err
			}
			return jsonResult(json.RawMessage(raw))
		})

	mcp.AddTool(srv, &mcp.Tool{Name: "get_training_history", Description: "Finished training sessions, newest first, with their exercises and sets (weight, reps, RIR).", Annotations: readOnly("Training history")},
		func(ctx context.Context, req *mcp.CallToolRequest, in historyArgs) (*mcp.CallToolResult, any, error) {
			uid, _, err := mcpUser(req)
			if err != nil {
				return nil, nil, err
			}
			q := url.Values{"limit": {strconv.Itoa(min(max(in.Limit, 1), 50))}}
			if in.Limit == 0 {
				q.Set("limit", "20")
			}
			if in.BeforeID != "" {
				if !isUUID(in.BeforeID) {
					return nil, nil, errors.New("beforeId must be a session id")
				}
				q.Set("beforeId", in.BeforeID)
			}
			raw, err := s.internal(ctx, uid, http.MethodGet, "/api/history/sessions?"+q.Encode())
			if err != nil {
				return nil, nil, err
			}
			return jsonResult(json.RawMessage(raw))
		})

	mcp.AddTool(srv, &mcp.Tool{Name: "get_weekly_progress", Description: "Weekly training volume and plan adherence for recent weeks.", Annotations: readOnly("Weekly progress")},
		func(ctx context.Context, req *mcp.CallToolRequest, in weeklyArgs) (*mcp.CallToolResult, any, error) {
			uid, _, err := mcpUser(req)
			if err != nil {
				return nil, nil, err
			}
			weeks := 8
			if in.Weeks > 0 {
				weeks = min(in.Weeks, 52)
			}
			raw, err := s.internal(ctx, uid, http.MethodGet, fmt.Sprintf("/api/progress/weekly?weeks=%d&today=%s", weeks, domain.FormatDate(now())))
			if err != nil {
				return nil, nil, err
			}
			return jsonResult(json.RawMessage(raw))
		})

	mcp.AddTool(srv, &mcp.Tool{Name: "get_exercise_progress", Description: "Without exerciseId: every trained exercise with its best marks. With exerciseId: its history (estimated 1RM, top weight, volume) and personal records.", Annotations: readOnly("Exercise progress")},
		func(ctx context.Context, req *mcp.CallToolRequest, in exerciseArgs) (*mcp.CallToolResult, any, error) {
			uid, _, err := mcpUser(req)
			if err != nil {
				return nil, nil, err
			}
			path := "/api/progress/exercises"
			if in.ExerciseID != "" {
				if !isUUID(in.ExerciseID) {
					return nil, nil, errors.New("exerciseId must be an exercise id")
				}
				path += "/" + in.ExerciseID
			}
			raw, err := s.internal(ctx, uid, http.MethodGet, path)
			if err != nil {
				return nil, nil, err
			}
			return jsonResult(json.RawMessage(raw))
		})

	mcp.AddTool(srv, &mcp.Tool{Name: "get_recovery_checkins", Description: "Daily recovery check-ins (sleep, energy, fatigue, soreness, stress, joint discomfort) and their rating, from from to to (default: the last 30 days).", Annotations: readOnly("Recovery check-ins")},
		func(ctx context.Context, req *mcp.CallToolRequest, in rangeArgs) (*mcp.CallToolResult, any, error) {
			uid, _, err := mcpUser(req)
			if err != nil {
				return nil, nil, err
			}
			if err := errors.Join(validDate("from", in.From), validDate("to", in.To)); err != nil {
				return nil, nil, err
			}
			q := url.Values{}
			if in.From != "" {
				q.Set("from", in.From)
			}
			if in.To != "" {
				q.Set("to", in.To)
			}
			raw, err := s.internal(ctx, uid, http.MethodGet, "/api/recovery/checkins?"+q.Encode())
			if err != nil {
				return nil, nil, err
			}
			return jsonResult(json.RawMessage(raw))
		})

	get("get_body_weight", "Body weight", "The athlete's body weight measurements.", "/api/athlete/measurements")
	get("list_program_templates", "Built-in programs", "The built-in programs of the app, as a reference.", "/api/programs/blueprints")

	mcp.AddTool(srv, &mcp.Tool{Name: "list_exercises", Description: "The exercise and mobility library the athlete can use, with ids for create_program_draft: category (strength, core, carry, plyometric, cardio), muscles, load type and whether it is unilateral.", Annotations: readOnly("Exercise library")},
		func(ctx context.Context, req *mcp.CallToolRequest, _ noArgs) (*mcp.CallToolResult, any, error) {
			uid, _, err := mcpUser(req)
			if err != nil {
				return nil, nil, err
			}
			ex, err := s.internal(ctx, uid, http.MethodGet, "/api/library/exercises")
			if err != nil {
				return nil, nil, err
			}
			mob, err := s.internal(ctx, uid, http.MethodGet, "/api/library/mobility")
			if err != nil {
				return nil, nil, err
			}
			var exercises, mobility []map[string]any
			_ = json.Unmarshal(ex, &exercises)
			_ = json.Unmarshal(mob, &mobility)
			pick := func(list []map[string]any, keys ...string) []map[string]any {
				out := make([]map[string]any, 0, len(list))
				for _, e := range list {
					m := map[string]any{}
					for _, k := range keys {
						if v, ok := e[k]; ok && v != nil {
							m[k] = v
						}
					}
					out = append(out, m)
				}
				return out
			}
			return jsonResult(map[string]any{
				"exercises": pick(exercises, "id", "name", "category", "bodyRegion", "primaryMuscles", "secondaryMuscles", "loadType", "isUnilateral"),
				"mobility":  pick(mobility, "id", "name", "zone", "level", "initialDosage"),
			})
		})

	f := false
	mcp.AddTool(srv, &mcp.Tool{Name: "create_program_draft",
		Description: "Creates a program as a draft for the athlete. It does not change the current program or the calendar: the athlete reviews it in the app (previewUrl), may adjust it and starts it there. " +
			"Rules: 1-104 weeks numbered 1..durationWeeks once each; phases cover the weeks in order; weekdays 1-7, one session per weekday; roles primary (sets, reps and RIR from the week), secondary or accessory (own reps); reps or durationSeconds or distanceMeters per exercise.",
		Annotations: &mcp.ToolAnnotations{Title: "Create program draft", DestructiveHint: &f, OpenWorldHint: &f}},
		func(ctx context.Context, req *mcp.CallToolRequest, in draftArgs) (*mcp.CallToolResult, any, error) {
			uid, scopes, err := mcpUser(req)
			if err != nil {
				return nil, nil, err
			}
			if !slices.Contains(scopes, scopeDrafts) {
				return nil, nil, errors.New("this connection may only read; reconnect and allow creating drafts")
			}
			return s.createDraftTool(ctx, uid, &in.Program)
		})
}

func (s *Server) exerciseNames(ctx context.Context, userID string) (map[string]string, error) {
	rows, err := s.db.Query(ctx, `select id::text, name from exercises where owner_user_id is null or owner_user_id = $1
		union all select id::text, name from mobility_exercises where owner_user_id is null or owner_user_id = $1`, userID)
	if err != nil {
		return nil, err
	}
	out := map[string]string{}
	var id, name string
	_, err = pgx.ForEachRow(rows, []any{&id, &name}, func() error { out[id] = name; return nil })
	return out, err
}

func (s *Server) createDraftTool(ctx context.Context, userID string, doc *domain.ProgramDocument) (*mcp.CallToolResult, any, error) {
	var athleteID string
	err := s.db.QueryRow(ctx, `select id from athletes where user_id = $1`, userID).Scan(&athleteID)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, nil, errors.New("the athlete has not created a profile in FORGE yet")
	}
	if err != nil {
		return nil, nil, err
	}
	for i := range doc.Templates {
		doc.Templates[i].ID = nil
	}
	doc.Normalize()
	if is := domain.ValidateProgramDocument(doc); is != nil {
		return nil, nil, errors.New("invalid program: " + is.Text)
	}
	id, err := inTx(ctx, s.db, func(tx DB) (string, error) {
		if err := checkExerciseRefs(ctx, tx, userID, doc); err != nil {
			return "", err
		}
		return insertProgram(ctx, tx, programScope{AthleteID: &athleteID, Status: "draft"}, doc)
	})
	var fe *ForgeError
	if errors.As(err, &fe) {
		return nil, nil, errors.New(fe.Message)
	}
	if err != nil {
		return nil, nil, err
	}
	origin, _ := ctx.Value(mcpCtxKey{}).(string)
	return jsonResult(map[string]any{
		"programId":  id,
		"status":     "draft",
		"previewUrl": origin + "/programs/" + id + "/preview",
		"message":    "Draft created. Ask the athlete to open previewUrl to review it, adjust it and start it.",
		"createdAt":  now().Format(time.RFC3339),
	})
}
