package main

import (
	"fmt"
	"math"
)

type decimalUnit struct {
	ID, Name, Symbol string
	Factor           float64 // grams or milliliters per unit
	Default          bool
}

type category struct {
	Name  string
	Units []decimalUnit
}

const ounce = 28.349523125
const fluidOunce = 29.5735295625 // US customary

var categories = map[string]category{
	"/": {Name: "Length"},
	"/weight": {"Weight", []decimalUnit{
		{"grams", "Grams", "g", 1, true},
		{"ounces", "Ounces", "oz", ounce, true},
		{"kilograms", "Kilograms", "kg", 1000, true},
		{"pounds", "Pounds", "lb", 16 * ounce, true},
		{"milligrams", "Milligrams", "mg", 0.001, false},
	}},
	"/volume": {"Volume", []decimalUnit{
		{"milliliters", "Milliliters", "mL", 1, true},
		{"liters", "Liters", "L", 1000, true},
		{"fluid-ounces", "US fluid ounces", "fl oz", fluidOunce, true},
		{"cups", "US cups", "cup", 8 * fluidOunce, true},
		{"gallons", "US gallons", "gal", 128 * fluidOunce, true},
		{"teaspoons", "US teaspoons", "tsp", fluidOunce / 6, false},
		{"tablespoons", "US tablespoons", "tbsp", fluidOunce / 2, false},
		{"pints", "US pints", "pt", 16 * fluidOunce, false},
		{"quarts", "US quarts", "qt", 32 * fluidOunce, false},
	}},
}

func (c category) convert(id string, value float64, places int) (map[string]string, error) {
	for _, src := range c.Units {
		if src.ID != id {
			continue
		}
		values := make(map[string]string, len(c.Units))
		for _, dst := range c.Units {
			result := value * (src.Factor / dst.Factor)
			if math.IsInf(result, 0) || math.IsNaN(result) {
				return nil, fmt.Errorf("Enter a smaller finite number")
			}
			values[dst.ID] = formatDecimal(result, places)
		}
		return values, nil
	}
	return nil, fmt.Errorf("Choose a supported unit")
}
