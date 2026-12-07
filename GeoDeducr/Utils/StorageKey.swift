/// The names under which small values are saved in UserDefaults (with @AppStorage in views).
/// One place for all of them, so a typo in a key can't make two screens save to different places.
/// A caseless enum is used as a namespace, like Scoring.
enum StorageKey {
    static let hasSeenOnboarding = "hasSeenOnboarding"   // Bool, false until the tutorial was finished or skipped
    static let isSoundOn = "isSoundOn"                   // Bool, default true
    static let usesMiles = "usesMiles"                   // Bool, default false = kilometres
    static let usesFahrenheit = "usesFahrenheit"         // Bool, default false = °C
    static let totalScore = "totalScore"                 // Int, the sum of all finished games
    static let gamesPlayed = "gamesPlayed"               // Int
    static let bestGameScore = "bestGameScore"           // Int, the best total of one game
    static let dailyDay = "dailyDay"                     // Int, day number of the last finished Daily Challenge
    static let dailyScore = "dailyScore"                 // Int, the total of that game
}
