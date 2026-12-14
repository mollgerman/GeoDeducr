import SwiftUI

/// The end of a game (Module 1 design, screen 6): stars, the total score and the list of rounds.
/// It gets plain values and two actions, so it does not need to know GameViewModel.
struct GameSummaryView: View {
    let mode: GameMode
    let results: [RoundResult]
    let totalScore: Int
    /// 0 to 3, worked out by the ViewModel.
    let stars: Int
    /// Each round's distance as text, e.g. "412 km", in the same order as `results`
    /// (prepared by GameViewModel.distanceText(for:)); nil = no pin.
    let distanceTexts: [String?]
    let onPlayAgain: () -> Void
    let onHome: () -> Void

    /// The total on screen: 0 at first, the real total once the screen has appeared,
    /// so the digits roll up to it.
    @State private var shownTotal = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollView {    // scrolls on small iPhones or with large text, no bounce when everything fits
            VStack(spacing: 20) {
                header
                scoreCard
                roundsCard
                buttons
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background { SkyBackground() }
        .onAppear {
            // contentTransition only works inside an animation, so the change is wrapped in one.
            withAnimation(.easeOut(duration: 0.8)) {
                shownTotal = totalScore
            }
        }
    }

    /// Title on the left, the mode that was played on the right.
    private var header: some View {
        HStack {
            Text("Game complete!")
                .font(.gdTitle1)
                .foregroundStyle(Color.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)   // shrinks a little instead of wrapping on a narrow iPhone
            Spacer()
            Text(mode.title)
                .font(.gdFootnote)
                .foregroundStyle(mode.textColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .chunkyBackground(fill: mode.fill, lip: mode.lip, cornerRadius: 14,
                                  lineWidth: 2, lipHeight: 3)
        }
    }

    private var scoreCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "trophy.fill")
                .font(.title)
                .foregroundStyle(Color.modeDailyLip)   // dark gold: the light gold is too pale on cream
                .accessibilityHidden(true)   // decoration: "Total score" already says what this is
            VStack(alignment: .leading, spacing: 2) {
                Text("TOTAL SCORE")
                    .font(.gdCaption)
                    .foregroundStyle(Color.textSecondary)
                Text("\(shownTotal.formatted()) pts")
                    .font(.gdTitle1)
                    .foregroundStyle(Color.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    // without Reduce Motion the digits roll; with it the number just changes
                    .contentTransition(reduceMotion ? .identity : .numericText())
            }
            Spacer()
            starRow
        }
        .padding(16)
        .chunkyBackground(fill: .surfaceCard, lip: .surfaceLip)
    }

    /// Three stars; the earned ones are filled and gold.
    private var starRow: some View {
        HStack(spacing: 4) {
            ForEach(1...3, id: \.self) { number in
                Image(systemName: number <= stars ? "star.fill" : "star")
                    // dark gold for earned stars: the light gold is too pale on the cream card (1.4:1)
                    .foregroundStyle(number <= stars ? Color.modeDailyLip : Color.textSecondary)
            }
        }
        .font(.title2)
        .accessibilityElement(children: .ignore)   // VoiceOver reads one sentence, not three images
        .accessibilityLabel("\(stars) of 3 stars")
    }

    /// One row per round, with a line between the rows.
    private var roundsCard: some View {
        VStack(spacing: 0) {
            ForEach(results.indices, id: \.self) { index in
                if index > 0 {
                    Divider()
                }
                roundRow(number: index + 1, result: results[index], distance: distanceLine(at: index))
            }
        }
        .padding(.horizontal, 16)
        .chunkyBackground(fill: .surfaceCard, lip: .surfaceLip)
    }

    private func roundRow(number: Int, result: RoundResult, distance: String) -> some View {
        HStack(spacing: 12) {
            Text("\(number)")
                .font(.gdFootnote)
                .foregroundStyle(Color.textOnBoard)
                .frame(width: 28, height: 28)
                .background {
                    Circle().fill(Color.surfaceBoard)
                }
            Text(result.city.name)
                .font(.gdHeadline)
            Spacer()
            Text(distance)
                .font(.gdSubheadline)
                .foregroundStyle(Color.textSecondary)
            Text(result.score.formatted())
                .font(.gdHeadline)
                .frame(minWidth: 52, alignment: .trailing)   // the points line up in a column
        }
        .foregroundStyle(Color.textPrimary)
        .padding(.vertical, 12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Round \(number): \(result.city.name), \(distance), \(result.score) points")
    }

    /// "412 km", or "no pin" when a timed round ended without a guess.
    /// The index check protects against a list shorter than `results`.
    private func distanceLine(at index: Int) -> String {
        guard distanceTexts.indices.contains(index), let text = distanceTexts[index] else { return "no pin" }
        return text
    }

    private var buttons: some View {
        VStack(spacing: 14) {
            if mode.canBePlayedAgain {
                ChunkyButton(title: "Play again", action: onPlayAgain)
            }
            ChunkyButton(title: "Home", fill: .surfaceCard, lip: .surfaceLip, textColor: .textPrimary,
                         action: onHome)
        }
    }
}

#Preview {
    let results = RoundResult.previewSamples
    GameSummaryView(mode: .classic, results: results,
                    totalScore: results.reduce(0) { $0 + $1.score }, stars: 2,
                    distanceTexts: results.map { _ in "412 km" }, onPlayAgain: { }, onHome: { })
}
