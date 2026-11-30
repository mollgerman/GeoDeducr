import Foundation
import SwiftUI

/// City detail (Module 1 design, screen 12): the photo, the fun fact and what the player has
/// achieved in a city of the Passport. PassportView pushes it onto its NavigationStack.
/// It gets plain values and one action, so it does not need to know PassportViewModel.
struct CityDetailView: View {
    let entry: PassportEntry
    /// Plays the city's "hello" clip (PassportViewModel.playHello).
    let onHearHello: () -> Void

    /// How many times "Hear hello" was tapped. Each change makes the speaker icon wiggle.
    @State private var helloTaps = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                cityPhoto
                title
                funFactCard
                stats
                // No clip for this city (yet): no button, instead of a button that does nothing.
                if entry.city.helloAudio != nil {
                    helloButton
                }
            }
            .padding(20)
        }
        .background { PassportBackground() }
        .navigationTitle(entry.city.name)
        .navigationBarTitleDisplayMode(.inline)   // a small title in the bar: the big name is below the photo
    }

    /// The photo from Assets on top of a placeholder; the placeholder shows until the photo is added
    /// (same idea as RoundResultView). The photo is an overlay of a fixed-height shape, so a wide
    /// photo is cropped to the card instead of making the card wider than the screen.
    private var cityPhoto: some View {
        Color.surfaceLip
            .frame(height: 200)
            .overlay {
                ZStack {
                    Image(systemName: "photo")
                        .font(.largeTitle)
                        .foregroundStyle(Color.textSecondary)
                    Image(entry.city.photo)
                        .resizable()
                        .scaledToFill()
                }
            }
            .clipShape(.rect(cornerRadius: 20))
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(Color.outline, lineWidth: 3)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Photo of \(entry.city.name)")
    }

    /// The stamp next to the city name and its country.
    private var title: some View {
        HStack(spacing: 12) {
            CityStampView(entry: entry)
            VStack(alignment: .leading, spacing: 0) {
                Text(entry.city.name)
                    .font(.gdLargeTitle)
                    .foregroundStyle(Color.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)   // "Rio de Janeiro" shrinks instead of wrapping
                Text(entry.city.country)
                    .font(.gdSubheadline)
                    .foregroundStyle(Color.textSecondary)
            }
        }
    }

    private var funFactCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("FUN FACT")
                .font(.gdCaption)
                .foregroundStyle(Color.textSecondary)
            Text(entry.city.funFact)
                .font(.gdBody)
                .foregroundStyle(Color.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)   // the card is full width, the text starts on the left
        .padding(16)
        .chunkyBackground(fill: .surfaceCard, lip: .surfaceLip)
    }

    private var stats: some View {
        HStack(spacing: 12) {
            StatTile(value: entry.bestScore.formatted(), label: "Best score")
            StatTile(value: "\(entry.timesFound)×", label: "Found")
                .accessibilityLabel("Found \(entry.timesFound) times")
        }
    }

    private var helloButton: some View {
        Button {
            helloTaps += 1   // starts the wiggle
            onHearHello()
        } label: {
            Label("Hear hello", systemImage: "speaker.wave.2.fill")
                .font(.gdHeadline)
                .foregroundStyle(Color.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)   // 14 + text + 14 is taller than the 44 pt HIG minimum
                .chunkyBackground(fill: .surfaceCard, lip: .surfaceLip, cornerRadius: 18, lipHeight: 4)
                // SF Symbol animation (lecture W5): the icon wiggles once every time helloTaps changes
                .symbolEffect(.wiggle, value: helloTaps)
        }
        .buttonStyle(.plain)   // keep our own look instead of the default button style
    }
}

#Preview("With a hello clip") {
    NavigationStack {
        CityDetailView(entry: PassportEntry.previewSamples[0], onHearHello: { })
    }
}

#Preview("Without a hello clip") {
    NavigationStack {
        CityDetailView(entry: PassportEntry.previewSamples[1], onHearHello: { })
    }
}
