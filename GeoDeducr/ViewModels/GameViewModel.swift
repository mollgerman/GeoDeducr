import CoreLocation
import Foundation
import Observation
import OSLog
import SwiftData

/// Runs one game: 5 rounds, the clues of each round, the pin, the countdown and the scores.
/// MVVM (lectures W4/W5): GameView shows this state and calls these methods;
/// it never calls Scoring, UnitFormatting or a service itself. (Views do show model values,
/// e.g. a RoundResult's city.)
@MainActor
@Observable
final class GameViewModel {
    private static let roundsPerGame = 5
    /// The countdown turns red when this many seconds are left (design: "low timer").
    private static let lowTimeSeconds = 10

    let mode: GameMode

    // State the View reads. private(set): only this class may change it.
    private(set) var cities: [City] = []          // the cities of this game, one per round
    private(set) var roundsStarted = 0            // +1 for every new round, also after "Restart"
    private(set) var clues: [Clue] = []           // all clues prepared for this round
    private(set) var cluesShown = 1               // how many of them the player can see
    private(set) var pin: CLLocationCoordinate2D? // nil until the player taps the map
    private(set) var lastResult: RoundResult?     // set when the round is scored
    private(set) var results: [RoundResult] = []  // one per finished round
    private(set) var hasWeather = false           // true = the live clue shows downloaded weather (needs a credit)
    private(set) var isPaused = false             // true = the pause card is on screen
    private(set) var isGameOver = false           // true = show the Game summary
    private(set) var errorMessage: String?
    private(set) var countries: [Country] = []    // borders and names drawn on the map

    // State only this class needs.
    private var dailyDay: Int?            // the day whose Daily Challenge is being played; nil in other modes
    private var roundIndex = 0            // 0 = first round
    private var timeLeft: TimeInterval?   // seconds left in this round; nil in untimed modes

    /// When tick(now:) last ran with the countdown running; nil while it is stopped.
    private var lastTick: Date?

    /// The weather download of the current round, kept so it can be cancelled when the round changes.
    private var weatherTask: Task<Void, Never>?

    private let cityService: CityService
    private let countryService: CountryService
    private let weatherService: WeatherService
    private let soundPlayer: SoundPlayer

    /// The app writes only GameViewModel(mode:), and the services are created here (after ??).
    /// A unit test can pass its own instead (Module 3).
    init(mode: GameMode, cityService: CityService? = nil, countryService: CountryService? = nil,
         weatherService: WeatherService? = nil, soundPlayer: SoundPlayer? = nil) {
        self.mode = mode
        self.cityService = cityService ?? CityService()
        self.countryService = countryService ?? CountryService()
        self.weatherService = weatherService ?? WeatherService()
        self.soundPlayer = soundPlayer ?? SoundPlayer()
    }

    // MARK: - Values derived from the state (the View only reads these)

    private var currentCity: City? {
        cities.indices.contains(roundIndex) ? cities[roundIndex] : nil
    }
    var roundNumber: Int { roundIndex + 1 }
    var visibleClues: [Clue] { Array(clues.prefix(cluesShown)) }
    var canUnlockClue: Bool { cluesShown < clues.count && lastResult == nil }
    var currentMaxPoints: Int { Scoring.maxPoints(cluesShown: cluesShown) }
    var canConfirmGuess: Bool { pin != nil && lastResult == nil }
    var isLastRound: Bool { roundIndex == cities.count - 1 }
    var totalScore: Int { results.reduce(0) { $0 + $1.score } }
    /// 0 to 3 stars for the game total (shown on the Game summary).
    var stars: Int { Scoring.stars(total: totalScore) }

    /// Daily, Speed run and Blitz have a countdown; Classic and Few hints do not.
    var isTimed: Bool { mode.secondsPerRound != nil }

    /// Whole seconds left, rounded up: 0.3 s left still shows "0:01". nil in untimed modes.
    var secondsLeft: Int? {
        guard let timeLeft else { return nil }
        return Int(timeLeft.rounded(.up))
    }

    /// True in the last 10 seconds of a timed round.
    var isTimeLow: Bool {
        guard let secondsLeft else { return false }
        return secondsLeft <= Self.lowTimeSeconds
    }

    /// Timed modes: whole seconds until the next clue shows up by itself. nil when none is coming.
    var secondsUntilNextClue: Int? {
        guard canUnlockClue, let timeLeft, let roundDuration, let secondsPerClue else { return nil }
        let elapsed = roundDuration - timeLeft
        let arrival = Double(cluesShown) * secondsPerClue   // clue 2 after 1 interval, clue 3 after 2 …
        return max(Int((arrival - elapsed).rounded(.up)), 0)
    }

    /// Timed modes: how much of the wait for the next clue is over, from 0 to 1 (for the progress bar).
    /// nil when no clue is coming.
    var nextClueProgress: Double? {
        guard canUnlockClue, let timeLeft, let roundDuration, let secondsPerClue else { return nil }
        let elapsed = roundDuration - timeLeft
        let arrival = Double(cluesShown) * secondsPerClue      // when the next clue arrives
        let waited = secondsPerClue - (arrival - elapsed)      // seconds of this wait already gone
        return min(max(waited / secondsPerClue, 0), 1)         // kept between 0 and 1
    }

    /// The distance of a round in the unit chosen in Settings, e.g. "412 km" or "256 mi";
    /// nil when the round ended without a pin. The ViewModel turns raw data into text for the
    /// View (lecture W4, MVVM), so the Views never call UnitFormatting themselves.
    func distanceText(for result: RoundResult) -> String? {
        guard let km = result.distanceKm else { return nil }
        // bool(forKey:) is false (kilometres) until the player changes the setting.
        let usesMiles = UserDefaults.standard.bool(forKey: StorageKey.usesMiles)
        return UnitFormatting.distanceText(km: km, usesMiles: usesMiles)
    }

    // MARK: - Actions (called by the View)

    /// Loads the cities, chooses 5 of them and starts round 1.
    func startGame() {
        loadCountriesIfNeeded()
        do {
            let allCities = try cityService.loadCities()
            guard !allCities.isEmpty else {
                // Empty state: a cities.json without cities can't start a game.
                errorMessage = "There are no cities to play with."
                Logger.game.error("cities.json contains no cities")
                return
            }
            chooseCities(from: allCities)
            results = []
            roundIndex = 0
            errorMessage = nil
            isPaused = false
            isGameOver = false
            startRound()
        } catch {
            errorMessage = "The cities could not be loaded."
            Logger.game.error("Starting a game failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    /// "Play again" and "Restart": a new game in the same mode, with new random cities.
    func restartGame() {
        startGame()
    }

    /// Shows one more clue; the round's maximum drops by 1,000 (see Scoring).
    func unlockNextClue() {
        guard canUnlockClue else { return }
        cluesShown += 1
        soundPlayer.play(.clueReveal)
    }

    /// The player tapped the map. The pin can move until the round is scored, but not while paused.
    func placePin(at coordinate: CLLocationCoordinate2D) {
        guard lastResult == nil, !isPaused else { return }
        pin = coordinate
        soundPlayer.play(.pinDrop)
    }

    /// "Confirm guess": scores the pin against the real city.
    func confirmGuess() {
        guard canConfirmGuess else { return }
        finishRound()
    }

    /// "Next round" after the Round result (rounds 1 to 4).
    func nextRound() {
        guard !isLastRound else { return }
        roundIndex += 1
        startRound()
    }

    /// "See results" after the last round's result: shows the Game summary.
    func finishGame() {
        guard isLastRound, lastResult != nil else { return }
        isGameOver = true
        Logger.game.info("Game over: \(self.totalScore) points, \(self.stars) stars")
    }

    /// Saves the finished game: Passport stamps (SwiftData) and the score totals (UserDefaults).
    /// GameView calls it once, when the Game summary appears, with the app's model context.
    func saveProgress(in modelContext: ModelContext) {
        guard isGameOver else { return }
        ProgressService(modelContext: modelContext).saveGame(results, dailyDay: dailyDay)
    }

    /// The game screen is closing: a weather download still running is not needed any more.
    /// "A task runs regardless of whether you keep a reference to it"
    /// (https://developer.apple.com/documentation/swift/task), so it is cancelled here.
    func stop() {
        weatherTask?.cancel()
        weatherTask = nil
    }

    /// Opens the pause card. The countdown stops because tick(now:) ignores a paused game.
    func pause() {
        guard !isGameOver else { return }
        isPaused = true
    }

    func resume() {
        isPaused = false
    }

    /// Moves the countdown of a timed round forward to `now`.
    /// GameView calls it a few times per second with the current time. A unit test can call it
    /// with made-up dates instead (first `tick(now: start)`, then `tick(now: start + 6)`),
    /// so the timer rules can be tested without waiting.
    func tick(now: Date) {
        guard isTimerRunning, let timeBefore = timeLeft else {
            lastTick = nil   // stopped (paused, result shown, untimed): this time must not be counted
            return
        }

        // Take away the real time that passed since the previous tick.
        // On the first tick of a round, or after a pause, there is no previous tick: only remember now.
        var newTimeLeft = timeBefore
        if let lastTick {
            // max(…, 0): if the iPhone's clock is set back mid-round, time must not be added.
            newTimeLeft -= max(now.timeIntervalSince(lastTick), 0)
        }
        lastTick = now
        timeLeft = max(newTimeLeft, 0)

        revealDueClues()
        if newTimeLeft <= 0 {
            // Design, "Scoring": the pin on the map when time runs out counts as the guess; no pin scores 0.
            finishRound()
        }
    }

    // MARK: - Private

    /// The round's length in seconds; nil in untimed modes.
    private var roundDuration: TimeInterval? {
        guard let seconds = mode.secondsPerRound else { return nil }
        return TimeInterval(seconds)
    }

    /// Timed modes show the clues at even intervals: Daily 60 s / 5 clues = one every 12 s.
    private var secondsPerClue: TimeInterval? {
        guard let roundDuration else { return nil }
        return roundDuration / Double(mode.clueCount)
    }

    /// The countdown runs only while a timed round is being played.
    private var isTimerRunning: Bool {
        timeLeft != nil && !isPaused && lastResult == nil && currentCity != nil
    }

    /// Daily Challenge: today's 5 cities, the same for every player. Other modes: 5 random ones.
    private func chooseCities(from allCities: [City]) {
        if mode == .daily {
            let today = DailyChallenge.dayNumber(for: .now)
            dailyDay = today
            cities = DailyChallenge.pickCities(from: allCities, count: Self.roundsPerGame, day: today)
        } else {
            cities = Array(allCities.shuffled().prefix(Self.roundsPerGame))
        }
    }

    /// The borders only decorate the map: if they fail to load, the game still works without them.
    private func loadCountriesIfNeeded() {
        guard countries.isEmpty else { return }
        do {
            countries = try countryService.loadCountries()
        } catch {
            Logger.map.error("Loading country borders failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    /// Resets everything that belongs to one round.
    private func startRound() {
        clues = currentCity?.makeClues(for: mode) ?? []
        cluesShown = 1
        pin = nil
        lastResult = nil
        timeLeft = roundDuration   // the full time again; nil in untimed modes
        lastTick = nil             // the countdown starts with the next tick
        roundsStarted += 1
        startWeatherDownload()
    }

    /// Starts downloading the weather for this round's live clue. The round does not wait for it.
    private func startWeatherDownload() {
        weatherTask?.cancel()   // the previous round's download is not needed any more
        weatherTask = nil
        hasWeather = false

        // Blitz picks 2 random clues, so a round may have no live clue: then there is nothing to download.
        guard let city = currentCity, clues.contains(where: { $0.kind == .live }) else { return }
        let round = roundsStarted
        weatherTask = Task {
            await loadWeather(for: city, round: round)
        }
    }

    /// Adds the weather to the live clue when it arrives, e.g. "It's 14°C and cloudy. Local time is 15:40."
    /// If the download fails (no internet), the clue keeps showing the local time only.
    private func loadWeather(for city: City, round: Int) async {
        do {
            let weather = try await weatherService.currentWeather(latitude: city.latitude,
                                                                  longitude: city.longitude)
            // A late answer must not change the clue of another round.
            guard !Task.isCancelled, round == roundsStarted,
                  let index = clues.firstIndex(where: { $0.kind == .live }) else { return }
            // The temperature unit chosen in Settings; bool(forKey:) is false (°C) until it is changed.
            let usesFahrenheit = UserDefaults.standard.bool(forKey: StorageKey.usesFahrenheit)
            let text = CurrentWeather.liveClueText(weather: weather, localTime: city.localTime(at: .now),
                                                   usesFahrenheit: usesFahrenheit)
            clues[index] = Clue(kind: .live, text: text)
            hasWeather = true
        } catch {
            // WeatherService has already logged the error. The local-time clue stays as it is.
        }
    }

    /// Timed modes: shows every clue whose time has come. Each one lowers the maximum by 1,000,
    /// exactly like a manual unlock, because the maximum is calculated from cluesShown.
    private func revealDueClues() {
        guard let timeLeft, let roundDuration, let secondsPerClue else { return }
        let elapsed = roundDuration - timeLeft
        let cluesDue = min(Int(elapsed / secondsPerClue) + 1, clues.count)
        if cluesDue > cluesShown {
            cluesShown = cluesDue
            soundPlayer.play(.clueReveal)
        }
    }

    /// Scores the round with the pin as it is now and shows the result.
    /// Without a pin (only possible when the time runs out) the round scores 0.
    private func finishRound() {
        guard lastResult == nil, let city = currentCity else { return }
        let result = RoundResult(city: city, guess: pin, cluesShown: cluesShown)
        lastResult = result
        results.append(result)
        soundPlayer.play(.roundResult)
        Logger.game.info("Round \(self.roundNumber): \(result.score) points")
    }
}
