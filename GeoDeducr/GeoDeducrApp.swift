import SwiftData
import SwiftUI

/// Entry point of the app: App → Scene (WindowGroup) → View (RootView).
/// RootView shows the splash, then the onboarding (first launch) or the tabs (ContentView).
@main
struct GeoDeducrApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        // SwiftData: creates the app's database for CityStamp objects (the Passport stamps) and puts
        // its model context into the environment of every view. @Query and
        // @Environment(\.modelContext) find it there.
        .modelContainer(for: CityStamp.self)
    }
}
