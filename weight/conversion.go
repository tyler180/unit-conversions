package main

import (
	"fmt"
	"math"
	"strconv"
)

// Avoirdupois ounces, the common kitchen and shop unit.
const gramsPerOunce = 28.349523125

var unitGrams = map[string]float64{
	"grams":  1,
	"ounces": gramsPerOunce,
}

func convertFrom(unit string, value float64, decimalPlaces int) (map[string]string, error) {
	factor, ok := unitGrams[unit]
	if !ok {
		return nil, fmt.Errorf("Choose a supported unit")
	}
	if math.IsNaN(value) || math.IsInf(value, 0) {
		return nil, fmt.Errorf("Enter a finite value")
	}

	grams := value * factor
	return map[string]string{
		"grams":  formatDecimal(grams, decimalPlaces),
		"ounces": formatDecimal(grams/gramsPerOunce, decimalPlaces),
	}, nil
}

func formatDecimal(value float64, places int) string {
	if math.Abs(value) < 0.5/math.Pow10(places) {
		value = 0
	}
	return strconv.FormatFloat(value, 'f', places, 64)
}
