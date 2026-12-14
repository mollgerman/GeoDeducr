import Foundation
import SwiftUI

/// One row of the Acknowledgements list, with lecture W3's "TASL":
/// the Title, the Author, a link to the Source and a link to the License.
struct CreditRow: View {
    let credit: Credit

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(credit.title)
                .font(.gdHeadline)
                .foregroundStyle(Color.textPrimary)
            Text(credit.author)
                .font(.gdFootnote)
                .foregroundStyle(Color.textSecondary)
            link(credit.sourceName, to: credit.sourceURL)
            link(credit.license.rawValue, to: credit.license.address)
        }
        .padding(.vertical, 4)
        .buttonStyle(.borderless)   // two links in one list row: each one reacts only to its own tap
    }

    /// Link opens the address in the browser and is drawn in the app's tint colour.
    /// URL(string:) returns nil when the text is not a valid address; then only the text is shown.
    @ViewBuilder
    private func link(_ title: String, to address: String) -> some View {
        if let url = URL(string: address) {
            Link(title, destination: url)
                .font(.gdSubheadline)
                // HIG, Accessibility: a control should be 44 × 44 pt, so each link gets that height
                // (the two links used to be only 4 pt apart).
                .frame(minHeight: 44, alignment: .leading)
                .contentShape(.rect)
        } else {
            Text(title)
                .font(.gdSubheadline)
        }
    }
}

#Preview {
    List {
        ForEach(Credit.all) { credit in
            CreditRow(credit: credit)
        }
    }
}
