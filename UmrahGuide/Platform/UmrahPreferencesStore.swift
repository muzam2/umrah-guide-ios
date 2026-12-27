import Foundation

struct PersistedUmrahState: Codable, Equatable {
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
