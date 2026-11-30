import SwiftUI

/// The star and the most points the current round can still earn, e.g. "★ 3,000" (Figma: the star pill).
struct MaxPointsLabel: View {
    let points: Int

    /// The user's "Reduce Motion" accessibility setting.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Label {
            Text(points.formatted())
                .foregroundStyle(Color.textPrimary)
                // the digits roll down when a clue costs 1,000
                .contentTransition(reduceMotion ? .identity : .numericText(countsDown: true))
        } icon: {
            // Dark gold: the light gold of the palette is too pale on the cream pill
            // (contrast 1.4:1; this one is 3.4:1). The number next to it stays dark brown.
            Image(systemName: "star.fill")
                .foregroundStyle(Color.modeDailyLip)
        }
        .accessibilityLabel("Up to \(points) points")
    }
}

#Preview {
    MaxPointsLabel(points: 3_000)
        .hudPill()
        .padding()
}
