import Foundation
import GameplayKit

/// The rules of the Daily Challenge (Module 1 design): the same 5 random cities for every player, once a day.
/// A caseless enum is used as a namespace, like Scoring.
enum DailyChallenge {
    private static let secondsPerDay: TimeInterval = 86_400   // 24 × 60 × 60

    /// The number of whole days since 1 January 1970 in Greenwich time (GMT).
    /// It is the same number on every iPhone in the world, and it goes up by 1 at midnight GMT.
    static func dayNumber(for date: Date) -> Int {
        Int((date.timeIntervalSince1970 / secondsPerDay).rounded(.down))
    }

    /// Picks the cities of a day. The choice is random, but every player gets the same one:
    /// GameplayKit's random source repeats the same sequence when it starts from the same seed,
    /// and the seed is the day's number.
    static func pickCities(from cities: [City], count: Int, day: Int) -> [City] {
        let ordered = cities.sorted { $0.id < $1.id }   // the same starting order on every iPhone
        let randomSource = GKMersenneTwisterRandomSource(seed: UInt64(max(day, 0)))
        // The method returns [Any], so each element is turned back into a City.
        let shuffled = randomSource.arrayByShufflingObjects(in: ordered).compactMap { $0 as? City }
        return Array(shuffled.prefix(count))
    }

    /// Whole hours until the next challenge, rounded up: 1 to 24.
    static func hoursUntilNext(from date: Date) -> Int {
        let nextStart = TimeInterval(dayNumber(for: date) + 1) * secondsPerDay
        return Int(((nextStart - date.timeIntervalSince1970) / 3_600).rounded(.up))
    }
}
