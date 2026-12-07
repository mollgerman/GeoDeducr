import SwiftUI
import MapKit

/// The map of a round: Apple's satellite imagery with country borders and names on top.
///
/// Why UIKit's MKMapView and not SwiftUI's Map: SwiftUI's Map can't draw an MKMultiPolygon,
/// so ~290 border shapes would become ~290 separate overlays and freeze the app.
/// MKMapView draws every border as ONE overlay, and hides colliding country names by itself.
/// UIViewRepresentable is Apple's bridge for showing a UIKit view inside SwiftUI.
struct GameMapView: UIViewRepresentable {
    let countries: [Country]
    let pin: CLLocationCoordinate2D?
    let result: RoundResult?
    /// Changes every time a round starts (also after "Restart"): the map then zooms back out to the world.
    let roundsStarted: Int
    /// Where the clue drawer begins, in points from the top of the screen; 0 until it was measured.
    let drawerTop: CGFloat
    /// Called with the map coordinate the player tapped.
    let onTap: (CLLocationCoordinate2D) -> Void

    /// The closest the camera may get to the ground, in metres (zoom in to find the city).
    private static let minimumCameraDistance: CLLocationDistance = 5_000

    /// What every round starts with: zoomed far out, with Europe and Africa in the middle.
    static let worldRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 30, longitude: 10),
        span: MKCoordinateSpan(latitudeDelta: 100, longitudeDelta: 140)
    )

    /// SwiftUI creates the Coordinator once; it receives the map's events (see GameMapView+Coordinator).
    func makeCoordinator() -> Coordinator {
        Coordinator(onTap: onTap)
    }

    /// Called once: create and configure the UIKit map.
    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.preferredConfiguration = MKImageryMapConfiguration()   // satellite photos, no labels
        mapView.cameraZoomRange = MKMapView.CameraZoomRange(
            minCenterCoordinateDistance: Self.minimumCameraDistance
        )
        mapView.showsCompass = false
        mapView.isRotateEnabled = false   // north stays up: there is no compass to turn the map back
        mapView.isPitchEnabled = false    // always seen from straight above
        mapView.delegate = context.coordinator
        mapView.setRegion(Self.worldRegion, animated: false)

        let tap = UITapGestureRecognizer(target: context.coordinator,
                                         action: #selector(Coordinator.handleTap(_:)))
        tap.delegate = context.coordinator   // lets the tap wait for a possible double tap (see Coordinator)
        mapView.addGestureRecognizer(tap)
        return mapView
    }

    /// Called every time the inputs change (new pin, result, round): bring the map up to date.
    func updateUIView(_ mapView: MKMapView, context: Context) {
        context.coordinator.onTap = onTap
        context.coordinator.update(mapView, from: self)
    }

    /// Called when the map leaves the screen. Apple's MKMapViewDelegate documentation asks to set
    /// the delegate to nil before the map view is released.
    static func dismantleUIView(_ mapView: MKMapView, coordinator: Coordinator) {
        mapView.delegate = nil
    }
}

#Preview {
    // Only the satellite map: borders, names and markers come from GameViewModel (see GameView's preview).
    GameMapView(countries: [], pin: nil, result: nil, roundsStarted: 1, drawerTop: 0, onTap: { _ in })
        .ignoresSafeArea()
}
