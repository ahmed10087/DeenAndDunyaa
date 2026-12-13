
import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var store: AppStore
    @State private var prayerService = PrayerTimeService()

    private let green = Color.deenGreen

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    header

                    XPCard(
                        prayerXP: store.prayerXP,
                        workoutXP: store.workoutXP
                    )

                    AppCard {
                        VStack(alignment: .leading, spacing: 14) {
                            SectionTitle(
                                title: "صلواتك اليوم",
                                subtitle: "صلاتك موعدك، وحركتك عادتك"
                            )

                            ForEach(store.prayerTimes) { item in
                                prayerRow(item)
                            }

                            if store.prayerTimes.isEmpty {
                                Text("جارٍ تحميل مواقيت الصلاة...")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    AppCard {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionTitle(title: "إنجاز اليوم")

                            HStack {
                                Label(
                                    "الصلوات المكتملة",
                                    systemImage: "checkmark.circle.fill"
                                )
                                Spacer()
                                Text("\(store.completedPrayers.count) / 5")
                                    .bold()
                            }

                            HStack {
                                Label(
                                    "جولات التمرين",
                                    systemImage: "figure.run"
                                )
                                Spacer()
                                Text("\(todayWorkoutCount) / 5")
                                    .bold()
                            }
                        }
                    }
                }
                .padding()
            }
            .background(Color.deenBackground)
            .navigationTitle("دين ودنيا")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                prayerService.onTimesUpdated = { times in
                    store.prayerTimes = times
                }
                prayerService.requestPrayerTimes()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("أهلًا بك في دين ودنيا")
                .font(.title2.bold())

            Text("خطوة صغيرة اليوم، عادة جميلة غدًا.")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func prayerRow(_ item: PrayerTime) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.prayer.rawValue)
                    .font(.headline)

                Text(item.time.formatted(date: .omitted, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if store.completedPrayers.contains(item.prayer) {
                Label("تمت", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else {
                Button("صليت") {
                    store.completePrayer(item.prayer)
                }
                .buttonStyle(.borderedProminent)
                .tint(green)
            }
        }
        .padding(.vertical, 5)
    }

    private var todayWorkoutCount: Int {
        store.workoutSessions.filter {
            Calendar.current.isDateInToday($0.date)
        }.count
    }
}
