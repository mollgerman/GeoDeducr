import SwiftUI

/// The big green "toy" button for the main action of a screen (Figma component "Chunky Button").
struct ChunkyButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.gdHeadline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)   // as wide as the parent allows
                .padding(.vertical, 14)
                .chunkyBackground(fill: .accent, lip: .outline, cornerRadius: 18, lipHeight: 4)
        }
        .buttonStyle(.plain)   // keep our own look instead of the default button style
    }
}

#Preview {
    ChunkyButton(title: "Next") { }
        .padding()
}
