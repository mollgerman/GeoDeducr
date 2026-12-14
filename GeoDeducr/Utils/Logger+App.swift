import OSLog

/// The app's loggers (lecture W4: use Logger instead of print()).
/// Apple recommends the app's bundle identifier as the subsystem and one category per area.
/// Logger hides text values in the device log ("the system redacts the value of that string or
/// object by default", https://developer.apple.com/documentation/os/logger). File names and error
/// messages are not private, so the app marks them with `privacy: .public` to keep them readable.
extension Logger {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "GeoDeducr"

    static let cities = Logger(subsystem: subsystem, category: "Cities")
    static let game = Logger(subsystem: subsystem, category: "Game")
    static let map = Logger(subsystem: subsystem, category: "Map")
    static let weather = Logger(subsystem: subsystem, category: "Weather")
    static let audio = Logger(subsystem: subsystem, category: "Audio")
    static let onboarding = Logger(subsystem: subsystem, category: "Onboarding")
}
