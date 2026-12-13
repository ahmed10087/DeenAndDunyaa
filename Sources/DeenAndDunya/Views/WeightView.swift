
import SwiftUI

struct WeightView: View {
    @EnvironmentObject var store: AppStore
    @State private var weightText = ""

    private var monthlyEntries: [WeightEntry] {
        let calendar = Calendar.current
        return store.weightEntries
            .filter {
                calendar.isDate($0.date, equalTo: Date(), toGranularity: .month)
            }
            .sorted { $0.date < $1.date }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    AppCard {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionTitle(
                                title: "سجل وزنك",
                                subtitle: "تابع تغيّرك بهدوء، فالصحة رحلة وليست سباقًا."
                            )

                            HStack {
                                TextField("الوزن بالكيلو", text: $weightText)
                                    .keyboardType(.decimalPad)
                                    .textFieldStyle(.roundedBorder)

                                Button("إضافة") {
                                    addWeight()
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(Color.deenGreen)
                            }
                        }
                    }

                    AppCard {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionTitle(title: "سجل هذا الشهر")

                            if monthlyEntries.isEmpty {
                                Text("لم تسجل وزنًا هذا الشهر بعد.")
                                    .foregroundStyle(.secondary)
                            } else {
                                ForEach(monthlyEntries) { entry in
                                    HStack {
                                        Text(entry.date.formatted(date: .numeric, time: .omitted))
                                        Spacer()
                                        Text("\(entry.weight, specifier: "%.1f") كجم")
                                            .bold()
                                    }
                                    Divider()
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .background(Color.deenBackground)
            .navigationTitle("الوزن")
        }
    }

    private func addWeight() {
        let normalized = weightText.replacingOccurrences(of: ",", with: ".")
        guard let value = Double(normalized), value > 0, value < 500 else {
            return
        }

        store.addWeight(value)
        weightText = ""
    }
}
