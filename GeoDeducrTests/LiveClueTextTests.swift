import Testing
@testable import GeoDeducr

/// The text of the live clue, with and without downloaded weather.
@MainActor   // the app's types are on the main actor by default (SWIFT_DEFAULT_ACTOR_ISOLATION)
struct LiveClueTextTests {
    @Test func weatherAndLocalTime() {
        let weather = CurrentWeather(temperatureCelsius: 13.6, weatherCode: 3)
        #expect(CurrentWeather.liveClueText(weather: weather, localTime: "15:40")
                == "It's 14°C and cloudy. Local time is 15:40.")
    }

    @Test func onlyLocalTimeWithoutWeather() {
        // Still loading, no internet, or the download failed
        #expect(CurrentWeather.liveClueText(weather: nil, localTime: "15:40") == "Local time is 15:40.")
    }
}
