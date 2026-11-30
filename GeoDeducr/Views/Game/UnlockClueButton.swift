import SwiftUI

/// The brown "Unlock next clue" button in the open drawer (Figma: the locked clue card).
struct UnlockClueButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: "lock.open.fill")
                Text("Unlock next clue")
                Spacer()
                Text("−1,000")
            }
            .font(.gdHeadline)
            .foregroundStyle(Color.textOnBoard)
            .padding(12)
            .chunkyBackground(fill: .surfaceBoard, lip: .outline, cornerRadius: 16, lipHeight: 4)
        }
        .buttonStyle(.plain)
        .accessibilityHint("Lowers the maximum points of this round by 1,000")
    }
}

#Preview {
    UnlockClueButton(action: { })
        .padding()
}
