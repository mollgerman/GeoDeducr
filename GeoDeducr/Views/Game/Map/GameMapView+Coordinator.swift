import SwiftUI
import MapKit

extension GameMapView {
    /// Receives the map's events (taps, "how do I draw this?") through UIKit's delegate pattern,
    /// and remembers what is already on the map so each update only changes what is different.
    final class Coordinator: NSObject, MKMapViewDelegate {
        var onTap: (CLLocationCoordinate2D) -> Void

        private var hasCountries = false
        private var guessMarker: GameMarkerAnnotation?
        private var cityMarker: GameMarkerAnnotation?
        private var answerLine: MKPolyline?
        private var shownResultID: UUID?
        private var shownRoundIndex: Int?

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

        // MARK: - Keeping the map in sync with the game

        func update(_ mapView: MKMapView, from map: GameMapView) {
            addCountriesIfNeeded(map.countries, to: mapView)
            showGuess(map.pin, on: mapView)
            showResult(map.result, on: mapView)

            if map.roundIndex != shownRoundIndex {
                if shownRoundIndex != nil {   // a new round (not the first time the map appears)
                    mapView.setRegion(GameMapView.worldRegion, animated: true)
                }
                shownRoundIndex = map.roundIndex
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

        /// After "Confirm guess": the real city, a dashed line to the pin, and a camera showing both.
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
            let coordinates = [result.guess, result.city.coordinate]
            let line = MKPolyline(coordinates: coordinates, count: coordinates.count)
            mapView.addAnnotation(marker)
            mapView.addOverlay(line, level: .aboveLabels)
            cityMarker = marker
            answerLine = line

            // Show the pin and the city together. The big bottom padding keeps them above the clue panel.
            mapView.setVisibleMapRect(
                line.boundingMapRect.insetBy(dx: -50_000, dy: -50_000),
                edgePadding: UIEdgeInsets(top: 120, left: 60, bottom: 380, right: 60),
                animated: true
            )
        }

        // MARK: - MKMapViewDelegate: how overlays and annotations look

        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let borders = overlay as? MKMultiPolygon {
                let renderer = MKMultiPolygonRenderer(multiPolygon: borders)
                renderer.fillColor = .clear
                renderer.strokeColor = UIColor.white.withAlphaComponent(0.8)
                renderer.lineWidth = 1
                return renderer
            }
            if let line = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: line)
                renderer.strokeColor = UIColor(Color.outline)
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
                return view

            default:
                return nil
            }
        }
    }
}
