import AVFoundation
import AVKit
import OSLog
import SwiftUI

/// Onboarding page 1: the tutorial video (the project's required video), played inline with AVKit.
/// If tutorial.mp4 is not in the app bundle, a placeholder is shown instead.
struct OnboardingVideoPage: View {
    /// true while this page is the one on screen. The video pauses when the player swipes to the rules.
    let isCurrentPage: Bool

    /// Created in .task, as Apple's VideoPlayer documentation does, and kept by @State.
    @State private var player: AVPlayer?
    /// true when tutorial.mp4 was not found.
    @State private var isVideoMissing = false

    var body: some View {
        VStack(spacing: 16) {
            Text("How to play")
                .font(.gdTitle1)
                .foregroundStyle(Color.textPrimary)
                .accessibilityAddTraits(.isHeader)
            video
            Text("Watch a round: read the clues, drop a pin, see how close you got.")
                .font(.gdCallout)
                .foregroundStyle(Color.textPrimary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 24)
        .task { loadVideo() }
        .onChange(of: isCurrentPage) {
            if isCurrentPage {
                player?.play()
            } else {
                player?.pause()
            }
        }
        .onDisappear { player?.pause() }   // the onboarding was closed: stop the video and its sound
    }

    /// The video (or the placeholder) in a frame with the app's outline and lip.
    private var video: some View {
        Group {
            if isVideoMissing {
                ContentUnavailableView(
                    "Video not available",
                    systemImage: "video.slash.fill",
                    description: Text("The next pages explain the rules.")
                )
            } else {
                VideoPlayer(player: player)   // Apple's player view with the native controls
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipShape(.rect(cornerRadius: 20))   // round the corners of the video
        .chunkyBackground(fill: .surfaceCard, lip: .outline)
    }

    /// Finds tutorial.mp4 in the app bundle and starts it. A missing file is logged, never a crash.
    private func loadVideo() {
        guard player == nil else { return }   // already loaded: the page only came back on screen

        guard let url = Bundle.main.url(forResource: "tutorial", withExtension: "mp4") else {
            Logger.onboarding.error("tutorial.mp4 is missing from the app bundle")
            isVideoMissing = true
            return
        }

        let newPlayer = AVPlayer(url: url)
        player = newPlayer
        if isCurrentPage {
            newPlayer.play()
        }
    }
}

#Preview {
    OnboardingVideoPage(isCurrentPage: true)
        .background { SkyBackground() }
}
