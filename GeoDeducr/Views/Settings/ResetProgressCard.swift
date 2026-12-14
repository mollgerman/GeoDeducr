import Foundation
import OSLog
import SwiftData
import SwiftUI

/// The "Data" card of Settings: one red button that deletes the saved progress
/// (Passport stamps in SwiftData, scores in UserDefaults) after the player confirms it.
struct ResetProgressCard: View {
    /// The SwiftData context of the app's model container. The stamps are deleted through it.
    @Environment(\.modelContext) private var modelContext

    // The same keys (and the same default, 0) as the screens that show these numbers.
    @AppStorage(StorageKey.totalScore) private var totalScore = 0
    @AppStorage(StorageKey.gamesPlayed) private var gamesPlayed = 0
    @AppStorage(StorageKey.bestGameScore) private var bestGameScore = 0
    @AppStorage(StorageKey.dailyDay) private var dailyDay = 0
    @AppStorage(StorageKey.dailyScore) private var dailyScore = 0

    /// true = the "are you sure?" dialog is on screen.
    @State private var isConfirmingReset = false
    /// true = deleting failed and the alert that says so is on screen.
    @State private var hasResetFailed = false

    var body: some View {
        SettingsCard(title: "Data", note: "Deletes your Passport stamps and scores. This can't be undone.") {
            // role: .destructive marks the action that deletes data; the red colour shows it on screen.
            // The button only asks; the dialog's button deletes (HIG, Alerts and Action sheets).
            SettingsRowButton(title: "Reset progress", systemImage: "trash.fill",
                              color: .feedbackDanger, role: .destructive) {
                isConfirmingReset = true
            }
            .confirmationDialog("Reset progress?", isPresented: $isConfirmingReset, titleVisibility: .visible) {
                Button("Delete stamps and scores", role: .destructive) {
                    resetProgress()
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Your Passport stamps and scores will be deleted. This can't be undone.")
            }
            .alert("Progress could not be reset", isPresented: $hasResetFailed) {
                Button("OK") { }
            } message: {
                Text("Nothing was deleted. Please try again.")
            }
        }
    }

    /// Deletes every CityStamp and sets the saved scores back to 0.
    /// The scores are only reset after the stamps are gone, so a failure leaves everything as it was.
    private func resetProgress() {
        do {
            // Without a predicate, delete(model:) removes all models of the type,
            // "during the next save operation" (Apple's documentation), so we save right away.
            try modelContext.delete(model: CityStamp.self)
            try modelContext.save()

            totalScore = 0
            gamesPlayed = 0
            bestGameScore = 0
            dailyDay = 0
            dailyScore = 0
            Logger.game.info("Progress reset: all stamps deleted, scores set to 0")
        } catch {
            hasResetFailed = true
            Logger.game.error("Resetting the progress failed: \(error.localizedDescription, privacy: .public)")
        }
    }
}

#Preview {
    ResetProgressCard()
        .padding()
        .modelContainer(for: CityStamp.self, inMemory: true)   // a throw-away database, only in memory
}
