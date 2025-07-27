import SwiftUI

struct SplashView: View {
    @State private var logoScale: CGFloat = 0.5
    @State private var logoOpacity: Double = 0
    @State private var titleOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var progressValue: CGFloat = 0
    @State private var showingPulse = false
    
    var body: some View {
        ZStack {
            // Background Gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.blue.opacity(0.9),
                    Color.purple.opacity(0.7),
                    Color.blue.opacity(0.5)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Animated Background Elements
            GeometryReader { geometry in
                ZStack {
                    // Floating circles
                    ForEach(0..<6) { index in
                        Circle()
                            .fill(Color.white.opacity(0.1))
                            .frame(width: CGFloat.random(in: 20...60))
                            .position(
                                x: CGFloat.random(in: 0...geometry.size.width),
                                y: CGFloat.random(in: 0...geometry.size.height)
                            )
                            .animation(
                                Animation.easeInOut(duration: Double.random(in: 3...6))
                                    .repeatForever(autoreverses: true)
                                    .delay(Double(index) * 0.5),
                                value: showingPulse
                            )
                    }
                }
            }
            
            VStack(spacing: 30) {
                Spacer()
                
                // Logo and Title Section
                VStack(spacing: 24) {
                    // Animated Logo
                    ZStack {
                        // Outer glow
                        Circle()
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 140, height: 140)
                            .scaleEffect(showingPulse ? 1.2 : 1.0)
                            .animation(
                                Animation.easeInOut(duration: 2)
                                    .repeatForever(autoreverses: true),
                                value: showingPulse
                            )
                        
                        // Main logo circle
                        Circle()
                            .fill(Color.white.opacity(0.3))
                            .frame(width: 120, height: 120)
                        
                        // App icon
                        Image(systemName: "pills.fill")
                            .font(.system(size: 50, weight: .bold))
                            .foregroundColor(.white)
                            .scaleEffect(logoScale)
                            .opacity(logoOpacity)
                    }
                    .scaleEffect(logoScale)
                    .opacity(logoOpacity)
                    
                    // Title and Subtitle
                    VStack(spacing: 12) {
                        Text("MediBuddy")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .opacity(titleOpacity)
                        
                        Text("Smart Medication Management")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.9))
                            .opacity(subtitleOpacity)
                    }
                }
                
                Spacer()
                
                // Loading Progress
                VStack(spacing: 16) {
                    // Progress Bar
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.white.opacity(0.3))
                            .frame(width: 200, height: 4)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.white)
                            .frame(width: 200 * progressValue, height: 4)
                            .animation(.easeInOut(duration: 0.5), value: progressValue)
                    }
                    
                    // Loading Text
                    Text("Initializing...")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                }
                .opacity(subtitleOpacity)
                
                Spacer()
                
                // Footer
                VStack(spacing: 8) {
                    Text("Version 1.0")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.6))
                    
                    Text("© 2025 MediBuddy")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.6))
                }
                .padding(.bottom, 40)
            }
            .padding(.horizontal, 40)
        }
        .onAppear {
            startAnimations()
        }
    }
    
    private func startAnimations() {
        // Start pulse animation
        showingPulse = true
        
        // Logo animation
        withAnimation(.easeOut(duration: 0.8)) {
            logoScale = 1.0
            logoOpacity = 1.0
        }
        
        // Title animation
        withAnimation(.easeOut(duration: 0.6).delay(0.3)) {
            titleOpacity = 1.0
        }
        
        // Subtitle animation
        withAnimation(.easeOut(duration: 0.6).delay(0.6)) {
            subtitleOpacity = 1.0
        }
        
        // Progress animation
        withAnimation(.easeInOut(duration: 1.5).delay(0.9)) {
            progressValue = 1.0
        }
    }
}

// MARK: - Splash View Preview
struct SplashView_Previews: PreviewProvider {
    static var previews: some View {
        SplashView()
    }
} 
