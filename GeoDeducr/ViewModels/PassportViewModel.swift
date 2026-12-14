import Foundation
import Observation
import OSLog

/// Prepares what the Passport tab shows: every city of the game (from cities.json),
/// paired with the stamp the player has saved for it.
/// MVVM (lectures W4/W5): the Passport views show this state and call these methods;
/// they never touch CityService or SoundPlayer directly.
@MainActor
@Observable
final class PassportViewModel {
    /// The states of a screen that loads data (lecture W5): an enum, so only one can be true at a time.
    enum LoadState {
        case loading
        case failed(String)   // the message for the error screen
        case loaded
    }

    // State the View reads. private(set): only this class may change it.
    private(set) var state = LoadState.loading
    private(set) var cities: [City] = []   // every city of the game, sorted by name

    private let service: CityService
    private let soundPlayer = SoundPlayer()

    /// A unit test can pass its own service; the app creates the normal one.
    init(service: CityService? = nil) {
        self.service = service ?? CityService()
    }

    /// The continents of the cities, each one once (a Set has no duplicates), A → Z.
    var continents: [String] {
        Set(cities.map { $0.continent }).sorted()
    }

    // MARK: - Actions (called by the View)

    /// Loads the list of cities. Also the action of the "Retry" button on the error screen.
    func loadCities() {
        do {
            let allCities = try service.loadCities()
            cities = allCities.sorted { $0.name < $1.name }   // A → Z
            state = .loaded
        } catch {
            state = .failed("The cities could not be loaded.")
            Logger.cities.error("Loading the Passport failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    /// Pairs every city with the player's stamp for it. A city without a stamp is "not found yet".
    /// - Parameter stamps: the saved stamps, which the View gets from SwiftData with @Query.
    func entries(stamps: [CityStamp]) -> [PassportEntry] {
        cities.map { city in
            let stamp = stamps.first { $0.cityID == city.id }   // nil = no stamp for this city
            return PassportEntry(city: city,
                                 timesFound: stamp?.timesFound ?? 0,
                                 bestScore: stamp?.bestScore ?? 0)
        }
    }

    /// Only the cities the player has found: the List view and the "found" count.
    /// Filtering is done here, not in the View (lecture W5: "The search filter is here, not in the View").
    func foundEntries(in entries: [PassportEntry]) -> [PassportEntry] {
        entries.filter { $0.isFound }
    }

    /// The entries of one continent, for its card of stamps.
    func entries(_ entries: [PassportEntry], on continent: String) -> [PassportEntry] {
        entries.filter { $0.city.continent == continent }
    }

    /// "Hear hello" in City detail: plays the city's greeting. Does nothing for a city without a clip.
    func playHello(for city: City) {
        guard let fileName = city.helloAudio else { return }
        soundPlayer.playHello(fileNamed: fileName)
    }
}
