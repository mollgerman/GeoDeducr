import SwiftUI

/// The launch screen (Module 1 design, screen 1): a spinning globe, the logo and "Loading…".
/// It only draws. RootView decides how long it stays on screen.
struct SplashView: View {
    /// The system setting Accessibility → Motion → Reduce Motion.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The angle of the globe. Animating it from 0 to 360 again and again makes the globe spin.
    @State private var rotationDegrees = 0.0

    var body: some View {
        VStack(spacing: 16) {
            globe
            LogoView()
            Text("Loading…")
                .font(.gdHeadline)
                .foregroundStyle(Color.textPrimary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)   // fill the screen, content in the centre
        .background { SkyBackground() }
        .onAppear { startSpinning() }
    }

    private var globe: some View {
        Image("globe")   // our own drawing from Figma: SF Symbols must not be used in logos (lecture W3)
            .resizable()
            .scaledToFit()
            .frame(width: 72, height: 72)
            .rotationEffect(.degrees(rotationDegrees))
            .accessibilityHidden(true)   // decoration: VoiceOver reads the logo and "Loading…"
    }

    /// One full turn every 2 seconds, at a constant speed, for as long as the view exists.
    /// People who turned on Reduce Motion get a still globe.
    private func startSpinning() {
        guard !reduceMotion else { return }
        withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
            rotationDegrees = 360
        }
    }
}

#Preview {
    SplashView()
}
