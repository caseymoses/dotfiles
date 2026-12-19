// Local browser entry point for ascendant-dev. Only the disposable DB is allowed.
// Build this file from the staged game module, never as a replacement for main.go.
package main

import (
	"crypto/rand"
	"log"
	"net"
	"net/http"
	"os"
	"regexp"
	"time"

	"app/bootstrap"
	laravel "go.laravel.com"
)

const address = "127.0.0.1:8787"
const origin = "http://" + address

func main() {
	if !regexp.MustCompile("^postgres://builder@/app[?]host=/tmp/asc-dev-[a-z0-9_]+&sslmode=disable$").MatchString(os.Getenv("DATABASE_URL")) {
		log.Fatal("Start with ascendant-dev dev")
	}
	owner := rand.Text() + rand.Text()
	for key, value := range map[string]string{"APP_URL": origin, "ASCENDANT_OWNER_KEY": owner, "SESSION_COOKIE": "ascendant_dev"} {
		if err := os.Setenv(key, value); err != nil {
			log.Fatal(err)
		}
	}
	app, err := laravel.New(bootstrap.Options())
	if err != nil {
		log.Fatal(err)
	}
	defer app.Close()

	// Keep the synthetic identity server-side. The normal app still checks
	// its own owner, Origin, action, session and CSRF requirements.
	handler := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		r.Header.Del("X-Ascendant-Owner")
		if r.Host != address || (r.Header.Get("Origin") != "" && r.Header.Get("Origin") != origin) {
			http.Error(w, "Local preview only", http.StatusForbidden)
			return
		}
		if r.URL.Path == "/progress" {
			r.Header.Set("X-Ascendant-Owner", owner)
		}
		w.Header().Set("X-Frame-Options", "DENY")
		app.ServeHTTP(w, r)
	})
	listener, err := net.Listen("tcp4", address)
	if err != nil {
		log.Fatal(err)
	}
	log.Printf("Ascendant at %s (disposable journal, Ctrl-C to stop)", origin)
	server := http.Server{Handler: http.NewCrossOriginProtection().Handler(handler), ReadHeaderTimeout: 5 * time.Second}
	if err := server.Serve(listener); err != nil {
		log.Fatal(err)
	}
}
