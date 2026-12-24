// Command server runs the FORGE API and serves the built PWA.
package main

import (
	"bufio"
	"context"
	"errors"
	"fmt"
	"io"
	"log/slog"
	"net"
	"net/http"
	"os"
	"os/signal"
	"strconv"
	"strings"
	"syscall"
	"time"

	"forge/server/api"
	"forge/server/store"
)

func env(key, fallback string) string {
	if v, ok := os.LookupEnv(key); ok && v != "" {
		return v
	}
	return fallback
}

func logLevel() slog.Level {
	var l slog.Level
	if err := l.UnmarshalText([]byte(env("LOG_LEVEL", "info"))); err != nil {
		return slog.LevelInfo
	}
	return l
}

const usage = `forge-server: FORGE API and PWA server

Usage:
  forge-server                         start the server (configuration in environment variables)
  forge-server reset-password <email>  read a new password from stdin, set it and sign the user out everywhere
  forge-server help                    show this help
`

func main() {
	log := slog.New(slog.NewJSONHandler(os.Stdout, &slog.HandlerOptions{Level: logLevel()}))
	if len(os.Args) > 1 {
		switch os.Args[1] {
		case "help", "-h", "--help":
			fmt.Print(usage)
			return
		case "reset-password":
			if len(os.Args) != 3 {
				fmt.Fprint(os.Stderr, usage)
				os.Exit(2)
			}
			if err := resetPassword(os.Args[2], os.Stdin, os.Stderr); err != nil {
				fmt.Fprintln(os.Stderr, "error:", err)
				os.Exit(1)
			}
			return
		default:
			fmt.Fprintf(os.Stderr, "unknown command %q\n\n%s", os.Args[1], usage)
			os.Exit(2)
		}
	}
	if err := run(log); err != nil {
		log.Error("server stopped", "err", err)
		os.Exit(1)
	}
}

// resetPassword implements `forge-server reset-password <email>`.
func resetPassword(email string, in io.Reader, out io.Writer) error {
	url := os.Getenv("DATABASE_URL")
	if url == "" {
		return errors.New("DATABASE_URL is required")
	}
	fmt.Fprint(out, "New password (min 10 characters): ")
	line, err := bufio.NewReader(in).ReadString('\n')
	if err != nil && line == "" {
		return errors.New("no password on stdin")
	}
	password := strings.TrimRight(line, "\r\n")
	ctx, stop := signal.NotifyContext(context.Background(), syscall.SIGINT, syscall.SIGTERM)
	defer stop()
	pool, err := store.Connect(ctx, url)
	if err != nil {
		return err
	}
	defer pool.Close()
	if err := api.ResetUserPassword(ctx, pool, email, password); err != nil {
		return err
	}
	fmt.Fprintln(out, "\nPassword updated; all sessions were closed.")
	return nil
}

// mailerFromEnv builds the mailer: SMTP_*, or the log mailer with MAIL_LOG=true.
func mailerFromEnv(log *slog.Logger, publicURL string) (api.Mailer, error) {
	if os.Getenv("SMTP_HOST") != "" {
		if publicURL == "" {
			return nil, errors.New("PUBLIC_URL is required when SMTP_HOST is set")
		}
		return api.NewSMTPMailer(api.SMTPConfig{
			Host: os.Getenv("SMTP_HOST"), Port: env("SMTP_PORT", "587"),
			User: os.Getenv("SMTP_USER"), Password: os.Getenv("SMTP_PASSWORD"),
			From: os.Getenv("SMTP_FROM"),
			// Test-only: SMTP_TLS=none speaks plain SMTP to a local fake server.
			TLS: os.Getenv("SMTP_TLS"),
		})
	}
	if os.Getenv("MAIL_LOG") == "true" {
		return api.LogMailer{Log: log}, nil
	}
	return nil, nil
}

func run(log *slog.Logger) error {
	url := os.Getenv("DATABASE_URL")
	if url == "" {
		return errors.New("DATABASE_URL is required")
	}
	production := os.Getenv("NODE_ENV") == "production" || os.Getenv("APP_ENV") == "production"
	secure := production
	if v := os.Getenv("COOKIE_SECURE"); v != "" {
		secure = v == "true"
	}

	ctx, stop := signal.NotifyContext(context.Background(), syscall.SIGINT, syscall.SIGTERM)
	defer stop()

	pool, err := store.Connect(ctx, url)
	if err != nil {
		return err
	}
	defer pool.Close()
	if err := api.EnsureLibraries(ctx, pool); err != nil {
		return err
	}
	if err := api.PurgeExpiredSessions(ctx, pool); err != nil {
		return err
	}

	push, err := api.NewPush(ctx, pool, api.PushConfig{
		Subject:    os.Getenv("VAPID_SUBJECT"),
		PrivateKey: os.Getenv("VAPID_PRIVATE_KEY"),
		// Test-only: lets the contract tests use a local http:// push service.
		AllowInsecureEndpoints: os.Getenv("PUSH_ALLOW_INSECURE_ENDPOINTS") == "true",
	}, log)
	if err != nil {
		return err
	}
	if push != nil {
		go push.RunScheduler(ctx, pool, time.Second)
		log.Info("web push enabled")
	}

	publicURL := strings.TrimRight(os.Getenv("PUBLIC_URL"), "/")
	mailer, err := mailerFromEnv(log, publicURL)
	if err != nil {
		return err
	}
	if mailer != nil && publicURL == "" {
		publicURL = "http://localhost:" + env("PORT", "3000") // MAIL_LOG only: links for local development
	}
	if mailer != nil {
		log.Info("email enabled", "public_url", publicURL)
	}

	var groq *api.Groq
	if key := os.Getenv("GROQ_API_KEY"); key != "" {
		groq = api.NewGroq(api.GroqConfig{APIKey: key, Model: env("GROQ_MODEL", api.DefaultGroqModel),
			BaseURL: env("GROQ_BASE_URL", api.DefaultGroqBaseURL), Log: log})
		log.Info("ai analysis enabled", "model", groq.Model())
	}
	aiLimit, err := strconv.Atoi(env("AI_DAILY_LIMIT", "20"))
	if err != nil || aiLimit < 1 {
		return errors.New("AI_DAILY_LIMIT must be a positive integer")
	}

	if os.Getenv("SCIENCE_SYNC") == "true" {
		// PUBMED_BASE_URL is test-only: lets the contract tests use a fake E-utilities server.
		go api.RunScience(ctx, pool, api.PubMed{Base: os.Getenv("PUBMED_BASE_URL")}, log)
		log.Info("science sync enabled")
	}
	handler := api.New(pool, api.Config{
		SecureCookies:     secure,
		AllowRegistration: env("ALLOW_REGISTRATION", "true") == "true",
		WebDir:            env("WEB_DIR", "../web/dist"),
		RateLimit:         env("RATE_LIMIT", "true") == "true",
		TrustProxy:        env("TRUST_PROXY", "false") == "true",
		Push:              push,
		Mailer:            mailer,
		PublicURL:         publicURL,
		Groq:              groq,
		AIDailyLimit:      aiLimit,
		Log:               log,
	})
	addr := net.JoinHostPort(env("HOST", "0.0.0.0"), env("PORT", "3000"))
	srv := &http.Server{
		Addr:              addr,
		Handler:           handler,
		ReadHeaderTimeout: 10 * time.Second,
		ReadTimeout:       30 * time.Second,
		WriteTimeout:      60 * time.Second,
		IdleTimeout:       90 * time.Second,
	}
	errc := make(chan error, 1)
	go func() { errc <- srv.ListenAndServe() }()
	log.Info("listening", "addr", addr)
	select {
	case err := <-errc:
		return err
	case <-ctx.Done():
	}
	shutdown, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	return srv.Shutdown(shutdown)
}
