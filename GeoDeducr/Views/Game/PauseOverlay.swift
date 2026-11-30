import SwiftUI

/// The pause card over a blurred game screen (Module 1 design, screen 4 overlay).
/// While it is on screen the ViewModel's countdown is stopped.
struct PauseOverlay: View {
    let viewModel: GameViewModel
    /// "Quit to Home": GameView closes the game. Pausing first and then choosing Quit is
    /// already a deliberate two-step action, so there is no extra "Are you sure?" alert.
    let onQuit: () -> Void

    var body: some View {
        ZStack {
            // A material blurs what is behind it. The rectangle fills the whole screen,
            // so it also catches every tap: the map can't be touched while paused.
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea()

            card
        }
        // VoiceOver: treat the overlay as one group and stay inside it, not on the game behind it.
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
    }

    private var card: some View {
        VStack(spacing: 14) {
            Image(systemName: "pause.fill")
                .font(.largeTitle)
                .accessibilityHidden(true)   // decoration: the title below says the same
            Text("Paused")
                .font(.gdTitle1)
            Text(statusText)
                .font(.gdSubheadline)
                .foregroundStyle(Color.textSecondary)

            Button {
                viewModel.resume()
            } label: {
                GameButtonLabel(title: "Resume")
            }
            Button {
                viewModel.restartGame()
            } label: {
                GameButtonLabel(title: "Restart game", fill: .surfaceCard, lip: .surfaceLip,
                                textColor: .textPrimary)
            }
            Button(role: .destructive, action: onQuit) {
                Text("Quit to Home")
                    .font(.gdHeadline)
                    .foregroundStyle(Color.feedbackDanger)
                    .frame(maxWidth: .infinity, minHeight: 44)   // HIG: tap targets at least 44 pt high
                    .contentShape(.rect)                         // the whole frame is tappable, not only the letters
            }
        }
        .buttonStyle(.plain)
        .foregroundStyle(Color.textPrimary)
        .padding(24)
        .chunkyBackground(fill: .surfaceCard, lip: .outline, cornerRadius: 28)
        .padding(.horizontal, 36)
    }

    /// e.g. "Round 2 of 5 · 24 s left"; the time only in timed modes while the round is still open.
    private var statusText: String {
        let round = "Round \(viewModel.roundNumber) of \(viewModel.cities.count)"
        if let secondsLeft = viewModel.secondsLeft, viewModel.lastResult == nil {
            return "\(round) · \(secondsLeft) s left"
        }
        return round
    }
}

#Preview {
    ZStack {
        SkyBackground()
        PauseOverlay(viewModel: GameViewModel(mode: .speedRun), onQuit: { })
    }
}
