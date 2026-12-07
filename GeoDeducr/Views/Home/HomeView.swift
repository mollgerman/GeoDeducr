//
//  HomeView.swift
//  GeoDeducr
//
//  Created by stud on 17/11/2026.
//

import SwiftData
import SwiftUI

struct HomeView: View {
    /// The sum of all finished games. ProgressService saves it in UserDefaults after every game;
    /// @AppStorage reads it from there and redraws this view when it changes. 0 until a game is saved.
    @AppStorage(StorageKey.totalScore) private var totalScore = 0

    /// nil = no game running. Setting a mode opens the game full screen.
    @State private var selectedMode: GameMode?

    var body: some View {
        // ViewThatFits shows the first version that fits above the tab bar: everything, then without
        // the tagline (iPhone mini), and with a very large text size a version that scrolls.
        ViewThatFits(in: .vertical) {
            content(showsTagline: true)
            content(showsTagline: false)
            ScrollView { content(showsTagline: false) }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background { SkyBackground() }
        .fullScreenCover(item: $selectedMode) { mode in
            GameView(viewModel: GameViewModel(mode: mode))    // closing it sets selectedMode back to nil
        }
    }

    private func content(showsTagline: Bool) -> some View {
        VStack(spacing: 16) {
            VStack(spacing: 4) {   // the tagline sits right under the logo
                LogoView()
                if showsTagline {
                    tagline
                }
            }
            ModeBoard(selectedMode: $selectedMode)   // $ = pass a Binding, not a copy
            ScorePanel(score: totalScore)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 16)
    }

    private var tagline: some View {
        Text("Guess the city from the clues!")
            .font(.gdSubheadline)
            .foregroundStyle(Color.textPrimary)
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .chunkyBackground(fill: .surfaceCard, lip: .outline, cornerRadius: 16,
                              lineWidth: 2.5, lipHeight: 3)
    }
}

#Preview {
    HomeView()
        // A game played in the preview saves its stamps here: a database in memory, not the real one.
        .modelContainer(for: CityStamp.self, inMemory: true)
}
