import SwiftUI

/// The look of the big buttons on the game screens: bold text on a chunky rounded shape.
/// Use it as the label of a Button. Green with white text unless other colours are given.
struct GameButtonLabel: View {
    let title: String
    var fill: Color = .accent
    var lip: Color = .outline
    var textColor: Color = .white

    var body: some View {
        Text(title)
            .font(.gdHeadline)
            .foregroundStyle(textColor)
            .frame(maxWidth: .infinity)   // as wide as the space allows
            .padding(.vertical, 14)       // 14 + text + 14 is taller than the 44 pt HIG minimum
            .chunkyBackground(fill: fill, lip: lip, cornerRadius: 18, lipHeight: 4)
    }
}

#Preview {
    VStack(spacing: 16) {
        GameButtonLabel(title: "Confirm guess")
        GameButtonLabel(title: "Home", fill: .surfaceCard, lip: .surfaceLip, textColor: .textPrimary)
    }
    .padding()
}
