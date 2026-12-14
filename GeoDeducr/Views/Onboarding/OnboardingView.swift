import SwiftUI

/// The tutorial of the first launch (Module 1 design, screen 2): the video, then three rule cards.
/// The player swipes or taps "Next". "Skip" and "Let's play!" both end it by calling `onFinish`.
struct OnboardingView: View {
    /// Settings → Accessibility → Motion → Reduce Motion.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// What to do when the tutorial ends. The parent view decides (RootView saves "hasSeenOnboarding").
    let onFinish: () -> Void

    /// The page on screen: 0 = video, 1–3 = the rule cards.
    @State private var page = 0

    private let pageCount = 4
    private var isLastPage: Bool { page == pageCount - 1 }

    var body: some View {
        VStack(spacing: 16) {
            skipButton
            pages
            PageDots(count: pageCount, current: page)
                // a cream pill behind the dots keeps them readable on the sky and on the green lawn
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .chunkyBackground(fill: .surfaceCard, lip: .outline, cornerRadius: 12, lineWidth: 2, lipHeight: 2)
            ChunkyButton(title: isLastPage ? "Let's play!" : "Next") {
                if isLastPage {
                    onFinish()
                } else {
                    // Slides to the next page; with Reduce Motion it changes without the slide
                    // (HIG, Accessibility: "Replacing transitions in x-, y-, and z-axes with fades").
                    withAnimation(reduceMotion ? nil : .default) { page += 1 }
                }
            }
            .padding(.horizontal, 60)
        }
        .padding(.bottom, 24)
        .background { SkyBackground() }
    }

    private var skipButton: some View {
        Button(action: onFinish) {
            Text("Skip")
                .font(.gdHeadline)
                .foregroundStyle(Color.textPrimary)
                .frame(minWidth: 44, minHeight: 44)   // HIG: tap targets at least 44 × 44 pt
        }
        .accessibilityLabel("Skip the tutorial")
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, alignment: .trailing)   // pushed to the right edge
    }

    /// A TabView in the page style: one full page per tab, changed by swiping.
    /// `selection` ties the page on screen to `page`, so the "Next" button can change it too.
    private var pages: some View {
        TabView(selection: $page) {
            Tab(value: 0) {
                OnboardingVideoPage(isCurrentPage: page == 0)
            }
            Tab(value: 1) {
                OnboardingRuleCard(
                    step: 1,
                    systemImage: "text.bubble.fill",
                    title: "Read the clues",
                    text: "Every round hides a city. The clues go from vague to revealing: the local time, geography, language, food… and last, what the city is famous for."
                )
            }
            Tab(value: 2) {
                OnboardingRuleCard(
                    step: 2,
                    systemImage: "mappin.and.ellipse",
                    title: "Drop a pin",
                    text: "Tap the map where you think the city is. You can move the pin until you confirm your guess."
                )
            }
            Tab(value: 3) {
                OnboardingRuleCard(
                    step: 3,
                    systemImage: "star.fill",
                    title: "Closer = more points",
                    text: "A round is worth up to \(Scoring.maxPointsPerRound.formatted()) points. A pin within \(Int(Scoring.fullPointsRadiusKm)) km scores them all, and every extra clue lowers the maximum by \(Scoring.pointsPerExtraClue.formatted())."
                )
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))   // no system dots: PageDots draws ours
    }
}

#Preview {
    OnboardingView(onFinish: { })
}
