import MapKit

/// One country name on the map. In MapKit an annotation is "something placed at a coordinate";
/// its view (CountryLabelView) decides how it looks.
/// nonisolated: the app's default isolation is the main actor, but MKPointAnnotation's init() is not
/// isolated, and Swift 6 does not allow an override with a different isolation. The class only stores
/// constant data, so it needs no actor.
nonisolated final class CountryLabelAnnotation: MKPointAnnotation {
    /// Natural Earth's label rank: 2 = big, important country … 7 = tiny one.
    let rank: Int

    init(country: Country) {
        rank = country.labelRank
        super.init()
        title = country.name
        coordinate = country.labelCoordinate
    }
}
