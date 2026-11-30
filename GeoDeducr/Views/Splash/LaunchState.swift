/// The three screens RootView can show, in the order the player sees them.
enum LaunchState {
    case splash       // the logo, for about 1.5 seconds
    case onboarding   // the tutorial, until the player has seen it once
    case main         // the tabs (ContentView)
}
