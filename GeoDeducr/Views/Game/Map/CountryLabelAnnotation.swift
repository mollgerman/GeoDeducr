import MapKit

/// One country name on the map. In MapKit an annotation is "something placed at a coordinate";
/// its view (CountryLabelView) decides how it looks.
final class CountryLabelAnnotation: MKPointAnnotation {
    /// Natural Earth's label rank: 2 = big, important country … 7 = tiny one.
    let rank: Int

    init(country: Country) {
        rank = country.labelRank
        super.init()
        title = country.name
        coordinate = country.labelCoordinate
    }
}
