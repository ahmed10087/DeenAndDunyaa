
import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: AppStore
    @State private var selectedTab: AppTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("الرئيسية", systemImage: "house.fill")
                }
                .tag(AppTab.home)

            WorkoutsView()
                .tabItem {
                    Label("التمارين", systemImage: "figure.run")
                }
                .tag(AppTab.workouts)

            WeightView()
                .tabItem {
                    Label("الوزن", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(AppTab.weight)

            SettingsView()
                .tabItem {
                    Label("الإعدادات", systemImage: "gearshape.fill")
                }
                .tag(AppTab.settings)
        }
        .environment(\.layoutDirection, .rightToLeft)
        .tint(Color(red: 0.20, green: 0.48, blue: 0.32))
    }
}
