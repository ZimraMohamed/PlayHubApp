import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HomeTab()
                .tabItem {
                    Label("Home", systemImage: "house")
                }

            StatsTab()
                .tabItem {
                    Label("Stats", systemImage: "chart.bar")
                }

            MapTab()
                .tabItem {
                    Label("Map", systemImage: "map")
                }

            SettingsTab()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
        }
        .preferredColorScheme(.dark)
    }
}

