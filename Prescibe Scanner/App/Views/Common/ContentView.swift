//
//  ContentView.swift
//  Prescibe Scanner
//
//  Created by Guest User on 2025-07-29.
//

import SwiftUI


struct ContentView: View {
    @State private var selectedTab = 0
    @StateObject private var loginManager = LoginManager()
    
    var body: some View {
        if loginManager.isAuthenticated {
            TabView(selection: $selectedTab) {
                DashboardView()
                    .tabItem {
                        Label("Dashboard", systemImage: "house.fill")
                    }
                    .tag(0)
                PrescriptionListView()
                    .tabItem {
                        Label("Prescriptions", systemImage: "pills")
                    }
                    .tag(1)
                QuickAccessView()
                    .tabItem {
                        Label("Quick Access", systemImage: "bolt.fill")
                    }
                    .tag(2)
                HistoryView()
                    .tabItem {
                        Label("History", systemImage: "clock.arrow.circlepath")
                    }
                    .tag(3)
                UserProfileView(loginManager: loginManager)
                    .tabItem {
                        Label("Profile", systemImage: "person.crop.circle")
                    }
                    .tag(4)
            }
            .accentColor(.blue)
        } else {
            LoginView(loginManager: loginManager)
        }
    }
}

#Preview("Authenticated") {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
        .onAppear {
            // Simulate authenticated state
            let loginManager = LoginManager()
            loginManager.isAuthenticated = true
        }
}

#Preview("Login") {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
