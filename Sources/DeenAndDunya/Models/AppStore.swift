
import Foundation
import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    @Published var isDarkMode = false
    @Published var prayerTimes: [PrayerTime] = []
    @Published var weightEntries: [WeightEntry] = []
    @Published var workoutSessions: [WorkoutSession] = []

    @Published var prayerXP = 0
    @Published var workoutXP = 0

    @Published var completedPrayers: Set<Prayer> = []
    @Published var exerciseDelays: [Prayer: Int] = Dictionary(
        uniqueKeysWithValues: Prayer.allCases.map { ($0, 15) }
    )
    @Published var exerciseRemindersEnabled: [Prayer: Bool] =
        Dictionary(uniqueKeysWithValues: Prayer.allCases.map { ($0, true) })

    private let defaults = UserDefaults.standard

    init() {
        isDarkMode = defaults.bool(forKey: "isDarkMode")
        prayerXP = defaults.integer(forKey: "prayerXP")
        workoutXP = defaults.integer(forKey: "workoutXP")
        loadSettings()
    }

    var totalXP: Int {
        prayerXP + workoutXP
    }

    func toggleDarkMode() {
        isDarkMode.toggle()
        defaults.set(isDarkMode, forKey: "isDarkMode")
    }

    func completePrayer(_ prayer: Prayer) {
        guard !completedPrayers.contains(prayer) else { return }
        completedPrayers.insert(prayer)
        prayerXP += 50
        defaults.set(prayerXP, forKey: "prayerXP")
    }

    func completeWorkout(_ prayer: Prayer) {
        guard !workoutSessions.contains(where: {
            $0.prayer == prayer && Calendar.current.isDateInToday($0.date)
        }) else { return }

        workoutSessions.append(
            WorkoutSession(prayer: prayer, date: Date(), completed: true)
        )
        workoutXP += 20
        defaults.set(workoutXP, forKey: "workoutXP")

        if workoutSessions.filter({
            Calendar.current.isDateInToday($0.date)
        }).count == 5 {
            workoutXP += 100
            defaults.set(workoutXP, forKey: "workoutXP")
        }
    }

    func addWeight(_ weight: Double) {
        guard weight > 0 else { return }
        weightEntries.append(
            WeightEntry(date: Date(), weight: weight)
        )
        if let data = try? JSONEncoder().encode(weightEntries) {
            defaults.set(data, forKey: "weightEntries")
        }
    }

    func loadSettings() {
        for prayer in Prayer.allCases {
            let delayKey = prayer.exerciseDelayKey
            if defaults.object(forKey: delayKey) != nil {
                exerciseDelays[prayer] = defaults.integer(forKey: delayKey)
            }

            let enabledKey = prayer.exerciseEnabledKey
            if defaults.object(forKey: enabledKey) != nil {
                exerciseRemindersEnabled[prayer] = defaults.bool(forKey: enabledKey)
            }
        }

        if let data = defaults.data(forKey: "weightEntries"),
           let saved = try? JSONDecoder().decode([WeightEntry].self, from: data) {
            weightEntries = saved
        }
    }

    func saveExerciseSettings() {
        for prayer in Prayer.allCases {
            defaults.set(
                exerciseDelays[prayer] ?? 15,
                forKey: prayer.exerciseDelayKey
            )
            defaults.set(
                exerciseRemindersEnabled[prayer] ?? true,
                forKey: prayer.exerciseEnabledKey
            )
        }
    }
}
