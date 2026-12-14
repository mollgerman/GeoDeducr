import SwiftUI

/// The splash (Module 1 design, screen 1): a spinning globe and the logo, with a short start animation.
/// HIG, Launching: "If you need a splash screen, … you might display your splash screen as soon as
/// launching completes." (The system's launch screen before it is only the sky colour: Info.plist.)
/// It only draws. RootView decides how long it stays on screen, and a tap skips it.
struct SplashView: View {
    /// The system setting Accessibility → Motion → Reduce Motion.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The angle of the globe. Animating it from 0 to 360 again and again makes the globe spin.
    @State private var rotationDegrees = 0.0

    /// Changing this value starts the start animation (the KeyframeAnimator's trigger).
    @State private var hasAppeared = false

    var body: some View {
        // KeyframeAnimator (lecture W3, slide 11): it calls the closure again for every frame
        // with the current values, while the keyframes below move them from start to end.
        KeyframeAnimator(initialValue: reduceMotion ? SplashIntro.end : SplashIntro.start, trigger: hasAppeared) { intro in
            VStack(spacing: 16) {
                globe
                    .scaleEffect(intro.globeScale)
                LogoView()
                    .offset(y: intro.logoOffset)
                    .opacity(intro.logoOpacity)
            }
        } keyframes: { _ in
            // The globe grows to its size with a bounce (0.5 s)
            KeyframeTrack(\.globeScale) {
                SpringKeyframe(1, duration: 0.5, spring: .bouncy)
            }
            // The logo waits 0.25 s, then jumps up into place
            KeyframeTrack(\.logoOffset) {
                LinearKeyframe(60, duration: 0.25)
                SpringKeyframe(0, duration: 0.5, spring: .bouncy)
            }
            // ...and fades in while it moves
            KeyframeTrack(\.logoOpacity) {
                LinearKeyframe(0, duration: 0.25)
                LinearKeyframe(1, duration: 0.3)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)   // fill the screen, content in the centre
        .background { SkyBackground() }
        .onAppear { start() }
    }

    private var globe: some View {
        Image("globe")   // our own drawing from Figma: SF Symbols must not be used in logos (lecture W3)
            .resizable()
            .scaledToFit()
            .frame(width: 72, height: 72)
            .rotationEffect(.degrees(rotationDegrees))
            .accessibilityHidden(true)   // decoration: VoiceOver reads the logo
    }

    /// Starts the start animation and the spinning: one full turn every 2 seconds,
    /// at a constant speed, for as long as the view exists.
    /// People who turned on Reduce Motion see the finished screen with a still globe
    /// (HIG, Motion: "make motion optional").
    private func start() {
        guard !reduceMotion else { return }
        hasAppeared = true
        withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
            rotationDegrees = 360
        }
    }
}

#Preview {
    SplashView()
}
