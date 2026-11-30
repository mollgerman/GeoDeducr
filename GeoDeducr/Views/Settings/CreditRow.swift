import Foundation
import SwiftUI

/// One row of the Acknowledgements list: what is used, who made it, its licence and a link to the source.
struct CreditRow: View {
    let credit: Credit

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(credit.title)
                .font(.gdHeadline)
                .foregroundStyle(Color.textPrimary)
            Text("\(credit.author) · \(credit.license)")
                .font(.gdFootnote)
                .foregroundStyle(Color.textSecondary)
            // URL(string:) returns nil when the text is not a valid address; then the row has no link.
            if let url = URL(string: credit.sourceURL) {
                // Link opens the address in the browser and is drawn in the app's tint colour.
                Link(destination: url) {
                    Text(credit.sourceName)
                        .font(.gdSubheadline)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    List {
        ForEach(Credit.all) { credit in
            CreditRow(credit: credit)
        }
    }
}
