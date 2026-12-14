import AVFAudio
import CoreLocation
import Foundation
import SwiftData
import Testing
import SwiftUI
import UIKit
@testable import GeoDeducr

@MainActor
struct CIExtras {
    private func allCities() throws -> [City] { try CityService().loadCities() }

    // MARK: data and media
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
}
