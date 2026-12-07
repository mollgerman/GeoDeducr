import AVFAudio
import CoreLocation
import Foundation
import SwiftData
import Testing
import SwiftUI
import UIKit
@testable import GeoDeducr

@MainActor
struct GeoDeducrTests {
    private func allCities() throws -> [City] { try CityService().loadCities() }

    // MARK: data and media
    @Test func citiesAreCompleteAndUnique() throws {
        let cities = try allCities()
        #expect(cities.count == 100)
        #expect(Set(cities.map(\.id)).count == cities.count)
        for city in cities {
            #expect(UIImage(named: city.photo) != nil, "photo missing: \(city.id)")
            #expect(TimeZone(identifier: city.timeZone) != nil, "time zone: \(city.id)")
            #expect(city.makeClues(for: .classic).count == 5, "clues: \(city.id)")
            if let clip = city.helloAudio {
                #expect(Bundle.main.url(forResource: clip, withExtension: "m4a") != nil, "clip: \(clip)")
            }
        }
    }
    @Test func everyPhotoHasACredit() throws {
        let titles = Credit.all.filter { $0.kind == .photos }.map(\.title)
        for city in try allCities() {
            #expect(titles.contains { $0.hasPrefix(city.name + ":") }, "no credit: \(city.name)")
        }
        for credit in Credit.all {
            #expect(URL(string: credit.sourceURL) != nil)
            #expect(URL(string: credit.license.address) != nil)
        }
    }
    @Test func symbolsFontsAndBordersExist() throws {
        let symbols = GameMode.allCases.map(\.icon) + ClueKind.allCases.map(\.icon) + [
            "trophy.fill", "stopwatch.fill", "pause.fill", "lock.open.fill", "star.fill", "star", "photo",
            "speaker.wave.2.fill", "book.closed", "book.closed.fill", "house.fill", "gearshape.fill", "mappin",
            "mappin.and.ellipse", "text.bubble.fill", "video.slash.fill", "exclamationmark.triangle", "doc.text"]
        for name in symbols { #expect(UIImage(systemName: name) != nil, "symbol: \(name)") }
        for font in ["Nunito-SemiBold", "Nunito-Bold", "Nunito-ExtraBold", "Nunito-Black", "LuckiestGuy-Regular"] {
            #expect(UIFont(name: font, size: 12) != nil, "font: \(font)")
        }
        #expect(UIImage(named: "globe") != nil)
        #expect(try CountryService().loadCountries().count > 170)
    }

    @Test func snapshots() async throws {
        let container = try ModelContainer(for: CityStamp.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        for (id, score) in [("paris", 4_600), ("tokyo", 3_950), ("wroclaw", 2_700), ("cairo", 4_100), ("rio-de-janeiro", 5_000)] {
            container.mainContext.insert(CityStamp(cityID: id, bestScore: score))
        }
        try await snap(PassportView().modelContainer(container).tint(Color.accent), "passport_stamps")
        let city = try #require(try allCities().first { $0.id == "paris" })
        try await snap(NavigationStack { CityDetailView(entry: PassportEntry(city: city, timesFound: 2, bestScore: 4_600), onHearHello: {}) }, "city_detail")
    }
    private func snap(_ view: some View, _ name: String) async throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        window.overrideUserInterfaceStyle = .light
        window.rootViewController = UIHostingController(rootView: view)
        window.makeKeyAndVisible()
        try await Task.sleep(for: .seconds(2))
        let image = UIGraphicsImageRenderer(bounds: window.bounds).image { _ in window.drawHierarchy(in: window.bounds, afterScreenUpdates: true) }
        try FileManager.default.createDirectory(atPath: "/tmp/snaps", withIntermediateDirectories: true)
        try image.pngData()?.write(to: URL(filePath: "/tmp/snaps/\(name).png"))
        window.isHidden = true
    }

    @Test func helloClipsPlay() throws {
        let cities = try allCities().filter { $0.helloAudio != nil }
        #expect(cities.count == 15)
        for city in cities {
            let url = try #require(Bundle.main.url(forResource: city.helloAudio, withExtension: "m4a"))
            let player = try AVAudioPlayer(contentsOf: url)
            let started = player.play()
            print("CLIP", city.name, String(format: "%.2f s", player.duration), started ? "plays" : "DOES NOT START")
            #expect(player.duration > 0.5)
        }
    }

    // MARK: rules
    @Test func scoring() {
        #expect(Scoring.maxPoints(cluesShown: 1) == 5_000)
        #expect(Scoring.maxPoints(cluesShown: 5) == 1_000)
        #expect(Scoring.distancePenalty(km: 25) == 0)
        #expect(Scoring.distancePenalty(km: 412) == 155)
        #expect([4_999, 5_000, 12_000, 20_000].map { Scoring.stars(total: $0) } == [0, 1, 2, 3])
        #expect(Scoring.earnsStamp(distanceKm: 100) && !Scoring.earnsStamp(distanceKm: 100.1) && !Scoring.earnsStamp(distanceKm: nil))
    }
    @Test func clueCountsPerMode() throws {
        let city = try #require(try allCities().first)
        #expect(city.makeClues(for: .fewHints).map(\.kind) == [.live, .geography, .language])
        #expect(city.makeClues(for: .blitz).count == 2)
    }
    @Test func dailyIsTheSameForEveryoneAndChangesDaily() throws {
        let cities = try allCities()
        let day = DailyChallenge.dayNumber(for: .now)
        let a = DailyChallenge.pickCities(from: cities, count: 5, day: day).map(\.id)
        let b = DailyChallenge.pickCities(from: cities.shuffled(), count: 5, day: day).map(\.id)
        #expect(a.count == 5 && a == b && Set(a).count == 5)
        let week = Set((0..<7).map { DailyChallenge.pickCities(from: cities, count: 5, day: day + $0).map(\.id) })
        #expect(week.count == 7)
        let d = Date(timeIntervalSince1970: 86_400 * 10 + 64_800)   // 18:00 GMT on day 10
        #expect(DailyChallenge.dayNumber(for: d) == 10)
        #expect(DailyChallenge.timeUntilNext(from: d) == .seconds(21_600))
        print("DAILYTEXT", DailyChallenge.timeUntilNext(from: d + 600).formatted(.units(allowed: [.hours, .minutes], width: .narrow)))
    }
    @Test func timedRoundRevealsCluesAndTimesOut() {
        let game = GameViewModel(mode: .speedRun)
        game.startGame()
        let t0 = Date(timeIntervalSince1970: 1_000_000)
        game.tick(now: t0)
        game.tick(now: t0 + 6.1)
        #expect(game.cluesShown == 2 && game.currentMaxPoints == 4_000)
        game.pause()
        game.tick(now: t0 + 500)
        game.resume()
        game.tick(now: t0 + 501)
        #expect(game.secondsLeft == 24)
        game.tick(now: t0 + 540)
        #expect(game.lastResult?.score == 0 && game.lastResult?.hasGuess == false)
    }
    @Test func wholeGameIsSavedOnce() throws {
        let suite = try #require(UserDefaults(suiteName: "test-\(UUID().uuidString)"))
        let container = try ModelContainer(for: CityStamp.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let cities = Array(try allCities().prefix(5))
        let results = cities.map { RoundResult(city: $0, guess: $0.coordinate, cluesShown: 1) }
        let service = ProgressService(modelContext: container.mainContext, defaults: suite)
        service.saveGame(results, dailyDay: 77)
        service.saveGame(results)
        let stamps = try container.mainContext.fetch(FetchDescriptor<CityStamp>())
        #expect(stamps.count == 5 && stamps.allSatisfy { $0.timesFound == 2 && $0.bestScore == 5_000 })
        #expect(suite.integer(forKey: StorageKey.totalScore) == 50_000)
        #expect(suite.integer(forKey: StorageKey.gamesPlayed) == 2)
        #expect(suite.integer(forKey: StorageKey.dailyDay) == 77)
    }
    @Test func unitsAndWeatherText() {
        #expect(UnitFormatting.distanceText(km: 412, usesMiles: true) == "256 mi")
        let w = CurrentWeather(temperatureCelsius: 13.6, weatherCode: 3)
        #expect(CurrentWeather.liveClueText(weather: w, localTime: "15:40") == "It's 14°C and cloudy. Local time is 15:40.")
        #expect(CurrentWeather.liveClueText(weather: nil, localTime: "15:40") == "Local time is 15:40.")
    }
}
