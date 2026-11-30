import SwiftUI

/// The cream panel under the map: the clues while guessing, the round result after the round is scored.
struct CluePanel: View {
    /// GameViewModel is @Observable, so a plain property is enough: this view redraws when what it reads changes.
    let viewModel: GameViewModel

    /// Only this panel cares whether all clues are listed, so the state lives here.
    @State private var showsAllClues = false
    /// The user's "Reduce Motion" accessibility setting.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 12) {
            header
            if let result = viewModel.lastResult {
                RoundResultView(
                    result: result,
                    isLastRound: viewModel.isLastRound,
                    totalScore: viewModel.totalScore,
                    onNext: { viewModel.nextRound() },
                    onFinish: { viewModel.finishGame() }
                )
            } else {
                clues
                guessButton
            }
        }
        .padding(16)
        .chunkyBackground(fill: .surfaceCard, lip: .surfaceLip, cornerRadius: 24)
        .animation(.spring, value: viewModel.cluesShown)   // also runs when a clue arrives by itself
        .animation(.spring, value: showsAllClues)
        .onChange(of: viewModel.roundsStarted) {
            showsAllClues = false
        }
    }

    /// Round number, then (while guessing) the countdown of timed modes and the points still possible.
    private var header: some View {
        HStack(spacing: 12) {
            Text("Round \(viewModel.roundNumber) of \(viewModel.cities.count)")
            Spacer()
            if viewModel.lastResult == nil {
                if let secondsLeft = viewModel.secondsLeft {
                    CountdownLabel(secondsLeft: secondsLeft, isLow: viewModel.isTimeLow)
                }
                Label(viewModel.currentMaxPoints.formatted(), systemImage: "star.fill")
                    // the digits roll down when a clue costs 1,000
                    .contentTransition(reduceMotion ? .identity : .numericText(countsDown: true))
                    .accessibilityLabel("Up to \(viewModel.currentMaxPoints) points")
            }
        }
        .font(.gdHeadline)
        .foregroundStyle(Color.textPrimary)
    }

    /// The newest clue (or all of them), and the button to unlock the next one.
    @ViewBuilder
    private var clues: some View {
        let shownClues = showsAllClues ? viewModel.visibleClues : Array(viewModel.visibleClues.suffix(1))

        ForEach(shownClues) { clue in
            ClueCard(clue: clue)
                .transition(clueTransition)
        }

        if viewModel.visibleClues.count > 1 {
            Button(showsAllClues ? "Show the newest clue only" : "Show all \(viewModel.visibleClues.count) clues") {
                showsAllClues.toggle()
            }
            .font(.gdFootnote)
            .foregroundStyle(Color.textSecondary)
        }

        if viewModel.canUnlockClue {
            UnlockClueButton(secondsUntilAutoReveal: viewModel.secondsUntilNextClue) {
                viewModel.unlockNextClue()
            }
        }
    }

    /// How a clue card comes and goes: it slides in from the right and fades out.
    /// With Reduce Motion it only fades, without moving.
    private var clueTransition: AnyTransition {
        if reduceMotion {
            return .opacity
        }
        return .asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity)
    }

    private var guessButton: some View {
        Button {
            viewModel.confirmGuess()
        } label: {
            GameButtonLabel(title: viewModel.pin == nil ? "Tap the map to drop a pin" : "Confirm guess",
                            fill: viewModel.canConfirmGuess ? .accent : .textSecondary)
        }
        .buttonStyle(.plain)
        .disabled(!viewModel.canConfirmGuess)
    }
}

#Preview {
    // Shows the empty panel only: the clues appear after GameViewModel.startGame() (see GameView's preview).
    CluePanel(viewModel: GameViewModel(mode: .speedRun))
        .padding()
}
