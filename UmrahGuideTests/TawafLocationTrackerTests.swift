import XCTest
@testable import UmrahGuide

final class TawafLocationTrackerTests: XCTestCase {

    func testMakkahModeCountsAllSevenRounds() {
        let tracker = TawafLocationTracker()
        tracker.setTrackingEnabled(true)

        var timeMs: Int64 = 100_000
        var gpsCompletions = 0

        for _ in 0..<7 {
            for step in 0..<24 {
                let fix = UmrahSimulator.tawafPointAtSweep(
                    antiClockwiseSweepDeg: Double(step) * 15.0,
                    radiusMeters: 30.0,
                    timestampMs: timeMs
                )
                let events = tracker.onLocationUpdate(fix)
                gpsCompletions += events.filter {
                    if case .roundCompletedByGps = $0 { return true }
                    return false
                }.count
                timeMs += 2500
            }
        }
        let finalFix = UmrahSimulator.tawafPointAtSweep(antiClockwiseSweepDeg: 0.0, radiusMeters: 30.0, timestampMs: timeMs)
        gpsCompletions += tracker.onLocationUpdate(finalFix).filter {
            if case .roundCompletedByGps = $0 { return true }
            return false
        }.count

        XCTAssertEqual(tracker.snapshot().completedRounds, 7)
        XCTAssertEqual(gpsCompletions, 7)
        XCTAssertTrue(tracker.snapshot().isComplete)
        XCTAssertFalse(tracker.snapshot().isYemeniDuaActive)
    }

    func testYemeniCalibrationOnRound1RemindsOnRounds2Through7UnderCrowdShiftAndStopsEachRound() {
        let tracker = TawafLocationTracker()
        tracker.setTrackingEnabled(true)

        var timeMs: Int64 = 100_000
        var remindedRounds: [Int] = []

        for round in 1...7 {
            let radius = 25.0 + Double(round - 1) * 3.5
            for step in 0..<24 {
                let angle = Double(step) * 15.0
                let fix = UmrahSimulator.tawafPointAtSweep(
                    antiClockwiseSweepDeg: angle,
                    radiusMeters: radius,
                    timestampMs: timeMs
                )
                let events = tracker.onLocationUpdate(fix)

                if round == 1 && angle == 270.0 {
                    let cal = tracker.calibrateYemeniCorner(nowMs: timeMs)
                    XCTAssertNotNil(cal)
                    XCTAssertTrue(tracker.snapshot().isYemeniDuaActive)
                }

                for event in events {
                    if case let .yemeniCornerApproaching(currentRound, _) = event {
                        remindedRounds.append(currentRound)
                        XCTAssertTrue(tracker.snapshot().isYemeniDuaActive)
                    }
                    if case .roundCompletedByGps = event {
                        XCTAssertFalse(tracker.snapshot().isYemeniDuaActive, "Yemeni dua must stop once round completes")
                    }
                }
                timeMs += 2500
            }
        }

        XCTAssertEqual(remindedRounds, [2, 3, 4, 5, 6, 7])
    }

    func testManualButtonCompletionStopsYemeniDuaAndPreventsDuplicateGpsCount() {
        let tracker = TawafLocationTracker()
        tracker.setTrackingEnabled(true)

        var timeMs: Int64 = 100_000
        for step in 0...22 {
            let angle = Double(step) * 15.0
            let fix = UmrahSimulator.tawafPointAtSweep(antiClockwiseSweepDeg: angle, timestampMs: timeMs)
            _ = tracker.onLocationUpdate(fix)
            if angle == 270.0 {
                _ = tracker.calibrateYemeniCorner(nowMs: timeMs)
            }
            timeMs += 2500
        }
        XCTAssertEqual(tracker.snapshot().completedRounds, 0)
        XCTAssertTrue(tracker.snapshot().isYemeniDuaActive)

        tracker.onManualRoundSet(1, nowMs: timeMs)
        XCTAssertEqual(tracker.snapshot().completedRounds, 1)
        XCTAssertFalse(tracker.snapshot().isYemeniDuaActive)

        timeMs += 2500
        let e1 = tracker.onLocationUpdate(UmrahSimulator.tawafPointAtSweep(antiClockwiseSweepDeg: 345.0, timestampMs: timeMs))
        timeMs += 2500
        let e2 = tracker.onLocationUpdate(UmrahSimulator.tawafPointAtSweep(antiClockwiseSweepDeg: 0.0, timestampMs: timeMs))

        XCTAssertTrue(e1.allSatisfy { if case .roundCompletedByGps = $0 { return false }; return true })
        XCTAssertTrue(e2.allSatisfy { if case .roundCompletedByGps = $0 { return false }; return true })
        XCTAssertEqual(tracker.snapshot().completedRounds, 1)
        XCTAssertFalse(tracker.snapshot().isYemeniDuaActive)
    }

    func testDeferredCalibrationLocksOnNextFix() {
        let tracker = TawafLocationTracker()
        tracker.setTrackingEnabled(true)

        let immediate = tracker.calibrateYemeniCorner(nowMs: 1000)
        XCTAssertNil(immediate)
        XCTAssertTrue(tracker.snapshot().pendingYemeniCalibration)
        XCTAssertTrue(tracker.snapshot().isYemeniDuaActive)

        let fix = UmrahSimulator.tawafPointAtSweep(antiClockwiseSweepDeg: 270.0, timestampMs: 3000)
        let events = tracker.onLocationUpdate(fix)
        XCTAssertTrue(events.contains {
            if case .yemeniCornerCalibrated = $0 { return true }
            return false
        })
        XCTAssertFalse(tracker.snapshot().pendingYemeniCalibration)
        XCTAssertNotNil(tracker.snapshot().calibratedYemeniCorner)
    }

    func testIgnoresJitterAndPoorAccuracy() {
        let tracker = TawafLocationTracker()
        tracker.setTrackingEnabled(true)

        let badFix = LocationFix(latitude: GeoMath.kaabaLat + 0.0003, longitude: GeoMath.kaabaLon, accuracyMeters: 80.0, timestampMs: 1000)
        _ = tracker.onLocationUpdate(badFix)
        XCTAssertEqual(tracker.snapshot().completedRounds, 0)

        var t: Int64 = 5000
        for a in [0.0, 5.0, 355.0, 8.0, 352.0, 0.0, 10.0, 350.0, 0.0] {
            let events = tracker.onLocationUpdate(UmrahSimulator.tawafPointAtSweep(antiClockwiseSweepDeg: a, timestampMs: t))
            XCTAssertTrue(events.allSatisfy { if case .roundCompletedByGps = $0 { return false }; return true })
            t += 3000
        }
        XCTAssertEqual(tracker.snapshot().completedRounds, 0)
    }

    func testLocalPracticeModeCountsRoundsAndYemeniRemindersOutsideMakkah() {
        let tracker = TawafLocationTracker()
        tracker.setTrackingEnabled(true)

        let centerLat = 51.5074
        let centerLon = -0.1278
        let radius = 20.0
        var timeMs: Int64 = 100_000
        var remindedRounds: [Int] = []

        for round in 1...3 {
            for step in 0..<16 {
                let bearing = GeoMath.normalizeDegrees(90.0 - Double(step) * 22.5)
                let (lat, lon) = GeoMath.destinationPoint(lat: centerLat, lon: centerLon, bearingDeg: bearing, distanceMeters: radius)
                let events = tracker.onLocationUpdate(LocationFix(latitude: lat, longitude: lon, accuracyMeters: 4.0, timestampMs: timeMs))
                if round == 1 && step == 12 {
                    _ = tracker.calibrateYemeniCorner(nowMs: timeMs)
                }
                for ev in events {
                    if case let .yemeniCornerApproaching(r, _) = ev {
                        remindedRounds.append(r)
                    }
                }
                timeMs += 3000
            }
        }
        let (endLat, endLon) = GeoMath.destinationPoint(lat: centerLat, lon: centerLon, bearingDeg: 90.0, distanceMeters: radius)
        _ = tracker.onLocationUpdate(LocationFix(latitude: endLat, longitude: endLon, accuracyMeters: 4.0, timestampMs: timeMs))

        XCTAssertEqual(tracker.snapshot().completedRounds, 3)
        XCTAssertEqual(remindedRounds, [2, 3])
    }
}
