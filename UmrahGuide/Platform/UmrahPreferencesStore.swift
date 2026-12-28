import Foundation

struct PersistedUmrahState: Codable, Equatable {
    var selectedMode: AppMode? = nil
    var currentStepIndex: Int = 0
    var checkedItemIds: [String] = []
    var tawafCompletedRounds: Int = 0
    var saiCompletedLaps: Int = 0
    var calibratedYemeniCorner: CalibratedCorner? = nil
    var madhhab: Madhhab = .hanafi
    var gender: PilgrimGender = .men
    var darkMode: Bool = false
    var showTransliteration: Bool = true
    var keepScreenOn: Bool = true
    var compassAutoRoundCounter: Bool = true

    enum CodingKeys: String, CodingKey {
        case selectedMode, currentStepIndex, checkedItemIds, tawafCompletedRounds, saiCompletedLaps,
             calibratedYemeniCorner, madhhab, gender, darkMode, showTransliteration,
             keepScreenOn, compassAutoRoundCounter
    }

    init(
        selectedMode: AppMode? = nil,
        currentStepIndex: Int = 0,
        checkedItemIds: [String] = [],
        tawafCompletedRounds: Int = 0,
        saiCompletedLaps: Int = 0,
        calibratedYemeniCorner: CalibratedCorner? = nil,
        madhhab: Madhhab = .hanafi,
        gender: PilgrimGender = .men,
        darkMode: Bool = false,
        showTransliteration: Bool = true,
        keepScreenOn: Bool = true,
        compassAutoRoundCounter: Bool = true
    ) {
        self.selectedMode = selectedMode
        self.currentStepIndex = currentStepIndex
        self.checkedItemIds = checkedItemIds
        self.tawafCompletedRounds = tawafCompletedRounds
        self.saiCompletedLaps = saiCompletedLaps
        self.calibratedYemeniCorner = calibratedYemeniCorner
        self.madhhab = madhhab
        self.gender = gender
        self.darkMode = darkMode
        self.showTransliteration = showTransliteration
        self.keepScreenOn = keepScreenOn
        self.compassAutoRoundCounter = compassAutoRoundCounter
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        selectedMode = try c.decodeIfPresent(AppMode.self, forKey: .selectedMode)
        currentStepIndex = try c.decodeIfPresent(Int.self, forKey: .currentStepIndex) ?? 0
        checkedItemIds = try c.decodeIfPresent([String].self, forKey: .checkedItemIds) ?? []
        tawafCompletedRounds = try c.decodeIfPresent(Int.self, forKey: .tawafCompletedRounds) ?? 0
        saiCompletedLaps = try c.decodeIfPresent(Int.self, forKey: .saiCompletedLaps) ?? 0
        calibratedYemeniCorner = try c.decodeIfPresent(CalibratedCorner.self, forKey: .calibratedYemeniCorner)
        madhhab = try c.decodeIfPresent(Madhhab.self, forKey: .madhhab) ?? .hanafi
        gender = try c.decodeIfPresent(PilgrimGender.self, forKey: .gender) ?? .men
        darkMode = try c.decodeIfPresent(Bool.self, forKey: .darkMode) ?? false
        showTransliteration = try c.decodeIfPresent(Bool.self, forKey: .showTransliteration) ?? true
        keepScreenOn = try c.decodeIfPresent(Bool.self, forKey: .keepScreenOn) ?? true
        compassAutoRoundCounter = try c.decodeIfPresent(Bool.self, forKey: .compassAutoRoundCounter) ?? true
    }
}

protocol UmrahStateStoring {
    func load() -> PersistedUmrahState
    func save(_ state: PersistedUmrahState)
}

final class UserDefaultsUmrahStateStore: UmrahStateStoring {
    private let defaults: UserDefaults
    private let key = "com.muzam2.umrahguide.state.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> PersistedUmrahState {
        guard let data = defaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode(PersistedUmrahState.self, from: data) else {
            return PersistedUmrahState()
        }
        return decoded
    }

    func save(_ state: PersistedUmrahState) {
        if let data = try? JSONEncoder().encode(state) {
            defaults.set(data, forKey: key)
        }
    }
}
