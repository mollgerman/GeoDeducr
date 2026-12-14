import AVFAudio
import Foundation
import OSLog

/// Plays the app's short sounds (sound effects and the cities' "hello" clips) with AVAudioPlayer.
/// The files are .m4a files bundled with the app. A missing file is only logged: the game goes on in silence.
final class SoundPlayer {
    /// The player of the sound that is playing now. Keeping it in a property keeps it alive:
    /// a player stored only in a local variable is released when the function ends, and the sound stops.
    private var player: AVAudioPlayer?

    /// The sound switch that Settings saves with @AppStorage("isSoundOn").
    /// object(forKey:) returns nil while the switch was never changed, so the default is "on".
    private var isSoundOn: Bool {
        UserDefaults.standard.object(forKey: StorageKey.isSoundOn) as? Bool ?? true
    }

    /// Plays one of the game's sound effects, e.g. `play(.pinDrop)`.
    /// The "Sound effects" switch in Settings can turn them off.
    /// .ambient = "the app also works with the sound turned off" (Apple): the effects mix with
    /// the player's music instead of stopping it, and the iPhone's Silent switch silences them.
    func play(_ effect: SoundEffect) {
        guard isSoundOn else { return }
        setCategory(.ambient, options: [])
        play(fileNamed: effect.rawValue)
    }

    /// "Hear hello": plays a city's greeting, e.g. `playHello(fileNamed: "hello_paris")`.
    /// The player asked for it with a button, so it plays even with the Silent switch on and with
    /// the sound effects turned off. HIG, Playing audio: "When a device is in silent mode, it plays
    /// only the audio that people explicitly initiate". .playback is the category whose audio
    /// "continues with the Silent switch set to silent"; .mixWithOthers keeps the player's music going.
    func playHello(fileNamed name: String) {
        setCategory(.playback, options: .mixWithOthers)
        play(fileNamed: name)
    }

    private func setCategory(_ category: AVAudioSession.Category, options: AVAudioSession.CategoryOptions) {
        do {
            try AVAudioSession.sharedInstance().setCategory(category, options: options)
        } catch {
            Logger.audio.error("Setting the audio session category failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    /// Plays a bundled .m4a file by its name.
    private func play(fileNamed name: String) {

        // cities.json may say "hello_paris" or "hello_paris.m4a": both work
        let baseName = name.hasSuffix(".m4a") ? String(name.dropLast(4)) : name

        guard let url = Bundle.main.url(forResource: baseName, withExtension: "m4a") else {
            Logger.audio.error("\(baseName, privacy: .public).m4a is missing from the app bundle")
            return
        }

        do {
            let newPlayer = try AVAudioPlayer(contentsOf: url)
            player = newPlayer   // replaces (and so stops) the sound that was playing before
            if !newPlayer.play() {
                Logger.audio.error("\(baseName, privacy: .public).m4a could not start playing")
            }
        } catch {
            Logger.audio.error("Opening \(baseName, privacy: .public).m4a failed: \(error.localizedDescription, privacy: .public)")
        }
    }
}
