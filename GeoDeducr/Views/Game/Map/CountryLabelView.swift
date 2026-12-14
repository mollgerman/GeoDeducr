import MapKit
import SwiftUI

/// How a country name looks: the app's cream text with a dark-brown glow (the colours of the cards),
/// in capitals as in the Figma map. Light text with a dark edge stays readable on satellite photos.
/// displayPriority tells MapKit which names to hide first when two would overlap.
final class CountryLabelView: MKAnnotationView {
    static let reuseIdentifier = "CountryLabel"

    private let label = UILabel()

    override init(annotation: MKAnnotation?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        collisionMode = .rectangle   // two names collide when their rectangles overlap
        canShowCallout = false
        isEnabled = false            // not selectable: a tap goes through to the map and drops the pin

        // The design system's font and colours, converted from SwiftUI's Color to UIKit's UIColor.
        // UIFontMetrics makes the 11 pt font follow the player's text size (Dynamic Type), like
        // Font.custom(_:size:relativeTo:) does in SwiftUI.
        let baseFont = UIFont(name: "Nunito-ExtraBold", size: 11) ?? .boldSystemFont(ofSize: 11)
        label.font = UIFontMetrics(forTextStyle: .caption2).scaledFont(for: baseFont)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = UIColor(Color.surfaceCard)
        label.layer.shadowColor = UIColor(Color.outline).cgColor
        label.layer.shadowOpacity = 0.9
        label.layer.shadowRadius = 2
        label.layer.shadowOffset = .zero
        addSubview(label)
        configure()

        // The new font arrives by itself, but the label's frame was measured for the old size:
        // measure again when the player changes the text size while the map is on screen.
        registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) { (view: CountryLabelView, _: UITraitCollection) in
            view.configure()
        }
    }

    /// Only used when a view is loaded from a storyboard, which this app never does.
    required init?(coder: NSCoder) {
        return nil
    }

    /// MapKit reuses views (like table cells), so refresh the text whenever the annotation changes.
    override var annotation: MKAnnotation? {
        didSet { configure() }
    }

    private func configure() {
        guard let country = annotation as? CountryLabelAnnotation else { return }
        label.text = country.title?.uppercased()
        label.sizeToFit()
        frame.size = label.bounds.size
        label.frame = bounds
        // Rank 2 (big countries) → priority 800 … rank 7 → 300. Markers use .required (1000).
        displayPriority = MKFeatureDisplayPriority(rawValue: 1000 - Float(country.rank) * 100)
    }
}
