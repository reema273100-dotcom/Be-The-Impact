//
//  ContentView.swift
//  Be-The-Impact
//
//  Created by Reema on 12/07/1448 AH.
//

import SwiftData
import SwiftUI

struct ContentView: View {
    private enum Screen { case main, progress, settings }

    @State private var screen = Screen.main

    var body: some View {
        TabView(selection: $screen) {
            Tab("Home", systemImage: "house", value: .main) {
                HomeView { screen = .progress }
            }
            Tab("Progress", systemImage: "chart.bar.fill", value: .progress) {
                ProgressScreen { screen = .main }
            }
            Tab("Settings", systemImage: "gearshape", value: .settings) {
                SettingsView()
            }
        }
        .tint(.accent)
        
    }
}

#if DEBUG
#Preview {
    ContentView().modelContainer(DemoData.container)
}
#endif
