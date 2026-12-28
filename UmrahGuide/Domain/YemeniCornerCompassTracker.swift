import Foundation

enum CompassYemeniEvent: Equatable {
    case cornerCalibrated(corner: CalibratedCorner)
    case cornerReached(roundNumber: Int, headingDeg: Double)
    case roundCompletedByCompass(completedRounds: Int)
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
    // Magnetometer backup rounds counter state
    var autoCountRoundsEnabled: Bool = true
    var compassRoundProgress: Double = 0.0
    var compassSweepDegrees: Int = 0
    var visitedSidesCount: Int = 0

    var isCalibrated: Bool { calibratedHeadingDeg != nil }
}

/// Pure-Swift magnetometer / compass Tawaf engine providing TWO GPS-free capabilities:
///
/// 1. **Yemeni Corner (Rukn al-Yamani) Calibration & Notification:**
///    - Round 1: User taps "Mark Yemeni Corner" -> saves smoothed magnetic compass heading.
///    - Rounds 2–7: Once heading departs >= 100° (opposite/Hatim side), returning within ±24°
///      of the saved heading for >= 0.8s fires haptic + local notification + Rabbana atina.
///
/// 2. **Backup Magnetometer Rounds Counter:**
///    - Walking one full anti-clockwise circuit around the Kaaba rotates your compass heading
///      through all 4 quadrants (360° anti-clockwise).
///    - When Yemeni Corner is calibrated, anchors the Black Stone finish heading 90° anti-clockwise
///      past the Yemeni wall so Yemeni Corner always alerts first and the round completes at the Black Stone.
///    - Guards against fast spins/fidgeting with a minimum round duration (10s) and post-manual cooldown.
final class YemeniCornerCompassTracker {
    private let smoothingAlpha: Double
    private let departureThresholdDeg: Double
    private let matchToleranceDeg: Double
    private let resetToleranceDeg: Double
    private let dwellDurationMs: Int64
    private let minRoundDurationMs: Int64
    private let postManualCooldownMs: Int64

    private var smoothedSin: Double = 0.0
    private var smoothedCos: Double = 0.0
    private var hasHeading: Bool = false
    private var currentHeadingDeg: Double? = nil
    private var compassAvailable: Bool = true

    // Yemeni Corner state
    private var calibratedCornerValue: CalibratedCorner? = nil
    private var pendingCalibration: Bool = false
    private var isYemeniDuaActive: Bool = false
    private var completedRounds: Int = 0
    private var lastAlertedRound: Int = 0
    private var maxDepartureDeg: Double = 0.0
    private var hasDepartedOppositeSide: Bool = false
    private var dwellStartMs: Int64? = nil

    // Magnetometer backup rounds counter state
    private var autoCountRoundsEnabled: Bool = true
    private var roundStartHeadingDeg: Double? = nil
    private var prevSmoothedHeadingDeg: Double? = nil
    private var cumulativeAntiClockwiseSweepDeg: Double = 0.0
    private var visitedQuadrants: Set<Int> = []
    private var roundStartMs: Int64 = 0
    private var lastRoundCompletionMs: Int64 = 0

    init(
        smoothingAlpha: Double = 0.75,
        departureThresholdDeg: Double = 100.0,
        matchToleranceDeg: Double = 24.0,
        resetToleranceDeg: Double = 32.0,
        dwellDurationMs: Int64 = 800,
        minRoundDurationMs: Int64 = 10_000,
        postManualCooldownMs: Int64 = 10_000
    ) {
        self.smoothingAlpha = smoothingAlpha
        self.departureThresholdDeg = departureThresholdDeg
        self.matchToleranceDeg = matchToleranceDeg
        self.resetToleranceDeg = resetToleranceDeg
        self.dwellDurationMs = dwellDurationMs
        self.minRoundDurationMs = minRoundDurationMs
        self.postManualCooldownMs = postManualCooldownMs
    }

    func setCompassAvailable(_ available: Bool) {
        compassAvailable = available
    }

    func setAutoCountRoundsEnabled(_ enabled: Bool) {
        autoCountRoundsEnabled = enabled
    }

    func restoreState(completedRounds: Int, corner: CalibratedCorner?, autoCountEnabled: Bool = true) {
        self.completedRounds = max(0, min(7, completedRounds))
        if let corner, corner.headingDeg != nil {
            self.calibratedCornerValue = corner
        } else {
            self.calibratedCornerValue = nil
        }
        self.autoCountRoundsEnabled = autoCountEnabled
        self.pendingCalibration = false
        self.isYemeniDuaActive = false
        self.lastAlertedRound = (self.calibratedCornerValue != nil && self.completedRounds == 0) ? 1 : 0
        self.maxDepartureDeg = 0.0
        self.hasDepartedOppositeSide = false
        self.dwellStartMs = nil
        resetCompassRoundProgress(nowMs: 0)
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
        resetCompassRoundProgress(nowMs: 0)
    }

    func markRoundStartHeading(nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) {
        resetCompassRoundProgress(nowMs: nowMs)
        if let h = currentHeadingDeg {
            roundStartHeadingDeg = h
            visitedQuadrants.insert(0)
        }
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

    func onRoundCountChanged(_ newCompletedRounds: Int, nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) {
        completedRounds = max(0, min(7, newCompletedRounds))
        isYemeniDuaActive = false
        pendingCalibration = false
        maxDepartureDeg = 0.0
        hasDepartedOppositeSide = false
        dwellStartMs = nil
        lastRoundCompletionMs = nowMs
        resetCompassRoundProgress(nowMs: nowMs)
        let anchorHeading = calibratedCornerValue?.headingDeg.map {
            GeoMath.normalizeDegrees($0 - 90.0)
        } ?? currentHeadingDeg
        if let h = anchorHeading {
            roundStartHeadingDeg = h
            visitedQuadrants.insert(0)
        }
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
        let prevSmoothed = prevSmoothedHeadingDeg
        currentHeadingDeg = smoothed
        prevSmoothedHeadingDeg = smoothed

        if pendingCalibration {
            pendingCalibration = false
            events.append(applyCalibration(headingDeg: smoothed, nowMs: timestampMs))
            return events
        }

        // 1. Update Magnetometer Backup Rounds Counter (4-quadrant 360° anti-clockwise sweep)
        if completedRounds < 7 {
            if roundStartHeadingDeg == nil {
                roundStartHeadingDeg = calibratedCornerValue?.headingDeg.map {
                    GeoMath.normalizeDegrees($0 - 90.0)
                } ?? smoothed
                roundStartMs = timestampMs
                visitedQuadrants.removeAll()
                visitedQuadrants.insert(0)
            } else if let startH = roundStartHeadingDeg {
                let acwOffset = GeoMath.normalizeDegrees(startH - smoothed)
                let quadrant = max(0, min(3, Int(acwOffset / 90.0)))

                if let prev = prevSmoothed {
                    let prevAcwOffset = GeoMath.normalizeDegrees(startH - prev)
                    let initialEntryFromYemeni = prevAcwOffset >= 210.0 && acwOffset < 60.0 && visitedQuadrants.count <= 1
                    let delta = GeoMath.antiClockwiseDeltaDegrees(prevBearing: prev, newBearing: smoothed)
                    if !initialEntryFromYemeni && delta >= -35.0 && delta <= 115.0 {
                        cumulativeAntiClockwiseSweepDeg = max(0.0, cumulativeAntiClockwiseSweepDeg + delta)
                    }
                }

                if quadrant != 3 || visitedQuadrants.contains(1) || visitedQuadrants.contains(2) {
                    visitedQuadrants.insert(quadrant)
                }

                let durationOk = (timestampMs - roundStartMs) >= minRoundDurationMs
                let cooldownOk = (timestampMs - lastRoundCompletionMs) >= postManualCooldownMs
                let nearStartHeading = GeoMath.angularDifferenceDegrees(smoothed, startH) <= 35.0
                let completedFullCircuit = visitedQuadrants.count == 4 &&
                    cumulativeAntiClockwiseSweepDeg >= 315.0 &&
                    nearStartHeading

                if autoCountRoundsEnabled && completedFullCircuit && durationOk && cooldownOk {
                    completedRounds += 1
                    isYemeniDuaActive = false
                    maxDepartureDeg = 0.0
                    hasDepartedOppositeSide = false
                    dwellStartMs = nil
                    lastRoundCompletionMs = timestampMs
                    resetCompassRoundProgress(nowMs: timestampMs)
                    roundStartHeadingDeg = calibratedCornerValue?.headingDeg.map {
                        GeoMath.normalizeDegrees($0 - 90.0)
                    } ?? smoothed
                    visitedQuadrants.insert(0)
                    events.append(.roundCompletedByCompass(completedRounds: completedRounds))
                    return events
                }
            }
        }

        // 2. Check Yemeni Corner (Rukn al-Yamani) heading match on Rounds 2..7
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

    private func resetCompassRoundProgress(nowMs: Int64) {
        roundStartHeadingDeg = nil
        cumulativeAntiClockwiseSweepDeg = 0.0
        visitedQuadrants.removeAll()
        roundStartMs = nowMs
    }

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

        let progress = completedRounds >= 7
            ? 1.0
            : max(0.0, min(1.0, cumulativeAntiClockwiseSweepDeg / 360.0))

        return CompassYemeniSnapshot(
            currentHeadingDeg: currentHeadingDeg,
            calibratedHeadingDeg: target,
            calibratedAtRound: calibratedCornerValue?.calibratedAtRound,
            pendingCalibration: pendingCalibration,
            isYemeniDuaActive: isYemeniDuaActive && completedRounds < 7,
            hasDepartedOppositeSide: hasDepartedOppositeSide,
            angularDistanceToCornerDeg: angularDist,
            compassAvailable: compassAvailable,
            autoCountRoundsEnabled: autoCountRoundsEnabled,
            compassRoundProgress: progress,
            compassSweepDegrees: max(0, min(360, Int(cumulativeAntiClockwiseSweepDeg.rounded()))),
            visitedSidesCount: visitedQuadrants.count
        )
    }

    static func cardinalLabel(_ headingDeg: Double) -> String {
        let dirs = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        let idx = Int(((GeoMath.normalizeDegrees(headingDeg) + 22.5) / 45.0).rounded(.down)) % 8
        return dirs[idx]
    }
}
