import SwiftUI

/// The game screen: the satellite map (GameMapView) to drop a pin on, a panel with the clues or
/// the round result, the pause card, and the Game summary after the last round.
/// MVVM: this view only shows GameViewModel's state and calls its methods.
struct GameView: View {
    /// Passed in by HomeView, as in the W5 "Good MVVM" slide. @State keeps this first instance
    /// for as long as the screen is open, so the game is not reset when HomeView redraws.
    @State var viewModel: GameViewModel

    @State private var isConfirmingQuit = false
    @Environment(\.dismiss) private var dismiss
    /// Active while the app is in front and in use; inactive or background when the player leaves it.
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            if let message = viewModel.errorMessage {
                errorView(message)
            } else if viewModel.isGameOver {
                GameSummaryView(
                    mode: viewModel.mode,
                    results: viewModel.results,
                    totalScore: viewModel.totalScore,
                    stars: viewModel.stars,
                    onPlayAgain: { viewModel.restartGame() },
                    onHome: { dismiss() }
                )
                .transition(.opacity)
            } else {
                gameScreen
                    .transition(.opacity)
            }
        }
        .animation(.default, value: viewModel.isGameOver)   // cross-fade between the game and the summary
        .task {
            if viewModel.cities.isEmpty {   // start only once, not every time the view appears
                viewModel.startGame()
            }
        }
        .onChange(of: scenePhase) {
            // The player left the app (Home screen, another app, Control Centre): pause, so the countdown stops.
            if scenePhase != .active {
                viewModel.pause()
            }
        }
        .alert("Quit this game?", isPresented: $isConfirmingQuit) {
            Button("Quit", role: .destructive) { dismiss() }
            Button("Keep playing", role: .cancel) { }
        } message: {
            Text("Your points from this game will be lost.")
        }
    }

    /// The map with the clue panel under it, the pause button, and the pause card while paused.
    private var gameScreen: some View {
        GameMapView(
            countries: viewModel.countries,
            pin: viewModel.pin,
            result: viewModel.lastResult,
            roundsStarted: viewModel.roundsStarted,
            onTap: { viewModel.placePin(at: $0) }
        )
        .safeAreaInset(edge: .bottom) {
            CluePanel(viewModel: viewModel)
                .padding(.horizontal, 12)
                .padding(.bottom, 8)
        }
        .overlay(alignment: .topLeading) { pauseButton }
        .overlay {
            if viewModel.isPaused {
                PauseOverlay(viewModel: viewModel, onQuit: { isConfirmingQuit = true })
                    .transition(.opacity)
            }
        }
        .animation(.default, value: viewModel.isPaused)   // the pause card fades in and out
        .task {
            await runCountdown()
        }
    }

    /// Drives the countdown of the timed modes. The rules are in GameViewModel.tick(now:);
    /// this loop only tells it the current time 4 times per second.
    /// .task belongs to the game screen: when that disappears SwiftUI cancels the task,
    /// Task.sleep throws, Task.isCancelled becomes true and the loop ends.
    private func runCountdown() async {
        guard viewModel.isTimed else { return }
        while !Task.isCancelled {
            viewModel.tick(now: .now)
            try? await Task.sleep(for: .milliseconds(250))
        }
    }

    private var pauseButton: some View {
        Button {
            viewModel.pause()
        } label: {
            Image(systemName: "pause.fill")
                .font(.headline)
                .foregroundStyle(Color.textPrimary)
                .frame(width: 44, height: 44)   // HIG: tap targets at least 44 × 44 pt
                .chunkyBackground(fill: .surfaceCard, lip: .surfaceLip, cornerRadius: 22, lipHeight: 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Pause")
        .padding(.leading, 16)
        .padding(.top, 8)
    }

    /// W5 "Loading, error and empty states": say what happened and offer an action.
    private func errorView(_ message: String) -> some View {
        ContentUnavailableView {
            Label("Couldn't start the game", systemImage: "exclamationmark.triangle")
        } description: {
            Text(message)
        } actions: {
            Button("Try again") { viewModel.startGame() }
            Button("Back to Home") { dismiss() }
        }
    }
}

#Preview {
    GameView(viewModel: GameViewModel(mode: .speedRun))
}
