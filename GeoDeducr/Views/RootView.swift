import SwiftData
import SwiftUI

/// The first view of the app. It decides which screen is on show:
/// the splash, then the onboarding (until it has been seen once), then the tabs (ContentView).
struct RootView: View {
    /// Saved in UserDefaults, so it survives closing the app. false until the tutorial is finished or skipped.
    /// Settings can replay the tutorial by setting this value back to false.
    @AppStorage(StorageKey.hasSeenOnboarding) private var hasSeenOnboarding = false

    /// true once the splash has been on screen long enough.
    @State private var isSplashDone = false

    /// Module 1 design: "Shown for about 1 second at launch". HIG, Launching: "Launch instantly".
    private let splashDuration = Duration.seconds(1)

    /// Worked out from the two values above, so the screen can never disagree with them.
    private var launchState: LaunchState {
        if !isSplashDone {
            return .splash
        }
        return hasSeenOnboarding ? .main : .onboarding
    }

    var body: some View {
        // A ZStack so the old and the new screen overlap while one fades out and the other fades in
        ZStack {
            switch launchState {
            case .splash:
                SplashView()
                    .contentShape(.rect)   // the whole screen reacts to a tap, also the empty sky
                    .onTapGesture { isSplashDone = true }   // HIG, Motion: "Let people cancel motion"
                    .accessibilityAction(named: "Skip") { isSplashDone = true }
                    .transition(.opacity)
            case .onboarding:
                OnboardingView(onFinish: { hasSeenOnboarding = true })
                    .transition(.opacity)
            case .main:
                ContentView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: launchState)   // animates the change of screen
        .tint(Color.accent)             // every system control (links, toggles) in the accent green; ContentView gives the tab bar its own
        // Module 1 design: the app runs in light mode (the palette has no dark colours).
        // Info.plist (UIUserInterfaceStyle = Light) does the same for the whole app, also the launch screen;
        // this line keeps the Xcode previews light too.
        .preferredColorScheme(.light)
        .task {
            // sleep(for:) only throws when the task is cancelled; either way the splash is over
            try? await Task.sleep(for: splashDuration)
            isSplashDone = true
        }
    }
}

#Preview {
    RootView()
        .modelContainer(for: CityStamp.self, inMemory: true)   // the Passport tab reads stamps with @Query
}
