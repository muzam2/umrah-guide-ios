import Foundation
import SwiftUI

@MainActor
final class UmrahStore: ObservableObject {
    let steps: [UmrahStep] = UmrahGuideContent.steps

    @Published var selectedMode: AppMode? = nil
    @Published var tawafOnlyStepIndex: Int = 0
    @Published var currentStepIndex: Int = 0
    @Published var checkedItemIds: Set<String> = []
    @Published var tawaf: TawafTrackerSnapshot = TawafTrackerSnapshot()
    @Published var yemeniCompass: CompassYemeniSnapshot = CompassYemeniSnapshot()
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
    private let notifier: UmrahAlertNotifying
    private let locationManager: LocationTrackerManager?
    private let compassManager: CompassHeadingManager?
    private let clockMs: () -> Int64

    private let tawafTracker = TawafLocationTracker()
    private let yemeniCompassTracker = YemeniCornerCompassTracker()
    private let saiTracker = SaiLocationTracker()

    private var simulatorTask: Task<Void, Never>?
    private var bannerTask: Task<Void, Never>?
    private var dwellCheckTask: Task<Void, Never>?

    init(
        store: UmrahStateStoring = UserDefaultsUmrahStateStore(),
        haptics: HapticFeedbackPlaying? = nil,
        notifier: UmrahAlertNotifying? = nil,
        locationManager: LocationTrackerManager? = LocationTrackerManager(),
        compassManager: CompassHeadingManager? = CompassHeadingManager(),
        clockMs: @escaping () -> Int64 = { Int64(Date().timeIntervalSince1970 * 1000) },
        applyLaunchEnvironment: Bool = true
    ) {
        self.store = store
        self.haptics = haptics ?? IOSHapticCueManager()
        self.notifier = notifier ?? IOSUmrahAlertNotifier()
        self.locationManager = locationManager
        self.compassManager = compassManager
        self.clockMs = clockMs

        let saved = store.load()
        tawafTracker.restoreState(completedRounds: saved.tawafCompletedRounds)
        yemeniCompassTracker.restoreState(
            completedRounds: saved.tawafCompletedRounds,
            corner: saved.calibratedYemeniCorner,
            autoCountEnabled: saved.compassAutoRoundCounter
        )
        if let cm = compassManager {
            yemeniCompassTracker.setCompassAvailable(cm.isAvailable)
        }
        saiTracker.restoreState(completedLaps: saved.saiCompletedLaps)

        self.selectedMode = saved.selectedMode
        self.currentStepIndex = max(0, min(steps.count - 1, saved.currentStepIndex))
        self.checkedItemIds = Set(saved.checkedItemIds)
        self.tawaf = tawafTracker.snapshot()
        self.yemeniCompass = yemeniCompassTracker.snapshot()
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

        compassManager?.configure { [weak self] headingDeg in
            Task { @MainActor in
                guard let self, !self.isSimulatorRunning else { return }
                self.onCompassHeading(headingDeg)
            }
        }

        if applyLaunchEnvironment {
            configureFromLaunchEnvironment()
        }
        syncCompassLifecycle()
    }

    var currentStep: UmrahStep {
        steps[max(0, min(steps.count - 1, currentStepIndex))]
    }

    var tawafPrepStep: UmrahStep {
        steps.first(where: { $0.id == "step_tawaf_prep" }) ?? steps[0]
    }

    var tawafStep: UmrahStep {
        steps.first(where: { $0.stepType == .tawafCounter }) ?? steps[0]
    }

    var isTawafActive: Bool {
        (selectedMode == .tawafOnly && tawafOnlyStepIndex == 1) ||
            (selectedMode == .umrah && currentStep.stepType == .tawafCounter)
    }

    var isSaiActive: Bool {
        selectedMode == .umrah && currentStep.stepType == .saiCounter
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

    private func syncCompassLifecycle() {
        guard let cm = compassManager else { return }
        if isTawafActive {
            _ = cm.start()
        } else {
            cm.stop()
        }
    }

    // MARK: - Mode Selection (Tawaf Only vs Complete Umrah)

    func selectMode(_ mode: AppMode) {
        if mode == .tawafOnly && tawafTracker.snapshot().isComplete {
            tawafTracker.reset()
            yemeniCompassTracker.reset()
            notifier.clearYemeniCornerNotification()
            tawaf = tawafTracker.snapshot()
            yemeniCompass = yemeniCompassTracker.snapshot()
        }
        let tawafSnap = tawafTracker.snapshot()
        selectedMode = mode
        tawafOnlyStepIndex = (mode == .tawafOnly && tawafSnap.completedRounds >= 1 && tawafSnap.completedRounds <= 6) ? 1 : 0
        activeBannerMessage = nil
        isYemeniBannerHighlighted = false
        syncCompassLifecycle()
        persist()
    }

    func setTawafOnlyStep(_ index: Int) {
        let clamped = max(0, min(1, index))
        if clamped == 0 && isSimulatorRunning {
            stopSimulator()
        }
        tawafOnlyStepIndex = clamped
        syncCompassLifecycle()
    }

    func returnToModeSelector() {
        stopSimulator()
        bannerTask?.cancel()
        selectedMode = nil
        activeBannerMessage = nil
        isYemeniBannerHighlighted = false
        syncCompassLifecycle()
        persist()
    }

    func resetTawafOnly() {
        stopSimulator()
        tawafTracker.reset()
        yemeniCompassTracker.reset()
        notifier.clearYemeniCornerNotification()
        bannerTask?.cancel()
        tawafOnlyStepIndex = 0
        tawaf = tawafTracker.snapshot()
        yemeniCompass = yemeniCompassTracker.snapshot()
        isYemeniBannerHighlighted = false
        syncCompassLifecycle()
        showBanner("Started a fresh Tawaf", isYemeni: false)
        persist()
    }

    func finishTawafOnlyAndReturnHome() {
        stopSimulator()
        tawafTracker.reset()
        yemeniCompassTracker.reset()
        notifier.clearYemeniCornerNotification()
        bannerTask?.cancel()
        selectedMode = nil
        tawafOnlyStepIndex = 0
        tawaf = tawafTracker.snapshot()
        yemeniCompass = yemeniCompassTracker.snapshot()
        activeBannerMessage = nil
        isYemeniBannerHighlighted = false
        syncCompassLifecycle()
        persist()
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
        syncCompassLifecycle()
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
        yemeniCompassTracker.reset()
        saiTracker.reset()
        notifier.clearYemeniCornerNotification()
        bannerTask?.cancel()
        currentStepIndex = 0
        checkedItemIds = []
        tawaf = tawafTracker.snapshot()
        yemeniCompass = yemeniCompassTracker.snapshot()
        sai = saiTracker.snapshot()
        isYemeniBannerHighlighted = false
        syncCompassLifecycle()
        showBanner("Started a fresh Umrah session", isYemeni: false)
        persist()
    }

    // MARK: - Magnetometer / Compass Heading Input for Yemeni Corner

    func onCompassHeading(_ headingDeg: Double, timestampMs: Int64? = nil) {
        guard isTawafActive else { return }
        let ts = timestampMs ?? clockMs()
        let events = yemeniCompassTracker.onHeadingUpdate(headingDeg, timestampMs: ts)
        var shouldPersist = false

        for event in events {
            switch event {
            case let .cornerCalibrated(corner):
                haptics.play(.cornerCalibrated)
                let deg = Int((corner.headingDeg ?? 0).rounded())
                let dir = corner.headingDeg.map { YemeniCornerCompassTracker.cardinalLabel($0) } ?? ""
                let nextRound = min(7, corner.calibratedAtRound + 1)
                showBanner(
                    "Yemeni Corner calibrated (\(deg)° \(dir)). You'll be notified on Rounds \(nextRound)–7.",
                    isYemeni: true,
                    autoDismissSeconds: 7
                )
                shouldPersist = true
            case let .cornerReached(roundNumber, _):
                dwellCheckTask?.cancel()
                dwellCheckTask = nil
                handleYemeniCornerReached(roundNumber: roundNumber)
            case let .roundCompletedByCompass(completedRounds):
                dwellCheckTask?.cancel()
                dwellCheckTask = nil
                tawafTracker.onManualRoundSet(completedRounds, nowMs: ts)
                notifier.clearYemeniCornerNotification()
                haptics.play(.roundCompleted)
                if completedRounds >= 7 {
                    checkedItemIds.insert("tawaf_all7")
                }
                bannerTask?.cancel()
                activeBannerMessage = nil
                isYemeniBannerHighlighted = false
                tawaf = tawafTracker.snapshot()
                let msg = completedRounds >= 7
                    ? "Compass: All 7 circuits of Tawaf completed!"
                    : "Compass: Round \(completedRounds) completed — starting Round \(completedRounds + 1)"
                showBanner(msg, isYemeni: false)
                shouldPersist = true
            }
        }
        // Schedule dwell check so holding the phone steady at the corner still fires reliably
        if yemeniCompassTracker.isDwellPending && dwellCheckTask == nil {
            dwellCheckTask = Task { [weak self] in
                try? await Task.sleep(nanoseconds: 900_000_000)
                guard !Task.isCancelled, let self else { return }
                self.dwellCheckTask = nil
                if case let .cornerReached(roundNumber, _) = self.yemeniCompassTracker.checkPendingDwell(nowMs: self.clockMs()) {
                    self.handleYemeniCornerReached(roundNumber: roundNumber)
                    self.yemeniCompass = self.yemeniCompassTracker.snapshot()
                }
            }
        } else if !yemeniCompassTracker.isDwellPending {
            dwellCheckTask?.cancel()
            dwellCheckTask = nil
        }
        yemeniCompass = yemeniCompassTracker.snapshot()
        if shouldPersist { persist() }
    }

    private func handleYemeniCornerReached(roundNumber: Int) {
        haptics.play(.yemeniCornerReminder)
        notifier.notifyYemeniCorner(roundNumber: roundNumber)
        showBanner(
            "Yemeni Corner (Round \(roundNumber)) — recite Rabbana atina until the Black Stone",
            isYemeni: true,
            autoDismissSeconds: 30
        )
    }

    // MARK: - Tawaf Controls & Magnetometer Yemeni Corner Calibration

    func incrementTawafRound() {
        let next = min(7, tawaf.completedRounds + 1)
        let msg = next >= 7 ? "All 7 circuits of Tawaf complete" : "Completed Round \(next) of 7"
        setTawafCompletedRounds(next, feedbackMessage: msg)
    }

    func decrementTawafRound() {
        let prev = max(0, tawaf.completedRounds - 1)
        setTawafCompletedRounds(prev, feedbackMessage: nil)
    }

    func toggleCompassAutoRoundCounter() {
        let next = !yemeniCompass.autoCountRoundsEnabled
        yemeniCompassTracker.setAutoCountRoundsEnabled(next)
        yemeniCompass = yemeniCompassTracker.snapshot()
        persist()
    }

    func setTawafCompletedRounds(_ rounds: Int, feedbackMessage: String? = nil) {
        let clamped = max(0, min(7, rounds))
        let prev = tawaf.completedRounds
        let now = clockMs()
        tawafTracker.onManualRoundSet(clamped, nowMs: now)
        yemeniCompassTracker.onRoundCountChanged(clamped, nowMs: now)
        notifier.clearYemeniCornerNotification()

        if clamped >= 7 {
            checkedItemIds.insert("tawaf_all7")
        }
        bannerTask?.cancel()
        activeBannerMessage = nil
        isYemeniBannerHighlighted = false
        tawaf = tawafTracker.snapshot()
        yemeniCompass = yemeniCompassTracker.snapshot()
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
        yemeniCompassTracker.markRoundStartHeading(nowMs: clockMs())
        haptics.play(.cornerCalibrated)
        tawaf = tawafTracker.snapshot()
        yemeniCompass = yemeniCompassTracker.snapshot()
        showBanner("Hajar al-Aswad starting line & heading marked", isYemeni: false)
    }

    func calibrateYemeniCorner() {
        notifier.requestAuthorizationIfNeeded()
        _ = compassManager?.start()
        let event = yemeniCompassTracker.calibrate(nowMs: clockMs())
        checkedItemIds.insert("tawaf_yemeni_cal")
        yemeniCompass = yemeniCompassTracker.snapshot()
        isYemeniBannerHighlighted = true
        haptics.play(.cornerCalibrated)

        if case let .cornerCalibrated(corner) = event {
            let deg = Int((corner.headingDeg ?? 0).rounded())
            let dir = corner.headingDeg.map { YemeniCornerCompassTracker.cardinalLabel($0) } ?? ""
            let nextRound = min(7, corner.calibratedAtRound + 1)
            showBanner(
                "Yemeni Corner saved (\(deg)° \(dir))! You'll be notified here on Rounds \(nextRound)–7.",
                isYemeni: true,
                autoDismissSeconds: 7
            )
        } else {
            showBanner(
                "Yemeni Corner marked — reading compass heading… Recite Rabbana atina until the Black Stone.",
                isYemeni: true,
                autoDismissSeconds: 6
            )
        }
        persist()
    }

    func markAtYemeniCornerThisRound() {
        notifier.requestAuthorizationIfNeeded()
        yemeniCompassTracker.triggerManuallyForCurrentRound()
        let round = tawaf.activeRoundNumber
        haptics.play(.yemeniCornerReminder)
        notifier.notifyYemeniCorner(roundNumber: round)
        yemeniCompass = yemeniCompassTracker.snapshot()
        showBanner(
            "Yemeni Corner (Round \(round)) — recite Rabbana atina until the Black Stone",
            isYemeni: true,
            autoDismissSeconds: 20
        )
    }

    func clearYemeniCalibration() {
        yemeniCompassTracker.clearCalibration()
        notifier.clearYemeniCornerNotification()
        bannerTask?.cancel()
        activeBannerMessage = nil
        isYemeniBannerHighlighted = false
        yemeniCompass = yemeniCompassTracker.snapshot()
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

    // MARK: - Optional GPS Location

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
        if isTawafActive {
            handleTawafFix(fix)
        } else if isSaiActive {
            handleSaiFix(fix)
        } else if (selectedMode == .tawafOnly && tawafOnlyStepIndex == 0) ||
                    (selectedMode == .umrah && currentStep.id == "step_tawaf_prep") {
            _ = tawafTracker.onLocationUpdate(fix)
            tawaf = tawafTracker.snapshot()
        }
    }

    private func handleTawafFix(_ fix: LocationFix) {
        let events = tawafTracker.onLocationUpdate(fix)
        var shouldPersist = false
        for event in events {
            switch event {
            case let .roundCompletedByGps(completedRounds):
                haptics.play(.roundCompleted)
                yemeniCompassTracker.onRoundCountChanged(completedRounds, nowMs: fix.timestampMs)
                notifier.clearYemeniCornerNotification()
                if completedRounds >= 7 {
                    checkedItemIds.insert("tawaf_all7")
                }
                bannerTask?.cancel()
                activeBannerMessage = nil
                isYemeniBannerHighlighted = false
                yemeniCompass = yemeniCompassTracker.snapshot()
                let msg = completedRounds >= 7
                    ? "GPS: All 7 circuits of Tawaf completed!"
                    : "GPS: Round \(completedRounds) completed — starting Round \(completedRounds + 1)"
                showBanner(msg, isYemeni: false)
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

    // MARK: - Built-in Walk & Compass Simulator

    func toggleSimulator() {
        if isSimulatorRunning {
            stopSimulator()
        } else {
            startSimulator()
        }
    }

    private func startSimulator() {
        simulatorTask?.cancel()
        if selectedMode == nil {
            selectedMode = .tawafOnly
            tawafOnlyStepIndex = 1
        } else if selectedMode == .tawafOnly && tawafOnlyStepIndex == 0 {
            tawafOnlyStepIndex = 1
        } else if selectedMode == .umrah && !isTawafActive && !isSaiActive,
                  let tawafIdx = steps.firstIndex(where: { $0.stepType == .tawafCounter }) {
            currentStepIndex = tawafIdx
        }

        isSimulatorRunning = true
        tawafTracker.setTrackingEnabled(true, simulated: true)
        saiTracker.setTrackingEnabled(true, simulated: true)
        tawaf = tawafTracker.snapshot()
        sai = saiTracker.snapshot()
        showBanner("Walk & Compass Simulator active — tap Mark Yemeni Corner on Round 1!", isYemeni: false)

        simulatorTask = Task { [weak self] in
            guard let self else { return }
            var simTime = self.clockMs()
            var tawafAngle = 0.0
            var saiProgress = 0.0
            var saiForward = true

            while !Task.isCancelled {
                if self.isTawafActive {
                    if self.tawaf.isComplete {
                        self.stopSimulator()
                        break
                    }
                    let fix = UmrahSimulator.tawafPointAtSweep(
                        antiClockwiseSweepDeg: tawafAngle,
                        timestampMs: simTime
                    )
                    let radialBearing = GeoMath.normalizeDegrees(GeoMath.defaultBlackStoneBearingDeg - tawafAngle)
                    let walkHeading = GeoMath.normalizeDegrees(radialBearing - 90.0)
                    self.onCompassHeading(walkHeading, timestampMs: simTime)
                    self.onCompassHeading(walkHeading, timestampMs: simTime + 1300)
                    self.handleTawafFix(fix)
                    tawafAngle = (tawafAngle + 15.0).truncatingRemainder(dividingBy: 360.0)
                    simTime += 2500
                } else if self.isSaiActive {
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
                selectedMode: selectedMode,
                currentStepIndex: currentStepIndex,
                checkedItemIds: Array(checkedItemIds),
                tawafCompletedRounds: tawaf.completedRounds,
                saiCompletedLaps: sai.completedLaps,
                calibratedYemeniCorner: yemeniCompassTracker.calibratedCorner(),
                madhhab: madhhab,
                gender: gender,
                darkMode: darkMode,
                showTransliteration: showTransliteration,
                keepScreenOn: keepScreenOn,
                compassAutoRoundCounter: yemeniCompass.autoCountRoundsEnabled
            )
        )
    }

    private func configureFromLaunchEnvironment() {
        let env = ProcessInfo.processInfo.environment
        if env["UMRAH_RESET_ON_LAUNCH"] == "1" {
            tawafTracker.reset()
            yemeniCompassTracker.reset()
            saiTracker.reset()
            selectedMode = nil
            currentStepIndex = 0
            checkedItemIds = []
            darkMode = false
            showTransliteration = true
            tawaf = tawafTracker.snapshot()
            yemeniCompass = yemeniCompassTracker.snapshot()
            sai = saiTracker.snapshot()
            activeBannerMessage = nil
            isYemeniBannerHighlighted = false
        }
        if let dark = env["UMRAH_DEMO_DARK"], dark == "1" {
            darkMode = true
        }
        if let modeStr = env["UMRAH_DEMO_MODE"] {
            switch modeStr {
            case "tawaf_prep":
                selectedMode = .tawafOnly
                tawafOnlyStepIndex = 0
            case "tawaf":
                selectedMode = .tawafOnly
                tawafOnlyStepIndex = 1
            case "umrah": selectedMode = .umrah
            case "selector": selectedMode = nil
            default: break
            }
        }
        if let stepStr = env["UMRAH_DEMO_STEP"], let stepNum = Int(stepStr) {
            if selectedMode == nil && env["UMRAH_DEMO_MODE"] == nil {
                selectedMode = .umrah
            }
            currentStepIndex = max(0, min(steps.count - 1, stepNum - 1))
        }
        if env["UMRAH_DEMO_TAWAF_COMPLETE"] == "1" {
            tawafTracker.onManualRoundSet(7, nowMs: clockMs())
            tawaf = tawafTracker.snapshot()
        }
        if env["UMRAH_DEMO_YEMENI"] == "1" {
            _ = yemeniCompassTracker.onHeadingUpdate(45.0, timestampMs: clockMs())
            _ = yemeniCompassTracker.calibrate(nowMs: clockMs())
            yemeniCompass = yemeniCompassTracker.snapshot()
            activeBannerMessage = "Yemeni Corner (Round 2) — recite Rabbana atina until the Black Stone"
            isYemeniBannerHighlighted = true
        }
    }
}
