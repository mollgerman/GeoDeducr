import Testing
@testable import GeoDeducr

/// The units chosen in Settings (km or miles, °C or °F).
@MainActor   // the app's types are on the main actor by default (SWIFT_DEFAULT_ACTOR_ISOLATION)
struct UnitFormattingTests {
    @Test func kilometresAndMiles() {
        #expect(UnitFormatting.distanceText(km: 412, usesMiles: false) == "412 km")
        #expect(UnitFormatting.distanceText(km: 412, usesMiles: true) == "256 mi")
    }

    @Test func celsiusAndFahrenheit() {
        #expect(UnitFormatting.temperatureText(celsius: 13.6, usesFahrenheit: false) == "14°C")
        #expect(UnitFormatting.temperatureText(celsius: 0, usesFahrenheit: true) == "32°F")
        #expect(UnitFormatting.temperatureText(celsius: 100, usesFahrenheit: true) == "212°F")
    }

    @Test func notANumberGivesNoText() {
        #expect(UnitFormatting.temperatureText(celsius: .nan, usesFahrenheit: false) == nil)
    }
}
