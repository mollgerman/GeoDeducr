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

    init() {
        // .ambient = "the app also works with the sound turned off" (Apple): our sounds mix with
        // the player's music instead of stopping it, and the iPhone's Silent switch silences them.
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient)
        } catch {
            Logger.audio.error("Setting the audio session category failed: \(error.localizedDescription)")
        }
    }

    /// Plays one of the game's sound effects, e.g. `play(.pinDrop)`.
    func play(_ effect: SoundEffect) {
        play(fileNamed: effect.rawValue)
    }

    /// Plays a bundled .m4a file by its name, e.g. a city's greeting: `play(fileNamed: "hello_paris")`.
    func play(fileNamed name: String) {
        guard isSoundOn else { return }

        // cities.json may say "hello_paris" or "hello_paris.m4a": both work
        let baseName = name.hasSuffix(".m4a") ? String(name.dropLast(4)) : name

        guard let url = Bundle.main.url(forResource: baseName, withExtension: "m4a") else {
            Logger.audio.error("\(baseName).m4a is missing from the app bundle")
            return
        }

        do {
            let newPlayer = try AVAudioPlayer(contentsOf: url)
            player = newPlayer   // replaces (and so stops) the sound that was playing before
            if !newPlayer.play() {
                Logger.audio.error("\(baseName).m4a could not start playing")
            }
        } catch {
            Logger.audio.error("Opening \(baseName).m4a failed: \(error.localizedDescription)")
        }
    }
}
