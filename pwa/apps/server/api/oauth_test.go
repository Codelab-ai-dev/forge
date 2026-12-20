package api

import (
	"crypto/sha256"
	"encoding/base64"
	"slices"
	"testing"
)

func TestValidRedirectURI(t *testing.T) {
	for raw, want := range map[string]bool{
		"https://claude.ai/api/mcp/auth_callback":      true,
		"https://chatgpt.com/connector_platform_oauth": true,
		"http://localhost:7777/oauth/callback":         true,
		"http://127.0.0.1:33418/callback":              true,
		"http://[::1]:8080/cb":                         true,
		"cursor://anysphere.cursor-mcp/oauth/callback": true,
		"http://evil.example/cb":                       false,
		"javascript:alert(1)":                          false,
		"data:text/html,hi":                            false,
		"https://x.example/cb#frag":                    false,
		"/relative":                                    false,
		"https:///nohost":                              false,
	} {
		if got := validRedirectURI(raw); got != want {
			t.Errorf("%s: %v", raw, got)
		}
	}
}

func TestRedirectAllowed(t *testing.T) {
	reg := []string{"https://claude.ai/api/mcp/auth_callback", "http://127.0.0.1:5000/cb"}
	for raw, want := range map[string]bool{
		"https://claude.ai/api/mcp/auth_callback":          true,
		"https://claude.ai/api/mcp/auth_callback?x=1":      false,
		"https://claude.ai.evil.com/api/mcp/auth_callback": false,
		"http://127.0.0.1:61234/cb":                        true,
		"http://127.0.0.1:61234/other":                     false,
		"http://localhost:5000/cb":                         false,
	} {
		if got := redirectAllowed(reg, raw); got != want {
			t.Errorf("%s: %v", raw, got)
		}
	}
}

func TestPKCE(t *testing.T) {
	verifier := "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk"
	sum := sha256.Sum256([]byte(verifier))
	challenge := base64.RawURLEncoding.EncodeToString(sum[:])
	if !pkceMatches(verifier, challenge) || pkceMatches(verifier+"x", challenge) || pkceMatches("short", challenge) {
		t.Error("pkce")
	}
}

func TestGrantedScopes(t *testing.T) {
	for scope, want := range map[string][]string{
		"":                        allScopes,
		"openid offline_access":   allScopes,
		"forge.read":              {scopeRead},
		"forge.drafts":            {scopeRead, scopeDrafts},
		"forge.read forge.read x": {scopeRead},
	} {
		if got := grantedScopes(scope); !slices.Equal(got, want) {
			t.Errorf("%q: %v", scope, got)
		}
	}
}
