package api

import (
	"bufio"
	"context"
	"io"
	"mime"
	"mime/multipart"
	"net"
	"net/mail"
	"strings"
	"testing"
	"time"
)

func TestBuildMessage(t *testing.T) {
	from, _ := mail.ParseAddress("FORGE <no-reply@forge.example.com>")
	to, _ := mail.ParseAddress("ana@example.com")
	m := verifyMail("es", "ana@example.com", "https://forge.example.com/verify-email?token=abc_-123")
	m.Subject += "\r\nBcc: evil@example.com"
	raw := buildMessage(from, to, m, time.Date(2026, 12, 15, 10, 0, 0, 0, time.UTC), "id1")
	msg, err := mail.ReadMessage(strings.NewReader(string(raw)))
	if err != nil {
		t.Fatal(err)
	}
	if msg.Header.Get("Bcc") != "" {
		t.Error("header injection through the subject")
	}
	subj, err := new(mime.WordDecoder).DecodeHeader(msg.Header.Get("Subject"))
	if err != nil || !strings.HasPrefix(subj, "Confirma tu correo de FORGE") {
		t.Errorf("subject %q: %v", subj, err)
	}
	if msg.Header.Get("Message-ID") != "<id1@forge.example.com>" || msg.Header.Get("MIME-Version") != "1.0" {
		t.Errorf("headers: %v", msg.Header)
	}
	if _, err := msg.Header.Date(); err != nil {
		t.Errorf("date: %v", err)
	}
	mt, params, err := mime.ParseMediaType(msg.Header.Get("Content-Type"))
	if err != nil || mt != "multipart/alternative" {
		t.Fatalf("content type %q %v", mt, err)
	}
	mr := multipart.NewReader(msg.Body, params["boundary"])
	var types []string
	for {
		p, err := mr.NextPart()
		if err == io.EOF {
			break
		}
		if err != nil {
			t.Fatal(err)
		}
		b, _ := io.ReadAll(p)
		types = append(types, p.Header.Get("Content-Type"))
		if !strings.Contains(string(b), "https://forge.example.com/verify-email?token=abc_-123") {
			t.Errorf("%s lacks the link: %s", p.Header.Get("Content-Type"), b)
		}
	}
	if len(types) != 2 || !strings.HasPrefix(types[0], "text/plain") || !strings.HasPrefix(types[1], "text/html") {
		t.Errorf("parts %v", types)
	}
}

func TestMailTexts(t *testing.T) {
	if m := resetMail("en-US", "a@b.co", "https://x/y?token=1"); !strings.Contains(m.Subject, "Reset") {
		t.Errorf("english: %q", m.Subject)
	}
	if m := resetMail("", "a@b.co", "https://x/y?token=1"); !strings.Contains(m.Subject, "Restablece") {
		t.Errorf("spanish default: %q", m.Subject)
	}
	m := verifyMail("en", "a@b.co", `https://x/y?a="<b>`)
	if strings.Contains(m.HTML, `"<b>`) {
		t.Error("link not escaped in HTML")
	}
}

func TestSMTPMailerPlain(t *testing.T) {
	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer ln.Close()
	got := make(chan string, 1)
	go func() {
		c, err := ln.Accept()
		if err != nil {
			return
		}
		defer c.Close()
		r := bufio.NewReader(c)
		say := func(s string) { _, _ = c.Write([]byte(s + "\r\n")) }
		say("220 fake ESMTP")
		var rcpt string
		for {
			line, err := r.ReadString('\n')
			if err != nil {
				return
			}
			up := strings.ToUpper(line)
			switch {
			case strings.HasPrefix(up, "EHLO"), strings.HasPrefix(up, "HELO"):
				say("250 fake")
			case strings.HasPrefix(up, "MAIL"):
				say("250 ok")
			case strings.HasPrefix(up, "RCPT"):
				rcpt = strings.TrimSpace(line)
				say("250 ok")
			case strings.HasPrefix(up, "DATA"):
				say("354 go")
				var sb strings.Builder
				for {
					l, _ := r.ReadString('\n')
					if l == ".\r\n" {
						break
					}
					sb.WriteString(l)
				}
				say("250 queued")
				got <- rcpt + "\n" + sb.String()
			case strings.HasPrefix(up, "QUIT"):
				say("221 bye")
				return
			}
		}
	}()
	host, port, _ := net.SplitHostPort(ln.Addr().String())
	mm, err := NewSMTPMailer(SMTPConfig{Host: host, Port: port, From: "FORGE <no-reply@example.com>", TLS: "none"})
	if err != nil {
		t.Fatal(err)
	}
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	if err := mm.Send(ctx, resetMail("es", "ana@example.com", "https://x/reset-password?token=t")); err != nil {
		t.Fatal(err)
	}
	select {
	case s := <-got:
		if !strings.Contains(s, "RCPT TO:<ana@example.com>") || !strings.Contains(s, "multipart/alternative") {
			t.Errorf("unexpected message:\n%s", s)
		}
	case <-time.After(2 * time.Second):
		t.Fatal("no message received")
	}
}

func TestNewSMTPMailerValidation(t *testing.T) {
	if _, err := NewSMTPMailer(SMTPConfig{Host: "h", From: "not an address"}); err == nil {
		t.Error("bad SMTP_FROM accepted")
	}
	if _, err := NewSMTPMailer(SMTPConfig{Host: "h"}); err == nil {
		t.Error("missing SMTP_FROM accepted")
	}
}
