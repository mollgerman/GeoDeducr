import AVFoundation
import AVKit
import OSLog
import SwiftUI

/// Onboarding page 1: the tutorial video (the project's required video), played inline with AVKit.
/// If tutorial.mp4 is not in the app bundle, a placeholder is shown instead.
struct OnboardingVideoPage: View {
    /// true while this page is the one on screen. The video pauses when the player swipes to the rules.
    /// It never starts by itself: the player taps play (HIG: let people control audio and video).
    let isCurrentPage: Bool

    /// Created in .task, as Apple's VideoPlayer documentation does, and kept by @State.
    @State private var player: AVPlayer?
    /// The video's width divided by its height. Until the file was read: the shape of an iPhone screen.
    @State private var videoRatio: CGFloat = 9 / 19.5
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
        .task { await loadVideo() }
        .onChange(of: isCurrentPage) {
            if !isCurrentPage {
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
                    // HIG, Playing video: "Always display video content at its original aspect ratio."
                    // The frame gets the shape of the video, so there are no black bars beside it.
                    .aspectRatio(videoRatio, contentMode: .fit)
            }
        }
        .clipShape(.rect(cornerRadius: 20))   // round the corners of the video
        .chunkyBackground(fill: .surfaceCard, lip: .outline)
        .frame(maxWidth: .infinity, maxHeight: .infinity)   // centred in the space between the two texts
    }

    /// Finds tutorial.mp4 in the app bundle and gets it ready to play. A missing file is logged, never a crash.
    private func loadVideo() async {
        guard player == nil else { return }   // already loaded: the page only came back on screen

        guard let url = Bundle.main.url(forResource: "tutorial", withExtension: "mp4") else {
            Logger.onboarding.error("tutorial.mp4 is missing from the app bundle")
            isVideoMissing = true
            return
        }

        let asset = AVURLAsset(url: url)
        player = AVPlayer(playerItem: AVPlayerItem(asset: asset))
        await readRatio(of: asset)
    }

    /// Reads the proportions of the video from the file itself.
    private func readRatio(of asset: AVURLAsset) async {
        do {
            guard let track = try await asset.loadTracks(withMediaType: .video).first else { return }
            // An iPhone can save an upright video lying on its side, plus the rotation to apply.
            let (size, rotation) = try await track.load(.naturalSize, .preferredTransform)
            let shownSize = size.applying(rotation)
            guard abs(shownSize.height) > 0 else { return }
            videoRatio = abs(shownSize.width / shownSize.height)   // abs: the rotation can give negative sides
        } catch {
            Logger.onboarding.error("Reading the size of tutorial.mp4 failed: \(error.localizedDescription, privacy: .public)")
        }
    }
}

#Preview {
    OnboardingVideoPage(isCurrentPage: true)
        .background { SkyBackground() }
}
