import Accessibility
import SwiftData
import SwiftUI

/// The game screen: the satellite map (GameMapView) to drop a pin on, a panel with the clues or
/// the round result, the pause card, and the Game summary after the last round.
/// MVVM: this view only shows GameViewModel's state and calls its methods.
struct GameView: View {
    /// Passed in by HomeView, as in the W5 "Good MVVM" slide. @State keeps this first instance
    /// for as long as the screen is open, so the game is not reset when HomeView redraws:
    /// "SwiftUI initializes the state's storage only once for each container instance"
    /// (https://developer.apple.com/documentation/swiftui/state/init(wrappedvalue:)).
    /// Apple's State page advises private state; this is the one exception, taken from the lecture.
    @State var viewModel: GameViewModel

    /// Where the clue drawer begins, in points from the top of the screen. The map needs it to show
    /// the pin and the city above the drawer.
    @State private var drawerTop: CGFloat = 0
    @Environment(\.dismiss) private var dismiss
    /// Active while the app is in front and in use; inactive or background when the player leaves it.
    @Environment(\.scenePhase) private var scenePhase
    /// The SwiftData context of the app's model container; the finished game is saved through it.
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        // A ZStack (not a Group): it stays on screen while its content changes, so the cross-fade
        // below and the .task (once) belong to it and not to each screen inside.
        ZStack {
            if let message = viewModel.errorMessage {
                errorView(message)
            } else if viewModel.isGameOver {
                summary
                    .transition(.opacity)
            } else if viewModel.cities.isEmpty {
                // Loading state, in case the cities are not there yet. In practice it is rarely seen:
                // startGame() has no await, so it runs before the first frame is drawn.
                ProgressView("Loading…")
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
        .onDisappear {
            viewModel.stop()   // Quit or the end of the game: stop the weather download
        }
        .onChange(of: scenePhase) {
            // The player left the app (Home screen, another app, Control Centre): pause, so the countdown stops.
            if scenePhase != .active {
                viewModel.pause()
            }
        }
        // HIG, VoiceOver: "Inform VoiceOver when visible content or layout changes occur."
        // A timed round shows clues by itself and ends by itself: VoiceOver reads them out.
        .onChange(of: viewModel.cluesShown) { oldCount, newCount in
            if newCount > oldCount, let clue = viewModel.visibleClues.last {
                announce("New clue: \(clue.text)")
            }
        }
        .onChange(of: viewModel.lastResult?.id) {
            if let result = viewModel.lastResult {
                let distance = viewModel.distanceText(for: result).map { "\($0) away" } ?? "No pin"
                announce("\(result.city.name). \(distance). \(result.score) points.")
            }
        }
        .onChange(of: viewModel.isGameOver) {
            // isGameOver turns true once per game, when the summary appears: save the game then.
            if viewModel.isGameOver {
                viewModel.saveProgress(in: modelContext)
            }
        }
    }

    /// Asks VoiceOver to read a sentence out (does nothing when VoiceOver is off).
    private func announce(_ text: String) {
        AccessibilityNotification.Announcement(text).post()
    }

    /// The Game summary after the last round.
    private var summary: some View {
        GameSummaryView(
            mode: viewModel.mode,
            results: viewModel.results,
            totalScore: viewModel.totalScore,
            stars: viewModel.stars,
            distanceTexts: viewModel.results.map { viewModel.distanceText(for: $0) },
            onPlayAgain: { viewModel.restartGame() },
            onHome: { dismiss() }
        )
    }

    /// The full-screen map with the clue drawer over its bottom, the pause button,
    /// and the pause card while paused.
    private var gameScreen: some View {
        ZStack(alignment: .top) {
            GameMapView(
                countries: viewModel.countries,
                pin: viewModel.pin,
                result: viewModel.lastResult,
                roundsStarted: viewModel.roundsStarted,
                drawerTop: drawerTop,
                onTap: { viewModel.placePin(at: $0) }
            )
            // The map fills the whole screen: behind the status bar and behind the drawer below.
            .ignoresSafeArea()

            topBar   // stays inside the safe area, under the status bar
        }
        .overlay(alignment: .top) { statusBarBackground }
        // safeAreaInset puts the drawer at the bottom, over the map.
        .safeAreaInset(edge: .bottom) { bottomControls }
        .overlay {
            if viewModel.isPaused {
                PauseOverlay(viewModel: viewModel, onQuit: { dismiss() })
                    .transition(.opacity)
            }
        }
        .animation(.default, value: viewModel.isPaused)   // the pause card fades in and out
        .task {
            await runCountdown()
        }
    }

    /// HIG, "Obscure content under the status bar": a blurred strip keeps the time and the battery
    /// readable on the dark satellite photos. The view has no height itself; its background grows
    /// into the safe area above it, which is exactly the status bar.
    private var statusBarBackground: some View {
        Color.clear
            .frame(height: 0)
            .background(.regularMaterial, ignoresSafeAreaEdges: .top)
    }

    /// "Confirm guess" floating above the clue drawer (as in the Figma design).
    /// The button only exists once there is a pin to confirm.
    private var bottomControls: some View {
        VStack(spacing: 10) {
            if viewModel.canConfirmGuess {
                ChunkyButton(title: "Confirm guess") {
                    viewModel.confirmGuess()
                }
                .padding(.horizontal, 60)
                .transition(.opacity)
            }
            CluePanel(viewModel: viewModel)
                .onGeometryChange(for: CGFloat.self) { geometry in
                    geometry.frame(in: .global).minY   // global = measured from the top of the screen
                } action: { newTop in
                    drawerTop = newTop
                }
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
        .animation(.default, value: viewModel.canConfirmGuess)   // the button fades in when the pin is placed
    }

    /// Drives the countdown of the timed modes. The rules are in GameViewModel.tick(now:);
    /// this loop only tells it the current time 4 times per second.
    /// .task belongs to the game screen: when that disappears SwiftUI cancels the task.
    /// Task.isCancelled becomes true, Task.sleep throws CancellationError, and the loop ends.
    private func runCountdown() async {
        guard viewModel.isTimed else { return }
        while !Task.isCancelled {
            viewModel.tick(now: .now)
            try? await Task.sleep(for: .milliseconds(250))
        }
    }

    /// Over the top of the map (Figma): the pause button on the left; while guessing,
    /// the countdown of timed modes and the points still possible on the right.
    private var topBar: some View {
        HStack(spacing: 8) {
            pauseButton
            Spacer()
            if viewModel.lastResult == nil {
                if let secondsLeft = viewModel.secondsLeft {
                    CountdownLabel(secondsLeft: secondsLeft, isLow: viewModel.isTimeLow)
                        .hudPill()
                }
                MaxPointsLabel(points: viewModel.currentMaxPoints)
                    .hudPill()
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .animation(.default, value: viewModel.currentMaxPoints)   // lets the points' digits roll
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
        .modelContainer(for: CityStamp.self, inMemory: true)   // a throw-away database for the preview
}
