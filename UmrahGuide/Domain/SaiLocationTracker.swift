import Foundation

enum SaiTrackerEvent: Equatable {
    case lapCompletedByGps(completedLaps: Int, reachedHill: String)
    case enteredGreenLightsZone
}

struct SaiTrackerSnapshot: Equatable {
    var completedLaps: Int = 0
    var currentLapProgress: Double = 0.0
    var direction: SaiDirection = .safaToMarwa
    var zone: SaiZone = .atSafa
    var signalQuality: GpsSignalQuality = .off
    var inGreenLightsZone: Bool = false

    var activeLapNumber: Int { min(completedLaps + 1, 7) }
    var isComplete: Bool { completedLaps >= 7 }
}

/// Pure-Swift GPS Sa'i lap tracker between Safa and Marwa, including detection
/// of the Milayn al-Akhdarayn (Two Green Lights) brisk-walk zone.
final class SaiLocationTracker {
    private let maxAccuracyMeters: Double
    private let postManualCooldownMs: Int64

    private var completedLaps: Int = 0
    private var safaLat: Double = GeoMath.safaLat
    private var safaLon: Double = GeoMath.safaLon
    private var marwaLat: Double = GeoMath.marwaLat
    private var marwaLon: Double = GeoMath.marwaLon

    private var currentProjection: Double = 0.0
    private var hasLeftOriginHill: Bool = false
    private var lastLapCompletionMs: Int64 = 0
    private var inGreenLights: Bool = false
    private var greenLightsAlertedLap: Int = 0
    private var currentZone: SaiZone = .atSafa
    private var signalQuality: GpsSignalQuality = .off
    private var isSimulated: Bool = false

    init(maxAccuracyMeters: Double = 45.0, postManualCooldownMs: Int64 = 15_000) {
        self.maxAccuracyMeters = maxAccuracyMeters
        self.postManualCooldownMs = postManualCooldownMs
    }

    func setTrackingEnabled(_ enabled: Bool, simulated: Bool = false) {
        isSimulated = simulated
        if !enabled {
            signalQuality = .off
        } else if simulated {
            signalQuality = .simulated
        } else {
            signalQuality = .searching
        }
    }

    func restoreState(completedLaps: Int) {
        self.completedLaps = max(0, min(7, completedLaps))
        self.hasLeftOriginHill = false
        self.inGreenLights = false
        self.currentZone = (self.completedLaps % 2 == 0) ? .atSafa : .atMarwa
    }

    func reset() {
        completedLaps = 0
        currentProjection = 0.0
        hasLeftOriginHill = false
        lastLapCompletionMs = 0
        inGreenLights = false
        greenLightsAlertedLap = 0
        currentZone = .atSafa
    }

    func onManualLapSet(_ newCompletedLaps: Int, nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) {
        let clamped = max(0, min(7, newCompletedLaps))
        guard clamped != completedLaps else { return }
        completedLaps = clamped
        hasLeftOriginHill = false
        inGreenLights = false
        lastLapCompletionMs = nowMs
        currentZone = (completedLaps % 2 == 0) ? .atSafa : .atMarwa
    }

    func currentDirection() -> SaiDirection {
        completedLaps % 2 == 0 ? .safaToMarwa : .marwaToSafa
    }

    func onLocationUpdate(_ fix: LocationFix) -> [SaiTrackerEvent] {
        var events: [SaiTrackerEvent] = []

        if fix.accuracyMeters > maxAccuracyMeters {
            signalQuality = .weak
            return events
        }

        let distSafa = GeoMath.distanceMeters(lat1: safaLat, lon1: safaLon, lat2: fix.latitude, lon2: fix.longitude)
        let distMarwa = GeoMath.distanceMeters(lat1: marwaLat, lon1: marwaLon, lat2: fix.latitude, lon2: fix.longitude)
        let nearMasa = min(distSafa, distMarwa) <= 600.0

        if isSimulated {
            signalQuality = .simulated
        } else if nearMasa {
            signalQuality = .activeMakkah
        } else {
            signalQuality = .activeLocal
        }

        guard nearMasa && completedLaps < 7 else { return events }

        let rawT = GeoMath.projectOntoSegment(
            aLat: safaLat, aLon: safaLon,
            bLat: marwaLat, bLon: marwaLon,
            pLat: fix.latitude, pLon: fix.longitude
        )
        let t = max(0.0, min(1.0, rawT))
        currentProjection = t

        let direction = currentDirection()
        let activeLap = completedLaps + 1

        switch direction {
        case .safaToMarwa:
            if t >= 0.20 { hasLeftOriginHill = true }
        case .marwaToSafa:
            if t <= 0.80 { hasLeftOriginHill = true }
        }

        let nowInGreen = t >= GeoMath.greenLightsStartFraction && t <= GeoMath.greenLightsEndFraction
        inGreenLights = nowInGreen
        if nowInGreen && greenLightsAlertedLap < activeLap {
            greenLightsAlertedLap = activeLap
            events.append(.enteredGreenLightsZone)
        }

        let cooldownElapsed = (fix.timestampMs - lastLapCompletionMs) >= postManualCooldownMs
        let reachedTarget: Bool
        switch direction {
        case .safaToMarwa:
            reachedTarget = hasLeftOriginHill && (t >= 0.88 || distMarwa <= 25.0)
        case .marwaToSafa:
            reachedTarget = hasLeftOriginHill && (t <= 0.12 || distSafa <= 25.0)
        }

        if reachedTarget && cooldownElapsed {
            completedLaps += 1
            hasLeftOriginHill = false
            lastLapCompletionMs = fix.timestampMs
            let hill = direction == .safaToMarwa ? "Marwa" : "Safa"
            currentZone = direction == .safaToMarwa ? .atMarwa : .atSafa
            events.append(.lapCompletedByGps(completedLaps: completedLaps, reachedHill: hill))
        } else if nowInGreen {
            currentZone = .greenLights
        } else if t <= 0.12 {
            currentZone = .atSafa
        } else if t >= 0.88 {
            currentZone = .atMarwa
        } else {
            currentZone = .walking
        }

        return events
    }

    func snapshot() -> SaiTrackerSnapshot {
        let dir = currentDirection()
        let progress: Double
        if completedLaps >= 7 {
            progress = 1.0
        } else if dir == .safaToMarwa {
            progress = max(0.0, min(1.0, currentProjection))
        } else {
            progress = max(0.0, min(1.0, 1.0 - currentProjection))
        }
        return SaiTrackerSnapshot(
            completedLaps: completedLaps,
            currentLapProgress: progress,
            direction: dir,
            zone: currentZone,
            signalQuality: signalQuality,
            inGreenLightsZone: inGreenLights
        )
    }
}
