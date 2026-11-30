import CoreLocation

/// What happened in one round: where the player guessed, how far off it was and the points earned.
struct RoundResult: Identifiable {
    let id = UUID()
    let city: City
    /// nil = a timed round ran out before the player dropped a pin.
    let guess: CLLocationCoordinate2D?
    /// nil when there is no guess to measure from.
    let distanceKm: Double?
    let maxPoints: Int
    let penalty: Int

    var hasGuess: Bool { guess != nil }

    /// Never below 0, even for a guess on the other side of the world.
    var score: Int { max(maxPoints - penalty, 0) }

    init(city: City, guess: CLLocationCoordinate2D?, cluesShown: Int) {
        self.city = city
        self.guess = guess
        maxPoints = Scoring.maxPoints(cluesShown: cluesShown)

        if let guess {
            let cityLocation = CLLocation(latitude: city.latitude, longitude: city.longitude)
            let guessLocation = CLLocation(latitude: guess.latitude, longitude: guess.longitude)
            let km = guessLocation.distance(from: cityLocation) / 1_000   // metres → km
            distanceKm = km
            // Never more than the maximum, so "maximum − penalty = score" also adds up for a far guess.
            penalty = min(Scoring.distancePenalty(km: km), maxPoints)
        } else {
            // Design, "Scoring": "no pin scores 0". The whole maximum is the penalty, so score = 0.
            distanceKm = nil
            penalty = maxPoints
        }
    }
}
