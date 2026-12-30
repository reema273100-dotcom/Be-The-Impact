//
//  ContentView.swift
//  Be-The-Impact
//
//  Created by Reema on 12/07/1448 AH.
//

import SwiftData
import SwiftUI

struct ContentView: View {
    // No tab bar: Home is the start, Progress opens from its week card and
    // Settings from the gear at the top of Home.
    var body: some View {
        NavigationStack {
            HomeView()
        }
        .tint(.accent)
    }
}

#if DEBUG
#Preview {
    ContentView().modelContainer(DemoData.container)
}
#endif
