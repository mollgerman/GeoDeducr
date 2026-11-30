import SwiftData
import SwiftUI

/// The main screen: the app's three main sections in a tab bar (Module 1 design).
/// RootView shows it after the splash and the onboarding.
struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Home", systemImage: "house.fill") {
                HomeView()
            }
            Tab("Passport", systemImage: "book.closed.fill") {
                PassportView()
            }
            Tab("Settings", systemImage: "gearshape.fill") {
                SettingsView()
            }
        }
        .tint(Color.accent)   // the selected tab (and later every system control) in the accent green
    }
}

#Preview {
    ContentView()
        .modelContainer(for: CityStamp.self, inMemory: true)   // the Passport tab reads stamps with @Query
}
