import XCTest
@testable import UmrahGuide

final class YemeniCornerCompassTrackerTests: XCTestCase {

    func testMagnetometerCalibrationOnRound1NotifiesOnRounds2Through7WithoutGps() {
        let tracker = YemeniCornerCompassTracker(dwellDurationMs: 800)
        var t: Int64 = 10_000

        // Round 1: facing ~45° NE at Yemeni Corner
        _ = tracker.onHeadingUpdate(45.0, timestampMs: t)
        let cal = tracker.calibrate(nowMs: t)
        XCTAssertNotNil(cal)
        XCTAssertTrue(tracker.snapshot().isYemeniDuaActive)

        var notifiedRounds: [Int] = []

        for round in 2...7 {
            tracker.onRoundCountChanged(round - 1)
            XCTAssertFalse(tracker.snapshot().isYemeniDuaActive)
            XCTAssertFalse(tracker.snapshot().hasDepartedOppositeSide)

            for heading in [315.0, 270.0, 225.0, 225.0, 180.0, 135.0, 135.0] {
                t += 1500
                XCTAssertTrue(tracker.onHeadingUpdate(heading, timestampMs: t).isEmpty)
            }
            XCTAssertTrue(tracker.snapshot().hasDepartedOppositeSide)

            t += 500; _ = tracker.onHeadingUpdate(50.0, timestampMs: t)
            t += 500; _ = tracker.onHeadingUpdate(46.0, timestampMs: t)
            t += 600
            let evs = tracker.onHeadingUpdate(44.0, timestampMs: t)
            let reached = evs.compactMap { ev -> Int? in
                if case let .cornerReached(r, _) = ev { return r }
                return nil
            }
            XCTAssertEqual(reached, [round])
            XCTAssertTrue(tracker.snapshot().isYemeniDuaActive)
            notifiedRounds.append(round)

            // Duplicate check on same round
            t += 1500
            XCTAssertTrue(tracker.onHeadingUpdate(45.0, timestampMs: t).isEmpty)
        }

        XCTAssertEqual(notifiedRounds, [2, 3, 4, 5, 6, 7])
        tracker.onRoundCountChanged(7)
        XCTAssertFalse(tracker.snapshot().isYemeniDuaActive)
    }

    func testSteadyHoldTriggersViaCheckPendingDwellEvenWithNoNewSamples() {
        let tracker = YemeniCornerCompassTracker(dwellDurationMs: 800)
        var t: Int64 = 10_000

        _ = tracker.onHeadingUpdate(45.0, timestampMs: t)
        _ = tracker.calibrate(nowMs: t)
        tracker.onRoundCountChanged(1)

        // Pass opposite side
        t += 1000; _ = tracker.onHeadingUpdate(225.0, timestampMs: t)
        t += 1000; _ = tracker.onHeadingUpdate(225.0, timestampMs: t)

        // Turn back to 45° and hold phone completely still
        t += 1000; _ = tracker.onHeadingUpdate(45.0, timestampMs: t)
        t += 100; _ = tracker.onHeadingUpdate(45.0, timestampMs: t)
        XCTAssertTrue(tracker.isDwellPending)

        // 900ms later with zero new sensor events, checkPendingDwell fires!
        let reached = tracker.checkPendingDwell(nowMs: t + 900)
        if case let .cornerReached(round, _) = reached {
            XCTAssertEqual(round, 2)
        } else {
            XCTFail("Expected cornerReached on Round 2 via checkPendingDwell")
        }
        XCTAssertTrue(tracker.snapshot().isYemeniDuaActive)
    }

    func testHandlesNorthWrapAround355To5Degrees() {
        let tracker = YemeniCornerCompassTracker(dwellDurationMs: 800)
        var t: Int64 = 10_000

        _ = tracker.onHeadingUpdate(2.0, timestampMs: t)
        _ = tracker.calibrate(nowMs: t)
        tracker.onRoundCountChanged(1)

        t += 1000; _ = tracker.onHeadingUpdate(180.0, timestampMs: t)
        t += 1000; _ = tracker.onHeadingUpdate(180.0, timestampMs: t)
        t += 1000; _ = tracker.onHeadingUpdate(355.0, timestampMs: t)
        t += 500; _ = tracker.onHeadingUpdate(358.0, timestampMs: t)
        t += 600
        let evs = tracker.onHeadingUpdate(359.0, timestampMs: t)
        XCTAssertTrue(evs.contains {
            if case .cornerReached(2, _) = $0 { return true }
            return false
        })
    }
}
