import Foundation
import SwiftUI

@MainActor
final class UmrahStore: ObservableObject {
    let steps: [UmrahStep] = UmrahGuideContent.steps

    @Published var currentStepIndex: Int = 0
    @Published var checkedItemIds: Set<String> = []
    @Published var tawaf: TawafTrackerSnapshot = TawafTrackerSnapshot()
    @Published var sai: SaiTrackerSnapshot = SaiTrackerSnapshot()
    @Published var madhhab: Madhhab = .hanafi
    @Published var gender: PilgrimGender = .men
    @Published var darkMode: Bool = false
    @Published var showTransliteration: Bool = true
    @Published var keepScreenOn: Bool = true
    @Published var isGpsTrackingEnabled: Bool = false
    @Published var isSimulatorRunning: Bool = false
    @Published var activeBannerMessage: String? = nil
    @Published var isYemeniBannerHighlighted: Bool = false

    private let store: UmrahStateStoring
    private let haptics: HapticFeedbackPlaying
    private let locationManager: LocationTrackerManager?
    private let clockMs: () -> Int64

    private let tawafTracker = TawafLocationTracker()
    private let saiTracker = SaiLocationTracker()

    private var simulatorTask: Task<Void, Never>?
    private var bannerTask: Task<Void, Never>?

    init(
        store: UmrahStateStoring = UserDefaultsUmrahStateStore(),
        haptics: HapticFeedbackPlaying? = nil,
        locationManager: LocationTrackerManager? = LocationTrackerManager(),
        clockMs: @escaping () -> Int64 = { Int64(Date().timeIntervalSince1970 * 1000) },
        applyLaunchEnvironment: Bool = true
    ) {
        self.store = store
        self.haptics = haptics ?? IOSHapticCueManager()
        self.locationManager = locationManager
        self.clockMs = clockMs

        let saved = store.load()
        tawafTracker.restoreState(
            completedRounds: saved.tawafCompletedRounds,
            calibratedYemeni: saved.calibratedYemeniCorner
        )
        saiTracker.restoreState(completedLaps: saved.saiCompletedLaps)

        self.currentStepIndex = max(0, min(steps.count - 1, saved.currentStepIndex))
        self.checkedItemIds = Set(saved.checkedItemIds)
        self.tawaf = tawafTracker.snapshot()
        self.sai = saiTracker.snapshot()
        self.madhhab = saved.madhhab
        self.gender = saved.gender
        self.darkMode = saved.darkMode
        self.showTransliteration = saved.showTransliteration
        self.keepScreenOn = saved.keepScreenOn

        locationManager?.configure(
            onFix: { [weak self] fix in
                Task { @MainActor in
                    self?.onLocationFix(fix)
                }
            },
            onStatusChange: { [weak self] active, errorMessage in
                Task { @MainActor in
                    guard let self else { return }
                    self.setGpsTrackingActive(active)
                    if let errorMessage {
                        self.showBanner(errorMessage, isYemeni: false, autoDismissSeconds: 6)
                    }
                }
            }
        )

        if applyLaunchEnvironment {
            configureFromLaunchEnvironment()
        }
    }

    var currentStep: UmrahStep {
        steps[max(0, min(steps.count - 1, currentStepIndex))]
    }

    var isFirstStep: Bool { currentStepIndex <= 0 }
    var isLastStep: Bool { currentStepIndex >= steps.count - 1 }
    var nextStep: UmrahStep? {
        let nextIdx = currentStepIndex + 1
        return nextIdx < steps.count ? steps[nextIdx] : nil
    }
    var overallProgress: Double {
        Double(currentStepIndex + 1) / Double(steps.count)
    }

    // MARK: - Navigation & Checklist

    func goToNextStep() {
        if currentStepIndex < steps.count - 1 {
            goToStep(currentStepIndex + 1)
        }
    }

    func goToPreviousStep() {
        if currentStepIndex > 0 {
            goToStep(currentStepIndex - 1)
        }
    }

    func goToStep(_ index: Int) {
        let clamped = max(0, min(steps.count - 1, index))
        stopSimulatorIfStepChanged(clamped)
        currentStepIndex = clamped
        persist()
    }

    func toggleChecklistItem(_ itemId: String) {
        if checkedItemIds.contains(itemId) {
            checkedItemIds.remove(itemId)
        } else {
            checkedItemIds.insert(itemId)
        }
        persist()
    }

    // MARK: - Preferences

    func setMadhhab(_ value: Madhhab) {
        madhhab = value
        persist()
    }

    func setGender(_ value: PilgrimGender) {
        gender = value
        persist()
    }

    func setDarkMode(_ enabled: Bool) {
        darkMode = enabled
        persist()
    }

    func setShowTransliteration(_ show: Bool) {
        showTransliteration = show
        persist()
    }

    func setKeepScreenOn(_ keepOn: Bool) {
        keepScreenOn = keepOn
        persist()
    }

    func resetUmrah() {
        stopSimulator()
        tawafTracker.reset()
        saiTracker.reset()
        bannerTask?.cancel()
        currentStepIndex = 0
        checkedItemIds = []
        tawaf = tawafTracker.snapshot()
        sai = saiTracker.snapshot()
        isYemeniBannerHighlighted = false
        showBanner("Started a fresh Umrah session", isYemeni: false)
        persist()
    }

    // MARK: - Tawaf Controls & Yemeni Corner Calibration

    func incrementTawafRound() {
        let next = min(7, tawaf.completedRounds + 1)
        let msg = next >= 7 ? "All 7 circuits of Tawaf complete" : "Completed Round \(next) of 7"
        setTawafCompletedRounds(next, feedbackMessage: msg)
    }

    func decrementTawafRound() {
        let prev = max(0, tawaf.completedRounds - 1)
        setTawafCompletedRounds(prev, feedbackMessage: nil)
    }

    func setTawafCompletedRounds(_ rounds: Int, feedbackMessage: String? = nil) {
        let clamped = max(0, min(7, rounds))
        let prev = tawaf.completedRounds
        tawafTracker.onManualRoundSet(clamped, nowMs: clockMs())
        if clamped >= 7 {
            checkedItemIds.insert("tawaf_all7")
        }
        // Immediately stop any active Yemeni Corner dua & banner when round finishes
        bannerTask?.cancel()
        activeBannerMessage = nil
        isYemeniBannerHighlighted = false
        tawaf = tawafTracker.snapshot()
        if clamped > prev {
            haptics.play(.roundCompleted)
        }
        if let feedbackMessage {
            showBanner(feedbackMessage, isYemeni: false)
        }
        persist()
    }

    func markBlackStoneStart() {
        tawafTracker.markStartLine()
        haptics.play(.cornerCalibrated)
        tawaf = tawafTracker.snapshot()
        showBanner("Hajar al-Aswad starting line marked", isYemeni: false)
    }

    func calibrateYemeniCorner() {
        if !isGpsTrackingEnabled && !isSimulatorRunning, let lm = locationManager, lm.isAuthorized {
            lm.start()
        }
        let event = tawafTracker.calibrateYemeniCorner(nowMs: clockMs())
        checkedItemIds.insert("tawaf_yemeni_cal")
        tawaf = tawafTracker.snapshot()
        isYemeniBannerHighlighted = true
        haptics.play(.cornerCalibrated)

        if case let .yemeniCornerCalibrated(corner) = event {
            let nextRound = min(7, corner.calibratedAtRound + 1)
            showBanner(
                "Yemeni Corner saved! You'll be reminded here on Rounds \(nextRound)–7.",
                isYemeni: true,
                autoDismissSeconds: 7
            )
        } else {
            showBanner(
                "Yemeni Corner marked — recite Rabbana atina until the Black Stone.",
                isYemeni: true,
                autoDismissSeconds: 6
            )
        }
        persist()
    }

    func markAtYemeniCornerThisRound() {
        tawafTracker.triggerYemeniCornerForCurrentRound()
        haptics.play(.yemeniCornerReminder)
        let round = tawaf.activeRoundNumber
        tawaf = tawafTracker.snapshot()
        showBanner(
            "Yemeni Corner (Round \(round)) — recite Rabbana atina until the Black Stone",
            isYemeni: true,
            autoDismissSeconds: 10
        )
    }

    func clearYemeniCalibration() {
        tawafTracker.clearYemeniCalibration()
        bannerTask?.cancel()
        activeBannerMessage = nil
        isYemeniBannerHighlighted = false
        tawaf = tawafTracker.snapshot()
        persist()
    }

    // MARK: - Sa'i Controls

    func incrementSaiLap() {
        let next = min(7, sai.completedLaps + 1)
        let msg = next >= 7 ? "All 7 laps of Sa'i complete at Marwa" : "Completed Lap \(next) of 7"
        setSaiCompletedLaps(next, feedbackMessage: msg)
    }

    func decrementSaiLap() {
        let prev = max(0, sai.completedLaps - 1)
        setSaiCompletedLaps(prev, feedbackMessage: nil)
    }

    func setSaiCompletedLaps(_ laps: Int, feedbackMessage: String? = nil) {
        let clamped = max(0, min(7, laps))
        let prev = sai.completedLaps
        saiTracker.onManualLapSet(clamped, nowMs: clockMs())
        if clamped >= 7 {
            checkedItemIds.insert("sai_finish")
        }
        sai = saiTracker.snapshot()
        if clamped > prev {
            haptics.play(.roundCompleted)
        }
        if let feedbackMessage {
            showBanner(feedbackMessage, isYemeni: false)
        }
        persist()
    }

    // MARK: - GPS Location

    func toggleGpsTracking() {
        if isSimulatorRunning {
            stopSimulator()
            return
        }
        if isGpsTrackingEnabled {
            locationManager?.stop()
            setGpsTrackingActive(false)
        } else {
            locationManager?.start()
        }
    }

    func setGpsTrackingActive(_ active: Bool) {
        isGpsTrackingEnabled = active
        tawafTracker.setTrackingEnabled(active, simulated: isSimulatorRunning)
        saiTracker.setTrackingEnabled(active, simulated: isSimulatorRunning)
        tawaf = tawafTracker.snapshot()
        sai = saiTracker.snapshot()
    }

    func onLocationFix(_ fix: LocationFix) {
        switch currentStep.stepType {
        case .tawafCounter:
            handleTawafFix(fix)
        case .saiCounter:
            handleSaiFix(fix)
        case .standard:
            if currentStep.id == "step_tawaf_prep" {
                _ = tawafTracker.onLocationUpdate(fix)
                tawaf = tawafTracker.snapshot()
            }
        }
    }

    private func handleTawafFix(_ fix: LocationFix) {
        let events = tawafTracker.onLocationUpdate(fix)
        var shouldPersist = false
        for event in events {
            switch event {
            case let .roundCompletedByGps(completedRounds):
                haptics.play(.roundCompleted)
                if completedRounds >= 7 {
                    checkedItemIds.insert("tawaf_all7")
                }
                bannerTask?.cancel()
                activeBannerMessage = nil
                isYemeniBannerHighlighted = false
                let msg = completedRounds >= 7
                    ? "GPS: All 7 circuits of Tawaf completed!"
                    : "GPS: Round \(completedRounds) completed — starting Round \(completedRounds + 1)"
                showBanner(msg, isYemeni: false)
                shouldPersist = true
            case let .yemeniCornerApproaching(currentRound, _):
                haptics.play(.yemeniCornerReminder)
                showBanner(
                    "Yemeni Corner (Round \(currentRound)) — recite Rabbana atina until the Black Stone",
                    isYemeni: true,
                    autoDismissSeconds: 15
                )
            case let .yemeniCornerCalibrated(corner):
                haptics.play(.cornerCalibrated)
                let nextRound = min(7, corner.calibratedAtRound + 1)
                showBanner(
                    "Yemeni Corner location locked for Rounds \(nextRound)–7",
                    isYemeni: true,
                    autoDismissSeconds: 6
                )
                shouldPersist = true
            case .blackStoneLineReached:
                break
            }
        }
        tawaf = tawafTracker.snapshot()
        if shouldPersist { persist() }
    }

    private func handleSaiFix(_ fix: LocationFix) {
        let events = saiTracker.onLocationUpdate(fix)
        var shouldPersist = false
        for event in events {
            switch event {
            case let .lapCompletedByGps(completedLaps, reachedHill):
                haptics.play(.roundCompleted)
                if completedLaps >= 7 {
                    checkedItemIds.insert("sai_finish")
                }
                let msg = completedLaps >= 7
                    ? "GPS: Lap 7 reached Marwa — Sa'i complete!"
                    : "GPS: Reached \(reachedHill) — Lap \(completedLaps) of 7 complete"
                showBanner(msg, isYemeni: false)
                shouldPersist = true
            case .enteredGreenLightsZone:
                haptics.play(.greenLightsZone)
                let msg = gender == .men
                    ? "Green Lights (Milayn al-Akhdarayn) — brisk walk / light jog if space allows"
                    : "Green Lights (Milayn al-Akhdarayn) — continue walking calmly"
                showBanner(msg, isYemeni: true, autoDismissSeconds: 10)
            }
        }
        sai = saiTracker.snapshot()
        if shouldPersist { persist() }
    }

    // MARK: - Built-in Walk Simulator

    func toggleSimulator() {
        if isSimulatorRunning {
            stopSimulator()
        } else {
            startSimulator()
        }
    }

    private func startSimulator() {
        simulatorTask?.cancel()
        if currentStep.stepType == .standard,
           let tawafIdx = steps.firstIndex(where: { $0.stepType == .tawafCounter }) {
            currentStepIndex = tawafIdx
        }

        isSimulatorRunning = true
        tawafTracker.setTrackingEnabled(true, simulated: true)
        saiTracker.setTrackingEnabled(true, simulated: true)
        tawaf = tawafTracker.snapshot()
        sai = saiTracker.snapshot()
        showBanner("GPS Walk Simulator active — try tapping Mark Yemeni Corner on Round 1!", isYemeni: false)

        simulatorTask = Task { [weak self] in
            guard let self else { return }
            var simTime = self.clockMs()
            var tawafAngle = 0.0
            var saiProgress = 0.0
            var saiForward = true

            while !Task.isCancelled {
                let activeType = self.currentStep.stepType
                if activeType == .tawafCounter {
                    if self.tawaf.isComplete {
                        self.stopSimulator()
                        break
                    }
                    let fix = UmrahSimulator.tawafPointAtSweep(
                        antiClockwiseSweepDeg: tawafAngle,
                        timestampMs: simTime
                    )
                    self.handleTawafFix(fix)
                    tawafAngle = (tawafAngle + 15.0).truncatingRemainder(dividingBy: 360.0)
                    simTime += 2500
                } else if activeType == .saiCounter {
                    if self.sai.isComplete {
                        self.stopSimulator()
                        break
                    }
                    let fix = UmrahSimulator.saiPointAtFraction(
                        fractionFromSafaToMarwa: saiProgress,
                        timestampMs: simTime
                    )
                    self.handleSaiFix(fix)
                    if saiForward {
                        saiProgress += 0.08
                        if saiProgress >= 1.0 { saiProgress = 1.0; saiForward = false }
                    } else {
                        saiProgress -= 0.08
                        if saiProgress <= 0.0 { saiProgress = 0.0; saiForward = true }
                    }
                    simTime += 3000
                }
                try? await Task.sleep(nanoseconds: 550_000_000)
            }
        }
    }

    func stopSimulator() {
        simulatorTask?.cancel()
        simulatorTask = nil
        isSimulatorRunning = false
        tawafTracker.setTrackingEnabled(isGpsTrackingEnabled, simulated: false)
        saiTracker.setTrackingEnabled(isGpsTrackingEnabled, simulated: false)
        tawaf = tawafTracker.snapshot()
        sai = saiTracker.snapshot()
    }

    private func stopSimulatorIfStepChanged(_ newIndex: Int) {
        guard isSimulatorRunning else { return }
        if steps[newIndex].stepType == .standard {
            stopSimulator()
        }
    }

    // MARK: - Banners & Persistence

    func dismissBanner() {
        bannerTask?.cancel()
        activeBannerMessage = nil
        isYemeniBannerHighlighted = false
    }

    private func showBanner(_ message: String, isYemeni: Bool, autoDismissSeconds: UInt64 = 5) {
        bannerTask?.cancel()
        activeBannerMessage = message
        isYemeniBannerHighlighted = isYemeni
        bannerTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: autoDismissSeconds * 1_000_000_000)
            guard !Task.isCancelled, let self else { return }
            if self.activeBannerMessage == message {
                self.activeBannerMessage = nil
                self.isYemeniBannerHighlighted = false
            }
        }
    }

    private func persist() {
        store.save(
            PersistedUmrahState(
                currentStepIndex: currentStepIndex,
                checkedItemIds: Array(checkedItemIds),
                tawafCompletedRounds: tawaf.completedRounds,
                saiCompletedLaps: sai.completedLaps,
                calibratedYemeniCorner: tawaf.calibratedYemeniCorner,
                madhhab: madhhab,
                gender: gender,
                darkMode: darkMode,
                showTransliteration: showTransliteration,
                keepScreenOn: keepScreenOn
            )
        )
    }

    /// Supports deterministic UI screenshot capture and XCUITest resets via launch environment.
    private func configureFromLaunchEnvironment() {
        let env = ProcessInfo.processInfo.environment
        if env["UMRAH_RESET_ON_LAUNCH"] == "1" {
            tawafTracker.reset()
            saiTracker.reset()
            currentStepIndex = 0
            checkedItemIds = []
            darkMode = false
            showTransliteration = true
            tawaf = tawafTracker.snapshot()
            sai = saiTracker.snapshot()
            activeBannerMessage = nil
            isYemeniBannerHighlighted = false
        }
        if let dark = env["UMRAH_DEMO_DARK"], dark == "1" {
            darkMode = true
        }
        if let stepStr = env["UMRAH_DEMO_STEP"], let stepNum = Int(stepStr) {
            currentStepIndex = max(0, min(steps.count - 1, stepNum - 1))
        }
        if env["UMRAH_DEMO_YEMENI"] == "1" {
            let fix = UmrahSimulator.tawafPointAtSweep(antiClockwiseSweepDeg: 270.0, timestampMs: clockMs())
            tawafTracker.setTrackingEnabled(true, simulated: true)
            _ = tawafTracker.onLocationUpdate(fix)
            _ = tawafTracker.calibrateYemeniCorner(nowMs: clockMs())
            tawaf = tawafTracker.snapshot()
            activeBannerMessage = "Yemeni Corner (Round 2) — recite Rabbana atina until the Black Stone"
            isYemeniBannerHighlighted = true
        }
    }
}
