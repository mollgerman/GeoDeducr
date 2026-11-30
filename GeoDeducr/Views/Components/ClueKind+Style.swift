import SwiftUI

/// How each kind of clue looks on its card: an SF Symbol and a colour from the palette.
/// Kept apart from the model (ClueKind.swift), like GameMode+Style: the model knows nothing about SwiftUI.
extension ClueKind {
    /// SF Symbol name for the round icon on the clue card.
    var icon: String {
        switch self {
        case .live:      return "cloud.sun.fill"
        case .geography: return "mountain.2.fill"
        case .language:  return "text.bubble.fill"
        case .food:      return "fork.knife"
        case .famousFor: return "building.columns.fill"
        }
    }

    /// The icon's colour. Each one has a contrast of at least 4.5:1 on the white card.
    /// The card's label names the kind in words, so the colour is never the only signal.
    var tint: Color {
        switch self {
        case .live:      return .modeHintsFill     // blue
        case .geography: return .accent            // green
        case .language:  return .modeHintsFill     // blue
        case .food:      return .modeSpeedFill     // orange
        case .famousFor: return .surfaceBoard      // wood brown
        }
    }
}
