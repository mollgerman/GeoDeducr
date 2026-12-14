import Foundation
import OSLog
import SwiftData

/// Saves what a finished game has earned (roadmap step 4.1):
/// - the Passport stamps as CityStamp objects in SwiftData,
/// - the totals in UserDefaults, under the keys of StorageKey. The views read the same
///   keys with @AppStorage, so they update by themselves.
/// One job only: writing the progress. It gets the model context and the UserDefaults from
/// outside, so a unit test can give it a database in memory and its own UserDefaults.
struct ProgressService {
    private let modelContext: ModelContext
    private let defaults: UserDefaults

    init(modelContext: ModelContext, defaults: UserDefaults = .standard) {
        self.modelContext = modelContext
        self.defaults = defaults
    }

    /// Saves one finished game. Call it once per game, with the results of all its rounds.
    /// - Parameter dailyDay: the day number of a Daily Challenge; nil for every other mode.
    func saveGame(_ results: [RoundResult], dailyDay: Int? = nil) {
        let gameScore = results.reduce(0) { $0 + $1.score }
        saveTotals(gameScore: gameScore)
        if let dailyDay {
            // Home reads these two: today's card shows the score and can't be played again.
            defaults.set(dailyDay, forKey: StorageKey.dailyDay)
            defaults.set(gameScore, forKey: StorageKey.dailyScore)
        }

        do {
            try saveStamps(results)
        } catch {
            // The totals are already saved; only the stamps of this game are lost.
            Logger.game.error("Saving the stamps failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    // MARK: - Private

    /// Total score, games played and best game. integer(forKey:) gives 0 while nothing is saved.
    private func saveTotals(gameScore: Int) {
        let totalScore = defaults.integer(forKey: StorageKey.totalScore) + gameScore
        let gamesPlayed = defaults.integer(forKey: StorageKey.gamesPlayed) + 1
        let bestGameScore = max(defaults.integer(forKey: StorageKey.bestGameScore), gameScore)

        defaults.set(totalScore, forKey: StorageKey.totalScore)
        defaults.set(gamesPlayed, forKey: StorageKey.gamesPlayed)
        defaults.set(bestGameScore, forKey: StorageKey.bestGameScore)
        Logger.game.info("Saved game \(gamesPlayed): \(gameScore) points, total \(totalScore)")
    }

    /// One stamp per city: a city found for the first time gets a new stamp,
    /// a city found again gets its existing stamp updated.
    private func saveStamps(_ results: [RoundResult]) throws {
        // A FetchDescriptor without a predicate fetches every saved stamp (one per city at most).
        var stamps = try modelContext.fetch(FetchDescriptor<CityStamp>())

        for result in results {
            // Only a guess close enough to the city earns its stamp (rule in Scoring).
            guard Scoring.earnsStamp(distanceKm: result.distanceKm) else { continue }

            if let stamp = stamps.first(where: { $0.cityID == result.city.id }) {
                stamp.timesFound += 1
                stamp.bestScore = max(stamp.bestScore, result.score)
            } else {
                let stamp = CityStamp(cityID: result.city.id, bestScore: result.score)
                modelContext.insert(stamp)   // from now on SwiftData tracks and saves this object
                stamps.append(stamp)         // so the same city later in this game finds it
            }
        }

        try modelContext.save()   // write to the database now instead of waiting for the autosave
    }
}
