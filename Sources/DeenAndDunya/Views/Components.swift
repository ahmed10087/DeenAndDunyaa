
import SwiftUI

extension Color {
    static let deenGreen = Color(red: 0.08, green: 0.30, blue: 0.20)
    static let deenLime = Color(red: 0.72, green: 0.88, blue: 0.34)
    static let deenBackground = Color(uiColor: .systemGroupedBackground)
}

struct SectionTitle: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(.primary)

            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct XPCard: View {
    let prayerXP: Int
    let workoutXP: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("رحلتك مستمرة")
                .font(.headline)

            HStack {
                xpItem(title: "نقاط الصلاة", value: prayerXP, icon: "moon.stars.fill")
                Spacer()
                xpItem(title: "نقاط التمرين", value: workoutXP, icon: "figure.run")
            }

            Divider()

            HStack {
                Text("إجمالي الخبرة")
                Spacer()
                Text("\(prayerXP + workoutXP) XP")
                    .font(.title2.bold())
                    .foregroundStyle(Color.deenGreen)
            }
        }
        .padding()
        .background(Color.deenLime.opacity(0.16))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func xpItem(title: String, value: Int, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: icon)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text("\(value) XP")
                .font(.title3.bold())
        }
    }
}

struct AppCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding()
            .background(Color(uiColor: .secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}
