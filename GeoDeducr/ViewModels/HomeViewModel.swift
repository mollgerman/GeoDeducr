import Foundation
import Observation

/// Prepares what the Home screen's mode board shows about the Daily Challenge.
/// MVVM (lecture W4: "the View never talks to the Model directly – it uses the ViewModel"):
/// ModeBoard asks this class instead of calling DailyChallenge itself.
/// The saved values stay in the View with @AppStorage (lecture W5), because @AppStorage
/// only works inside a View; they are passed in as parameters.
@MainActor
@Observable
final class HomeViewModel {
    /// True when today's Daily Challenge has already been finished, so its card shows the result.
    /// - Parameters:
    ///   - lastDailyDay: the day number of the last finished Daily Challenge (saved by ProgressService).
    ///   - now: the current time (TimelineView gives a new one every minute).
    func isDailyPlayed(lastDailyDay: Int, now: Date) -> Bool {
        lastDailyDay == DailyChallenge.dayNumber(for: now)
    }

    /// Design, "Mode=Daily Played": "Next challenge in 6h 12m".
    func nextChallengeText(now: Date) -> String {
        let time = DailyChallenge.timeUntilNext(from: now)
        return "Next challenge in \(time.formatted(.units(allowed: [.hours, .minutes], width: .narrow)))"
    }
}
