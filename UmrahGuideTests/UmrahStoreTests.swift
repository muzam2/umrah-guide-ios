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

    private final class RecordingNotifier: UmrahAlertNotifying {
        var authRequested = false
        var notifiedRounds: [Int] = []
        var clearCount = 0
        func requestAuthorizationIfNeeded() { authRequested = true }
        func notifyYemeniCorner(roundNumber: Int) { notifiedRounds.append(roundNumber) }
        func clearYemeniCornerNotification() { clearCount += 1 }
    }

    func testPersistenceAcrossStoreRestart() {
        let backing = InMemoryStore()
        let s1 = UmrahStore(store: backing, haptics: RecordingHaptics(), notifier: RecordingNotifier(), locationManager: nil, compassManager: nil, applyLaunchEnvironment: false)

        s1.toggleChecklistItem("prep_ghusl")
        s1.goToNextStep()
        s1.goToNextStep()
        s1.setMadhhab(.shafii)
        s1.setGender(.women)

        let s2 = UmrahStore(store: backing, haptics: RecordingHaptics(), notifier: RecordingNotifier(), locationManager: nil, compassManager: nil, applyLaunchEnvironment: false)
        XCTAssertEqual(s2.currentStepIndex, 2)
        XCTAssertTrue(s2.checkedItemIds.contains("prep_ghusl"))
        XCTAssertEqual(s2.madhhab, .shafii)
        XCTAssertEqual(s2.gender, .women)
    }

    func testMagnetometerYemeniCornerNotifiesOnRound2WithoutGpsAndClearsOnComplete() {
        var nowMs: Int64 = 1_000_000
        let backing = InMemoryStore()
        let haptics = RecordingHaptics()
        let notifier = RecordingNotifier()
        let store = UmrahStore(store: backing, haptics: haptics, notifier: notifier, locationManager: nil, compassManager: nil, clockMs: { nowMs }, applyLaunchEnvironment: false)

        let tawafIdx = store.steps.firstIndex(where: { $0.stepType == .tawafCounter })!
        store.selectMode(.umrah)
        store.goToStep(tawafIdx)

        // GPS stays OFF the entire time!
        XCTAssertFalse(store.isGpsTrackingEnabled)
        XCTAssertFalse(store.yemeniCompass.isYemeniDuaActive)

        // Round 1: magnetometer reads 45° NE at Yemeni Corner
        store.onCompassHeading(45.0, timestampMs: nowMs)
        store.calibrateYemeniCorner()
        XCTAssertTrue(notifier.authRequested)
        XCTAssertNotNil(store.yemeniCompass.calibratedHeadingDeg)
        XCTAssertTrue(store.yemeniCompass.isYemeniDuaActive)
        XCTAssertTrue(haptics.played.contains(.cornerCalibrated))

        // Complete Round 1 -> immediately clears Yemeni dua & cancels notification
        nowMs += 3000
        store.incrementTawafRound()
        XCTAssertEqual(store.tawaf.completedRounds, 1)
        XCTAssertFalse(store.yemeniCompass.isYemeniDuaActive)
        XCTAssertGreaterThanOrEqual(notifier.clearCount, 1)

        // Round 2: pass opposite side (225° SW) and return to ~45° NE for >= 0.8s
        for heading in [315.0, 225.0, 225.0, 135.0] {
            nowMs += 1500
            store.onCompassHeading(heading, timestampMs: nowMs)
        }
        nowMs += 500; store.onCompassHeading(47.0, timestampMs: nowMs)
        nowMs += 500; store.onCompassHeading(46.0, timestampMs: nowMs)
        nowMs += 600; store.onCompassHeading(45.0, timestampMs: nowMs)

        XCTAssertTrue(store.yemeniCompass.isYemeniDuaActive)
        XCTAssertTrue(haptics.played.contains(.yemeniCornerReminder))
        XCTAssertEqual(notifier.notifiedRounds, [2])
        XCTAssertTrue(store.isYemeniBannerHighlighted)

        // Complete Round 2 -> immediately stops Yemeni dua & cancels notification
        let prevClears = notifier.clearCount
        nowMs += 2000
        store.incrementTawafRound()
        XCTAssertEqual(store.tawaf.completedRounds, 2)
        XCTAssertFalse(store.yemeniCompass.isYemeniDuaActive)
        XCTAssertGreaterThan(notifier.clearCount, prevClears)
    }

    func testResetClearsAllState() {
        let backing = InMemoryStore()
        let notifier = RecordingNotifier()
        let store = UmrahStore(store: backing, haptics: RecordingHaptics(), notifier: notifier, locationManager: nil, compassManager: nil, applyLaunchEnvironment: false)

        store.goToStep(7)
        store.onCompassHeading(50.0)
        store.setTawafCompletedRounds(3)
        store.calibrateYemeniCorner()
        store.setSaiCompletedLaps(2)
        store.resetUmrah()

        XCTAssertEqual(store.currentStepIndex, 0)
        XCTAssertEqual(store.tawaf.completedRounds, 0)
        XCTAssertEqual(store.sai.completedLaps, 0)
        XCTAssertNil(store.yemeniCompass.calibratedHeadingDeg)
        XCTAssertFalse(store.yemeniCompass.isYemeniDuaActive)
        XCTAssertTrue(store.checkedItemIds.isEmpty)
        XCTAssertGreaterThanOrEqual(notifier.clearCount, 1)
    }

    func testModeSelectorAndStandaloneTawafOnlyEndAtTawaf() {
        var nowMs: Int64 = 1_000_000
        let backing = InMemoryStore()
        let store = UmrahStore(store: backing, haptics: RecordingHaptics(), notifier: RecordingNotifier(), locationManager: nil, compassManager: nil, clockMs: { nowMs }, applyLaunchEnvironment: false)

        // Starts on Mode Selector (selectedMode == nil)
        XCTAssertNil(store.selectedMode)
        XCTAssertFalse(store.isTawafActive)

        // Select Tawaf Only -> starts on Step 1 of 2 (Prepare & Begin Tawaf)
        store.selectMode(.tawafOnly)
        XCTAssertEqual(store.selectedMode, .tawafOnly)
        XCTAssertEqual(store.tawafOnlyStepIndex, 0)
        XCTAssertFalse(store.isTawafActive)
        XCTAssertFalse(store.isSaiActive)

        // Advance to Step 2 of 2 (Tawaf 7 Circuits) -> activates magnetometer compass immediately
        store.setTawafOnlyStep(1)
        XCTAssertEqual(store.tawafOnlyStepIndex, 1)
        XCTAssertTrue(store.isTawafActive)

        // Magnetometer Yemeni Corner works identically inside Tawaf Only mode
        store.onCompassHeading(45.0, timestampMs: nowMs)
        store.calibrateYemeniCorner()
        XCTAssertTrue(store.yemeniCompass.isYemeniDuaActive)

        // Complete all 7 rounds -> Tawaf Only ends cleanly at Tawaf
        nowMs += 3000
        store.setTawafCompletedRounds(7)
        XCTAssertTrue(store.tawaf.isComplete)
        XCTAssertFalse(store.yemeniCompass.isYemeniDuaActive)

        // Finish Tawaf Only -> resets Tawaf and returns to Mode Selector
        store.finishTawafOnlyAndReturnHome()
        XCTAssertNil(store.selectedMode)
        XCTAssertEqual(store.tawaf.completedRounds, 0)
        XCTAssertNil(store.yemeniCompass.calibratedHeadingDeg)
    }
}
