//
//  Prescibe_ScannerApp.swift
//  Prescibe Scanner
//
//  Created by Guest User on 2025-07-29.
//

import SwiftUI
import UserNotifications
import FirebaseCore
import AVFoundation

@main
struct Prescibe_ScannerApp: App {
    let persistenceController = PersistenceController.shared
    @State private var showingSplash = true
    
    init() {
        FirebaseApp.configure()
        
        // Request notification permissions immediately
        NotificationManager.shared.requestPermission()
        
        // Request camera permissions
        AVCaptureDevice.requestAccess(for: .video) { granted in
            print("Camera permission granted: \(granted)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                if showingSplash {
                    SplashView()
                        .transition(.opacity)
                        .zIndex(1)
                } else {
                    ContentView()
                        .environment(\.managedObjectContext, persistenceController.container.viewContext)
                        .transition(.opacity)
                        .zIndex(0)
                }
            }
            .animation(.easeInOut(duration: 0.5), value: showingSplash)
            .onAppear {
                // Show splash for 2.5 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                    withAnimation {
                        showingSplash = false
                    }
                }
            }
        }
    }
}
// Final optimizations and bug fixes
// Ready for production release
