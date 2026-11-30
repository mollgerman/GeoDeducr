import SwiftUI

/// The plain sky behind the Passport screens (Module 1 design):
/// the same gradient as SkyBackground, without the sun and the lawn.
struct PassportBackground: View {
    var body: some View {
        LinearGradient(colors: [.skyTop, .skyBottom], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()          // fill behind the navigation bar and the tab bar too
            .accessibilityHidden(true)  // decoration only
    }
}

#Preview {
    PassportBackground()
}
