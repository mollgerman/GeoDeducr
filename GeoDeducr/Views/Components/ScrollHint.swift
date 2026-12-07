import SwiftUI

/// Shows that a scrolling list continues beyond its edge: the content fades into the cream card,
/// with a small arrow pointing to the rest.
/// HIG, Scroll views: "Make it apparent when content is scrollable", because the system's own
/// scroll indicator only appears while the player is scrolling.
struct ScrollHint: View {
    /// The side of the list where more content is hidden.
    let edge: VerticalEdge

    var body: some View {
        Image(systemName: edge == .top ? "chevron.up" : "chevron.down")
            .font(.gdCaption)
            .foregroundStyle(Color.textOnBoard)
            .padding(.horizontal, 14)
            .padding(.vertical, 5)
            .background(Color.surfaceBoard, in: .capsule)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: edge == .top ? .top : .bottom)
            .background { fade }
            .allowsHitTesting(false)     // only a hint: swipes go through it to the list
            .accessibilityHidden(true)   // VoiceOver moves through the clues without it
    }

    /// From see-through (towards the list) to the colour of the card (at the edge).
    private var fade: some View {
        LinearGradient(
            colors: [Color.surfaceCard.opacity(0), Color.surfaceCard],
            startPoint: edge == .top ? .bottom : .top,
            endPoint: edge == .top ? .top : .bottom
        )
    }
}

#Preview {
    VStack {
        ScrollHint(edge: .top)
        Spacer()
        ScrollHint(edge: .bottom)
    }
    .frame(height: 200)
    .background(Color.white)
    .padding()
}
