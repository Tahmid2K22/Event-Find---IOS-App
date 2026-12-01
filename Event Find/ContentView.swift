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

    private let violet = Color(red: 0.42, green: 0.15, blue: 0.82)

    var body: some View {
        Group {
            if authManager.isAuthenticated {
                TabView {
                    HomeView(authManager: authManager, eventManager: eventManager)
                        .tabItem {
                            Label("Events", systemImage: "calendar")
                        }

                    ProfileView(authManager: authManager)
                        .tabItem {
                            Label("Profile", systemImage: "person")
                        }
                }
                .tint(violet)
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
