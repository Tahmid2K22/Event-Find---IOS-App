//
//  Event_FindApp.swift
//  Event Find
//
//  Created by Tahmid Hossain Chowdhury Mahin on 27/11/26.
//

import FirebaseCore
import SwiftUI

@main
struct Event_FindApp: App {
    init() {
        if Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil {
            FirebaseApp.configure()
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.light)
        }
    }
}
