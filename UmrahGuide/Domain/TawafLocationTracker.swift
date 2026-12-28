import Foundation

enum TawafTrackerEvent: Equatable {
    case roundCompletedByGps(completedRounds: Int)
    case blackStoneLineReached
}

struct TawafTrackerSnapshot: Equatable {
    var completedRounds: Int = 0
    var currentRoundProgress: Double = 0.0
    var zone: TawafZone = .general
    var signalQuality: GpsSignalQuality = .off
    var isInMakkahMode: Bool = false
    var distanceToKaabaMeters: Double? = nil
    var currentBearingFromKaabaDeg: Double? = nil

    var activeRoundNumber: Int { min(completedRounds + 1, 7) }
    var isComplete: Bool { completedRounds >= 7 }
}

/// Pure-Swift optional GPS Tawaf round counter.
/// Note: Yemeni Corner calibration & detection is handled independently by
/// `YemeniCornerCompassTracker` using the hardware magnetometer (no GPS needed).
final class TawafLocationTracker {
    private let maxAccuracyMeters: Double
    private let minMoveMeters: Double
    private let makkahRadiusMeters: Double
    private let postManualCooldownMs: Int64

    private var completedRounds: Int = 0
    private var lastValidFix: LocationFix?
    private var lastBearingDeg: Double?
    private var startBearingDeg: Double?
    private var cumulativeSweepDeg: Double = 0.0
    private var lastRoundCompletionMs: Int64 = 0

    private var localStartFix: LocationFix?
    private var localLoopDistanceMeters: Double = 0.0
    private var localMaxDistFromStartMeters: Double = 0.0

    private var currentZone: TawafZone = .general
    private var signalQuality: GpsSignalQuality = .off
    private var isSimulated: Bool = false

    init(
        maxAccuracyMeters: Double = 35.0,
        minMoveMeters: Double = 1.5,
        makkahRadiusMeters: Double = 500.0,
        postManualCooldownMs: Int64 = 18_000
    ) {
        self.maxAccuracyMeters = maxAccuracyMeters
        self.minMoveMeters = minMoveMeters
        self.makkahRadiusMeters = makkahRadiusMeters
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

    func restoreState(completedRounds: Int) {
        self.completedRounds = max(0, min(7, completedRounds))
        self.cumulativeSweepDeg = 0.0
        self.currentZone = .general
    }

    func reset() {
        completedRounds = 0
        lastValidFix = nil
        lastBearingDeg = nil
        startBearingDeg = nil
        cumulativeSweepDeg = 0.0
        lastRoundCompletionMs = 0
        localStartFix = nil
        localLoopDistanceMeters = 0.0
        localMaxDistFromStartMeters = 0.0
        currentZone = .general
    }

    func markStartLine() {
        guard let fix = lastValidFix else { return }
        let distToKaaba = GeoMath.distanceMeters(
            lat1: GeoMath.kaabaLat, lon1: GeoMath.kaabaLon,
            lat2: fix.latitude, lon2: fix.longitude
        )
        if distToKaaba <= makkahRadiusMeters {
            startBearingDeg = GeoMath.bearingDegrees(
                lat1: GeoMath.kaabaLat, lon1: GeoMath.kaabaLon,
                lat2: fix.latitude, lon2: fix.longitude
            )
            cumulativeSweepDeg = 0.0
        } else {
            localStartFix = fix
            localLoopDistanceMeters = 0.0
            localMaxDistFromStartMeters = 0.0
        }
        currentZone = .blackStoneLine
    }

    func onManualRoundSet(_ newCompletedRounds: Int, nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) {
        let clamped = max(0, min(7, newCompletedRounds))
        guard clamped != completedRounds else { return }
        completedRounds = clamped
        cumulativeSweepDeg = 0.0
        localLoopDistanceMeters = 0.0
        localMaxDistFromStartMeters = 0.0
        lastRoundCompletionMs = nowMs
        currentZone = .blackStoneLine
        if let fix = lastValidFix {
            let distKaaba = GeoMath.distanceMeters(
                lat1: GeoMath.kaabaLat, lon1: GeoMath.kaabaLon,
                lat2: fix.latitude, lon2: fix.longitude
            )
            if distKaaba <= makkahRadiusMeters && startBearingDeg == nil {
                startBearingDeg = GeoMath.bearingDegrees(
                    lat1: GeoMath.kaabaLat, lon1: GeoMath.kaabaLon,
                    lat2: fix.latitude, lon2: fix.longitude
                )
            }
        }
    }

    func onLocationUpdate(_ fix: LocationFix) -> [TawafTrackerEvent] {
        var events: [TawafTrackerEvent] = []

        if fix.accuracyMeters > maxAccuracyMeters {
            signalQuality = .weak
            return events
        }

        let distToKaaba = GeoMath.distanceMeters(
            lat1: GeoMath.kaabaLat, lon1: GeoMath.kaabaLon,
            lat2: fix.latitude, lon2: fix.longitude
        )
        let inMakkah = distToKaaba <= makkahRadiusMeters

        if isSimulated {
            signalQuality = .simulated
        } else if inMakkah {
            signalQuality = .activeMakkah
        } else {
            signalQuality = .activeLocal
        }

        let prevFix = lastValidFix
        if let prev = prevFix {
            let stepDist = GeoMath.distanceMeters(
                lat1: prev.latitude, lon1: prev.longitude,
                lat2: fix.latitude, lon2: fix.longitude
            )
            if stepDist < minMoveMeters {
                lastValidFix = fix
                return events
            }
        }

        if inMakkah {
            processMakkahMode(fix: fix, events: &events)
        } else {
            processLocalMode(fix: fix, prevFix: prevFix, events: &events)
        }

        lastValidFix = fix
        return events
    }

    private func processMakkahMode(fix: LocationFix, events: inout [TawafTrackerEvent]) {
        let bearing = GeoMath.bearingDegrees(
            lat1: GeoMath.kaabaLat, lon1: GeoMath.kaabaLon,
            lat2: fix.latitude, lon2: fix.longitude
        )

        if startBearingDeg == nil {
            startBearingDeg = bearing
        }

        if let prevB = lastBearingDeg, completedRounds < 7 {
            let delta = GeoMath.antiClockwiseDeltaDegrees(prevBearing: prevB, newBearing: bearing)
            if delta >= -25.0 && delta <= 60.0 {
                cumulativeSweepDeg = max(0.0, cumulativeSweepDeg + delta)
            }
        }
        lastBearingDeg = bearing

        let cooldownElapsed = (fix.timestampMs - lastRoundCompletionMs) >= postManualCooldownMs
        let anchorBearing = startBearingDeg ?? GeoMath.defaultBlackStoneBearingDeg
        let distToAnchorDeg = GeoMath.angularDifferenceDegrees(bearing, anchorBearing)

        let completedBySweep = cumulativeSweepDeg >= 360.0 ||
            (cumulativeSweepDeg >= 335.0 && distToAnchorDeg <= 18.0)

        if completedRounds < 7 && completedBySweep && cooldownElapsed {
            completedRounds += 1
            cumulativeSweepDeg = 0.0
            lastRoundCompletionMs = fix.timestampMs
            currentZone = .blackStoneLine
            events.append(.blackStoneLineReached)
            events.append(.roundCompletedByGps(completedRounds: completedRounds))
        } else if cumulativeSweepDeg > 25.0 {
            currentZone = .general
        }
    }

    private func processLocalMode(fix: LocationFix, prevFix: LocationFix?, events: inout [TawafTrackerEvent]) {
        guard let start = localStartFix else {
            localStartFix = fix
            return
        }

        if let prev = prevFix {
            let step = GeoMath.distanceMeters(
                lat1: prev.latitude, lon1: prev.longitude,
                lat2: fix.latitude, lon2: fix.longitude
            )
            if step < 80.0 {
                localLoopDistanceMeters += step
            }
        }

        let distFromStart = GeoMath.distanceMeters(
            lat1: start.latitude, lon1: start.longitude,
            lat2: fix.latitude, lon2: fix.longitude
        )
        if distFromStart > localMaxDistFromStartMeters {
            localMaxDistFromStartMeters = distFromStart
        }

        let cooldownElapsed = (fix.timestampMs - lastRoundCompletionMs) >= postManualCooldownMs
        let returnRadius = max(12.0, min(22.0, fix.accuracyMeters * 1.2))
        if completedRounds < 7 &&
            cooldownElapsed &&
            localLoopDistanceMeters >= 40.0 &&
            localMaxDistFromStartMeters >= 12.0 &&
            distFromStart <= returnRadius {
            completedRounds += 1
            localLoopDistanceMeters = 0.0
            localMaxDistFromStartMeters = 0.0
            lastRoundCompletionMs = fix.timestampMs
            currentZone = .blackStoneLine
            events.append(.blackStoneLineReached)
            events.append(.roundCompletedByGps(completedRounds: completedRounds))
        } else if distFromStart > returnRadius {
            currentZone = .general
        }
    }

    func snapshot() -> TawafTrackerSnapshot {
        let distToKaaba = lastValidFix.map {
            GeoMath.distanceMeters(
                lat1: GeoMath.kaabaLat, lon1: GeoMath.kaabaLon,
                lat2: $0.latitude, lon2: $0.longitude
            )
        }
        let inMakkah = (distToKaaba ?? .infinity) <= makkahRadiusMeters

        let progress: Double
        if completedRounds >= 7 {
            progress = 1.0
        } else if inMakkah {
            progress = max(0.0, min(1.0, cumulativeSweepDeg / 360.0))
        } else {
            progress = max(0.0, min(0.99, localLoopDistanceMeters / 60.0))
        }

        return TawafTrackerSnapshot(
            completedRounds: completedRounds,
            currentRoundProgress: progress,
            zone: currentZone,
            signalQuality: signalQuality,
            isInMakkahMode: inMakkah,
            distanceToKaabaMeters: distToKaaba,
            currentBearingFromKaabaDeg: inMakkah ? lastBearingDeg : nil
        )
    }
}
