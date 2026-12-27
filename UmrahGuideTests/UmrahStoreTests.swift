import XCTest
@testable import UmrahGuide

@MainActor
final class UmrahStoreTests: XCTestCase {

    private final class InMemoryStore: UmrahStateStoring {
        var state = PersistedUmrahState()
        func load() -> PersistedUmrahState { state }
        func save(_ state: PersistedUmrahState) { self.state = state }
    }

    private final class RecordingHaptics: HapticFeedbackPlaying {
        var played: [HapticCue] = []
        func play(_ cue: HapticCue) { played.append(cue) }
    }

    func testPersistenceAcrossStoreRestart() {
        let backing = InMemoryStore()
        let haptics = RecordingHaptics()
        let s1 = UmrahStore(store: backing, haptics: haptics, locationManager: nil, applyLaunchEnvironment: false)

        s1.toggleChecklistItem("prep_ghusl")
        s1.goToNextStep()
        s1.goToNextStep()
        s1.setMadhhab(.shafii)
        s1.setGender(.women)

        let s2 = UmrahStore(store: backing, haptics: haptics, locationManager: nil, applyLaunchEnvironment: false)
        XCTAssertEqual(s2.currentStepIndex, 2)
        XCTAssertTrue(s2.checkedItemIds.contains("prep_ghusl"))
        XCTAssertEqual(s2.madhhab, .shafii)
        XCTAssertEqual(s2.gender, .women)
    }

    func testYemeniCornerDuaStartsAtCornerAndStopsImmediatelyWhenRoundCompletes() {
        var nowMs: Int64 = 1_000_000
        let backing = InMemoryStore()
        let haptics = RecordingHaptics()
        let store = UmrahStore(store: backing, haptics: haptics, locationManager: nil, clockMs: { nowMs }, applyLaunchEnvironment: false)

        let tawafIdx = store.steps.firstIndex(where: { $0.stepType == .tawafCounter })!
        store.goToStep(tawafIdx)
        store.setGpsTrackingActive(true)

        XCTAssertFalse(store.tawaf.isYemeniDuaActive)

        for step in 0...18 {
            store.onLocationFix(UmrahSimulator.tawafPointAtSweep(antiClockwiseSweepDeg: Double(step) * 15.0, timestampMs: nowMs))
            nowMs += 2500
        }

        store.calibrateYemeniCorner()
        XCTAssertNotNil(store.tawaf.calibratedYemeniCorner)
        XCTAssertTrue(store.tawaf.isYemeniDuaActive)
        XCTAssertTrue(haptics.played.contains(.cornerCalibrated))

        // Completing Round 1 stops Yemeni Corner dua immediately
        nowMs += 5000
        store.incrementTawafRound()
        XCTAssertEqual(store.tawaf.completedRounds, 1)
        XCTAssertFalse(store.tawaf.isYemeniDuaActive)
        XCTAssertFalse(store.isYemeniBannerHighlighted)

        // Round 2 GPS triggers Yemeni Corner reminder automatically
        for step in 0...19 {
            store.onLocationFix(UmrahSimulator.tawafPointAtSweep(antiClockwiseSweepDeg: Double(step) * 15.0, timestampMs: nowMs))
            nowMs += 2500
        }
        XCTAssertTrue(store.tawaf.isYemeniDuaActive)
        XCTAssertTrue(haptics.played.contains(.yemeniCornerReminder))

        // Round 2 completion via GPS stops Yemeni Corner dua immediately
        for step in 20...24 {
            store.onLocationFix(UmrahSimulator.tawafPointAtSweep(antiClockwiseSweepDeg: Double(step * 15 % 360), timestampMs: nowMs))
            nowMs += 2500
        }
        XCTAssertEqual(store.tawaf.completedRounds, 2)
        XCTAssertFalse(store.tawaf.isYemeniDuaActive)
        XCTAssertFalse(store.isYemeniBannerHighlighted)
    }

    func testResetClearsAllState() {
        let backing = InMemoryStore()
        let store = UmrahStore(store: backing, haptics: RecordingHaptics(), locationManager: nil, applyLaunchEnvironment: false)

        store.goToStep(7)
        store.setTawafCompletedRounds(3)
        store.calibrateYemeniCorner()
        store.setSaiCompletedLaps(2)
        store.resetUmrah()

        XCTAssertEqual(store.currentStepIndex, 0)
        XCTAssertEqual(store.tawaf.completedRounds, 0)
        XCTAssertEqual(store.sai.completedLaps, 0)
        XCTAssertNil(store.tawaf.calibratedYemeniCorner)
        XCTAssertFalse(store.tawaf.isYemeniDuaActive)
        XCTAssertTrue(store.checkedItemIds.isEmpty)
    }
}
