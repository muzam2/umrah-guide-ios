import XCTest
@testable import UmrahGuide

final class SaiLocationTrackerTests: XCTestCase {

    func testCountsAllSevenLapsAndGreenLights() {
        let tracker = SaiLocationTracker()
        tracker.setTrackingEnabled(true)

        var timeMs: Int64 = 100_000
        var hills: [String] = []
        var greenEvents = 0

        for lap in 1...7 {
            let goingToMarwa = (lap % 2 == 1)
            XCTAssertEqual(tracker.snapshot().direction, goingToMarwa ? .safaToMarwa : .marwaToSafa)
            for step in 0...10 {
                let frac = goingToMarwa ? Double(step) / 10.0 : 1.0 - (Double(step) / 10.0)
                let events = tracker.onLocationUpdate(UmrahSimulator.saiPointAtFraction(fractionFromSafaToMarwa: frac, timestampMs: timeMs))
                for ev in events {
                    switch ev {
                    case let .lapCompletedByGps(_, hill): hills.append(hill)
                    case .enteredGreenLightsZone: greenEvents += 1
                    }
                }
                timeMs += 3000
            }
        }

        XCTAssertEqual(tracker.snapshot().completedLaps, 7)
        XCTAssertTrue(tracker.snapshot().isComplete)
        XCTAssertEqual(hills, ["Marwa", "Safa", "Marwa", "Safa", "Marwa", "Safa", "Marwa"])
        XCTAssertEqual(greenEvents, 7)
    }

    func testStandingAtSafaDoesNotFalseTriggerLap() {
        let tracker = SaiLocationTracker()
        tracker.setTrackingEnabled(true)

        var timeMs: Int64 = 100_000
        for _ in 0..<10 {
            let events = tracker.onLocationUpdate(UmrahSimulator.saiPointAtFraction(fractionFromSafaToMarwa: 0.05, timestampMs: timeMs))
            XCTAssertTrue(events.allSatisfy { if case .lapCompletedByGps = $0 { return false }; return true })
            timeMs += 4000
        }
        XCTAssertEqual(tracker.snapshot().completedLaps, 0)
    }
}
