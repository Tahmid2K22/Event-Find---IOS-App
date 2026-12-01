//
//  ContentView.swift
//  Event Find
//
//  Created by Tahmid Hossain Chowdhury Mahin on 27/11/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var authManager = AuthManager()
    @StateObject private var eventManager = EventManager(startListening: false)

    var body: some View {
        Group {
            if authManager.isAuthenticated {
                HomeView(authManager: authManager, eventManager: eventManager)
            } else {
                AuthView(authManager: authManager)
            }
        }
        .onAppear {
            if authManager.isAuthenticated {
                eventManager.listenToEvents()
            }
        }
        .onChange(of: authManager.isAuthenticated) { _, isAuthenticated in
            if isAuthenticated {
                eventManager.listenToEvents()
            } else {
                eventManager.stopListening()
            }
        }
    }
}

#Preview {
    ContentView()
}
