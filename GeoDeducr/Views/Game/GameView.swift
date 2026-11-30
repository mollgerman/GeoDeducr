import SwiftUI

/// The game screen: the satellite map (GameMapView) to drop a pin on, and a panel with the clues or the round result.
/// MVVM: this view only shows GameViewModel's state and calls its methods.
struct GameView: View {
    /// Passed in by HomeView, as in the W5 "Good MVVM" slide. @State keeps this first instance
    /// for as long as the screen is open, so the game is not reset when HomeView redraws.
    @State var viewModel: GameViewModel

    @State private var isConfirmingQuit = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if let message = viewModel.errorMessage {
                errorView(message)
            } else {
                GameMapView(
                    countries: viewModel.countries,
                    pin: viewModel.pin,
                    result: viewModel.lastResult,
                    roundIndex: viewModel.roundIndex,
                    onTap: { viewModel.placePin(at: $0) }
                )
                .safeAreaInset(edge: .bottom) {
                    CluePanel(viewModel: viewModel, onFinish: { dismiss() })
                        .padding(.horizontal, 12)
                        .padding(.bottom, 8)
                }
                .overlay(alignment: .topLeading) { quitButton }
            }
        }
        .task {
            if viewModel.cities.isEmpty {   // start only once, not every time the view appears
                viewModel.startGame()
            }
        }
        .alert("Quit this game?", isPresented: $isConfirmingQuit) {
            Button("Quit", role: .destructive) { dismiss() }
            Button("Keep playing", role: .cancel) { }
        } message: {
            Text("Your points from this game will be lost.")
        }
    }

    private var quitButton: some View {
        Button {
            isConfirmingQuit = true
        } label: {
            Image(systemName: "xmark")
                .font(.headline)
                .foregroundStyle(Color.textPrimary)
                .frame(width: 44, height: 44)   // HIG: tap targets at least 44 × 44 pt
                .chunkyBackground(fill: .surfaceCard, lip: .surfaceLip, cornerRadius: 22, lipHeight: 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Quit game")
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
    GameView(viewModel: GameViewModel(mode: .classic))
}
