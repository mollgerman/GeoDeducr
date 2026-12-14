import SwiftUI
import MapKit

/// The player's pin (red) or the real city (green star), shown as a marker balloon.
/// nonisolated: for the same reason as CountryLabelAnnotation (Swift 6 language mode).
nonisolated final class GameMarkerAnnotation: MKPointAnnotation {
    enum Kind {
        case guess
        case city
    }

    private let kind: Kind

    init(kind: Kind, coordinate: CLLocationCoordinate2D, title: String) {
        self.kind = kind
        super.init()
        self.coordinate = coordinate
        self.title = title
    }

    /// Our design-system colours, converted from SwiftUI's Color to UIKit's UIColor.
    /// @MainActor: the colours Xcode generates from the asset catalog belong to the main actor
    /// (the app's default isolation); the map's Coordinator reads this on the main actor anyway.
    @MainActor var tint: UIColor {
        kind == .guess ? UIColor(Color.feedbackDanger) : UIColor(Color.feedbackSuccess)
    }

    var symbolName: String {
        kind == .guess ? "mappin" : "star.fill"
    }
}
