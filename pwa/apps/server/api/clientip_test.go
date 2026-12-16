package api

import (
	"net/http/httptest"
	"testing"
)

func TestClientIP(t *testing.T) {
	req := httptest.NewRequest("POST", "/api/auth/login", nil)
	req.RemoteAddr = "10.0.0.5:41234"
	// A client trying to spoof its address, then Traefik appending the real one.
	req.Header.Add("X-Forwarded-For", "1.2.3.4, 203.0.113.7")

	direct := &Server{cfg: Config{TrustProxy: false}}
	if got := direct.clientIP(req); got != "10.0.0.5" {
		t.Errorf("without proxy: got %q, want the TCP peer", got)
	}
	proxied := &Server{cfg: Config{TrustProxy: true}}
	if got := proxied.clientIP(req); got != "203.0.113.7" {
		t.Errorf("behind proxy: got %q, want the entry the proxy appended", got)
	}
	req.Header.Del("X-Forwarded-For")
	if got := proxied.clientIP(req); got != "10.0.0.5" {
		t.Errorf("behind proxy without header: got %q", got)
	}
}
