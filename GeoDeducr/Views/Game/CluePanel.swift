import SwiftUI

/// The cream drawer over the bottom of the map: the clues while guessing, the round result after the round is scored.
/// While guessing it can be minimized with the handle at its top, so more of the map is visible.
struct CluePanel: View {
    /// GameViewModel is @Observable, so a plain property is enough: this view redraws when what it reads changes.
    let viewModel: GameViewModel

    /// Open = every clue and the unlock button. Minimized = only the newest clue.
    /// Only this panel cares, so the state lives here.
    @State private var isExpanded = true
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
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 20)      // room for the handle above the header
        .padding(.bottom, 16)
        .chunkyBackground(fill: .surfaceCard, lip: .surfaceLip, cornerRadius: 24)
        .overlay(alignment: .top) {
            if viewModel.lastResult == nil {   // the result card can't be minimized
                handle
            }
        }
        .animation(.spring, value: viewModel.cluesShown)   // also runs when a clue arrives by itself
        .animation(.spring, value: isExpanded)
    }

    /// The small bar at the top of the drawer. Tap it, or swipe it up or down, to open or minimize the drawer.
    /// The bar is thin, but the button around it is 44 pt tall (HIG). It lies over the header text,
    /// which is not tappable itself.
    private var handle: some View {
        Button {
            isExpanded.toggle()
        } label: {
            Capsule()
                .fill(Color.surfaceLip)
                .frame(width: 44, height: 5)
                .padding(.top, 8)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .top)
                .contentShape(.rect)   // the whole frame reacts, not only the thin bar
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isExpanded ? "Minimize the clues" : "Show all clues")
        // High priority: when the finger moves, it is a swipe and the button's tap does not also fire.
        .highPriorityGesture(
            DragGesture().onEnded { drag in
                isExpanded = drag.translation.height < 0   // swiped up = open, swiped down = minimize
            }
        )
    }

    /// Round number, then (while guessing) the countdown of timed modes and the points still possible.
    private var header: some View {
        HStack(spacing: 12) {
            Text("Round \(viewModel.roundNumber) of \(viewModel.cities.count)")
                .foregroundStyle(Color.textSecondary)
            Spacer()
            if viewModel.lastResult == nil {
                if let secondsLeft = viewModel.secondsLeft {
                    CountdownLabel(secondsLeft: secondsLeft, isLow: viewModel.isTimeLow)
                }
                Label {
                    Text(viewModel.currentMaxPoints.formatted())
                        // the digits roll down when a clue costs 1,000
                        .contentTransition(reduceMotion ? .identity : .numericText(countsDown: true))
                } icon: {
                    // Dark gold: the light gold of the palette is too pale on the cream card
                    // (contrast 1.4:1; this one is 3.4:1). The number next to it stays dark brown.
                    Image(systemName: "star.fill")
                        .foregroundStyle(Color.modeDailyLip)
                }
                .accessibilityLabel("Up to \(viewModel.currentMaxPoints) points")
            }
        }
        .font(.gdHeadline)
        .foregroundStyle(Color.textPrimary)
    }

    /// Open: all the clues so far and the button to unlock the next one. Minimized: the newest clue only.
    @ViewBuilder
    private var clues: some View {
        if isExpanded {
            HStack {
                Text("Your clues")
                    .font(.gdTitle3)
                    .foregroundStyle(Color.textPrimary)
                Spacer()
                Text("\(viewModel.visibleClues.count) of \(viewModel.clues.count)")
                    .font(.gdSubheadline)
                    .foregroundStyle(Color.textSecondary)
            }

            ForEach(viewModel.visibleClues) { clue in
                ClueCard(clue: clue)
                    .transition(clueTransition)
            }

            if viewModel.canUnlockClue {
                UnlockClueButton(secondsUntilAutoReveal: viewModel.secondsUntilNextClue) {
                    viewModel.unlockNextClue()
                }
            }
        } else if let newestClue = viewModel.visibleClues.last {
            ClueCard(clue: newestClue)
                .transition(clueTransition)
        }

        if viewModel.pin == nil {
            Text("Tap the map to drop your pin")
                .font(.gdFootnote)
                .foregroundStyle(Color.textSecondary)
        }
    }

    /// How a clue card comes and goes: it rises from the bottom and fades out.
    /// With Reduce Motion it only fades, without moving.
    private var clueTransition: AnyTransition {
        if reduceMotion {
            return .opacity
        }
        return .asymmetric(insertion: .move(edge: .bottom).combined(with: .opacity), removal: .opacity)
    }
}

#Preview {
    // Shows the empty panel only: the clues appear after GameViewModel.startGame() (see GameView's preview).
    CluePanel(viewModel: GameViewModel(mode: .speedRun))
        .padding()
}
