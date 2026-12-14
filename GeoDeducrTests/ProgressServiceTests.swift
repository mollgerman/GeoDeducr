import Foundation
import SwiftData
import Testing
@testable import GeoDeducr

/// Saving a finished game: Passport stamps in SwiftData, totals in UserDefaults.
/// The test uses an in-memory database and its own UserDefaults, so the app's real
/// progress is never touched.
@MainActor
struct ProgressServiceTests {
    @Test func savesStampsAndTotals() throws {
        let defaults = try #require(UserDefaults(suiteName: "test-\(UUID().uuidString)"))
        let container = try ModelContainer(for: CityStamp.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let cities = Array(try CityService().loadCities().prefix(5))
        let perfectGame = cities.map { RoundResult(city: $0, guess: $0.coordinate, cluesShown: 1) }
        let service = ProgressService(modelContext: container.mainContext, defaults: defaults)

        service.saveGame(perfectGame, dailyDay: 77)
        service.saveGame(perfectGame)

        let stamps = try container.mainContext.fetch(FetchDescriptor<CityStamp>())
        #expect(stamps.count == 5)                            // one stamp per city, not per game
        #expect(stamps.allSatisfy { $0.timesFound == 2 })
        #expect(stamps.allSatisfy { $0.bestScore == 5_000 })
        #expect(defaults.integer(forKey: StorageKey.totalScore) == 50_000)
        #expect(defaults.integer(forKey: StorageKey.gamesPlayed) == 2)
        #expect(defaults.integer(forKey: StorageKey.dailyDay) == 77)
    }
}
