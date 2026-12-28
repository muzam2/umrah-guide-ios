import Foundation

enum AppMode: String, Codable, Equatable {
    case umrah
    case tawafOnly
}

enum UmrahPhase: String, CaseIterable, Codable {
    case ihram = "Ihram"
    case entering = "Entering Makkah"
    case tawaf = "Tawaf"
    case sai = "Sa'i"
    case completion = "Completion"

    var displayName: String { rawValue }
}

enum Madhhab: String, CaseIterable, Codable, Identifiable {
    case hanafi = "Hanafi"
    case maliki = "Maliki"
    case shafii = "Shafi'i"
    case hanbali = "Hanbali"

    var id: String { rawValue }
    var displayName: String { rawValue }
}

enum PilgrimGender: String, CaseIterable, Codable, Identifiable {
    case men = "Men"
    case women = "Women"

    var id: String { rawValue }
    var displayName: String { rawValue }
}

enum StepType: Equatable {
    case standard
    case tawafCounter
    case saiCounter
}

struct DuaItem: Identifiable, Equatable {
    let id: String
    let title: String
    let contextNote: String?
    let arabic: String
    let transliteration: String
    let translation: String
    let source: String?
    let repeatHint: String?

    init(
        id: String,
        title: String,
        contextNote: String? = nil,
        arabic: String,
        transliteration: String,
        translation: String,
        source: String? = nil,
        repeatHint: String? = nil
    ) {
        self.id = id
        self.title = title
        self.contextNote = contextNote
        self.arabic = arabic
        self.transliteration = transliteration
        self.translation = translation
        self.source = source
        self.repeatHint = repeatHint
    }
}

struct ChecklistItem: Identifiable, Equatable {
    let id: String
    let text: String
    let subtitle: String?

    init(id: String, text: String, subtitle: String? = nil) {
        self.id = id
        self.text = text
        self.subtitle = subtitle
    }
}

struct UmrahStep: Identifiable {
    let id: String
    let stepNumber: Int
    let phase: UmrahPhase
    let title: String
    let shortTitle: String
    let summary: String
    let stepType: StepType
    let duas: [DuaItem]
    let checklist: [ChecklistItem]
    let guidanceNotes: [String]
    let madhhabNote: (Madhhab, PilgrimGender) -> String?

    init(
        id: String,
        stepNumber: Int,
        phase: UmrahPhase,
        title: String,
        shortTitle: String,
        summary: String,
        stepType: StepType = .standard,
        duas: [DuaItem] = [],
        checklist: [ChecklistItem] = [],
        guidanceNotes: [String] = [],
        madhhabNote: @escaping (Madhhab, PilgrimGender) -> String? = { _, _ in nil }
    ) {
        self.id = id
        self.stepNumber = stepNumber
        self.phase = phase
        self.title = title
        self.shortTitle = shortTitle
        self.summary = summary
        self.stepType = stepType
        self.duas = duas
        self.checklist = checklist
        self.guidanceNotes = guidanceNotes
        self.madhhabNote = madhhabNote
    }
}

struct LocationFix: Equatable {
    let latitude: Double
    let longitude: Double
    let accuracyMeters: Double
    let timestampMs: Int64

    init(
        latitude: Double,
        longitude: Double,
        accuracyMeters: Double = 5.0,
        timestampMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
    ) {
        self.latitude = latitude
        self.longitude = longitude
        self.accuracyMeters = accuracyMeters
        self.timestampMs = timestampMs
    }
}

struct CalibratedCorner: Codable, Equatable {
    let headingDeg: Double?
    let latitude: Double?
    let longitude: Double?
    let bearingFromKaabaDeg: Double?
    let distanceFromKaabaMeters: Double?
    let calibratedAtRound: Int
    let calibratedTimestampMs: Int64

    init(
        headingDeg: Double? = nil,
        latitude: Double? = nil,
        longitude: Double? = nil,
        bearingFromKaabaDeg: Double? = nil,
        distanceFromKaabaMeters: Double? = nil,
        calibratedAtRound: Int,
        calibratedTimestampMs: Int64
    ) {
        self.headingDeg = headingDeg
        self.latitude = latitude
        self.longitude = longitude
        self.bearingFromKaabaDeg = bearingFromKaabaDeg
        self.distanceFromKaabaMeters = distanceFromKaabaMeters
        self.calibratedAtRound = calibratedAtRound
        self.calibratedTimestampMs = calibratedTimestampMs
    }
}

enum GpsSignalQuality: Equatable {
    case off
    case searching
    case activeMakkah
    case activeLocal
    case simulated
    case weak
}

enum TawafZone: Equatable {
    case general
    case yemeniCornerToBlackStone
    case blackStoneLine
}

enum SaiDirection: Equatable {
    case safaToMarwa
    case marwaToSafa

    var fromLabel: String {
        switch self {
        case .safaToMarwa: return "Safa"
        case .marwaToSafa: return "Marwa"
        }
    }

    var toLabel: String {
        switch self {
        case .safaToMarwa: return "Marwa"
        case .marwaToSafa: return "Safa"
        }
    }
}

enum SaiZone: Equatable {
    case atSafa
    case walking
    case greenLights
    case atMarwa
}
