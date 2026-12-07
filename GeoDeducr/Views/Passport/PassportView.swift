import Foundation
import SwiftData
import SwiftUI

/// The Passport tab (Module 1 design, screen 7): the player's stats and a stamp for every city found,
/// as a grid of stamps or as a list. Tapping a found city opens its City detail.
/// MVVM: PassportViewModel loads the cities and pairs them with the saved stamps;
/// this view shows the result.
struct PassportView: View {
    /// The two ways to show the collection: the options of the segmented Picker.
    private enum DisplayMode: String, CaseIterable, Identifiable {
        case stamps = "Stamps"
        case list = "List"

        var id: String { rawValue }
    }

    @State private var viewModel = PassportViewModel()
    @State private var displayMode = DisplayMode.stamps

    /// SwiftData: @Query fetches every saved CityStamp and redraws this view when a stamp is
    /// added, changed or deleted (after a game, or after "Reset progress" in Settings).
    @Query private var stamps: [CityStamp]

    // The totals that ProgressService saves in UserDefaults after every game.
    @AppStorage(StorageKey.gamesPlayed) private var gamesPlayed = 0
    @AppStorage(StorageKey.bestGameScore) private var bestGameScore = 0

    var body: some View {
        NavigationStack {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)   // the sky fills the screen in every state
                .background { PassportBackground() }
                .navigationTitle("Passport")
                // Outside the grid and the list (lazy containers), as Apple's documentation asks:
                // a NavigationLink(value:) with a PassportEntry pushes the City detail.
                .navigationDestination(for: PassportEntry.self) { entry in
                    CityDetailView(entry: entry, onHearHello: { viewModel.playHello(for: entry.city) })
                }
        }
        .task {
            if viewModel.cities.isEmpty {   // load only once, not every time the tab appears
                viewModel.loadCities()
            }
        }
    }

    /// The four states of a screen that loads data (lecture W5): loading, error, empty, data.
    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView("Loading cities…")
        case .failed(let message):
            errorView(message)
        case .loaded:
            let entries = viewModel.entries(stamps: stamps)   // every city, with its stamp if there is one
            let found = entries.filter { $0.isFound }
            if found.isEmpty {
                emptyView
            } else {
                passport(entries: entries, found: found)
            }
        }
    }

    /// Stats, the Stamps / List switch and the collection in the chosen form.
    private func passport(entries: [PassportEntry], found: [PassportEntry]) -> some View {
        VStack(spacing: 16) {
            statsRow(foundCount: found.count, cityCount: entries.count)

            Picker("Show as", selection: $displayMode) {
                ForEach(DisplayMode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)   // tag = the value this option gives to the selection
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 20)

            switch displayMode {
            case .stamps:
                ScrollView {
                    // One card of stamps per continent, as in the design.
                    VStack(spacing: 20) {
                        ForEach(viewModel.continents, id: \.self) { continent in
                            StampGrid(title: continent,
                                      entries: entries.filter { $0.city.continent == continent })
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 16)   // room for the last card's lip
                }
            case .list:
                PassportList(entries: found)
            }
        }
        .padding(.top, 8)
    }

    private func statsRow(foundCount: Int, cityCount: Int) -> some View {
        HStack(spacing: 12) {
            StatTile(value: "\(foundCount)/\(cityCount)", label: "Cities")
                .accessibilityLabel("\(foundCount) of \(cityCount) cities found")
            StatTile(value: gamesPlayed.formatted(), label: "Games")
            StatTile(value: bestGameScore.formatted(), label: "Best score")
        }
        .padding(.horizontal, 20)
    }

    /// Empty state. HIG: never hide a tab, explain its empty content.
    private var emptyView: some View {
        ContentUnavailableView {
            Label("No stamps yet", systemImage: "book.closed")
        } description: {
            Text("Play a game and drop your pin close to a city to earn its stamp.")
        }
        .foregroundStyle(Color.textPrimary, Color.textPrimary)   // the default grey is too pale on the sky
    }

    /// Error state: say what happened and offer an action.
    private func errorView(_ message: String) -> some View {
        ContentUnavailableView {
            Label("Couldn't open the Passport", systemImage: "exclamationmark.triangle")
        } description: {
            Text(message)
        } actions: {
            Button("Retry") { viewModel.loadCities() }
        }
    }
}

// Previews use a database in memory, so they never touch the real saved stamps.
#Preview("Empty") {
    PassportView()
        .modelContainer(for: CityStamp.self, inMemory: true)
}

#Preview("With stamps") {
    PassportView()
        .modelContainer(for: CityStamp.self, inMemory: true, onSetup: { result in
            // onSetup runs when the container is ready: put three sample stamps into it.
            if case .success(let container) = result {
                container.mainContext.insert(CityStamp(cityID: "paris", bestScore: 4_600))
                container.mainContext.insert(CityStamp(cityID: "tokyo", bestScore: 3_950))
                container.mainContext.insert(CityStamp(cityID: "wroclaw", bestScore: 2_700))
            }
        })
}
