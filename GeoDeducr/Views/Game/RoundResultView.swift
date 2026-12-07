import SwiftUI

/// The result of one round, shown in the panel after the round is scored:
/// city photo, distance and the points breakdown (Module 1 design, screen 5).
struct RoundResultView: View {
    let result: RoundResult
    let isLastRound: Bool
    let totalScore: Int
    let onNext: () -> Void
    let onFinish: () -> Void

    /// The round score on screen: 0 at first, the real score once the card has appeared,
    /// so the digits roll up to it.
    @State private var shownScore = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The distance unit chosen in Settings (false = kilometres).
    @AppStorage(StorageKey.usesMiles) private var usesMiles = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            cityHeader
            pointsBreakdown
            ChunkyButton(title: isLastRound ? "See results" : "Next round") {
                if isLastRound {
                    onFinish()   // on to the Game summary
                } else {
                    onNext()
                }
            }
        }
        .foregroundStyle(Color.textPrimary)
        .onAppear {
            // contentTransition only works inside an animation, so the change is wrapped in one.
            withAnimation(.easeOut(duration: 0.6)) {
                shownScore = result.score
            }
        }
    }

    /// The city's photo, name and country, and how far away the guess was.
    private var cityHeader: some View {
        HStack(spacing: 12) {
            cityPhoto
            VStack(alignment: .leading, spacing: 2) {
                Text(result.city.name)
                    .font(.gdTitle2)
                Text(result.city.country)
                    .font(.gdSubheadline)
                    .foregroundStyle(Color.textSecondary)
                Text(distanceText)
                    .font(.gdCallout)
            }
        }
    }

    /// Maximum − penalty = round score. Design palette: Danger red for penalties, green for what was earned.
    @ViewBuilder
    private var pointsBreakdown: some View {
        row("Max points for the clues used", result.maxPoints.formatted())
        row(result.hasGuess ? "Distance penalty" : "No pin on the map", penaltyText,
            valueColor: result.penalty > 0 ? .feedbackDanger : .textPrimary)
        Divider()
        row("Round score", shownScore.formatted(), isTotal: true,
            valueColor: result.score > 0 ? .feedbackSuccess : .textPrimary)
            // without Reduce Motion the digits roll; with it the number just changes
            .contentTransition(reduceMotion ? .identity : .numericText())
        if isLastRound {
            row("Game total", totalScore.formatted(), isTotal: true)
        }
    }

    /// "−155", or a plain "0" when the pin was close enough to lose nothing.
    private var penaltyText: String {
        result.penalty > 0 ? "−\(result.penalty.formatted())" : "0"
    }

    /// "412 km away", or what happened when a timed round ended without a pin.
    private var distanceText: String {
        guard let km = result.distanceKm else { return "Time ran out: no pin" }
        return "\(UnitFormatting.distanceText(km: km, usesMiles: usesMiles)) away"
    }

    /// The photo from Assets on top of a placeholder; the placeholder shows until the photo is added.
    private var cityPhoto: some View {
        ZStack {
            Color.surfaceLip
            Image(systemName: "photo")
                .foregroundStyle(Color.textSecondary)
            Image(result.city.photo)
                .resizable()
                .scaledToFill()
        }
        .frame(width: 88, height: 88)
        .clipShape(.rect(cornerRadius: 12))
        .accessibilityLabel("Photo of \(result.city.name)")
    }

    private func row(_ title: String, _ value: String, isTotal: Bool = false,
                     valueColor: Color = .textPrimary) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundStyle(valueColor)
        }
        .font(isTotal ? .gdHeadline : .gdCallout)
    }
}

#Preview {
    RoundResultView(result: RoundResult.previewSamples[0], isLastRound: false, totalScore: 2_838,
                    onNext: { }, onFinish: { })
        .padding()
}
