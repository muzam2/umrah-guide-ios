import Foundation

enum TawafTrackerEvent: Equatable {
    case roundCompletedByGps(completedRounds: Int)
    case yemeniCornerApproaching(currentRound: Int, distanceMeters: Double?)
    case yemeniCornerCalibrated(corner: CalibratedCorner)
    case blackStoneLineReached
}

struct TawafTrackerSnapshot: Equatable {
    var completedRounds: Int = 0
    var currentRoundProgress: Double = 0.0
    var zone: TawafZone = .general
    var signalQuality: GpsSignalQuality = .off
    var isInMakkahMode: Bool = false
    var calibratedYemeniCorner: CalibratedCorner? = nil
    var pendingYemeniCalibration: Bool = false
    var yemeniAlertActiveThisRound: Bool = false
    var distanceToYemeniMeters: Double? = nil
    var distanceToKaabaMeters: Double? = nil
    var currentBearingFromKaabaDeg: Double? = nil

    var activeRoundNumber: Int { min(completedRounds + 1, 7) }
    var isComplete: Bool { completedRounds >= 7 }
    var isYemeniDuaActive: Bool {
        !isComplete && (yemeniAlertActiveThisRound || zone == .yemeniCornerToBlackStone)
    }
}

/// Pure-Swift GPS Tawaf round counter and Yemeni Corner (Rukn al-Yamani) calibration engine.
///
/// Dual-mode architecture:
/// 1. Makkah Kaaba Mode (within 500m of the Kaaba): tracks continuous anti-clockwise angular sweep
///    and records both GPS position + bearing for Yemeni Corner calibration.
/// 2. Local Practice Mode (>500m from the Kaaba): tracks practice loop distance + start-point return
///    and triggers Yemeni Corner alerts by GPS proximity.
///
/// Completing a round (either via button or GPS) immediately clears `isYemeniDuaActive`.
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

    // Local practice mode state
    private var localStartFix: LocationFix?
    private var localLoopDistanceMeters: Double = 0.0
    private var localMaxDistFromStartMeters: Double = 0.0
    private var localMaxDistFromYemeniSinceCalOrAlert: Double = 0.0

    // Yemeni Corner calibration state
    private var calibratedYemeni: CalibratedCorner?
    private var pendingYemeniCalibration: Bool = false
    private var lastYemeniAlertRound: Int = 0
    private var yemeniAlertActiveThisRound: Bool = false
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

    func restoreState(completedRounds: Int, calibratedYemeni: CalibratedCorner?) {
        self.completedRounds = max(0, min(7, completedRounds))
        self.calibratedYemeni = calibratedYemeni
        self.lastYemeniAlertRound = (calibratedYemeni != nil && self.completedRounds == 0) ? 1 : 0
        self.yemeniAlertActiveThisRound = false
        self.pendingYemeniCalibration = false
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
        localMaxDistFromYemeniSinceCalOrAlert = 0.0
        calibratedYemeni = nil
        pendingYemeniCalibration = false
        lastYemeniAlertRound = 0
        yemeniAlertActiveThisRound = false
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

    /// Marks the Yemeni Corner on Round 1 (or re-calibrates). Immediately activates the
    /// Rabbana atina dua until the round completes, and locks coordinates when GPS is ready.
    func calibrateYemeniCorner(nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) -> TawafTrackerEvent? {
        guard let fix = lastValidFix else {
            pendingYemeniCalibration = true
            yemeniAlertActiveThisRound = true
            currentZone = .yemeniCornerToBlackStone
            return nil
        }
        return applyYemeniCalibration(fix: fix, nowMs: nowMs)
    }

    func clearYemeniCalibration() {
        calibratedYemeni = nil
        pendingYemeniCalibration = false
        lastYemeniAlertRound = 0
        yemeniAlertActiveThisRound = false
        if currentZone == .yemeniCornerToBlackStone {
            currentZone = .general
        }
    }

    /// Quiet manual button trigger on Rounds 2–7 in case indoor GPS dips.
    func triggerYemeniCornerForCurrentRound() {
        guard completedRounds < 7 else { return }
        let activeRound = min(completedRounds + 1, 7)
        lastYemeniAlertRound = activeRound
        yemeniAlertActiveThisRound = true
        currentZone = .yemeniCornerToBlackStone
    }

    /// Synchronizes state on button tap: immediately stops Yemeni Corner dua and applies GPS cooldown.
    func onManualRoundSet(_ newCompletedRounds: Int, nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) {
        let clamped = max(0, min(7, newCompletedRounds))
        guard clamped != completedRounds else { return }
        completedRounds = clamped
        cumulativeSweepDeg = 0.0
        localLoopDistanceMeters = 0.0
        localMaxDistFromStartMeters = 0.0
        lastRoundCompletionMs = nowMs
        // Immediately stop Yemeni Corner dua once the round completes
        yemeniAlertActiveThisRound = false
        pendingYemeniCalibration = false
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

        if pendingYemeniCalibration {
            pendingYemeniCalibration = false
            events.append(applyYemeniCalibration(fix: fix, nowMs: fix.timestampMs))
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

        let activeRound = min(completedRounds + 1, 7)

        // Check Yemeni Corner reminder on rounds AFTER calibration (e.g., Rounds 2..7)
        if let cal = calibratedYemeni,
           completedRounds < 7,
           activeRound > cal.calibratedAtRound,
           lastYemeniAlertRound < activeRound {
            let distToCorner = GeoMath.distanceMeters(
                lat1: cal.latitude, lon1: cal.longitude,
                lat2: fix.latitude, lon2: fix.longitude
            )
            let triggerRadius = max(12.0, min(25.0, fix.accuracyMeters * 1.2))
            let angularMatch: Bool
            if let calBearing = cal.bearingFromKaabaDeg {
                angularMatch = GeoMath.angularDifferenceDegrees(bearing, calBearing) <= 15.0 && cumulativeSweepDeg >= 160.0
            } else {
                angularMatch = false
            }
            let proximityMatch = distToCorner <= triggerRadius && cumulativeSweepDeg >= 160.0

            if angularMatch || proximityMatch {
                lastYemeniAlertRound = activeRound
                yemeniAlertActiveThisRound = true
                currentZone = .yemeniCornerToBlackStone
                events.append(.yemeniCornerApproaching(currentRound: activeRound, distanceMeters: distToCorner))
            }
        }

        let cooldownElapsed = (fix.timestampMs - lastRoundCompletionMs) >= postManualCooldownMs
        let anchorBearing = startBearingDeg ?? GeoMath.defaultBlackStoneBearingDeg
        let distToAnchorDeg = GeoMath.angularDifferenceDegrees(bearing, anchorBearing)

        let completedBySweep = cumulativeSweepDeg >= 360.0 ||
            (cumulativeSweepDeg >= 335.0 && distToAnchorDeg <= 18.0)

        if completedRounds < 7 && completedBySweep && cooldownElapsed {
            completedRounds += 1
            cumulativeSweepDeg = 0.0
            lastRoundCompletionMs = fix.timestampMs
            // Stop Yemeni Corner dua immediately upon completing the round
            yemeniAlertActiveThisRound = false
            currentZone = .blackStoneLine
            events.append(.blackStoneLineReached)
            events.append(.roundCompletedByGps(completedRounds: completedRounds))
        } else if !yemeniAlertActiveThisRound && cumulativeSweepDeg > 25.0 {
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

        let activeRound = min(completedRounds + 1, 7)

        if let cal = calibratedYemeni, completedRounds < 7 {
            let distToCorner = GeoMath.distanceMeters(
                lat1: cal.latitude, lon1: cal.longitude,
                lat2: fix.latitude, lon2: fix.longitude
            )
            if distToCorner > localMaxDistFromYemeniSinceCalOrAlert {
                localMaxDistFromYemeniSinceCalOrAlert = distToCorner
            }
            let triggerRadius = max(12.0, min(22.0, fix.accuracyMeters * 1.2))
            if activeRound > cal.calibratedAtRound &&
                lastYemeniAlertRound < activeRound &&
                localMaxDistFromYemeniSinceCalOrAlert >= 15.0 &&
                distToCorner <= triggerRadius {
                lastYemeniAlertRound = activeRound
                yemeniAlertActiveThisRound = true
                localMaxDistFromYemeniSinceCalOrAlert = 0.0
                currentZone = .yemeniCornerToBlackStone
                events.append(.yemeniCornerApproaching(currentRound: activeRound, distanceMeters: distToCorner))
            }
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
            yemeniAlertActiveThisRound = false
            currentZone = .blackStoneLine
            events.append(.blackStoneLineReached)
            events.append(.roundCompletedByGps(completedRounds: completedRounds))
        } else if !yemeniAlertActiveThisRound && distFromStart > returnRadius {
            currentZone = .general
        }
    }

    private func applyYemeniCalibration(fix: LocationFix, nowMs: Int64) -> TawafTrackerEvent {
        let distToKaaba = GeoMath.distanceMeters(
            lat1: GeoMath.kaabaLat, lon1: GeoMath.kaabaLon,
            lat2: fix.latitude, lon2: fix.longitude
        )
        let inMakkah = distToKaaba <= makkahRadiusMeters
        let bearing = inMakkah ? GeoMath.bearingDegrees(
            lat1: GeoMath.kaabaLat, lon1: GeoMath.kaabaLon,
            lat2: fix.latitude, lon2: fix.longitude
        ) : nil

        let activeRound = min(completedRounds + 1, 7)
        let corner = CalibratedCorner(
            latitude: fix.latitude,
            longitude: fix.longitude,
            bearingFromKaabaDeg: bearing,
            distanceFromKaabaMeters: inMakkah ? distToKaaba : nil,
            calibratedAtRound: activeRound,
            calibratedTimestampMs: nowMs
        )
        calibratedYemeni = corner
        lastYemeniAlertRound = activeRound
        yemeniAlertActiveThisRound = true
        localMaxDistFromYemeniSinceCalOrAlert = 0.0
        currentZone = .yemeniCornerToBlackStone
        return .yemeniCornerCalibrated(corner: corner)
    }

    func snapshot() -> TawafTrackerSnapshot {
        let distToKaaba = lastValidFix.map {
            GeoMath.distanceMeters(
                lat1: GeoMath.kaabaLat, lon1: GeoMath.kaabaLon,
                lat2: $0.latitude, lon2: $0.longitude
            )
        }
        let inMakkah = (distToKaaba ?? .infinity) <= makkahRadiusMeters
        let distToYemeni: Double?
        if let fix = lastValidFix, let cal = calibratedYemeni {
            distToYemeni = GeoMath.distanceMeters(
                lat1: cal.latitude, lon1: cal.longitude,
                lat2: fix.latitude, lon2: fix.longitude
            )
        } else {
            distToYemeni = nil
        }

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
            calibratedYemeniCorner: calibratedYemeni,
            pendingYemeniCalibration: pendingYemeniCalibration,
            yemeniAlertActiveThisRound: yemeniAlertActiveThisRound,
            distanceToYemeniMeters: distToYemeni,
            distanceToKaabaMeters: distToKaaba,
            currentBearingFromKaabaDeg: inMakkah ? lastBearingDeg : nil
        )
    }
}
