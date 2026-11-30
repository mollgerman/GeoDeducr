import SwiftUI

/// The countdown of a timed round in the clue panel header, e.g. "0:24".
/// Red in the last seconds (design: Danger colour for the low timer).
struct CountdownLabel: View {
    let secondsLeft: Int
    let isLow: Bool

    var body: some View {
        Label {
            Text(timeText)
                .foregroundStyle(isLow ? Color.feedbackDanger : Color.textPrimary)
        } icon: {
            // A green clock while there is time, red in the last seconds. The digits say the same,
            // so the colour is never the only signal (HIG: don't rely on colour alone).
            Image(systemName: "stopwatch.fill")
                .foregroundStyle(isLow ? Color.feedbackDanger : Color.accent)
                .symbolEffect(.pulse, isActive: isLow)   // the clock pulses in the last seconds
        }
        .monospacedDigit()   // digits of equal width, so the label doesn't jump every second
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
