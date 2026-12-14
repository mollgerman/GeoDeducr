import SwiftUI

/// A small cream tile with a big value and a label under it, e.g. "12" over "Games"
/// (Figma component "Stat Tile"). Used in the Passport's stats row and in City detail.
struct StatTile: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.gdTitle3)
                .foregroundStyle(Color.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.6)   // a long number shrinks a little instead of being cut off
            Text(label)
                .font(.gdCaption)
                .foregroundStyle(Color.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.92)   // 12 pt × 0.92 = 11 pt, the minimum text size (lecture W4)
        }
        .frame(maxWidth: .infinity)   // tiles in an HStack share its width equally
        .padding(.horizontal, 6)
        .padding(.vertical, 10)
        .chunkyBackground(fill: .surfaceCard, lip: .surfaceLip, cornerRadius: 16)
        .accessibilityElement(children: .combine)   // VoiceOver reads value + label together
    }
}

#Preview {
    HStack(spacing: 12) {
        StatTile(value: "3/15", label: "Cities")
        StatTile(value: "12", label: "Games")
        StatTile(value: "18,450", label: "Best score")
    }
    .padding()
}
