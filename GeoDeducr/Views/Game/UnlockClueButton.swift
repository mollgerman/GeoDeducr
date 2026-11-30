import SwiftUI

/// The brown "Unlock next clue" button in the clue panel.
/// In timed modes it also says when the clue will show up by itself.
struct UnlockClueButton: View {
    /// Seconds until the clue arrives by itself; nil in untimed modes.
    let secondsUntilAutoReveal: Int?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: "lock.open.fill")
                VStack(alignment: .leading, spacing: 2) {
                    Text("Unlock next clue")
                    if let seconds = secondsUntilAutoReveal {
                        Text("Arrives by itself in \(seconds) s")
                            .font(.gdFootnote)
                            .monospacedDigit()
                    }
                }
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
    VStack(spacing: 16) {
        UnlockClueButton(secondsUntilAutoReveal: nil, action: { })
        UnlockClueButton(secondsUntilAutoReveal: 8, action: { })
    }
    .padding()
}
