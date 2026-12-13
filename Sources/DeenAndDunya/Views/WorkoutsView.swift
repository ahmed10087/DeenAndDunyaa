
import SwiftUI

struct WorkoutsView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    SectionTitle(
                        title: "حرك جسمك",
                        subtitle: "خمس جولات، جولة بعد كل صلاة"
                    )

                    XPCard(
                        prayerXP: store.prayerXP,
                        workoutXP: store.workoutXP
                    )

                    ForEach(Prayer.allCases) { prayer in
                        AppCard {
                            HStack {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("جولة \(prayer.rawValue)")
                                        .font(.headline)

                                    Text(isCompleted(prayer) ? "اكتملت الجولة" : "20 XP عند الإنجاز")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                if isCompleted(prayer) {
                                    Label("مكتملة", systemImage: "checkmark.circle.fill")
                                        .foregroundStyle(.green)
                                } else {
                                    Button("إنهاء الجولة") {
                                        store.completeWorkout(prayer)
                                    }
                                    .buttonStyle(.borderedProminent)
                                    .tint(Color.deenGreen)
                                }
                            }
                        }
                    }

                    Text("عند إكمال الجولات الخمس تحصل على مكافأة إضافية قدرها 100 XP.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding()
            }
            .background(Color.deenBackground)
            .navigationTitle("التمارين")
        }
    }

    private func isCompleted(_ prayer: Prayer) -> Bool {
        store.workoutSessions.contains {
            $0.prayer == prayer &&
            Calendar.current.isDateInToday($0.date)
        }
    }
}
