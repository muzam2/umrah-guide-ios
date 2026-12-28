import Foundation

enum CompassYemeniEvent: Equatable {
    case cornerCalibrated(corner: CalibratedCorner)
    case cornerReached(roundNumber: Int, headingDeg: Double)
}

struct CompassYemeniSnapshot: Equatable {
    var currentHeadingDeg: Double? = nil
    var calibratedHeadingDeg: Double? = nil
    var calibratedAtRound: Int? = nil
    var pendingCalibration: Bool = false
    var isYemeniDuaActive: Bool = false
    var hasDepartedOppositeSide: Bool = false
    var angularDistanceToCornerDeg: Double? = nil
    var compassAvailable: Bool = true

    var isCalibrated: Bool { calibratedHeadingDeg != nil }
}

/// Pure-Swift magnetometer / compass-driven Yemeni Corner (Rukn al-Yamani) detector.
///
/// Works 100% indoors and on any floor of Masjid al-Haram without GPS:
/// - Round 1: User taps "Mark Yemeni Corner" -> saves smoothed magnetic compass heading.
/// - Rounds 2–7: Once heading passes the opposite side of the Kaaba (>= 100° away),
///   returning within ±22° of the saved heading for >= 1.2s triggers haptic + local notification + Rabbana atina.
/// - Completing a round immediately clears `isYemeniDuaActive` and resets departure state for the next round.
final class YemeniCornerCompassTracker {
    private let smoothingAlpha: Double
    private let departureThresholdDeg: Double
    private let matchToleranceDeg: Double
    private let resetToleranceDeg: Double
    private let dwellDurationMs: Int64

    private var smoothedSin: Double = 0.0
    private var smoothedCos: Double = 0.0
    private var hasHeading: Bool = false
    private var currentHeadingDeg: Double? = nil
    private var compassAvailable: Bool = true

    private var calibratedCornerValue: CalibratedCorner? = nil
    private var pendingCalibration: Bool = false
    private var isYemeniDuaActive: Bool = false
    private var completedRounds: Int = 0
    private var lastAlertedRound: Int = 0
    private var maxDepartureDeg: Double = 0.0
    private var hasDepartedOppositeSide: Bool = false
    private var dwellStartMs: Int64? = nil

    init(
        smoothingAlpha: Double = 0.75,
        departureThresholdDeg: Double = 100.0,
        matchToleranceDeg: Double = 24.0,
        resetToleranceDeg: Double = 32.0,
        dwellDurationMs: Int64 = 800
    ) {
        self.smoothingAlpha = smoothingAlpha
        self.departureThresholdDeg = departureThresholdDeg
        self.matchToleranceDeg = matchToleranceDeg
        self.resetToleranceDeg = resetToleranceDeg
        self.dwellDurationMs = dwellDurationMs
    }

    func setCompassAvailable(_ available: Bool) {
        compassAvailable = available
    }

    func restoreState(completedRounds: Int, corner: CalibratedCorner?) {
        self.completedRounds = max(0, min(7, completedRounds))
        if let corner, corner.headingDeg != nil {
            self.calibratedCornerValue = corner
        } else {
            self.calibratedCornerValue = nil
        }
        self.pendingCalibration = false
        self.isYemeniDuaActive = false
        self.lastAlertedRound = (self.calibratedCornerValue != nil && self.completedRounds == 0) ? 1 : 0
        self.maxDepartureDeg = 0.0
        self.hasDepartedOppositeSide = false
        self.dwellStartMs = nil
    }

    func reset() {
        completedRounds = 0
        calibratedCornerValue = nil
        pendingCalibration = false
        isYemeniDuaActive = false
        lastAlertedRound = 0
        maxDepartureDeg = 0.0
        hasDepartedOppositeSide = false
        dwellStartMs = nil
    }

    func calibrate(nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) -> CompassYemeniEvent? {
        guard let heading = currentHeadingDeg else {
            pendingCalibration = true
            isYemeniDuaActive = true
            return nil
        }
        return applyCalibration(headingDeg: heading, nowMs: nowMs)
    }

    func triggerManuallyForCurrentRound() {
        guard completedRounds < 7 else { return }
        let activeRound = min(completedRounds + 1, 7)
        lastAlertedRound = activeRound
        isYemeniDuaActive = true
        dwellStartMs = nil
    }

    func clearCalibration() {
        calibratedCornerValue = nil
        pendingCalibration = false
        isYemeniDuaActive = false
        lastAlertedRound = 0
        maxDepartureDeg = 0.0
        hasDepartedOppositeSide = false
        dwellStartMs = nil
    }

    func onRoundCountChanged(_ newCompletedRounds: Int) {
        completedRounds = max(0, min(7, newCompletedRounds))
        isYemeniDuaActive = false
        pendingCalibration = false
        maxDepartureDeg = 0.0
        hasDepartedOppositeSide = false
        dwellStartMs = nil
    }

    func onHeadingUpdate(_ rawHeadingDeg: Double, timestampMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) -> [CompassYemeniEvent] {
        var events: [CompassYemeniEvent] = []
        let normalized = GeoMath.normalizeDegrees(rawHeadingDeg)
        let rad = GeoMath.toRadians(normalized)

        if !hasHeading {
            smoothedSin = sin(rad)
            smoothedCos = cos(rad)
            hasHeading = true
        } else {
            smoothedSin = smoothingAlpha * sin(rad) + (1.0 - smoothingAlpha) * smoothedSin
            smoothedCos = smoothingAlpha * cos(rad) + (1.0 - smoothingAlpha) * smoothedCos
        }

        let smoothed = GeoMath.normalizeDegrees(GeoMath.toDegrees(atan2(smoothedSin, smoothedCos)))
        currentHeadingDeg = smoothed

        if pendingCalibration {
            pendingCalibration = false
            events.append(applyCalibration(headingDeg: smoothed, nowMs: timestampMs))
            return events
        }

        guard let cal = calibratedCornerValue,
              let targetHeading = cal.headingDeg,
              completedRounds < 7 else {
            return events
        }

        let activeRound = min(completedRounds + 1, 7)
        if activeRound <= cal.calibratedAtRound || lastAlertedRound >= activeRound {
            return events
        }

        let diff = GeoMath.angularDifferenceDegrees(smoothed, targetHeading)
        maxDepartureDeg = max(maxDepartureDeg, diff)
        if maxDepartureDeg >= departureThresholdDeg {
            hasDepartedOppositeSide = true
        }

        if hasDepartedOppositeSide {
            if diff <= matchToleranceDeg {
                if let start = dwellStartMs {
                    if (timestampMs - start) >= dwellDurationMs {
                        lastAlertedRound = activeRound
                        isYemeniDuaActive = true
                        dwellStartMs = nil
                        events.append(.cornerReached(roundNumber: activeRound, headingDeg: smoothed))
                    }
                } else {
                    dwellStartMs = timestampMs
                    if dwellDurationMs <= 0 {
                        lastAlertedRound = activeRound
                        isYemeniDuaActive = true
                        dwellStartMs = nil
                        events.append(.cornerReached(roundNumber: activeRound, headingDeg: smoothed))
                    }
                }
            } else if diff > resetToleranceDeg {
                dwellStartMs = nil
            }
        }

        return events
    }

    func checkPendingDwell(nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) -> CompassYemeniEvent? {
        guard let start = dwellStartMs,
              let cal = calibratedCornerValue,
              let cur = currentHeadingDeg,
              completedRounds < 7 else { return nil }
        let activeRound = min(completedRounds + 1, 7)
        guard activeRound > cal.calibratedAtRound, lastAlertedRound < activeRound, hasDepartedOppositeSide else {
            return nil
        }
        guard (nowMs - start) >= dwellDurationMs else { return nil }
        lastAlertedRound = activeRound
        isYemeniDuaActive = true
        dwellStartMs = nil
        return .cornerReached(roundNumber: activeRound, headingDeg: cur)
    }

    var isDwellPending: Bool { dwellStartMs != nil }

    private func applyCalibration(headingDeg: Double, nowMs: Int64) -> CompassYemeniEvent {
        let activeRound = min(completedRounds + 1, 7)
        let corner = CalibratedCorner(
            headingDeg: headingDeg,
            calibratedAtRound: activeRound,
            calibratedTimestampMs: nowMs
        )
        calibratedCornerValue = corner
        lastAlertedRound = activeRound
        isYemeniDuaActive = true
        maxDepartureDeg = 0.0
        hasDepartedOppositeSide = false
        dwellStartMs = nil
        return .cornerCalibrated(corner: corner)
    }

    func calibratedCorner() -> CalibratedCorner? { calibratedCornerValue }

    func snapshot() -> CompassYemeniSnapshot {
        let target = calibratedCornerValue?.headingDeg
        let angularDist: Double?
        if let cur = currentHeadingDeg, let tgt = target {
            angularDist = GeoMath.angularDifferenceDegrees(cur, tgt)
        } else {
            angularDist = nil
        }

        return CompassYemeniSnapshot(
            currentHeadingDeg: currentHeadingDeg,
            calibratedHeadingDeg: target,
            calibratedAtRound: calibratedCornerValue?.calibratedAtRound,
            pendingCalibration: pendingCalibration,
            isYemeniDuaActive: isYemeniDuaActive && completedRounds < 7,
            hasDepartedOppositeSide: hasDepartedOppositeSide,
            angularDistanceToCornerDeg: angularDist,
            compassAvailable: compassAvailable
        )
    }

    static func cardinalLabel(_ headingDeg: Double) -> String {
        let dirs = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        let idx = Int(((GeoMath.normalizeDegrees(headingDeg) + 22.5) / 45.0).rounded(.down)) % 8
        return dirs[idx]
    }
}
