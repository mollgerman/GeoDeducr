import Foundation
import SwiftUI

/// The "List" view of the Passport: the cities found so far as a native list,
/// each with its best score. A row opens the City detail.
struct PassportList: View {
    let entries: [PassportEntry]   // only the cities that were found

    var body: some View {
        List(entries) { entry in
            // The value is handed to PassportView's navigationDestination(for: PassportEntry.self).
            NavigationLink(value: entry) {
                row(for: entry)
            }
            .listRowBackground(Color.surfaceCard)
        }
        .scrollContentBackground(.hidden)   // hides the list's grey background, so the sky shows
    }

    /// Stamp, city and country on the left, the best score on the right.
    private func row(for entry: PassportEntry) -> some View {
        HStack(spacing: 12) {
            CityStampView(entry: entry, isSmall: true)
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.city.name)
                    .font(.gdHeadline)
                    .foregroundStyle(Color.textPrimary)
                Text(entry.city.country)
                    .font(.gdFootnote)
                    .foregroundStyle(Color.textSecondary)
            }
            Spacer()
            Text(entry.bestScore.formatted())   // 4,600 or 4 600 depending on the region
                .font(.gdHeadline)
                .foregroundStyle(Color.textPrimary)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .ignore)   // VoiceOver reads one sentence per row
        .accessibilityLabel("\(entry.city.name), \(entry.city.country), best score \(entry.bestScore) points")
    }
}

#Preview {
    NavigationStack {
        PassportList(entries: PassportEntry.previewSamples.filter { $0.isFound })
            .background { PassportBackground() }
            .navigationDestination(for: PassportEntry.self) { entry in
                Text(entry.city.name)
            }
    }
}
