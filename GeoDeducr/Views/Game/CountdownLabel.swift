import SwiftUI

/// The countdown of a timed round in the clue panel header, e.g. "0:24".
/// Red in the last seconds (design: Danger colour for the low timer).
struct CountdownLabel: View {
    let secondsLeft: Int
    let isLow: Bool

    var body: some View {
        Label(timeText, systemImage: "stopwatch.fill")
            .monospacedDigit()   // digits of equal width, so the label doesn't jump every second
            .foregroundStyle(isLow ? Color.feedbackDanger : Color.textPrimary)
            .accessibilityLabel("\(secondsLeft) seconds left")
            .accessibilityAddTraits(.updatesFrequently)   // tells VoiceOver that this value keeps changing
    }

    /// 24 → "0:24", 60 → "1:00"
    private var timeText: String {
        Duration.seconds(secondsLeft).formatted(.time(pattern: .minuteSecond))
    }
}

#Preview {
    VStack(spacing: 16) {
        CountdownLabel(secondsLeft: 24, isLow: false)
        CountdownLabel(secondsLeft: 9, isLow: true)
    }
    .font(.gdHeadline)
    .padding()
}
