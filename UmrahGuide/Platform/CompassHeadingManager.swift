import CoreLocation
import Foundation

/// Hardware magnetometer heading manager using CoreLocation's magneticHeading.
/// Works 100% indoors with ZERO GPS and ZERO location permission required!
final class CompassHeadingManager: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var onHeading: ((Double) -> Void)?
    private var isStarted = false

    override init() {
        super.init()
        manager.delegate = self
        manager.headingFilter = 1.0
        manager.headingOrientation = .portrait
    }

    var isAvailable: Bool {
        CLLocationManager.headingAvailable()
    }

    func configure(onHeading: @escaping (Double) -> Void) {
        self.onHeading = onHeading
    }

    func start() -> Bool {
        guard CLLocationManager.headingAvailable() else { return false }
        guard !isStarted else { return true }
        isStarted = true
        manager.startUpdatingHeading()
        return true
    }

    func stop() {
        guard isStarted else { return }
        isStarted = false
        manager.stopUpdatingHeading()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        // Negative headingAccuracy indicates invalid / uncalibrated reading
        guard newHeading.headingAccuracy >= 0 else { return }
        // Always use magneticHeading so Yemeni Corner calibration is 100% independent of GPS
        onHeading?(newHeading.magneticHeading)
    }

    func locationManagerShouldDisplayHeadingCalibration(_ manager: CLLocationManager) -> Bool {
        // Don't interrupt Tawaf with Apple's full-screen figure-8 calibration overlay
        return false
    }
}
