import SwiftUI

/// The brown "Unlock next clue" button in the open drawer (Figma: the locked clue card).
struct UnlockClueButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: "lock.open.fill")
                    .accessibilityHidden(true)   // decoration: the text says what the button does
                Text("Unlock next clue")
                Spacer()
                Text("−\(Scoring.pointsPerExtraClue.formatted())")   // in the player's region format
            }
            .font(.gdHeadline)
            .foregroundStyle(Color.textOnBoard)
            .padding(12)
            .chunkyBackground(fill: .surfaceBoard, lip: .outline, cornerRadius: 16, lipHeight: 4)
        }
        .buttonStyle(.plain)
        .accessibilityHint("Lowers the maximum points of this round by \(Scoring.pointsPerExtraClue)")
    }
}

#Preview {
    UnlockClueButton(action: { })
        .padding()
}
