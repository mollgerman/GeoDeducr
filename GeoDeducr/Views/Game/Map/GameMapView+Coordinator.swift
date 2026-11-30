import SwiftUI
import MapKit

extension GameMapView {
    /// Receives the map's events (taps, "how do I draw this?") through UIKit's delegate pattern,
    /// and remembers what is already on the map so each update only changes what is different.
    final class Coordinator: NSObject, MKMapViewDelegate, UIGestureRecognizerDelegate {
        var onTap: (CLLocationCoordinate2D) -> Void

        private var hasCountries = false
        private var guessMarker: GameMarkerAnnotation?
        private var cityMarker: GameMarkerAnnotation?
        private var answerLine: MKPolyline?
        private var shownResultID: UUID?
        private var shownRoundsStarted: Int?

        /// With no guess to frame, the camera shows this much around the city, in map points
        /// (MapKit's flat-map unit): 3,000,000 points are about 450 km at the equator.
        private static let noGuessMargin = 3_000_000.0

        /// Reduce Motion (Settings → Accessibility → Motion) turns the map's own animations off.
        private var animatesMap: Bool { !UIAccessibility.isReduceMotionEnabled }

        init(onTap: @escaping (CLLocationCoordinate2D) -> Void) {
            self.onTap = onTap
        }

        // MARK: - Taps

        /// Turns the tapped point on screen into a coordinate on the map.
        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let mapView = gesture.view as? MKMapView else { return }
            let point = gesture.location(in: mapView)
            onTap(mapView.convert(point, toCoordinateFrom: mapView))
        }

        /// UIGestureRecognizerDelegate: a double tap zooms the map. Our single tap waits until the
        /// map's double-tap recognizer has failed, so zooming in does not also move the pin.
        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                               shouldRequireFailureOf otherGestureRecognizer: UIGestureRecognizer) -> Bool {
            guard let otherTap = otherGestureRecognizer as? UITapGestureRecognizer else { return false }
            return otherTap.numberOfTapsRequired == 2
        }

        // MARK: - Keeping the map in sync with the game

        func update(_ mapView: MKMapView, from map: GameMapView) {
            addCountriesIfNeeded(map.countries, to: mapView)
            showGuess(map.pin, on: mapView)
            showResult(map.result, on: mapView)

            if map.roundsStarted != shownRoundsStarted {
                if shownRoundsStarted != nil {   // a new round (not the first time the map appears)
                    mapView.setRegion(GameMapView.worldRegion, animated: animatesMap)
                }
                shownRoundsStarted = map.roundsStarted
            }
        }

        /// Adds the borders and the country names once, when the countries have loaded.
        private func addCountriesIfNeeded(_ countries: [Country], to mapView: MKMapView) {
            guard !hasCountries, !countries.isEmpty else { return }
            hasCountries = true

            // Every border of every country in ONE overlay, drawn by one renderer: fast.
            let polygons = countries.flatMap { country in
                country.outlines.map { MKPolygon(coordinates: $0, count: $0.count) }
            }
            mapView.addOverlay(MKMultiPolygon(polygons), level: .aboveLabels)

            // One name per country. MapKit hides the less important names when they would overlap.
            mapView.addAnnotations(countries.map { CountryLabelAnnotation(country: $0) })
        }

        /// Shows, moves or removes the player's pin.
        private func showGuess(_ pin: CLLocationCoordinate2D?, on mapView: MKMapView) {
            guard let pin else {
                if let guessMarker { mapView.removeAnnotation(guessMarker) }
                guessMarker = nil
                return
            }
            if let guessMarker {
                guessMarker.coordinate = pin   // MapKit moves the existing marker
            } else {
                let marker = GameMarkerAnnotation(kind: .guess, coordinate: pin, title: "Your guess")
                mapView.addAnnotation(marker)
                guessMarker = marker
            }
        }

        /// After the round is scored: the real city, a dashed line to the pin, and a camera showing both.
        /// If the time ran out with no pin there is no line: the camera shows the city and the land around it.
        private func showResult(_ result: RoundResult?, on mapView: MKMapView) {
            guard result?.id != shownResultID else { return }   // nothing new
            shownResultID = result?.id

            // Remove the previous round's answer
            if let cityMarker { mapView.removeAnnotation(cityMarker) }
            if let answerLine { mapView.removeOverlay(answerLine) }
            cityMarker = nil
            answerLine = nil

            guard let result else { return }
            let marker = GameMarkerAnnotation(kind: .city, coordinate: result.city.coordinate,
                                              title: result.city.name)
            mapView.addAnnotation(marker)
            cityMarker = marker

            // The part of the map the camera must show.
            let visibleRect: MKMapRect
            if let guess = result.guess {
                let coordinates = [guess, result.city.coordinate]
                // Geodesic = the shortest path on the globe, the same path the distance is measured along
                // (a plain MKPolyline would be straight on the flat map: wrong across the Pacific).
                let line = MKGeodesicPolyline(coordinates: coordinates, count: coordinates.count)
                mapView.addOverlay(line, level: .aboveLabels)
                answerLine = line
                visibleRect = line.boundingMapRect.insetBy(dx: -50_000, dy: -50_000)
            } else {
                // No pin: a square with the city in the middle.
                let cityPoint = MKMapPoint(result.city.coordinate)
                let margin = Self.noGuessMargin
                visibleRect = MKMapRect(x: cityPoint.x - margin, y: cityPoint.y - margin,
                                        width: margin * 2, height: margin * 2)
            }

            // edgePadding = extra space around the rectangle, so the markers are not at the very edge.
            // The clue drawer is added with safeAreaInset, so it is part of the map's safe area.
            mapView.setVisibleMapRect(
                visibleRect,
                edgePadding: UIEdgeInsets(top: 60, left: 50, bottom: 40, right: 50),
                animated: animatesMap
            )
        }

        // MARK: - MKMapViewDelegate: how overlays and annotations look

        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let borders = overlay as? MKMultiPolygon {
                let renderer = MKMultiPolygonRenderer(multiPolygon: borders)
                renderer.fillColor = .clear
                renderer.strokeColor = UIColor(Color.surfaceCard).withAlphaComponent(0.8)   // the cards' cream
                renderer.lineWidth = 1
                return renderer
            }
            if let line = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: line)
                renderer.strokeColor = UIColor(Color.surfaceCard)   // cream, like the borders: visible on dark imagery
                renderer.lineWidth = 3
                renderer.lineDashPattern = [8, 6]
                return renderer
            }
            return MKOverlayRenderer(overlay: overlay)
        }

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            switch annotation {
            case let label as CountryLabelAnnotation:
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: CountryLabelView.reuseIdentifier)
                    as? CountryLabelView
                    ?? CountryLabelView(annotation: label, reuseIdentifier: CountryLabelView.reuseIdentifier)
                view.annotation = label
                return view

            case let marker as GameMarkerAnnotation:
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: "GameMarker")
                    as? MKMarkerAnnotationView
                    ?? MKMarkerAnnotationView(annotation: marker, reuseIdentifier: "GameMarker")
                view.annotation = marker
                view.markerTintColor = marker.tint
                view.glyphImage = UIImage(systemName: marker.symbolName)
                view.displayPriority = .required   // never hidden behind a country name
                view.animatesWhenAdded = animatesMap   // a new marker pops onto the map
                return view

            default:
                return nil
            }
        }
    }
}
