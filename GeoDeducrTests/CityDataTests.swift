import Foundation
import Testing
import UIKit
@testable import GeoDeducr

/// Checks cities.json and the media in the app bundle, so a typo in a file name
/// is found by ⌘U and not by a player.
@MainActor
struct CityDataTests {
    @Test func hundredCitiesWithUniqueIDs() throws {
        let cities = try CityService().loadCities()
        #expect(cities.count == 100)
        #expect(Set(cities.map(\.id)).count == cities.count)
    }

    @Test func everyCityIsComplete() throws {
        for city in try CityService().loadCities() {
            // The second argument of #expect is the message shown when it fails
            #expect(UIImage(named: city.photo) != nil, "no photo for \(city.id)")
            #expect(TimeZone(identifier: city.timeZone) != nil, "bad time zone for \(city.id)")
            #expect(city.makeClues(for: .classic).count == 5, "missing clues for \(city.id)")
        }
    }

    @Test func helloClipsExist() throws {
        let clips = try CityService().loadCities().compactMap(\.helloAudio)
        #expect(clips.count == 15)
        for clip in clips {
            #expect(Bundle.main.url(forResource: clip, withExtension: "m4a") != nil, "no file for \(clip)")
        }
    }

    /// Lecture W3: every photo needs a credit (title, author, source, licence).
    @Test func everyPhotoHasACredit() throws {
        let photoCredits = Credit.all.filter { $0.kind == .photos }.map(\.title)
        for city in try CityService().loadCities() {
            #expect(photoCredits.contains { $0.hasPrefix(city.name + ":") }, "no credit for \(city.name)")
        }
    }

    @Test func fewHintsAndBlitzShowFewerClues() throws {
        let city = try #require(try CityService().loadCities().first)
        #expect(city.makeClues(for: .fewHints).map(\.kind) == [.live, .geography, .language])
        #expect(city.makeClues(for: .blitz).count == 2)
    }
}
