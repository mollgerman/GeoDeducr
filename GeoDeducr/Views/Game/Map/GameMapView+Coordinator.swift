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
        private var resultRect: MKMapRect?        // the part of the map a result must show
        private var framedDrawerTop: CGFloat?     // the drawer position the result was framed for
        private var hasPlacedLegalLink = false

        /// When the camera can't show a pin too, it shows this much around the city, in map points
        /// (MapKit's flat-map unit): 6,000,000 points are about 900 km at the equator.
        private static let cityMargin = 6_000_000.0
        /// On an iPhone held upright, the flat map can't zoom out further than about 85 of the
        /// world's 360 degrees of longitude. Measured in the simulator, not a documented value.
        private static let widestResult = MKMapSize.world.width * 85 / 360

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

        /// UIGestureRecognizerDelegate: a double tap zooms the map. Our single tap waits until any
        /// double-tap recognizer on the map has failed, so zooming in does not also move the pin.
        /// MKMapView's own recognizers are not documented: that the map uses a double-tap
        /// recognizer is observed behaviour. The delegate method itself is documented:
        /// https://developer.apple.com/documentation/uikit/uigesturerecognizerdelegate/gesturerecognizer(_:shouldrequirefailureof:)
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
            placeLegalLink(on: mapView, drawerTop: map.drawerTop)
            frameResult(on: mapView, drawerTop: map.drawerTop)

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
        /// With no pin, or a pin too far away to fit on the screen, the camera shows the city and the land around it.
        private func showResult(_ result: RoundResult?, on mapView: MKMapView) {
            guard result?.id != shownResultID else { return }   // nothing new
            shownResultID = result?.id

            // Remove the previous round's answer
            if let cityMarker { mapView.removeAnnotation(cityMarker) }
            if let answerLine { mapView.removeOverlay(answerLine) }
            cityMarker = nil
            answerLine = nil
            resultRect = nil
            framedDrawerTop = nil

            guard let result else { return }
            let marker = GameMarkerAnnotation(kind: .city, coordinate: result.city.coordinate,
                                              title: result.city.name)
            mapView.addAnnotation(marker)
            cityMarker = marker

            let cityPoint = MKMapPoint(result.city.coordinate)
            let margin = Self.cityMargin
            resultRect = MKMapRect(x: cityPoint.x - margin, y: cityPoint.y - margin,
                                   width: margin * 2, height: margin * 2)

            if let guess = result.guess {
                let coordinates = [guess, result.city.coordinate]
                // Geodesic = the shortest path on the globe, the same path the distance is measured along
                // (a plain MKPolyline would be straight on the flat map: wrong across the Pacific).
                let line = MKGeodesicPolyline(coordinates: coordinates, count: coordinates.count)
                mapView.addOverlay(line, level: .aboveLabels)
                answerLine = line
                if line.boundingMapRect.width < Self.widestResult {
                    resultRect = line.boundingMapRect.insetBy(dx: -50_000, dy: -50_000)   // the pin and the city
                }
            }
        }

        /// Moves the camera so that the pin and the city are both visible above the result card.
        /// It runs again when the card's position changes, because the card is taller than the clues.
        private func frameResult(on mapView: MKMapView, drawerTop: CGFloat) {
            guard let resultRect, drawerTop > 0, drawerTop != framedDrawerTop else { return }
            framedDrawerTop = drawerTop

            // edgePadding = space to keep free around the rectangle: the pause button and the marker's
            // balloon at the top, and at the bottom what the card covers. In the simulator the map also
            // kept its layout margins free (see placeLegalLink), so that part is taken off here.
            // Observed behaviour: Apple's documentation of setVisibleMapRect does not mention the margins.
            let coveredHeight = max(mapView.bounds.height - drawerTop - mapView.layoutMargins.bottom, 0)
            mapView.setVisibleMapRect(
                resultRect,
                edgePadding: UIEdgeInsets(top: 150, left: 45, bottom: coveredHeight + 30, right: 45),
                animated: animatesMap
            )
        }

        /// HIG, Maps: "Help people see the Apple logo and legal link". Both stay 10 points above the
        /// lowest position of the drawer. The drawer starts there, so the first measured position is used.
        /// That MKMapView places its logo and legal link inside its layoutMargins was observed in the
        /// simulator; Apple documents layoutMargins for every UIView, but not this use by MapKit.
        private func placeLegalLink(on mapView: MKMapView, drawerTop: CGFloat) {
            guard !hasPlacedLegalLink, drawerTop > 0, mapView.bounds.height > 0 else { return }
            hasPlacedLegalLink = true
            mapView.layoutMargins = UIEdgeInsets(top: 0, left: 7,
                                                 bottom: mapView.bounds.height - drawerTop + 10, right: 7)
            // Observed in the simulator (not documented): the map centres its region between the margins.
            // So the start region is set again, and appears above the drawer.
            mapView.setRegion(GameMapView.worldRegion, animated: false)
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
