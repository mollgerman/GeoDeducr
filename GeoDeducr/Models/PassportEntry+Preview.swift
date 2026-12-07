/// Made-up Passport entries for the #Previews of the Passport views.
/// The app itself never uses them.
extension PassportEntry {
    /// Three found cities and two that are still to find. Only Paris has a "hello" clip.
    static let previewSamples: [PassportEntry] = [
        sample(city: "Paris", country: "France", timesFound: 3, bestScore: 4_600, helloAudio: "hello_paris"),
        sample(city: "Tokyo", country: "Japan", timesFound: 1, bestScore: 3_950),
        sample(city: "Lisbon", country: "Portugal", timesFound: 2, bestScore: 1_850),
        sample(city: "Cairo", country: "Egypt", timesFound: 0, bestScore: 0),
        sample(city: "Sydney", country: "Australia", timesFound: 0, bestScore: 0)
    ]

    /// Builds a city with only the fields the Passport shows.
    private static func sample(city name: String, country: String, timesFound: Int, bestScore: Int,
                               helloAudio: String? = nil) -> PassportEntry {
        let city = City(id: name.lowercased(), name: name, country: country, continent: "Europe",
                        latitude: 0, longitude: 0, timeZone: "UTC",
                        photo: name.lowercased(), helloAudio: helloAudio,
                        funFact: "A made-up fun fact about \(name), long enough to fill two lines of the card.",
                        facts: CityFacts(geography: [], language: [], food: [], famousFor: []))
        return PassportEntry(city: city, timesFound: timesFound, bestScore: bestScore)
    }
}
