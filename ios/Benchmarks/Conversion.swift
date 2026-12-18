import Foundation

enum Category: String, CaseIterable, Identifiable {
    case length = "Length", weight = "Weight", volume = "Volume"
    var id: String { rawValue }

    // Base units are inches, grams and milliliters respectively.
    var units: [Measure] {
        let ounce = 28.349523125
        let fluidOunce = 29.5735295625
        switch self {
        case .length:
            return [
                Measure("Millimeters", "mm", 1 / 25.4),
                Measure("Fractional inches", "in", 1, .fraction),
                Measure("Decimal inches", "in", 1),
                Measure("Centimeters", "cm", 1 / 2.54),
                Measure("Meters", "m", 1000 / 25.4),
                Measure("Decimal feet", "ft", 12),
                Measure("Feet + inches", "ft + in", 1, .feet),
                Measure("Yards", "yd", 36)
            ]
        case .weight:
            return [
                Measure("Grams", "g", 1), Measure("Ounces", "oz", ounce),
                Measure("Kilograms", "kg", 1000), Measure("Pounds", "lb", 16 * ounce),
                Measure("Milligrams", "mg", 0.001)
            ]
        case .volume:
            return [
                Measure("Milliliters", "mL", 1), Measure("Liters", "L", 1000),
                Measure("US fluid ounces", "fl oz", fluidOunce),
                Measure("US cups", "cup", 8 * fluidOunce),
                Measure("US gallons", "gal", 128 * fluidOunce),
                Measure("US teaspoons", "tsp", fluidOunce / 6),
                Measure("US tablespoons", "tbsp", fluidOunce / 2),
                Measure("US pints", "pt", 16 * fluidOunce),
                Measure("US quarts", "qt", 32 * fluidOunce)
            ]
        }
    }

    var defaultCount: Int {
        switch self {
        case .length: return 3
        case .weight: return 4
        case .volume: return 5
        }
    }
}

struct Measure: Identifiable, Equatable {
    enum Style { case decimal, fraction, feet }
    let name: String
    let symbol: String
    let scale: Double
    let style: Style
    var id: String { name }

    init(_ name: String, _ symbol: String, _ scale: Double, _ style: Style = .decimal) {
        self.name = name
        self.symbol = symbol
        self.scale = scale
        self.style = style
    }

    func parse(_ text: String) -> Double? {
        var raw = text.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")
            .replacingOccurrences(of: "−", with: "-")
        let negative = raw.first == "-"
        if negative { raw.removeFirst() }
        guard !raw.hasPrefix("-") else { return nil }
        let number: Double?
        switch style {
        case .decimal:
            number = Double(raw)
        case .fraction:
            number = Self.fraction(raw)
        case .feet:
            for marker in ["feet", "ft", "′", "’"] {
                raw = raw.replacingOccurrences(of: marker, with: "'")
            }
            let pieces = raw.components(separatedBy: "'")
            guard pieces.count == 2,
                  let feet = UInt(pieces[0].trimmingCharacters(in: .whitespaces)) else { return nil }
            var rest = pieces[1].trimmingCharacters(in: .whitespaces)
            for suffix in ["inches", "in", "″", "”", "\""] where rest.hasSuffix(suffix) {
                rest.removeLast(suffix.count)
                break
            }
            guard let inches = rest.isEmpty ? 0 : Self.fraction(rest), inches >= 0 else { return nil }
            number = Double(feet) * 12 + inches
        }
        guard let number, number.isFinite, number >= 0 else { return nil }
        let base = number * scale
        guard base.isFinite else { return nil }
        return negative ? -base : base
    }

    private static func fraction(_ raw: String) -> Double? {
        let text = raw.trimmingCharacters(in: .whitespaces)
        if let decimal = Double(text) { return decimal }
        let parts = text.replacingOccurrences(of: "-", with: " ").split(separator: " ")
        guard (1...2).contains(parts.count), let last = parts.last,
              let whole = parts.count == 2 ? UInt(parts[0]) : 0 else { return nil }
        let ratio = last.split(separator: "/", omittingEmptySubsequences: false)
        guard ratio.count == 2, let n = UInt(ratio[0]), let d = UInt(ratio[1]), d > 0 else { return nil }
        return Double(whole) + Double(n) / Double(d)
    }

    func display(_ base: Double, places: Int, denominator: Int) -> String {
        let value = base / scale
        guard value.isFinite else { return "Out of range" }
        if style == .decimal {
            let rounded = abs(value) < 0.5 / pow(10, Double(places)) ? 0 : value
            return String(format: "%.*f", places, rounded)
        }
        // Round once before splitting feet and inches so carries cross the foot boundary.
        guard [2, 4, 8, 16, 32, 64].contains(denominator),
              let ticks = Int(exactly: (abs(value) * Double(denominator)).rounded())
        else { return "Out of range" }
        let sign = value < 0 && ticks > 0 ? "-" : ""
        let total = ticks / denominator
        let whole = style == .feet ? total % 12 : total
        var n = ticks % denominator
        var d = denominator
        while n > 0 && n.isMultiple(of: 2) { n /= 2; d /= 2 }
        var inches = whole == 0 && n > 0 ? "" : String(whole)
        if n > 0 { inches += (whole > 0 ? " " : "") + "\(n)/\(d)" }
        return sign + (style == .feet ? "\(total / 12)' \(inches)\"" : inches)
    }
}
