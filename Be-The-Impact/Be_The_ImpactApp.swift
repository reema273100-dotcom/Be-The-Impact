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
    init() {
        #if DEBUG
        VoiceCommandFileTest.runIfAsked()
        #endif
    }

    var body: some Scene {
        WindowGroup {
            #if DEBUG
            if DemoData.isRequested {
                RootView().appLanguage().modelContainer(DemoData.container)
            } else {
                RootView().appLanguage().modelContainer(for: PracticeSession.self)
            }
            #else
            RootView().appLanguage().modelContainer(for: PracticeSession.self)
            #endif
        }
    }
}
