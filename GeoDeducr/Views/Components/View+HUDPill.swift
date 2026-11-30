import SwiftUI

extension View {
    /// The small cream pill that floats over the map (Figma components "HUD Pill" and "Timer Pill").
    /// Usage: `MaxPointsLabel(points: 3_000).hudPill()`
    func hudPill() -> some View {
        self
            .font(.gdHeadline)
            .padding(.horizontal, 12)
            .frame(height: 44)   // the same height as the round pause button next to it
            .chunkyBackground(fill: .surfaceCard, lip: .surfaceLip, cornerRadius: 22, lipHeight: 4)
    }
}
