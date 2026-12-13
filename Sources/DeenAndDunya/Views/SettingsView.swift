
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        NavigationStack {
            Form {
                Section("المظهر") {
                    Toggle(
                        "الوضع الداكن",
                        isOn: Binding(
                            get: { store.isDarkMode },
                            set: { _ in store.toggleDarkMode() }
                        )
                    )
                }

                Section("تذكيرات التمارين بعد الصلاة") {
                    ForEach(Prayer.allCases) { prayer in
                        VStack(alignment: .leading, spacing: 10) {
                            Toggle(
                                "بعد صلاة \(prayer.rawValue)",
                                isOn: Binding(
                                    get: {
                                        store.exerciseRemindersEnabled[prayer] ?? true
                                    },
                                    set: { value in
                                        store.exerciseRemindersEnabled[prayer] = value
                                        store.saveExerciseSettings()
                                    }
                                )
                            )

                            if store.exerciseRemindersEnabled[prayer] ?? true {
                                HStack {
                                    Text("مدة التأخير")
                                    Spacer()

                                    Picker(
                                        "مدة التأخير",
                                        selection: Binding(
                                            get: {
                                                store.exerciseDelays[prayer] ?? 15
                                            },
                                            set: { value in
                                                store.exerciseDelays[prayer] = value
                                                store.saveExerciseSettings()
                                            }
                                        )
                                    ) {
                                        Text("5 دقائق").tag(5)
                                        Text("10 دقائق").tag(10)
                                        Text("15 دقيقة").tag(15)
                                        Text("20 دقيقة").tag(20)
                                        Text("30 دقيقة").tag(30)
                                        Text("45 دقيقة").tag(45)
                                        Text("60 دقيقة").tag(60)
                                    }
                                    .labelsHidden()
                                }
                            }
                        }
                        .padding(.vertical, 5)
                    }
                }

                Section("نقاط الخبرة") {
                    HStack {
                        Text("نقاط الصلاة")
                        Spacer()
                        Text("\(store.prayerXP) XP")
                            .bold()
                    }

                    HStack {
                        Text("نقاط التمارين")
                        Spacer()
                        Text("\(store.workoutXP) XP")
                            .bold()
                    }

                    HStack {
                        Text("الإجمالي")
                        Spacer()
                        Text("\(store.totalXP) XP")
                            .bold()
                    }
                }

                Section {
                    VStack(spacing: 8) {
                        Text("دين ودنيا")
                            .font(.headline)

                        Text("صلاتك موعدك، وحركتك عادتك")
                            .font(.footnote)
                            .foregroundStyle(.secondary)

                        Text("الإصدار الأول")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
            }
            .navigationTitle("الإعدادات")
        }
    }
}
