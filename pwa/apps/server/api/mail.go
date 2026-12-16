package api

import (
	"bytes"
	"context"
	"crypto/rand"
	"crypto/tls"
	"encoding/hex"
	"errors"
	"fmt"
	"html"
	"log/slog"
	"mime"
	"mime/quotedprintable"
	"net"
	"net/mail"
	"net/smtp"
	"strings"
	"time"
)

// Mail is one outgoing message: plain text plus HTML alternative.
type Mail struct {
	To      string
	Subject string
	Text    string
	HTML    string
}

// Mailer sends email. Implementations must be safe for concurrent use.
type Mailer interface {
	Send(ctx context.Context, m Mail) error
}

// SMTPConfig configures the SMTP mailer.
type SMTPConfig struct {
	Host     string
	Port     string // 587 (STARTTLS, default) or 465 (implicit TLS)
	User     string
	Password string
	From     string // "FORGE <no-reply@example.com>"
	// TLS "none" speaks plain SMTP (test-only, for a local fake server).
	TLS string
}

const (
	smtpDialTimeout = 10 * time.Second
	smtpTotalTime   = 30 * time.Second
)

// SMTPMailer sends through an SMTP relay using only the standard library.
type SMTPMailer struct {
	cfg  SMTPConfig
	from *mail.Address
}

func NewSMTPMailer(cfg SMTPConfig) (*SMTPMailer, error) {
	if cfg.Host == "" {
		return nil, errors.New("SMTP_HOST is required")
	}
	if cfg.Port == "" {
		cfg.Port = "587"
	}
	if cfg.From == "" {
		return nil, errors.New("SMTP_FROM is required")
	}
	from, err := mail.ParseAddress(cfg.From)
	if err != nil {
		return nil, fmt.Errorf("SMTP_FROM: %w", err)
	}
	return &SMTPMailer{cfg: cfg, from: from}, nil
}

func (m *SMTPMailer) Send(ctx context.Context, msg Mail) error {
	to, err := mail.ParseAddress(msg.To)
	if err != nil {
		return fmt.Errorf("recipient: %w", err)
	}
	body := buildMessage(m.from, to, msg, time.Now(), randomHex(8))
	addr := net.JoinHostPort(m.cfg.Host, m.cfg.Port)
	d := net.Dialer{Timeout: smtpDialTimeout}
	tlsCfg := &tls.Config{ServerName: m.cfg.Host, MinVersion: tls.VersionTLS12}
	conn, err := d.DialContext(ctx, "tcp", addr)
	if err != nil {
		return err
	}
	defer conn.Close()
	_ = conn.SetDeadline(time.Now().Add(smtpTotalTime))
	if m.cfg.Port == "465" && m.cfg.TLS != "none" {
		conn = tls.Client(conn, tlsCfg)
	}
	c, err := smtp.NewClient(conn, m.cfg.Host)
	if err != nil {
		return err
	}
	defer c.Close()
	if err := c.Hello(localName()); err != nil {
		return err
	}
	if m.cfg.TLS != "none" && m.cfg.Port != "465" {
		if ok, _ := c.Extension("STARTTLS"); !ok {
			return errors.New("server does not offer STARTTLS")
		}
		if err := c.StartTLS(tlsCfg); err != nil {
			return err
		}
	}
	if m.cfg.User != "" {
		if err := c.Auth(smtp.PlainAuth("", m.cfg.User, m.cfg.Password, m.cfg.Host)); err != nil {
			return err
		}
	}
	if err := c.Mail(m.from.Address); err != nil {
		return err
	}
	if err := c.Rcpt(to.Address); err != nil {
		return err
	}
	w, err := c.Data()
	if err != nil {
		return err
	}
	if _, err := w.Write(body); err != nil {
		return err
	}
	if err := w.Close(); err != nil {
		return err
	}
	return c.Quit()
}

func localName() string { return "forge.local" }

func randomHex(n int) string {
	b := make([]byte, n)
	_, _ = rand.Read(b)
	return hex.EncodeToString(b)
}

// LogMailer writes the email to the structured log (development).
type LogMailer struct{ Log *slog.Logger }

func (l LogMailer) Send(_ context.Context, m Mail) error {
	l.Log.Info("mail (MAIL_LOG)", "to", m.To, "subject", m.Subject, "text", m.Text)
	return nil
}

// buildMessage renders a multipart/alternative message (text + HTML, UTF-8,
// quoted-printable) with CRLF line endings.
func buildMessage(from, to *mail.Address, m Mail, at time.Time, id string) []byte {
	domain := "forge.local"
	if i := strings.LastIndex(from.Address, "@"); i >= 0 {
		domain = from.Address[i+1:]
	}
	boundary := "forge_" + randomHex(12)
	var b bytes.Buffer
	h := func(k, v string) { b.WriteString(k + ": " + v + "\r\n") }
	h("From", from.String())
	h("To", to.String())
	h("Subject", mime.QEncoding.Encode("utf-8", cleanHeader(m.Subject)))
	h("Date", at.Format(time.RFC1123Z))
	h("Message-ID", "<"+id+"@"+domain+">")
	h("MIME-Version", "1.0")
	h("Auto-Submitted", "auto-generated")
	h("Content-Type", `multipart/alternative; boundary="`+boundary+`"`)
	b.WriteString("\r\n")
	part := func(ct, content string) {
		b.WriteString("--" + boundary + "\r\n")
		b.WriteString("Content-Type: " + ct + "; charset=UTF-8\r\n")
		b.WriteString("Content-Transfer-Encoding: quoted-printable\r\n\r\n")
		w := quotedprintable.NewWriter(&b)
		_, _ = w.Write([]byte(strings.ReplaceAll(strings.ReplaceAll(content, "\r\n", "\n"), "\n", "\r\n")))
		_ = w.Close()
		b.WriteString("\r\n")
	}
	part("text/plain", m.Text)
	part("text/html", m.HTML)
	b.WriteString("--" + boundary + "--\r\n")
	return b.Bytes()
}

func cleanHeader(s string) string {
	return strings.NewReplacer("\r", " ", "\n", " ").Replace(s)
}

// ── Texts ───────────────────────────────────────────────────────────────────

func normalizeLocale(s string) string {
	if strings.HasPrefix(strings.ToLower(s), "en") {
		return "en"
	}
	return "es"
}

func mailShell(title, intro, link, button, outro string) (text, htm string) {
	text = intro + "\n\n" + link + "\n\n" + outro + "\n\nFORGE\n"
	htm = `<!doctype html><html><body style="margin:0;padding:24px;background:#0f1115;font-family:-apple-system,Segoe UI,Roboto,sans-serif;color:#e8eaed">` +
		`<div style="max-width:480px;margin:0 auto;background:#171a21;border-radius:12px;padding:28px">` +
		`<h1 style="margin:0 0 16px;font-size:20px;letter-spacing:.08em">FORGE</h1>` +
		`<h2 style="margin:0 0 12px;font-size:18px">` + html.EscapeString(title) + `</h2>` +
		`<p style="line-height:1.5">` + html.EscapeString(intro) + `</p>` +
		`<p style="margin:24px 0"><a href="` + html.EscapeString(link) + `" style="background:#ff6a3d;color:#111;text-decoration:none;font-weight:600;padding:12px 20px;border-radius:8px;display:inline-block">` +
		html.EscapeString(button) + `</a></p>` +
		`<p style="font-size:13px;color:#9aa0a6;word-break:break-all">` + html.EscapeString(link) + `</p>` +
		`<p style="font-size:13px;color:#9aa0a6;line-height:1.5">` + html.EscapeString(outro) + `</p>` +
		`</div></body></html>`
	return
}

func verifyMail(locale, to, link string) Mail {
	if normalizeLocale(locale) == "en" {
		t, h := mailShell("Confirm your email", "Confirm your email address to finish setting up your FORGE account. The link works for 48 hours.",
			link, "Confirm email", "If you did not create a FORGE account, ignore this message.")
		return Mail{To: to, Subject: "Confirm your FORGE email", Text: t, HTML: h}
	}
	t, h := mailShell("Confirma tu correo", "Confirma tu correo para terminar de configurar tu cuenta de FORGE. El enlace funciona durante 48 horas.",
		link, "Confirmar correo", "Si no creaste una cuenta en FORGE, ignora este mensaje.")
	return Mail{To: to, Subject: "Confirma tu correo de FORGE", Text: t, HTML: h}
}

func resetMail(locale, to, link string) Mail {
	if normalizeLocale(locale) == "en" {
		t, h := mailShell("Reset your password", "We received a request to reset your FORGE password. The link works for 1 hour and can be used once.",
			link, "Choose a new password", "If you did not ask for this, ignore this message: your password does not change.")
		return Mail{To: to, Subject: "Reset your FORGE password", Text: t, HTML: h}
	}
	t, h := mailShell("Restablece tu contraseña", "Recibimos una solicitud para restablecer tu contraseña de FORGE. El enlace funciona durante 1 hora y solo se puede usar una vez.",
		link, "Elegir nueva contraseña", "Si no lo pediste, ignora este mensaje: tu contraseña no cambia.")
	return Mail{To: to, Subject: "Restablece tu contraseña de FORGE", Text: t, HTML: h}
}
