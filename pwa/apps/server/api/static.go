package api

import (
	"errors"
	"io/fs"
	"mime"
	"net/http"
	"os"
	"path"
	"strings"
)

func init() {
	_ = mime.AddExtensionType(".webmanifest", "application/manifest+json")
	_ = mime.AddExtensionType(".ico", "image/x-icon")
	_ = mime.AddExtensionType(".woff2", "font/woff2")
}

// serveWeb serves the built PWA. Hashed assets are immutable; the shell and
// the service worker revalidate. Unknown GET routes fall back to the shell.
func (s *Server) serveWeb(w http.ResponseWriter, req *http.Request) {
	if s.cfg.WebDir == "" {
		writeJSON(w, http.StatusNotFound, errorBody{Error: "not_found", Message: "Not found"})
		return
	}
	root, err := os.OpenRoot(s.cfg.WebDir)
	if err != nil {
		writeJSON(w, http.StatusNotFound, errorBody{Error: "not_found", Message: "Not found"})
		return
	}
	defer root.Close()
	name := strings.TrimPrefix(path.Clean("/"+req.URL.Path), "/")
	if name == "" {
		name = "index.html"
	}
	f, err := root.Open(name)
	if err == nil {
		if st, statErr := f.Stat(); statErr != nil || st.IsDir() {
			f.Close()
			err = fs.ErrNotExist
		}
	}
	if err != nil {
		if !errors.Is(err, fs.ErrNotExist) && !errors.Is(err, fs.ErrInvalid) {
			s.log.Warn("static file", "path", name, "err", err)
		}
		if req.Method != http.MethodGet && req.Method != http.MethodHead {
			writeJSON(w, http.StatusNotFound, errorBody{Error: "not_found", Message: "Not found"})
			return
		}
		name = "index.html"
		if f, err = root.Open(name); err != nil {
			writeJSON(w, http.StatusNotFound, errorBody{Error: "not_found", Message: "Not found"})
			return
		}
	}
	defer f.Close()
	st, err := f.Stat()
	if err != nil {
		writeJSON(w, http.StatusNotFound, errorBody{Error: "not_found", Message: "Not found"})
		return
	}
	if strings.HasPrefix(name, "assets/") {
		w.Header().Set("Cache-Control", "public, max-age=31536000, immutable")
	} else {
		w.Header().Set("Cache-Control", "no-cache")
	}
	if ct := mime.TypeByExtension(path.Ext(name)); ct != "" {
		w.Header().Set("Content-Type", ct)
	}
	http.ServeContent(w, req, name, st.ModTime(), f)
}
