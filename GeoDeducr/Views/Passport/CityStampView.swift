import SwiftUI

/// The round stamp of one city (Figma component "City Stamp"): a found city shows its
/// three-letter code inside a dashed ring, a city that is still to find shows "?".
struct CityStampView: View {
    let entry: PassportEntry
    /// The small stamp is for list rows; the normal one for the grid and City detail.
    var isSmall = false

    private var diameter: CGFloat { isSmall ? 44 : 64 }

    var body: some View {
        Text(entry.isFound ? entry.code : "?")
            .font(isSmall ? .gdCaption : .gdHeadline)
            .foregroundStyle(entry.isFound ? Color.surfaceBoard : Color.textSecondary)
            .lineLimit(1)
            // With a large text size the code shrinks to stay inside the ring,
            // but never below 11 pt at the standard size (lecture W4): 12 × 0.92 and 17 × 0.65.
            .minimumScaleFactor(isSmall ? 0.92 : 0.65)
            .padding(.horizontal, isSmall ? 6 : 10)
            .frame(width: diameter, height: diameter)
            // A corner radius of half the size turns the chunky rounded rectangle into a circle.
            .chunkyBackground(fill: entry.isFound ? .surfaceCard : .surfaceLip, lip: .outline,
                              cornerRadius: diameter / 2, lineWidth: 2.5, lipHeight: 3)
            .overlay {
                if entry.isFound {
                    dashedRing
                }
            }
            .accessibilityHidden(true)   // decoration: the city name is always written next to the stamp
    }

    /// The dashed inner circle that makes it look like a rubber stamp.
    private var dashedRing: some View {
        Circle()
            .strokeBorder(Color.surfaceBoard, style: StrokeStyle(lineWidth: 1.5, dash: [3, 3]))
            .padding(6)   // a little inside the outline
    }
}

#Preview {
    HStack(spacing: 16) {
        CityStampView(entry: PassportEntry.previewSamples[0])                  // found
        CityStampView(entry: PassportEntry.previewSamples[3])                  // not found yet
        CityStampView(entry: PassportEntry.previewSamples[0], isSmall: true)   // list row size
    }
    .padding()
}
