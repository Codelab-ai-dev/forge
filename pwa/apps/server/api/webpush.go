package api

// Web Push primitives: VAPID (RFC 8292) and message encryption (RFC 8291 over
// the RFC 8188 "aes128gcm" content coding). Stdlib only.

import (
	"crypto/aes"
	"crypto/cipher"
	"crypto/ecdh"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/hkdf"
	"crypto/rand"
	"crypto/sha256"
	"encoding/asn1"
	"encoding/binary"
	"encoding/json"
	"errors"
	"math/big"
	"net/url"
	"time"
)

// recordSize is the RFC 8188 record size we announce. A push message (a few
// hundred bytes of JSON) always fits one record; push services accept 4096.
const recordSize = 4096

// encryptPayload encrypts plaintext for a push subscription (RFC 8291 section 3.4).
// uaPublic is the subscription's p256dh (65-byte uncompressed point) and auth
// its 16-byte secret. It generates a fresh ephemeral key and salt.
func encryptPayload(plaintext, uaPublic, auth []byte) ([]byte, error) {
	asPriv, err := ecdh.P256().GenerateKey(rand.Reader)
	if err != nil {
		return nil, err
	}
	salt := make([]byte, 16)
	if _, err := rand.Read(salt); err != nil {
		return nil, err
	}
	return encryptWith(plaintext, uaPublic, auth, asPriv, salt)
}

// encryptWith is encryptPayload with the ephemeral key and salt given (for the RFC test vector).
func encryptWith(plaintext, uaPublic, auth []byte, asPriv *ecdh.PrivateKey, salt []byte) ([]byte, error) {
	if len(plaintext) > recordSize-16-1-86 { // single record: tag, delimiter and header leave room
		return nil, errors.New("push payload too large")
	}
	uaPub, err := ecdh.P256().NewPublicKey(uaPublic)
	if err != nil {
		return nil, err
	}
	secret, err := asPriv.ECDH(uaPub)
	if err != nil {
		return nil, err
	}
	asPublic := asPriv.PublicKey().Bytes()

	// RFC 8291 section 3.4: IKM = HKDF(salt=auth_secret, ikm=ecdh_secret,
	// info="WebPush: info\0" || ua_public || as_public, L=32).
	prkKey, err := hkdf.Extract(sha256.New, secret, auth)
	if err != nil {
		return nil, err
	}
	keyInfo := append(append([]byte("WebPush: info\x00"), uaPublic...), asPublic...)
	ikm, err := hkdf.Expand(sha256.New, prkKey, string(keyInfo), 32)
	if err != nil {
		return nil, err
	}
	// RFC 8188 section 2.2/2.3: CEK and nonce derived from the salt.
	prk, err := hkdf.Extract(sha256.New, ikm, salt)
	if err != nil {
		return nil, err
	}
	cek, err := hkdf.Expand(sha256.New, prk, "Content-Encoding: aes128gcm\x00", 16)
	if err != nil {
		return nil, err
	}
	nonce, err := hkdf.Expand(sha256.New, prk, "Content-Encoding: nonce\x00", 12)
	if err != nil {
		return nil, err
	}
	block, err := aes.NewCipher(cek)
	if err != nil {
		return nil, err
	}
	gcm, err := cipher.NewGCM(block)
	if err != nil {
		return nil, err
	}
	// RFC 8291 section 4: the last (here only) record ends with delimiter 0x02.
	record := gcm.Seal(nil, nonce, append(append([]byte{}, plaintext...), 0x02), nil)

	// RFC 8188 section 2.1 header: salt(16) || rs(4, big endian) || idlen(1) || keyid (= as_public, RFC 8291 section 4).
	out := make([]byte, 0, 16+4+1+len(asPublic)+len(record))
	out = append(out, salt...)
	out = binary.BigEndian.AppendUint32(out, recordSize)
	out = append(out, byte(len(asPublic)))
	out = append(out, asPublic...)
	return append(out, record...), nil
}

// vapidJWT signs the RFC 8292 JWT (ES256) for the push service of endpoint.
func vapidJWT(key *ecdsa.PrivateKey, subject, endpoint string, at time.Time) (string, error) {
	u, err := url.Parse(endpoint)
	if err != nil || u.Scheme == "" || u.Host == "" {
		return "", errors.New("invalid push endpoint")
	}
	claims, _ := json.Marshal(map[string]any{
		"aud": u.Scheme + "://" + u.Host,
		"exp": at.Add(12 * time.Hour).Unix(), // RFC 8292 section 2: at most 24 h; we use 12
		"sub": subject,
	})
	signing := b64.EncodeToString([]byte(`{"typ":"JWT","alg":"ES256"}`)) + "." + b64.EncodeToString(claims)
	h := sha256.Sum256([]byte(signing))
	der, err := ecdsa.SignASN1(rand.Reader, key, h[:])
	if err != nil {
		return "", err
	}
	// JWS ES256 (RFC 7518 section 3.4) wants raw r||s, 32 bytes each, not DER.
	var sig struct{ R, S *big.Int }
	if _, err := asn1.Unmarshal(der, &sig); err != nil {
		return "", err
	}
	raw := make([]byte, 64)
	sig.R.FillBytes(raw[:32])
	sig.S.FillBytes(raw[32:])
	return signing + "." + b64.EncodeToString(raw), nil
}

// vapidKeyFromScalar builds the P-256 key from its raw 32-byte scalar.
func vapidKeyFromScalar(d []byte) (*ecdsa.PrivateKey, error) {
	return ecdsa.ParseRawPrivateKey(elliptic.P256(), d)
}

// vapidPublic is the uncompressed public point (65 bytes), base64url: the applicationServerKey.
func vapidPublic(key *ecdsa.PrivateKey) (string, error) {
	pub, err := key.PublicKey.Bytes()
	if err != nil {
		return "", err
	}
	return b64.EncodeToString(pub), nil
}
