import Foundation
import SwiftData

/// One stamp in the Passport: a city the player has found
/// (a guess that landed within Scoring.stampRadiusKm of it).
///
/// @Model (SwiftData) turns the class into a saved model: its stored properties are written to
/// the app's database, and SwiftUI redraws the views that show them when one changes.
/// Only what the player achieved is saved here. The city itself (name, photo, fun fact)
/// stays in cities.json and is found again through `cityID`.
@Model
final class CityStamp {
    /// The city's `id` from cities.json, e.g. "paris".
    /// .unique: the database never holds two stamps for the same city.
    @Attribute(.unique) var cityID: String
    var bestScore: Int        // the best round score in this city
    var timesFound: Int       // how many rounds have earned this stamp
    var firstFoundAt: Date    // when the stamp was earned for the first time

    /// A new stamp, for the first time a city is found.
    init(cityID: String, bestScore: Int, firstFoundAt: Date = .now) {
        self.cityID = cityID
        self.bestScore = bestScore
        self.timesFound = 1
        self.firstFoundAt = firstFoundAt
    }
}
