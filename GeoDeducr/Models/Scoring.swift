/// The scoring rules from the Module 1 design, in one place so they are easy to change and to test.
/// A caseless enum is used as a namespace: it groups the rules and can't be created by mistake.
enum Scoring {
    static let maxPointsPerRound = 5_000
    static let pointsPerExtraClue = 1_000
    static let fullPointsRadiusKm = 25.0
    /// Points lost per km beyond 25 km. 0.4 gives 412 km → −155, close to the design's example (−150).
    private static let penaltyPerKm = 0.4
    /// Game totals that earn 1, 2 and 3 stars (Module 1 design, "Scoring").
    private static let starThresholds = [5_000, 12_000, 20_000]
    /// A guess this close to the city earns its Passport stamp.
    /// Provisional value: the Module 1 design does not give a number.
    static let stampRadiusKm = 100.0

    /// 1 clue → 5,000 · 2 clues → 4,000 · … · 5 clues → 1,000
    static func maxPoints(cluesShown: Int) -> Int {
        maxPointsPerRound - (cluesShown - 1) * pointsPerExtraClue
    }

    /// No penalty within 25 km of the city; after that it grows with the distance.
    static func distancePenalty(km: Double) -> Int {
        guard km > fullPointsRadiusKm else { return 0 }
        return Int(((km - fullPointsRadiusKm) * penaltyPerKm).rounded())
    }

    /// Stars for a whole game, 0 to 3: one star for every threshold the total reaches.
    /// 4,999 → 0 · 5,000 → 1 · 12,000 → 2 · 20,000 → 3
    static func stars(total: Int) -> Int {
        starThresholds.filter { total >= $0 }.count
    }

    /// True when a round's guess earns the city's Passport stamp: 100 km → true · 100.1 km → false.
    /// nil = the round ended without a pin, so there is no stamp.
    static func earnsStamp(distanceKm: Double?) -> Bool {
        guard let distanceKm else { return false }
        return distanceKm <= stampRadiusKm
    }
}
