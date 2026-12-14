import SwiftUI

/// What one tappable row of a SettingsCard shows: an icon, a title and, for a row that opens
/// another screen, a chevron (HIG, Lists and tables: a disclosure indicator shows that a row opens more).
struct SettingsRowLabel: View {
    let title: String
    let systemImage: String
    var color: Color = .textPrimary
    var showsChevron = false

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(spacing: 12) {
            // At the accessibility text sizes the icon is left out, so the title gets the room
            // (it is decoration only; the title says what the row does).
            if !dynamicTypeSize.isAccessibilitySize {
                Image(systemName: systemImage)
                    .font(.gdTitle3)
                    .foregroundStyle(color)
                    .accessibilityHidden(true)
            }
            Text(title)
                .font(.gdBody)
                .foregroundStyle(color)
                // A title of several words wraps between the words. A single long word
                // ("Acknowledgements") would be split in the middle at the largest sizes,
                // so it stays on one line and shrinks instead.
                .lineLimit(title.contains(" ") ? nil : 1)
                .minimumScaleFactor(title.contains(" ") ? 1 : 0.5)
            Spacer(minLength: 8)
            if showsChevron {
                Image(systemName: "chevron.forward")   // "forward" flips for right-to-left languages
                    .font(.gdSubheadline)
                    .foregroundStyle(Color.textSecondary)
                    .accessibilityHidden(true)
            }
        }
        .frame(minHeight: 44)   // HIG, Accessibility: at least 44 × 44 pt
        .contentShape(.rect)    // the whole row reacts to a tap, also the empty space
    }
}

/// A row of a SettingsCard that does something when tapped, e.g. "Replay tutorial".
struct SettingsRowButton: View {
    let title: String
    let systemImage: String
    var color: Color = .textPrimary
    var role: ButtonRole? = nil   // .destructive tells VoiceOver and the system that the action deletes data
    let action: () -> Void

    var body: some View {
        Button(role: role, action: action) {
            SettingsRowLabel(title: title, systemImage: systemImage, color: color)
        }
        .buttonStyle(.plain)   // keep our own look instead of the default button style
    }
}

#Preview {
    VStack(spacing: 0) {
        SettingsRowButton(title: "Replay tutorial", systemImage: "play.circle.fill") { }
        SettingsRowLabel(title: "Acknowledgements", systemImage: "doc.text.fill", showsChevron: true)
        SettingsRowButton(title: "Reset progress", systemImage: "trash.fill",
                          color: .feedbackDanger, role: .destructive) { }
    }
    .padding()
}
