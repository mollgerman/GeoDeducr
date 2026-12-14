import SwiftData
import SwiftUI

/// The main screen: the app's three main sections in a tab bar (Module 1 design).
/// RootView shows it after the splash and the onboarding.
///
/// The tab bar stays Apple's own: on iOS 26 and later it floats on Liquid Glass and gets the
/// system's behaviour for free (VoiceOver, Larger Text, Reduce Transparency, iPad sidebar).
/// HIG, Materials: "Standard components from system frameworks pick up the appearance and behavior
/// of this material automatically." We only adapt its colour to the design system:
/// HIG, Tab bars: "If your app already has bright, colorful content in the content layer, prefer a
/// monochromatic appearance for tab bars, or choose an accent color with sufficient visual
/// differentiation." The accent green almost disappears on Home's green lawn (1.7:1), so the
/// selected tab uses the design's dark brown (textPrimary): 9.6:1 on the glass over the lawn,
/// 13.9:1 over the sky.
struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Home", systemImage: "house.fill") {
                HomeView()
                    .tint(Color.accent)   // inside a tab, system controls keep the accent green
            }
            Tab("Passport", systemImage: "book.closed.fill") {
                PassportView()
                    .tint(Color.accent)
            }
            Tab("Settings", systemImage: "gearshape.fill") {
                SettingsView()
                    .tint(Color.accent)
            }
        }
        .tint(Color.textPrimary)   // the selected tab's icon and label
    }
}

#Preview {
    ContentView()
        .modelContainer(for: CityStamp.self, inMemory: true)   // the Passport tab reads stamps with @Query
}
