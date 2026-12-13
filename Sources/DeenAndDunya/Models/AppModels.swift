
import Foundation

enum AppTab: String, CaseIterable {
    case home
    case workouts
    case weight
    case settings
}

enum Prayer: String, CaseIterable, Identifiable, Codable {
    case fajr = "الفجر"
    case dhuhr = "الظهر"
    case asr = "العصر"
    case maghrib = "المغرب"
    case isha = "العشاء"

    var id: String { rawValue }

    var exerciseDelayKey: String {
        "exerciseDelay_\(rawValue)"
    }

    var exerciseEnabledKey: String {
        "exerciseEnabled_\(rawValue)"
    }
}

struct PrayerTime: Identifiable, Codable {
    var id: String { prayer.rawValue }
    let prayer: Prayer
    let time: Date
}

struct WeightEntry: Identifiable, Codable {
    var id: UUID = UUID()
    let date: Date
    let weight: Double
}

struct WorkoutSession: Identifiable, Codable {
    var id: UUID = UUID()
    let prayer: Prayer
    let date: Date
    var completed: Bool
}
