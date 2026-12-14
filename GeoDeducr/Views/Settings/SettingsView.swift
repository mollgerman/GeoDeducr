import Foundation
import SwiftData
import SwiftUI

/// The Settings tab (Module 1 design, screen 8): the player's preferences.
/// It uses the app's own design system (sky background, cream cards with the dark outline and lip,
/// Nunito text) instead of a system Form, like the Passport tab.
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
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    soundCard
                    unitsCard
                    helpCard
                    ResetProgressCard()
                    aboutCard
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 24)   // room for the last card's lip above the tab bar
            }
            .background { PassportBackground() }   // the same sky as the Passport tab
            .navigationTitle("Settings")
        }
    }

    private var soundCard: some View {
        SettingsCard(title: "Sound") {
            // SoundPlayer reads the same key before every sound effect. The "Hear hello" clips always
            // play: the player asks for them with a button (HIG, Playing audio).
            // A system Toggle stays: HIG, Toggles, and its Liquid Glass look while it moves (HIG, Materials).
            Toggle("Sound effects", isOn: $isSoundOn)
                .font(.gdBody)
                .foregroundStyle(Color.textPrimary)
                .frame(minHeight: 44)
        }
    }

    private var unitsCard: some View {
        SettingsCard(title: "Units", note: "Used for distances and the live weather clue.") {
            unitRow("Distance") {
                // Each option is the saved value itself (Bool): choosing "Miles" saves true.
                SegmentedSwitch(title: "Distance", options: [false, true],
                                label: { $0 ? "Miles" : "Kilometres" }, selection: $usesMiles)
            }
            Divider().overlay(Color.surfaceLip)
            unitRow("Temperature") {
                SegmentedSwitch(title: "Temperature", options: [false, true],
                                label: { $0 ? "°F" : "°C" }, selection: $usesFahrenheit)
            }
        }
    }

    /// A unit's name over its switch. One under the other, so both fit at the largest text sizes.
    private func unitRow(_ title: String, @ViewBuilder control: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.gdBody)
                .foregroundStyle(Color.textPrimary)
                .accessibilityHidden(true)   // the switch itself is labelled with the same title
            control()
        }
        .padding(.vertical, 10)
    }

    private var helpCard: some View {
        SettingsCard(title: "Help") {
            // RootView reads the same key: when it becomes false, it shows the onboarding again.
            SettingsRowButton(title: "Replay tutorial", systemImage: "play.circle.fill") {
                hasSeenOnboarding = false
            }
        }
    }

    private var aboutCard: some View {
        SettingsCard(title: "About") {
            NavigationLink {
                AcknowledgementsView()
            } label: {
                SettingsRowLabel(title: "Acknowledgements", systemImage: "doc.text.fill", showsChevron: true)
            }
            .buttonStyle(.plain)   // keep our own look instead of the blue link style
            Divider().overlay(Color.surfaceLip)
            LabeledContent {
                Text(appVersion)
                    .font(.gdBody)
                    .foregroundStyle(Color.textSecondary)
            } label: {
                Text("Version")
                    .font(.gdBody)
                    .foregroundStyle(Color.textPrimary)
            }
            .frame(minHeight: 44)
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
        .modelContainer(for: CityStamp.self, inMemory: true)   // ResetProgressCard needs a model context
        .tint(Color.accent)                                    // in the app, RootView sets the tint
}
