import AVFoundation
import Testing
@testable import GeoDeducr

/// SoundPlayer only logs a missing file, so the game would go on in silence:
/// this test makes sure every sound effect is really in the app and can be opened.
@MainActor
struct SoundEffectTests {
    @Test(arguments: [SoundEffect.pinDrop, .clueReveal, .roundResult])
    func effectIsBundled(_ effect: SoundEffect) throws {
        let url = try #require(Bundle.main.url(forResource: effect.rawValue, withExtension: "m4a"))
        let player = try AVAudioPlayer(contentsOf: url)
        #expect(player.duration > 0.2)   // a short effect, but not an empty file
        #expect(player.duration < 2)     // short enough not to cover the next action
    }
}
