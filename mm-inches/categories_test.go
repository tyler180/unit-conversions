package main

import (
	"html/template"
	"net/http/httptest"
	"strings"
	"testing"
)

func TestCategories(t *testing.T) {
	s := server{index: template.Must(template.ParseFS(webFiles, "web/templates/index.html"))}
	for path, page := range categories {
		w := httptest.NewRecorder()
		s.handleIndex(w, httptest.NewRequest("GET", path, nil))
		html := w.Body.String()
		if w.Code != 200 || !strings.Contains(html, "aria-current=\"page\">"+page.Name) || strings.Count(html, "aria-current=") != 1 || strings.Contains(html, "fraction-denominator") != (path == "/") {
			t.Errorf("incorrect controls on %s", path)
		}
		for _, unit := range page.Units {
			if !strings.Contains(html, "id=\""+unit.ID+"\"") || !strings.Contains(html, "data-unit-toggle=\""+unit.ID+"\"") {
				t.Errorf("missing %s", unit.ID)
			}
		}
	}
}

func TestCategoryConversions(t *testing.T) {
	for _, tc := range []struct{ path, unit, value, want string }{
		{"/weight", "grams", "100", `"ounces":"3.5274"`},
		{"/weight", "ounces", "16", `"pounds":"1.0000"`},
		{"/weight", "pounds", "1", `"grams":"453.5924"`},
		{"/volume", "cups", "1", `"milliliters":"236.5882"`},
		{"/volume", "gallons", "1", `"fluid-ounces":"128.0000"`},
		{"/volume", "liters", "1", `"cups":"4.2268"`},
		{"/volume", "ounces", "1", ""},
		{"/weight", "cups", "1", ""},
	} {
		w := httptest.NewRecorder()
		body := strings.NewReader(`{"unit":"` + tc.unit + `","value":"` + tc.value + `","decimalPlaces":4}`)
		(&server{}).handleConvert(w, httptest.NewRequest("POST", tc.path+"/api/convert", body))
		if tc.want == "" && w.Code != 400 || tc.want != "" && (w.Code != 200 || !strings.Contains(w.Body.String(), tc.want)) {
			t.Errorf("%s %s: %s", tc.path, tc.unit, w.Body.String())
		}
	}
}
