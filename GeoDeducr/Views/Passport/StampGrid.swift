import SwiftUI

/// One card of the Passport's "Stamps" view: a stamp for every city of one continent.
/// A found city is a link to its City detail; a city that is still to find is a "?" that does nothing.
struct StampGrid: View {
    let title: String              // the continent, e.g. "Europe"
    let entries: [PassportEntry]   // every city of that continent, found or not

    /// .adaptive: as many columns as fit, each at least 68 pt wide (the stamp is 64): 4 on an iPhone.
    private let columns = [GridItem(.adaptive(minimum: 68), spacing: 8)]

    private var foundCount: Int {
        entries.filter { $0.isFound }.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(entries) { entry in
                    if entry.isFound {
                        // The value is handed to PassportView's navigationDestination(for: PassportEntry.self).
                        NavigationLink(value: entry) {
                            cell(for: entry)
                        }
                        .buttonStyle(.plain)   // keep our own look instead of the blue link style
                    } else {
                        cell(for: entry)
                    }
                }
            }
        }
        .padding(16)
        .chunkyBackground(fill: .surfaceCard, lip: .surfaceLip)
    }

    /// Card title on the left, "found / all" on the right.
    private var header: some View {
        HStack {
            Text(title)
                .font(.gdTitle3)
                .foregroundStyle(Color.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Text("\(foundCount)/\(entries.count)")
                .font(.gdSubheadline)
                .foregroundStyle(Color.textSecondary)
                .accessibilityLabel("\(foundCount) of \(entries.count) found")
        }
    }

    /// A stamp with the city name under it; "???" hides the name of a city that is still to find.
    private func cell(for entry: PassportEntry) -> some View {
        VStack(spacing: 6) {
            CityStampView(entry: entry)
            Text(entry.isFound ? entry.city.name : "???")
                .font(.gdCaption)
                .foregroundStyle(Color.textPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(2)                // "Rio de Janeiro" goes on two lines instead of being cut off
                .minimumScaleFactor(0.92)    // 12 pt × 0.92 = 11 pt, the minimum text size (lecture W4)
        }
        .frame(maxWidth: .infinity)   // the whole cell is the tap target, wider than 44 pt
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(entry.isFound ? entry.city.name : "City not found yet")
    }
}

#Preview {
    // NavigationStack, so the links of the found cities work in the preview too
    NavigationStack {
        ScrollView {
            StampGrid(title: "Europe", entries: PassportEntry.previewSamples)
                .padding()
        }
        .navigationDestination(for: PassportEntry.self) { entry in
            Text(entry.city.name)
        }
    }
}
