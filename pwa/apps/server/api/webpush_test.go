package api

import (
	"bytes"
	"crypto/aes"
	"crypto/cipher"
	"crypto/ecdh"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/hkdf"
	"crypto/rand"
	"crypto/sha256"
	"encoding/json"
	"math/big"
	"strings"
	"testing"
	"time"
)

func mustB64(t *testing.T, s string) []byte {
	t.Helper()
	b, err := b64.DecodeString(s)
	if err != nil {
		t.Fatal(err)
	}
	return b
}

// RFC 8291 Appendix A: fixed keys and salt give an exact message.
func TestEncryptRFC8291Vector(t *testing.T) {
	asPriv, err := ecdh.P256().NewPrivateKey(mustB64(t, "yfWPiYE-n46HLnH0KqZOF1fJJU3MYrct3AELtAQ-oRw"))
	if err != nil {
		t.Fatal(err)
	}
	uaPublic := mustB64(t, "BCVxsr7N_eNgVRqvHtD0zTZsEc6-VV-JvLexhqUzORcxaOzi6-AYWXvTBHm4bjyPjs7Vd8pZGH6SRpkNtoIAiw4")
	auth := mustB64(t, "BTBZMqHH6r4Tts7J_aSIgg")
	salt := mustB64(t, "DGv6ra1nlYgDCS1FRnbzlw")
	got, err := encryptWith([]byte("When I grow up, I want to be a watermelon"), uaPublic, auth, asPriv, salt)
	if err != nil {
		t.Fatal(err)
	}
	want := "DGv6ra1nlYgDCS1FRnbzlwAAEABBBP4z9KsN6nGRTbVYI_c7VJSPQTBtkgcy27mlmlMoZIIgDll6e3vCYLocInmYWAmS6TlzAC8wEqKK6PBru3jl7A_yl95bQpu6cVPTpK4Mqgkf1CXztLVBSt2Ks3oZwbuwXPXLWyouBWLVWGNWQexSgSxsj_Qulcy4a-fN"
	if b64.EncodeToString(got) != want {
		t.Fatalf("ciphertext differs from RFC 8291 Appendix A:\n got %s\nwant %s", b64.EncodeToString(got), want)
	}
}

// decrypt is an independent receiver (RFC 8291 section 3.4 from the user agent side).
func decrypt(t *testing.T, msg []byte, uaPriv *ecdh.PrivateKey, auth []byte) []byte {
	t.Helper()
	salt, idlen := msg[:16], int(msg[20])
	asPublic := msg[21 : 21+idlen]
	body := msg[21+idlen:]
	asPub, err := ecdh.P256().NewPublicKey(asPublic)
	if err != nil {
		t.Fatal(err)
	}
	secret, _ := uaPriv.ECDH(asPub)
	info := append(append([]byte("WebPush: info\x00"), uaPriv.PublicKey().Bytes()...), asPublic...)
	prk := hmacHKDF(auth, secret)
	ikm := expand(prk, info, 32)
	prk2 := hmacHKDF(salt, ikm)
	block, _ := aes.NewCipher(expand(prk2, []byte("Content-Encoding: aes128gcm\x00"), 16))
	gcm, _ := cipher.NewGCM(block)
	plain, err := gcm.Open(nil, expand(prk2, []byte("Content-Encoding: nonce\x00"), 12), body, nil)
	if err != nil {
		t.Fatal(err)
	}
	if plain[len(plain)-1] != 2 {
		t.Fatal("missing delimiter")
	}
	return plain[:len(plain)-1]
}

func hmacHKDF(salt, ikm []byte) []byte {
	k, _ := hkdf.Extract(sha256.New, ikm, salt)
	return k
}

func expand(prk, info []byte, n int) []byte {
	k, _ := hkdf.Expand(sha256.New, prk, string(info), n)
	return k
}

func TestEncryptRoundTrip(t *testing.T) {
	ua, _ := ecdh.P256().GenerateKey(rand.Reader)
	auth := make([]byte, 16)
	rand.Read(auth)
	plain, _ := json.Marshal(restPayload("es", "Lower Body A", "id"))
	msg, err := encryptPayload(plain, ua.PublicKey().Bytes(), auth)
	if err != nil {
		t.Fatal(err)
	}
	if !bytes.Equal(decrypt(t, msg, ua, auth), plain) {
		t.Fatal("round trip differs")
	}
	if _, err := encryptPayload(make([]byte, 4000), ua.PublicKey().Bytes(), auth); err == nil {
		t.Error("oversized payload accepted")
	}
}

func TestVapidJWT(t *testing.T) {
	key, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	at := time.Unix(1_700_000_000, 0)
	jwt, err := vapidJWT(key, "mailto:a@b.c", "https://push.example.com:8443/send/abc", at)
	if err != nil {
		t.Fatal(err)
	}
	parts := strings.Split(jwt, ".")
	if len(parts) != 3 {
		t.Fatal(jwt)
	}
	h := sha256.Sum256([]byte(parts[0] + "." + parts[1]))
	sig := mustB64(t, parts[2])
	if len(sig) != 64 || !ecdsa.Verify(&key.PublicKey, h[:], new(big.Int).SetBytes(sig[:32]), new(big.Int).SetBytes(sig[32:])) {
		t.Fatal("signature does not verify")
	}
	var claims map[string]any
	if err := json.Unmarshal(mustB64(t, parts[1]), &claims); err != nil {
		t.Fatal(err)
	}
	if claims["aud"] != "https://push.example.com:8443" || claims["sub"] != "mailto:a@b.c" || int64(claims["exp"].(float64)) != at.Add(12*time.Hour).Unix() {
		t.Errorf("claims %v", claims)
	}
	if string(mustB64(t, parts[0])) != `{"typ":"JWT","alg":"ES256"}` {
		t.Error("header")
	}
	if _, err := vapidJWT(key, "mailto:a@b.c", "not a url", at); err == nil {
		t.Error("bad endpoint accepted")
	}
}

func TestVapidKeyRoundTrip(t *testing.T) {
	key, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	raw, _ := key.Bytes()
	back, err := vapidKeyFromScalar(raw)
	if err != nil || !back.Equal(key) {
		t.Fatalf("scalar round trip: %v", err)
	}
	pub, _ := vapidPublic(key)
	if len(mustB64(t, pub)) != 65 {
		t.Error("public key is not an uncompressed point")
	}
}

func TestPayloads(t *testing.T) {
	cases := []struct {
		got  PushPayloadDto
		json string
	}{
		{restPayload("es", "Pierna", "abc"), `{"title":"Descanso terminado","body":"Pierna: toca para seguir con la siguiente serie.","tag":"forge-rest","url":"/train/live/abc"}`},
		{restPayload("en", "Legs", "abc"), `{"title":"Rest is over","body":"Legs: tap to continue with your next set.","tag":"forge-rest","url":"/train/live/abc"}`},
		{testPayload("es"), `{"title":"Avisos activados","body":"Así te avisaremos cuando termine el descanso.","tag":"forge-test","url":"/profile"}`},
		{testPayload("en"), `{"title":"Alerts are on","body":"This is how you'll be told your rest is over.","tag":"forge-test","url":"/profile"}`},
	}
	for _, c := range cases {
		b, _ := json.Marshal(c.got)
		if string(b) != c.json {
			t.Errorf("got %s want %s", b, c.json)
		}
	}
}

func TestSubscriptionValidation(t *testing.T) {
	ua, _ := ecdh.P256().GenerateKey(rand.Reader)
	good := b64.EncodeToString(ua.PublicKey().Bytes())
	auth := b64.EncodeToString(make([]byte, 16))
	check := func(p *Push, endpoint, p256dh, auth string) bool {
		f, _ := parseFields([]byte(`{"endpoint":"` + endpoint + `","keys":{"p256dh":"` + p256dh + `","auth":"` + auth + `"}}`))
		p.validEndpoint(f, "endpoint")
		k := f.obj("keys", false)
		b64Bytes(k, "p256dh", 65)
		b64Bytes(k, "auth", 16)
		return f.done() == nil
	}
	strict, loose := &Push{}, &Push{insecure: true}
	if !check(strict, "https://push.example.com/x", good, auth) {
		t.Error("valid refused")
	}
	for name, ok := range map[string]bool{
		"http://127.0.0.1:1/x": false, "ftp://a/b": false, "/relative": false, "https://": false,
	} {
		if check(strict, name, good, auth) != ok {
			t.Errorf("strict %s", name)
		}
	}
	if !check(loose, "http://127.0.0.1:1/x", good, auth) {
		t.Error("insecure flag ignored")
	}
	if check(strict, "https://a.b/x", good[:20], auth) || check(strict, "https://a.b/x", good, auth[:10]) || check(strict, "https://a.b/x", good, "!!!") {
		t.Error("bad keys accepted")
	}
}
