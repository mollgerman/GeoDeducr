import SwiftUI

/// One clue in the drawer (Figma component "Clue Card"): a coloured icon for the kind of clue,
/// the kind in small capitals, and the clue text.
struct ClueCard: View {
    let clue: Clue
    /// true only for a live clue that shows downloaded weather: the source must then be credited.
    var showsWeatherCredit = false

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            icon
            VStack(alignment: .leading, spacing: 4) {
                Text(clue.kind.title.uppercased())
                    .font(.gdCaption)
                    .foregroundStyle(Color.textSecondary)
                Text(clue.text)
                    .font(.gdBody)
                    .foregroundStyle(Color.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)   // wrap onto more lines, never cut off
                if showsWeatherCredit {
                    weatherCredit
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .chunkyBackground(fill: .white, lip: .surfaceLip, cornerRadius: 16, lineWidth: 2, lipHeight: 3)
        .accessibilityElement(children: .combine)
    }

    /// The kind's SF Symbol in its palette colour, inside a round outline.
    private var icon: some View {
        Image(systemName: clue.kind.icon)
            .font(.headline)
            .foregroundStyle(clue.kind.tint)
            .frame(width: 36, height: 36)
            .overlay {
                Circle().strokeBorder(Color.outline, lineWidth: 2)
            }
            .accessibilityHidden(true)   // decoration: the label next to it names the kind
    }

    /// Open-Meteo's licence asks for a credit with a link next to the data.
    /// URL(string:) returns an optional, so the link only exists if the address is valid.
    @ViewBuilder
    private var weatherCredit: some View {
        if let url = URL(string: CurrentWeather.creditAddress) {
            Link(CurrentWeather.creditText, destination: url)
                .font(.gdCaption)
                .tint(Color.modeHintsFill)
                // HIG, Accessibility: controls need at least 28 × 28 pt (44 × 44 by default).
                // The drawer has little room, so the small text gets the minimum height.
                .frame(minHeight: 28)
                .contentShape(.rect)
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        ClueCard(clue: Clue(kind: .live, text: "It's 14°C and cloudy. Local time is 15:40."),
                 showsWeatherCredit: true)
        ClueCard(clue: Clue(kind: .geography, text: "A river splits the city into a north bank and a south bank."))
    }
    .padding()
}
