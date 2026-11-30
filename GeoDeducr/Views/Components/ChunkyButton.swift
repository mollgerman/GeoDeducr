import SwiftUI

/// The big "toy" button for the main actions of a screen (Figma component "Chunky Button"):
/// bold text on a rounded shape with the dark outline and a lip.
/// Green with white text unless other colours are given.
struct ChunkyButton: View {
    let title: String
    var fill: Color = .accent
    var lip: Color = .outline
    var textColor: Color = .white
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.gdHeadline)
                .foregroundStyle(textColor)
                .frame(maxWidth: .infinity)   // as wide as the parent allows
                .padding(.vertical, 14)       // 14 + text + 14 is taller than the 44 pt HIG minimum
                .chunkyBackground(fill: fill, lip: lip, cornerRadius: 18, lipHeight: 4)
        }
        .buttonStyle(.plain)   // keep our own look instead of the default button style
    }
}

#Preview {
    VStack(spacing: 16) {
        ChunkyButton(title: "Confirm guess") { }
        ChunkyButton(title: "Home", fill: .surfaceCard, lip: .surfaceLip, textColor: .textPrimary) { }
    }
    .padding()
}
