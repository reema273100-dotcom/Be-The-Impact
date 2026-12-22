//
//  Be_The_ImpactApp.swift
//  Be-The-Impact
//
//  Created by Reema on 12/07/1448 AH.
//

import SwiftData
import SwiftUI

@main
struct Be_The_ImpactApp: App {
    var body: some Scene {
        WindowGroup {
            #if DEBUG
            if DemoData.isRequested {
                ContentView().modelContainer(DemoData.container)
            } else {
                ContentView().modelContainer(for: PracticeSession.self)
            }
            #else
            ContentView().modelContainer(for: PracticeSession.self)
            #endif
        }
    }
}
