import Testing
@testable import GeoDeducr

/// The scoring rules of the Module 1 design ("Scoring"), checked with the numbers of the design.
/// Swift Testing (lecture W4, slide 32): @Test marks a test, #expect checks a value.
/// https://developer.apple.com/documentation/testing
@MainActor   // the app's types are on the main actor by default (SWIFT_DEFAULT_ACTOR_ISOLATION)
struct ScoringTests {
    @Test func everyExtraClueCostsAThousandPoints() {
        #expect(Scoring.maxPoints(cluesShown: 1) == 5_000)
        #expect(Scoring.maxPoints(cluesShown: 2) == 4_000)
        #expect(Scoring.maxPoints(cluesShown: 5) == 1_000)
    }

    @Test func noPenaltyWithin25Km() {
        #expect(Scoring.distancePenalty(km: 0) == 0)
        #expect(Scoring.distancePenalty(km: 25) == 0)
    }

    @Test func penaltyGrowsBeyond25Km() {
        // (412 − 25) × 0.4 = 154.8 → 155, close to the design's example of −150
        #expect(Scoring.distancePenalty(km: 412) == 155)
    }

    /// A parameterized test: Swift Testing runs it once for every pair in `arguments`
    /// and shows each run on its own in the test report.
    /// https://developer.apple.com/documentation/testing/parameterizedtesting
    @Test(arguments: [(4_999, 0), (5_000, 1), (11_999, 1), (12_000, 2), (20_000, 3), (25_000, 3)])
    func starsForAGameTotal(total: Int, stars: Int) {
        #expect(Scoring.stars(total: total) == stars)
    }

    @Test func stampOnlyWithin100Km() {
        #expect(Scoring.earnsStamp(distanceKm: 100))
        #expect(!Scoring.earnsStamp(distanceKm: 100.1))
        #expect(!Scoring.earnsStamp(distanceKm: nil))   // no pin when the time ran out
    }
}
