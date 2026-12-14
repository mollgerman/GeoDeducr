import CoreLocation
import Foundation
import Testing
@testable import GeoDeducr

/// The game's logic, tested without any screen: the reason the app uses MVVM
/// (lecture W4, slide 32: "logic in the ViewModel can be tested without the UI").
@MainActor
struct GameViewModelTests {
    @Test func newGameHasFiveCitiesAndOneClue() {
        let game = GameViewModel(mode: .classic)
        game.startGame()
        #expect(game.cities.count == 5)
        #expect(game.roundNumber == 1)
        #expect(game.cluesShown == 1)
        #expect(game.currentMaxPoints == 5_000)
        #expect(game.errorMessage == nil)
    }

    @Test func unlockingCluesLowersTheMaximum() {
        let game = GameViewModel(mode: .classic)
        game.startGame()
        game.unlockNextClue()
        #expect(game.cluesShown == 2)
        #expect(game.currentMaxPoints == 4_000)

        // Classic has 5 clues: after the fifth there is nothing more to unlock
        game.unlockNextClue()
        game.unlockNextClue()
        game.unlockNextClue()
        #expect(!game.canUnlockClue)
        game.unlockNextClue()
        #expect(game.cluesShown == 5)
        #expect(game.currentMaxPoints == 1_000)
    }

    @Test func aGuessNeedsAPin() {
        let game = GameViewModel(mode: .classic)
        game.startGame()
        #expect(!game.canConfirmGuess)
        game.confirmGuess()
        #expect(game.lastResult == nil)   // nothing happened
    }

    @Test func aPinOnTheCityScoresFullPoints() throws {
        let game = GameViewModel(mode: .classic)
        game.startGame()
        let city = try #require(game.cities.first)   // #require stops the test if there is no city
        game.placePin(at: city.coordinate)
        game.confirmGuess()
        #expect(game.lastResult?.distanceKm == 0)
        #expect(game.lastResult?.score == 5_000)
    }

    @Test func pausedGameIgnoresTaps() {
        let game = GameViewModel(mode: .classic)
        game.startGame()
        game.pause()
        game.placePin(at: CLLocationCoordinate2D(latitude: 51.1, longitude: 17.0))
        #expect(game.pin == nil)
    }

    @Test func wholeGameWithPerfectGuessesEarnsThreeStars() {
        let game = GameViewModel(mode: .classic)
        game.startGame()
        for city in game.cities {
            game.placePin(at: city.coordinate)
            game.confirmGuess()
            if game.isLastRound {
                game.finishGame()
            } else {
                game.nextRound()
            }
        }
        #expect(game.isGameOver)
        #expect(game.results.count == 5)
        #expect(game.totalScore == 25_000)
        #expect(game.stars == 3)
    }

    /// The timer is tested with made-up dates, so the test does not wait 30 real seconds.
    /// Speed run: 30 s per round and 5 clues, so one more clue every 6 s.
    @Test func timedRoundRevealsCluesAndTimesOut() {
        let game = GameViewModel(mode: .speedRun)
        game.startGame()
        let start = Date(timeIntervalSince1970: 1_000_000)

        game.tick(now: start)
        game.tick(now: start + 6.1)
        #expect(game.cluesShown == 2)
        #expect(game.currentMaxPoints == 4_000)   // an automatic clue costs like a manual one

        // While paused the time does not count
        game.pause()
        game.tick(now: start + 500)
        game.resume()
        game.tick(now: start + 501)
        #expect(game.secondsLeft == 24)

        // Time is up without a pin: the round scores 0
        game.tick(now: start + 540)
        #expect(game.lastResult?.hasGuess == false)
        #expect(game.lastResult?.score == 0)
    }

    @Test func dailyChallengePlaysTodaysCities() throws {
        let game = GameViewModel(mode: .daily)
        game.startGame()
        let allCities = try CityService().loadCities()
        let today = DailyChallenge.dayNumber(for: .now)
        let expected = DailyChallenge.pickCities(from: allCities, count: 5, day: today)
        #expect(game.cities.map(\.id) == expected.map(\.id))
    }
}
