import SwiftUI

/// One group of Settings in the design system's look: a title over a cream card with the
/// dark outline and lip, and an optional note under it. It replaces a Form Section
/// (title = section header, note = section footer), like the Passport's cards of stamps.
struct SettingsCard<Content: View>: View {
    let title: String
    /// The small text under the card, e.g. what a setting changes. nil = no text.
    var note: String? = nil
    /// The rows of the card. @ViewBuilder lets the caller list several views, like inside a VStack.
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.gdHeadline)
                .foregroundStyle(Color.textPrimary)
                .accessibilityAddTraits(.isHeader)   // VoiceOver can jump from title to title
                .padding(.leading, 4)

            VStack(alignment: .leading, spacing: 0) {
                content
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .chunkyBackground(fill: .surfaceCard, lip: .surfaceLip)

            if let note {
                Text(note)
                    .font(.gdFootnote)
                    .foregroundStyle(Color.textPrimary)
                    .padding(.horizontal, 4)
                    .padding(.top, 2)
            }
        }
    }
}

#Preview {
    SettingsCard(title: "Sound", note: "Plays when you drop a pin or unlock a clue.") {
        Toggle("Sound effects", isOn: .constant(true))
            .font(.gdBody)
            .frame(minHeight: 44)
    }
    .padding()
    .background { PassportBackground() }
}
