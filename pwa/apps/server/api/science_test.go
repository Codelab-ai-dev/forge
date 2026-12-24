package api

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"
)

// fakeEutils answers esearch with ids and esummary with result; it records the queries.
func fakeEutils(t *testing.T, ids []string, result map[string]any, queries *[]string) *httptest.Server {
	t.Helper()
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		*queries = append(*queries, r.URL.RawQuery)
		switch {
		case strings.HasSuffix(r.URL.Path, "/esearch.fcgi"):
			json.NewEncoder(w).Encode(map[string]any{"esearchresult": map[string]any{"idlist": ids}})
		case strings.HasSuffix(r.URL.Path, "/esummary.fcgi"):
			json.NewEncoder(w).Encode(map[string]any{"result": result})
		default:
			http.NotFound(w, r)
		}
	}))
	t.Cleanup(srv.Close)
	return srv
}

func summaryItem(uid, title string) map[string]any {
	return map[string]any{
		"uid": uid, "title": title, "fulljournalname": "Sports Medicine", "source": "Sports Med",
		"pubdate": "2026 Nov", "pubtype": []string{"Journal Article", "Systematic Review"},
		"authors":    []map[string]any{{"name": "Doe J"}},
		"articleids": []map[string]any{{"idtype": "pubmed", "value": uid}, {"idtype": "doi", "value": "10.1007/S40279-026-0" + uid}},
	}
}

func TestPubMedFetchKeepsMetadataSkipsBadItemsAndDedupes(t *testing.T) {
	var queries []string
	srv := fakeEutils(t,
		[]string{"111", "222", "111", "not-a-pmid", "333", "444"},
		map[string]any{
			"111": summaryItem("111", "  Resistance   training\nand strength "),
			"222": map[string]any{"uid": "222", "title": ""},          // no title
			"333": map[string]any{"uid": "999", "title": "Wrong uid"}, // uid mismatch
			// 444 missing from the summary
		}, &queries)
	recs, invalid, err := PubMed{Base: srv.URL}.Fetch(context.Background())
	if err != nil {
		t.Fatal(err)
	}
	if len(recs) != 1 || invalid != 4 {
		t.Fatalf("got %d records, %d invalid; want 1, 4", len(recs), invalid)
	}
	r := recs[0]
	if r.PMID != "111" || r.Title != "Resistance training and strength" || r.Journal != "Sports Medicine" ||
		r.Published != "2026 Nov" || r.DOI != "10.1007/s40279-026-0111" || len(r.PubTypes) != 2 {
		t.Fatalf("unexpected record %+v", r)
	}
	if len(queries) != 2 || strings.Count(queries[1], "111") != 1 {
		t.Fatalf("esummary should ask each id once: %v", queries)
	}
	for _, q := range queries {
		if !strings.Contains(q, "tool=forge") || strings.Contains(q, "email") || strings.Contains(q, "%40") {
			t.Fatalf("query must identify the tool and carry no personal data: %s", q)
		}
	}
}

func TestParseSummaryIgnoresAuthorsAndBadDOI(t *testing.T) {
	item := summaryItem("555", "Title")
	item["articleids"] = []map[string]any{{"idtype": "doi", "value": "not a doi"}}
	raw, _ := json.Marshal(item)
	rec, ok := parseSummary("555", raw)
	if !ok || rec.DOI != "" {
		t.Fatalf("want record without DOI, got %+v ok=%v", rec, ok)
	}
	if strings.Contains(strings.ToLower(string(mustJSON(t, rec))), "doe") {
		t.Fatal("author names must not be kept")
	}
	if _, ok := parseSummary("555", json.RawMessage(`{"uid":"555","error":"cannot get document summary"}`)); ok {
		t.Fatal("an esummary error item must be skipped")
	}
}

func TestPubMedFetchErrors(t *testing.T) {
	down := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusTooManyRequests)
	}))
	defer down.Close()
	if _, _, err := (PubMed{Base: down.URL}).Fetch(context.Background()); err == nil {
		t.Fatal("HTTP 429 must be an error")
	}
	var queries []string
	empty := fakeEutils(t, []string{}, nil, &queries)
	recs, invalid, err := PubMed{Base: empty.URL}.Fetch(context.Background())
	if err != nil || len(recs) != 0 || invalid != 0 || len(queries) != 1 {
		t.Fatalf("no results is not an error and needs no esummary: %v %v %v %v", recs, invalid, err, queries)
	}
	ctx, cancel := context.WithTimeout(context.Background(), 50*time.Millisecond)
	defer cancel()
	slow := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		select {
		case <-r.Context().Done():
		case <-time.After(2 * time.Second):
		}
	}))
	defer slow.Close()
	if _, _, err := (PubMed{Base: slow.URL}).Fetch(ctx); err == nil {
		t.Fatal("a timeout must be an error")
	}
}

func mustJSON(t *testing.T, v any) []byte {
	t.Helper()
	b, err := json.Marshal(v)
	if err != nil {
		t.Fatal(err)
	}
	return b
}
