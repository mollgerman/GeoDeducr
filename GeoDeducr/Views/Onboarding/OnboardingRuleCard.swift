import SwiftUI

/// One rule of the game on its own onboarding page: a big icon, a title and a short text.
struct OnboardingRuleCard: View {
    let step: Int             // 1, 2 or 3
    let systemImage: String   // SF Symbol name
    let title: String
    let text: String

    var body: some View {
        VStack(spacing: 16) {
            Text("STEP \(step) OF 3")
                .font(.gdCaption)
                .foregroundStyle(Color.textSecondary)
            icon
            Text(title)
                .font(.gdTitle1)
                .foregroundStyle(Color.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text(text)
                .font(.gdBody)
                .foregroundStyle(Color.textSecondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(24)
        .chunkyBackground(fill: .surfaceCard, lip: .surfaceLip, cornerRadius: 24)
        .padding(.horizontal, 24)
    }

    /// The SF Symbol on a small wooden board.
    private var icon: some View {
        Image(systemName: systemImage)
            .font(.system(size: 64))
            .foregroundStyle(Color.textOnBoard)
            .frame(width: 140, height: 140)
            .chunkyBackground(fill: .surfaceBoard, lip: .outline, cornerRadius: 24)
            .accessibilityHidden(true)   // decoration: the title and the text say everything
    }
}

#Preview {
    OnboardingRuleCard(
        step: 2,
        systemImage: "mappin.and.ellipse",
        title: "Drop a pin",
        text: "Tap the map where you think the city is. You can move the pin until you confirm your guess."
    )
    .background { SkyBackground() }
}
