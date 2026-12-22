//
//  ContentView.swift
//  Be-The-Impact
//
//  Created by Reema on 12/07/1448 AH.
//

import SwiftData
import SwiftUI

struct ContentView: View {
    private enum Screen { case main, progress, profile, settings }

    @State private var screen = Screen.main

    var body: some View {
        TabView(selection: $screen) {
            Tab("Main", systemImage: "house", value: .main) {
                HomeView()
            }
            Tab("Progress", systemImage: "chart.bar", value: .progress) {
                ProgressScreen { screen = .main }
            }
            Tab("Profile", systemImage: "person", value: .profile) {
                // Not designed yet.
                ContentUnavailableView("Profile is coming soon", systemImage: "person")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.night)
            }
            Tab("Settings", systemImage: "gearshape", value: .settings) {
                // Settings comes in its own branch.
                ContentUnavailableView("Settings is coming soon", systemImage: "gearshape")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.night)
            }
        }
        .tint(.signal)
        .preferredColorScheme(.dark)
    }
}

#if DEBUG
#Preview {
    ContentView().modelContainer(DemoData.container)
}
#endif
