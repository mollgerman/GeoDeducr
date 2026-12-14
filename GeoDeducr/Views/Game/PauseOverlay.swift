import SwiftUI

/// The pause card over a blurred game screen (Module 1 design, screen 4 overlay).
/// While it is on screen the ViewModel's countdown is stopped.
struct PauseOverlay: View {
    let viewModel: GameViewModel
    /// "Quit to Home": GameView closes the game.
    let onQuit: () -> Void

    /// The two choices that end the current game. They are confirmed first when finished rounds would be lost.
    private enum EndAction {
        case restart, quit

        var buttonTitle: String {
            switch self {
            case .restart: return "Restart game"
            case .quit:    return "Quit game"
            }
        }
    }

    /// The choice waiting for the player's answer in the confirmation dialog; nil = no dialog.
    @State private var pendingAction: EndAction?

    var body: some View {
        ZStack {
            // A material blurs what is behind it. The rectangle fills the whole screen,
            // so it also catches every tap: the map can't be touched while paused.
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea()

            card
        }
        // HIG, Modality: "help people avoid data loss by getting confirmation before closing a modal view".
        // HIG, Action sheets: "Use an action sheet – not an alert – to offer choices related to an
        // intentional action"; SwiftUI shows a confirmationDialog as an action sheet on iPhone.
        // It is not a second modal view: HIG, Modality: "an alert can appear on top of all other content –
        // including other modal views", and there is still only one dialog at a time.
        .confirmationDialog(dialogTitle, isPresented: isConfirming, titleVisibility: .visible,
                            presenting: pendingAction) { action in
            // HIG, Action sheets: "Use the destructive style for buttons that perform destructive actions".
            Button(action.buttonTitle, role: .destructive) {
                perform(action)
            }
            Button("Cancel", role: .cancel) { }   // HIG, Alerts: "Always use the title Cancel"
        } message: { _ in
            Text(lossText)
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

            ChunkyButton(title: "Resume") {
                viewModel.resume()
            }
            if viewModel.mode.canBePlayedAgain {
                ChunkyButton(title: "Restart game", fill: .surfaceCard, lip: .surfaceLip,
                             textColor: .textPrimary) {
                    ask(.restart)
                }
            }
            Button(role: .destructive) {
                ask(.quit)
            } label: {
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

    /// Asks first only when something would be lost: at least one finished round of this game.
    /// In round 1 nothing is saved yet, so the action happens at once (HIG, Action sheets: "Use action
    /// sheets sparingly").
    private func ask(_ action: EndAction) {
        if viewModel.results.isEmpty {
            perform(action)
        } else {
            pendingAction = action
        }
    }

    private func perform(_ action: EndAction) {
        switch action {
        case .restart: viewModel.restartGame()
        case .quit:    onQuit()
        }
    }

    /// The dialog is on screen while there is a pending action. Closing it (Cancel) sets it back to nil.
    private var isConfirming: Binding<Bool> {
        Binding(get: { pendingAction != nil },
                set: { isShown in if !isShown { pendingAction = nil } })
    }

    private var dialogTitle: String {
        pendingAction == .restart ? "Restart this game?" : "Quit this game?"
    }

    /// e.g. "Your 2 rounds and 7,450 points in this game will be lost."
    private var lossText: String {
        let rounds = viewModel.results.count
        return "Your \(rounds) \(rounds == 1 ? "round" : "rounds") and \(viewModel.totalScore.formatted()) points in this game will be lost."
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
