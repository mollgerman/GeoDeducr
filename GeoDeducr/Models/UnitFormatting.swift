import Foundation

/// Turns the game's kilometres and °C into text in the units chosen in Settings.
/// Pure functions: numbers and a Bool in, a String out. Nothing here reads the saved settings
/// or draws anything, so every function is easy to unit-test.
/// A caseless enum is used as a namespace, like Scoring.
enum UnitFormatting {
    /// One international mile is exactly 1.609344 km (1,609.344 m).
    private static let kilometresPerMile = 1.609344

    /// The distance as a whole number with its unit: "412 km", or "256 mi" when `usesMiles` is true.
    /// formatted() adds the thousands separator of the player's region, e.g. "1,234 km".
    static func distanceText(km: Double, usesMiles: Bool) -> String {
        let value = usesMiles ? miles(fromKm: km) : km
        let unit = usesMiles ? "mi" : "km"
        return "\(Int(value.rounded()).formatted()) \(unit)"
    }

    /// The temperature as a whole number with its unit: "14°C", or "57°F" when `usesFahrenheit` is true.
    /// rounded() is "schoolbook" rounding: 13.6 → 14, -0.4 → 0.
    /// Int(exactly:) gives nil instead of crashing when the value cannot be an Int
    /// (far too big, or "not a number"), so the result is optional.
    static func temperatureText(celsius: Double, usesFahrenheit: Bool) -> String? {
        let value = usesFahrenheit ? fahrenheit(fromCelsius: celsius) : celsius
        guard let degrees = Int(exactly: value.rounded()) else { return nil }
        let unit = usesFahrenheit ? "°F" : "°C"
        return "\(degrees)\(unit)"
    }

    /// 412 km → 256.0016… miles
    private static func miles(fromKm km: Double) -> Double {
        km / kilometresPerMile
    }

    /// °F = °C × 9/5 + 32, so 0°C → 32°F and 100°C → 212°F
    private static func fahrenheit(fromCelsius celsius: Double) -> Double {
        celsius * 9 / 5 + 32
    }
}
