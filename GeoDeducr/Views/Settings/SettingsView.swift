import Foundation
import SwiftData
import SwiftUI

/// The Settings tab (Module 1 design, screen 8): a native grouped list of the player's preferences.
/// Every control is bound to a value saved in UserDefaults with @AppStorage, so a change is saved
/// at once, and every other screen that reads the same key is redrawn.
struct SettingsView: View {
    // The default after "=" is used until the player changes the setting for the first time.
    @AppStorage(StorageKey.isSoundOn) private var isSoundOn = true
    @AppStorage(StorageKey.usesMiles) private var usesMiles = false
    @AppStorage(StorageKey.usesFahrenheit) private var usesFahrenheit = false
    @AppStorage(StorageKey.hasSeenOnboarding) private var hasSeenOnboarding = false

    var body: some View {
        NavigationStack {
            Form {
                soundSection
                unitsSection
                helpSection
                ResetProgressSection()
                aboutSection
            }
            .navigationTitle("Settings")
        }
    }

    private var soundSection: some View {
        Section("Sound") {
            // SoundPlayer reads the same key before every sound effect. The "Hear hello" clips always
            // play: the player asks for them with a button (HIG, Playing audio).
            Toggle("Sound effects", isOn: $isSoundOn)
        }
    }

    private var unitsSection: some View {
        Section {
            // Each option's tag has the type of the saved value (Bool): choosing "Miles" saves true.
            Picker("Distance", selection: $usesMiles) {
                Text("Kilometres").tag(false)
                Text("Miles").tag(true)
            }
            Picker("Temperature", selection: $usesFahrenheit) {
                Text("°C").tag(false)
                Text("°F").tag(true)
            }
        } header: {
            Text("Units")
        } footer: {
            Text("Used for distances and the live weather clue.")
        }
    }

    private var helpSection: some View {
        Section("Help") {
            // RootView reads the same key: when it becomes false, it shows the onboarding again.
            Button("Replay tutorial") {
                hasSeenOnboarding = false
            }
        }
    }

    private var aboutSection: some View {
        Section("About") {
            NavigationLink("Acknowledgements") {
                AcknowledgementsView()
            }
            LabeledContent("Version", value: appVersion)
        }
    }

    /// The app's version from its Info.plist, e.g. "1.0" (Xcode writes the target's "Version" field there).
    /// object(forInfoDictionaryKey:) returns Any?, so `as? String` and `??` replace a force unwrap.
    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "–"
    }
}

#Preview {
    SettingsView()
        .modelContainer(for: CityStamp.self, inMemory: true)   // ResetProgressSection needs a model context
        .tint(Color.accent)                                    // in the app, ContentView sets the tint
}
