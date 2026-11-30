import SwiftUI

/// Entry point of the app: App → Scene (WindowGroup) → View (RootView).
/// RootView shows the splash, then the onboarding (first launch) or the tabs (ContentView).
@main
struct GeoDeducrApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
