import SwiftUI

/// The cream drawer over the bottom of the map: the clues while guessing, the round result after the round is scored.
/// While guessing it can be minimized with the handle at its top, so more of the map is visible.
struct CluePanel: View {
    /// GameViewModel is @Observable, so a plain property is enough: this view redraws when what it reads changes.
    let viewModel: GameViewModel

    /// Open = every clue so far. Minimized = only the newest clue, so the map stays in view
    /// (the design's "map-first" default). Only this panel cares, so the state lives here.
    @State private var isExpanded = false

    /// The tallest the open list of clues may get, in points. With more clues (or a large text size)
    /// the list scrolls inside this height instead of pushing the drawer off the screen.
    private let maxClueListHeight: CGFloat = 300
    /// The real height of the list, measured while it is on screen.
    @State private var clueListHeight: CGFloat = 0
    /// true = there are clues above or below the visible part of the list, so a hint is shown there.
    @State private var hasCluesAbove = false
    @State private var hasCluesBelow = false
    /// The user's "Reduce Motion" accessibility setting.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 12) {
            header
            if let result = viewModel.lastResult {
                RoundResultView(
                    result: result,
                    distanceText: viewModel.distanceText(for: result),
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

    /// "ROUND 2 OF 5" and, in timed modes, when the next clue arrives by itself, with a progress bar.
    /// (The countdown and the points are in the pills at the top of the map, see GameView.)
    private var header: some View {
        VStack(spacing: 6) {
            HStack {
                Text("Round \(viewModel.roundNumber) of \(viewModel.cities.count)".uppercased())
                Spacer()
                if let seconds = viewModel.secondsUntilNextClue {
                    Text("Next clue in \(seconds) s")
                        .monospacedDigit()   // digits of equal width, so the text doesn't jump every second
                }
            }
            .font(.gdCaption)
            .foregroundStyle(Color.textSecondary)

            if let progress = viewModel.nextClueProgress {
                ProgressView(value: progress)   // the system's bar, filled from 0 to 1
                    .tint(Color.accent)
                    .animation(.linear(duration: 0.25), value: progress)   // moves smoothly between ticks
                    .accessibilityHidden(true)   // the text above already says the seconds
            }
        }
    }

    /// Open: all the clues so far. Minimized: the newest clue only.
    /// The button to unlock the next clue is there in both forms.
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

            scrollingClueList
        } else if let newestClue = viewModel.visibleClues.last {
            ClueCard(clue: newestClue, showsWeatherCredit: needsWeatherCredit(newestClue))
                .id(newestClue.id)   // a new clue is a new view, so it comes in with the transition
                .transition(clueTransition)
            // One dot per clue of this round; the long green one is the newest clue shown.
            PageDots(count: viewModel.clues.count, current: viewModel.cluesShown - 1, itemName: "Clue")
        }

        if viewModel.canUnlockClue {
            UnlockClueButton {
                viewModel.unlockNextClue()
            }
        }

        if viewModel.pin == nil {
            Text("Tap the map to drop your pin")
                .font(.gdFootnote)
                .foregroundStyle(Color.textSecondary)
        }
    }

    /// The list of clues, as tall as its content up to maxClueListHeight. A taller list scrolls,
    /// and a hint at its edge shows where the hidden clues are.
    private var scrollingClueList: some View {
        ScrollView {
            clueList
                .onGeometryChange(for: CGFloat.self) { geometry in
                    geometry.size.height
                } action: { newHeight in
                    clueListHeight = newHeight
                }
        }
        .defaultScrollAnchor(.bottom)                    // starts at the newest clue
        .defaultScrollAnchor(.bottom, for: .sizeChanges) // and keeps the bottom in view when a clue is added
        .scrollBounceBehavior(.basedOnSize)   // no bounce when all the clues fit
        // 8 points of tolerance, so the hint is gone as soon as the last clue is fully visible
        .onScrollGeometryChange(for: Bool.self) { geometry in
            geometry.visibleRect.minY > 8
        } action: { _, isHidden in
            hasCluesAbove = isHidden
        }
        .onScrollGeometryChange(for: Bool.self) { geometry in
            geometry.visibleRect.maxY < geometry.contentSize.height - 8
        } action: { _, isHidden in
            hasCluesBelow = isHidden
        }
        .frame(height: min(clueListHeight, maxClueListHeight))
        .overlay(alignment: .top) {
            if hasCluesAbove {
                ScrollHint(edge: .top)
            }
        }
        .overlay(alignment: .bottom) {
            if hasCluesBelow {
                ScrollHint(edge: .bottom)
            }
        }
    }

    /// Every clue shown so far, oldest first.
    private var clueList: some View {
        VStack(spacing: 12) {
            ForEach(viewModel.visibleClues) { clue in
                ClueCard(clue: clue, showsWeatherCredit: needsWeatherCredit(clue))
                    .transition(clueTransition)
            }
        }
        .padding(.bottom, 4)   // room for the last card's lip inside the scroll area
    }

    /// Only the live clue can show downloaded weather, and only then its source is credited on the card.
    private func needsWeatherCredit(_ clue: Clue) -> Bool {
        clue.kind == .live && viewModel.hasWeather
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
