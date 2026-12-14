import Foundation
import Testing
@testable import GeoDeducr

/// The Daily Challenge must give every player the same 5 cities on the same day.
@MainActor
struct DailyChallengeTests {
    @Test func sameCitiesForEveryoneOnTheSameDay() throws {
        let cities = try CityService().loadCities()
        let first = DailyChallenge.pickCities(from: cities, count: 5, day: 20_000)
        // Another iPhone may list the cities in another order: the result must not change
        let second = DailyChallenge.pickCities(from: cities.shuffled(), count: 5, day: 20_000)
        #expect(first.map(\.id) == second.map(\.id))
        #expect(Set(first.map(\.id)).count == 5)   // 5 different cities
    }

    @Test func otherCitiesEveryDayOfAWeek() throws {
        let cities = try CityService().loadCities()
        let week = (0..<7).map { day in
            DailyChallenge.pickCities(from: cities, count: 5, day: 20_000 + day).map(\.id)
        }
        #expect(Set(week).count == 7)
    }

    @Test func dayChangesAtMidnightGMT() {
        let sixPM = Date(timeIntervalSince1970: 86_400 * 10 + 64_800)   // day 10, 18:00 GMT
        #expect(DailyChallenge.dayNumber(for: sixPM) == 10)
        #expect(DailyChallenge.timeUntilNext(from: sixPM) == .seconds(6 * 60 * 60))
    }
}
