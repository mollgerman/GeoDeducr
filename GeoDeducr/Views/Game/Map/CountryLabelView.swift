import MapKit

/// How a country name looks: white text with a dark shadow, readable on satellite photos.
/// displayPriority tells MapKit which names to hide first when two would overlap.
final class CountryLabelView: MKAnnotationView {
    static let reuseIdentifier = "CountryLabel"

    private let label = UILabel()

    override init(annotation: MKAnnotation?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        collisionMode = .rectangle   // two names collide when their rectangles overlap
        canShowCallout = false
        isEnabled = false            // not selectable: a tap goes through to the map and drops the pin

        label.font = UIFont(name: "Nunito-ExtraBold", size: 12) ?? .boldSystemFont(ofSize: 12)
        label.textColor = .white
        label.layer.shadowColor = UIColor.black.cgColor
        label.layer.shadowOpacity = 0.9
        label.layer.shadowRadius = 2
        label.layer.shadowOffset = .zero
        addSubview(label)
        configure()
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
        label.text = country.title
        label.sizeToFit()
        frame.size = label.bounds.size
        label.frame = bounds
        // Rank 2 (big countries) → priority 800 … rank 7 → 300. Markers use .required (1000).
        displayPriority = MKFeatureDisplayPriority(rawValue: 1000 - Float(country.rank) * 100)
    }
}
