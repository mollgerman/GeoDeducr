import CoreLocation

/// Made-up rounds for the #Preview of RoundResultView and GameSummaryView.
/// The game itself never uses them.
extension RoundResult {
    /// Five rounds of one game. The last one ran out of time before a pin was dropped.
    static let previewSamples: [RoundResult] = [
        sample(city: "Paris", country: "France", latitude: 48.8566, longitude: 2.3522,
               guess: CLLocationCoordinate2D(latitude: 52.3676, longitude: 4.9041),    // pin on Amsterdam
               cluesShown: 3),
        sample(city: "Tokyo", country: "Japan", latitude: 35.6762, longitude: 139.6503,
               guess: CLLocationCoordinate2D(latitude: 35.4437, longitude: 139.6380),  // pin on Yokohama
               cluesShown: 1),
        sample(city: "Cairo", country: "Egypt", latitude: 30.0444, longitude: 31.2357,
               guess: CLLocationCoordinate2D(latitude: 31.2001, longitude: 29.9187),   // pin on Alexandria
               cluesShown: 2),
        sample(city: "Sydney", country: "Australia", latitude: -33.8688, longitude: 151.2093,
               guess: CLLocationCoordinate2D(latitude: -37.8136, longitude: 144.9631), // pin on Melbourne
               cluesShown: 4),
        sample(city: "Lisbon", country: "Portugal", latitude: 38.7223, longitude: -9.1393,
               guess: nil,                                                             // time ran out
               cluesShown: 5)
    ]

    /// Builds a city with only the fields a result needs, and scores the guess like the real game.
    private static func sample(city name: String, country: String, latitude: Double, longitude: Double,
                               guess: CLLocationCoordinate2D?, cluesShown: Int) -> RoundResult {
        let city = City(id: name.lowercased(), name: name, country: country, continent: "Europe",
                        latitude: latitude, longitude: longitude, timeZone: "UTC",
                        photo: name.lowercased(), helloAudio: nil, funFact: "",
                        facts: CityFacts(geography: [], language: [], food: [], famousFor: []))
        return RoundResult(city: city, guess: guess, cluesShown: cluesShown)
    }
}
