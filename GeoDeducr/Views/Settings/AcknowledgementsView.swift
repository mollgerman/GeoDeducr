import SwiftUI

/// Settings → Acknowledgements (lecture W3): whose data, fonts and media the app uses, and under which licence.
/// The rows come from Credit.all, grouped into one section per kind.
struct AcknowledgementsView: View {
    var body: some View {
        List {
            ForEach(CreditKind.allCases) { kind in
                let credits = Credit.all.filter { $0.kind == kind }
                // A kind with no credits yet (e.g. video) gets no section.
                if !credits.isEmpty {
                    Section {
                        ForEach(credits) { credit in
                            CreditRow(credit: credit)
                                .listRowBackground(Color.surfaceCard)   // the cream of the app's cards
                        }
                    } header: {
                        Text(kind.title)
                            .font(.gdHeadline)
                            .foregroundStyle(Color.textPrimary)
                    } footer: {
                        if let note = kind.note {
                            Text(note)
                                .font(.gdFootnote)
                                .foregroundStyle(Color.textPrimary)
                        }
                    }
                }
            }
        }
        // The same sky as Settings behind the list: the list's own grey background is hidden.
        .scrollContentBackground(.hidden)
        .background { PassportBackground() }
        .navigationTitle("Acknowledgements")
        .overlay {
            // Empty state, on top of the empty list
            if Credit.all.isEmpty {
                ContentUnavailableView(
                    "No credits yet",
                    systemImage: "doc.text",
                    description: Text("The sources of the app's media will be listed here.")
                )
            }
        }
    }
}

#Preview {
    // The screen is pushed from Settings, so the preview gives it a navigation bar too.
    NavigationStack {
        AcknowledgementsView()
    }
}
