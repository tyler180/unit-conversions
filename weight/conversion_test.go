package main

import (
	"math"
	"testing"
)

func TestConvertGrams(t *testing.T) {
	values, err := convertFrom("grams", 426, 4)
	if err != nil {
		t.Fatal(err)
	}
	want := map[string]string{
		"grams":  "426.0000",
		"ounces": "15.0267",
	}
	for key, expected := range want {
		if values[key] != expected {
			t.Errorf("%s = %q; want %q", key, values[key], expected)
		}
	}
}

func TestConvertOunces(t *testing.T) {
	values, err := convertFrom("ounces", 16, 4)
	if err != nil {
		t.Fatal(err)
	}
	want := map[string]string{
		"grams":  "453.5924",
		"ounces": "16.0000",
	}
	for key, expected := range want {
		if values[key] != expected {
			t.Errorf("%s = %q; want %q", key, values[key], expected)
		}
	}
}

func TestConvertRoundTrip(t *testing.T) {
	values, err := convertFrom("ounces", 5.25, 6)
	if err != nil {
		t.Fatal(err)
	}
	grams, err := parseValue(values["grams"])
	if err != nil {
		t.Fatal(err)
	}
	back := grams / gramsPerOunce
	if math.Abs(back-5.25) > 1e-5 {
		t.Errorf("round trip gave %v ounces; want 5.25", back)
	}
}

func TestConvertRejectsInvalidInput(t *testing.T) {
	if _, err := convertFrom("pounds", 1, 4); err == nil {
		t.Error("unsupported unit should fail")
	}
	for _, value := range []float64{math.NaN(), math.Inf(1), math.Inf(-1)} {
		if _, err := convertFrom("grams", value, 4); err == nil {
			t.Errorf("value %v should fail", value)
		}
	}
}

func TestParseValue(t *testing.T) {
	if got, err := parseValue("1,024.5"); err != nil || got != 1024.5 {
		t.Errorf("parseValue(1,024.5) = %v, %v; want 1024.5", got, err)
	}
	for _, raw := range []string{"", "  ", "abc"} {
		if _, err := parseValue(raw); err == nil {
			t.Errorf("parseValue(%q) should fail", raw)
		}
	}
}
