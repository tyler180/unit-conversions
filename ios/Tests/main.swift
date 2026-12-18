import Foundation

var checks = 0
func check(_ condition: Bool, _ message: String) {
    checks += 1
    if !condition { fatalError(message) }
}

func unit(_ name: String) -> Measure {
    Category.allCases.flatMap(\.units).first { $0.name == name }!
}

func expect(_ from: String, _ input: String, _ to: String, _ output: String, denominator: Int = 16) {
    guard let base = unit(from).parse(input) else { fatalError("Could not parse \(input)") }
    let result = unit(to).display(base, places: 4, denominator: denominator)
    check(result == output, "\(input) \(from) gave \(result) \(to), expected \(output)")
}

expect("Millimeters", "25.4", "Decimal inches", "1.0000")
expect("Millimeters", "426", "Fractional inches", "16 49/64", denominator: 64)
expect("Feet + inches", "-5' 6 1/2\"", "Decimal inches", "-66.5000")
expect("Feet + inches", "5 ft 6.5 in", "Fractional inches", "66 1/2")
expect("Fractional inches", "3-1/2", "Millimeters", "88.9000")
expect("Decimal inches", "11.99", "Feet + inches", "1' 0\"")
expect("Decimal inches", "-0.001", "Fractional inches", "0")
expect("Grams", "100", "Ounces", "3.5274")
expect("Ounces", "16", "Pounds", "1.0000")
expect("Pounds", "1", "Grams", "453.5924")
expect("Kilograms", "1,5", "Grams", "1500.0000")
expect("US cups", "1", "Milliliters", "236.5882")
expect("US gallons", "1", "US fluid ounces", "128.0000")
expect("US tablespoons", "1", "US teaspoons", "3.0000")
expect("Liters", "1", "US cups", "4.2268")
for bad in ["", "1/0", "NaN", "inf", "1/2/3", "1.2.3", "--1"] {
    check(unit("Fractional inches").parse(bad) == nil, "Accepted \(bad)")
}
check(unit("Feet + inches").parse("2' -1\"") == nil, "Accepted negative component")
for category in Category.allCases {
    for measure in category.units {
        for value in [-12.5, 0, 128.25] {
            let base = value * measure.scale
            let output = measure.display(base, places: 6, denominator: 64)
            guard let parsed = measure.parse(output) else { fatalError("Rejected \(output)") }
            check(abs(parsed - base) < 1e-8, "Round trip failed for \(measure.name)")
        }
    }
}
print("Passed \(checks) checks")
