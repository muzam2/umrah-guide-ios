import CoreLocation
import Foundation

/// Lightweight CoreLocation manager for optional, silent GPS tracking during Tawaf and Sa'i.
final class LocationTrackerManager: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var onFix: ((LocationFix) -> Void)?
    private var onStatusChange: ((Bool, String?) -> Void)?
    private var isTrackingRequested = false

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 1.0
        manager.activityType = .fitness
    }

    func configure(
        onFix: @escaping (LocationFix) -> Void,
        onStatusChange: @escaping (Bool, String?) -> Void
    ) {
        self.onFix = onFix
        self.onStatusChange = onStatusChange
    }

    var isAuthorized: Bool {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            return true
        default:
            return false
        }
    }

    func start() {
        isTrackingRequested = true
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.startUpdatingLocation()
            onStatusChange?(true, nil)
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
            onStatusChange?(false, nil)
        case .denied, .restricted:
            isTrackingRequested = false
            onStatusChange?(false, "Location permission denied. Enable in iOS Settings to use GPS.")
        @unknown default:
            isTrackingRequested = false
            onStatusChange?(false, nil)
        }
    }

    func stop() {
        isTrackingRequested = false
        manager.stopUpdatingLocation()
        onStatusChange?(false, nil)
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard isTrackingRequested else { return }
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.startUpdatingLocation()
            onStatusChange?(true, nil)
        case .denied, .restricted:
            isTrackingRequested = false
            onStatusChange?(false, "Location permission denied. Enable in iOS Settings to use GPS.")
        default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last, loc.horizontalAccuracy >= 0 else { return }
        let fix = LocationFix(
            latitude: loc.coordinate.latitude,
            longitude: loc.coordinate.longitude,
            accuracyMeters: loc.horizontalAccuracy,
            timestampMs: Int64(loc.timestamp.timeIntervalSince1970 * 1000)
        )
        onFix?(fix)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Ignore transient CLError.locationUnknown while waiting for GPS lock
        if let clErr = error as? CLError, clErr.code == .locationUnknown {
            return
        }
    }
}
