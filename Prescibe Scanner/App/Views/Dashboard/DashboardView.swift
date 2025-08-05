import SwiftUI
import UIKit

struct DashboardView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Prescription.schedule, ascending: true)],
        animation: .default)
    private var prescriptions: FetchedResults<Prescription>
    
    var total: Int { prescriptions.count }
    var active: Int { prescriptions.filter { $0.isActive }.count }
    var delayed: Int {
        let now = Date()
        return prescriptions.filter { $0.isActive && !$0.isCompleted && ($0.schedule ?? now) < now }.count
    }
    var nextPrescription: Prescription? {
        let now = Date()
        return prescriptions.filter { $0.isActive && !$0.isCompleted && ($0.schedule ?? now) > now }.sorted { ($0.schedule ?? now) < ($1.schedule ?? now) }.first
    }
    var status: (text: String, color: Color, icon: String) {
        if delayed > 0 {
            return ("Some Delayed", .orange, "exclamationmark.triangle.fill")
        } else if active == 0 {
            return ("No Active Prescriptions", .gray, "minus.circle")
        } else {
            return ("All Good", .green, "checkmark.seal.fill")
        }
    }
    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 6..<12: return "Good Morning"
        case 12..<18: return "Good Afternoon"
        case 18..<22: return "Good Evening"
        default: return "Welcome"
        }
    }
    var delayedPrescriptions: [Prescription] {
        let now = Date()
        return prescriptions.filter { $0.isActive && !$0.isCompleted && ($0.schedule ?? now) < now }
            .sorted { ($0.schedule ?? now) < ($1.schedule ?? now) }
    }
    var upcomingPrescriptions: [Prescription] {
        let now = Date()
        return prescriptions.filter { $0.isActive && !$0.isCompleted && ($0.schedule ?? now) > now }
            .sorted { ($0.schedule ?? now) < ($1.schedule ?? now) }
    }
    var completedPrescriptions: [Prescription] {
        prescriptions.filter { $0.isCompleted }
            .sorted { ($0.completedDate ?? .distantPast) > ($1.completedDate ?? .distantPast) }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                // Header Section
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(gradient: Gradient(colors: [Color.blue.opacity(0.85), Color.purple.opacity(0.7)]), startPoint: .topLeading, endPoint: .bottomTrailing)
                        .frame(height: 180)
                        .cornerRadius(32, corners: [.bottomLeft, .bottomRight])
                        .shadow(color: .blue.opacity(0.15), radius: 12, x: 0, y: 8)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(greeting)
                            .font(.largeTitle.bold())
                            .foregroundColor(.white)
                        Text("Here's your prescription summary")
                            .font(.title3)
                            .foregroundColor(.white.opacity(0.85))
                    }
                    .padding(.leading, 24)
                    .padding(.bottom, 24)
                }
                
                // Status Card
                HStack {
                    ZStack {
                        Circle()
                            .fill(status.color.opacity(0.18))
                            .frame(width: 60, height: 60)
                        Image(systemName: status.icon)
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(status.color)
                    }
                    VStack(alignment: .leading) {
                        Text("Status")
                            .font(.headline)
                        Text(status.text)
                            .font(.title2.bold())
                            .foregroundColor(status.color)
                    }
                    Spacer()
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(20)
                .shadow(color: status.color.opacity(0.08), radius: 8, x: 0, y: 4)
                
                // Enhanced Stats Cards
                VStack(spacing: 16) {
                    HStack(spacing: 16) {
                        EnhancedStatCard(
                            title: "Total",
                            value: total,
                            color: .blue,
                            icon: "pills.fill",
                            gradient: [Color.blue.opacity(0.8), Color.blue.opacity(0.6)]
                        )
                        
                        EnhancedStatCard(
                            title: "Active",
                            value: active,
                            color: .green,
                            icon: "checkmark.circle.fill",
                            gradient: [Color.green.opacity(0.8), Color.green.opacity(0.6)]
                        )
                    }
                    
                    HStack(spacing: 16) {
                        EnhancedStatCard(
                            title: "Delayed",
                            value: delayed,
                            color: .orange,
                            icon: "clock.arrow.circlepath",
                            gradient: [Color.orange.opacity(0.8), Color.orange.opacity(0.6)]
                        )
                        
                        EnhancedStatCard(
                            title: "Completed",
                            value: completedPrescriptions.count,
                            color: .purple,
                            icon: "checkmark.seal.fill",
                            gradient: [Color.purple.opacity(0.8), Color.purple.opacity(0.6)]
                        )
                    }
                }
                
                // Delayed Prescriptions Section
                if !delayedPrescriptions.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.orange)
                                .font(.system(size: 18, weight: .semibold))
                            Text("Delayed Prescriptions")
                                .font(.headline.bold())
                                .foregroundColor(.orange)
                            Spacer()
                            Text("\(delayedPrescriptions.count)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.orange.opacity(0.1))
                                .cornerRadius(8)
                        }
                        
                        ForEach(delayedPrescriptions, id: \.id) { prescription in
                            DelayedPrescriptionCard(prescription: prescription) {
                                markPrescriptionCompleted(prescription)
                            }
                        }
                    }
                    .padding()
                    .background(Color.orange.opacity(0.05))
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.orange.opacity(0.2), lineWidth: 1)
                    )
                }
                
                // Upcoming Prescriptions Section
                if !upcomingPrescriptions.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "clock.fill")
                                .foregroundColor(.blue)
                                .font(.system(size: 18, weight: .semibold))
                            Text("Upcoming Prescriptions")
                                .font(.headline.bold())
                                .foregroundColor(.blue)
                            Spacer()
                            Text("\(upcomingPrescriptions.count)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(8)
                        }
                        
                        ForEach(upcomingPrescriptions, id: \.id) { prescription in
                            UpcomingPrescriptionCard(prescription: prescription) {
                                markPrescriptionCompleted(prescription)
                            }
                        }
                    }
                    .padding()
                    .background(Color.blue.opacity(0.05))
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.blue.opacity(0.2), lineWidth: 1)
                    )
                }
                
                // Next Prescription Highlight
                if let next = nextPrescription {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                                .font(.system(size: 16, weight: .semibold))
                            Text("Next Prescription")
                                .font(.headline.bold())
                                .foregroundColor(.primary)
                        }
                        
                        HStack(alignment: .top, spacing: 16) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.blue.opacity(0.12))
                                    .frame(width: 54, height: 54)
                                Image(systemName: "calendar")
                                    .font(.system(size: 28, weight: .medium))
                                    .foregroundColor(.blue)
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text(next.name ?? "No Name")
                                    .font(.title3.bold())
                                if let date = next.schedule {
                                    Text(date, style: .date) + Text(", ") + Text(date, style: .time)
                                }
                                Text(next.dosage ?? "")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(20)
                    .shadow(color: .blue.opacity(0.07), radius: 8, x: 0, y: 2)
                }
                
                // Recent History Section
                if !completedPrescriptions.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundColor(.green)
                                .font(.system(size: 18, weight: .semibold))
                            Text("Recent History")
                                .font(.headline.bold())
                                .foregroundColor(.green)
                            Spacer()
                        }
                        
                        ForEach(completedPrescriptions.prefix(3), id: \.id) { prescription in
                            CompletedPrescriptionCard(prescription: prescription)
                        }
                    }
                    .padding()
                    .background(Color.green.opacity(0.05))
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.green.opacity(0.2), lineWidth: 1)
                    )
                }
                
                Spacer(minLength: 24)
            }
            .padding(.horizontal)
            .padding(.top, 0)
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .navigationTitle("")
        .navigationBarHidden(true)
    }

    private func markPrescriptionCompleted(_ prescription: Prescription) {
        prescription.isCompleted = true
        prescription.completedDate = Date()
        do {
            try viewContext.save()
        } catch {
            // Handle error
        }
    }
}

// MARK: - Enhanced Stat Card
struct EnhancedStatCard: View {
    let title: String
    let value: Int
    let color: Color
    let icon: String
    let gradient: [Color]
    
    var body: some View {
        VStack(spacing: 12) {
            // Icon with gradient background
            ZStack {
                Circle()
                    .fill(LinearGradient(gradient: Gradient(colors: gradient), startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 50, height: 50)
                    .shadow(color: color.opacity(0.3), radius: 4, x: 0, y: 2)
                
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            // Value
            Text("\(value)")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(color)
            
            // Title
            Text(title)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 150)
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(color.opacity(0.1), lineWidth: 1)
        )
        .shadow(color: color.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Prescription Card Components
struct DelayedPrescriptionCard: View {
    let prescription: Prescription
    let onComplete: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.orange.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(.orange)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(prescription.name ?? "No Name")
                    .font(.body.bold())
                    .foregroundColor(.primary)
                
                if let date = prescription.schedule {
                    HStack {
                        Image(systemName: "clock")
                            .font(.caption)
                            .foregroundColor(.orange)
                        Text("Was due: \(date, style: .date) at \(date, style: .time)")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
                
                Text(prescription.dosage ?? "")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: onComplete) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.green)
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(Color.orange.opacity(0.08))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.orange.opacity(0.2), lineWidth: 1)
        )
    }
}

struct UpcomingPrescriptionCard: View {
    let prescription: Prescription
    let onComplete: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.blue.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: "clock.fill")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(.blue)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(prescription.name ?? "No Name")
                    .font(.body.bold())
                    .foregroundColor(.primary)
                
                if let date = prescription.schedule {
                    HStack {
                        Image(systemName: "calendar")
                            .font(.caption)
                            .foregroundColor(.blue)
                        Text("Due: \(date, style: .date) at \(date, style: .time)")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
                
                Text(prescription.dosage ?? "")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: onComplete) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.green)
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(Color.blue.opacity(0.08))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.blue.opacity(0.2), lineWidth: 1)
        )
    }
}

struct CompletedPrescriptionCard: View {
    let prescription: Prescription
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.green.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(.green)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(prescription.name ?? "No Name")
                    .font(.body.bold())
                    .foregroundColor(.primary)
                
                if let date = prescription.completedDate {
                    HStack {
                        Image(systemName: "checkmark.circle")
                            .font(.caption)
                            .foregroundColor(.green)
                        Text("Completed: \(date, style: .date) at \(date, style: .time)")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
                
                Text(prescription.dosage ?? "")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(12)
        .background(Color.green.opacity(0.08))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.green.opacity(0.2), lineWidth: 1)
        )
    }
}

// Helper for rounded corners
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape( RoundedCorner(radius: radius, corners: corners) )
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = 16.0
    var corners: UIRectCorner = .allCorners
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

// MARK: - Dashboard Previews
#Preview("Dashboard") {
    DashboardView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

#Preview("Enhanced Stat Card - Total") {
    EnhancedStatCard(
        title: "Total",
        value: 12,
        color: .blue,
        icon: "pills.fill",
        gradient: [Color.blue.opacity(0.8), Color.blue.opacity(0.6)]
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}

#Preview("Enhanced Stat Card - Active") {
    EnhancedStatCard(
        title: "Active",
        value: 8,
        color: .green,
        icon: "checkmark.circle.fill",
        gradient: [Color.green.opacity(0.8), Color.green.opacity(0.6)]
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}

#Preview("Enhanced Stat Card - Delayed") {
    EnhancedStatCard(
        title: "Delayed",
        value: 3,
        color: .orange,
        icon: "clock.arrow.circlepath",
        gradient: [Color.orange.opacity(0.8), Color.orange.opacity(0.6)]
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}

#Preview("Enhanced Stat Card - Completed") {
    EnhancedStatCard(
        title: "Completed",
        value: 15,
        color: .purple,
        icon: "checkmark.seal.fill",
        gradient: [Color.purple.opacity(0.8), Color.purple.opacity(0.6)]
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}

#Preview("Delayed Prescription Card") {
    DelayedPrescriptionCard(
        prescription: Prescription.preview,
        onComplete: {}
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}

#Preview("Upcoming Prescription Card") {
    UpcomingPrescriptionCard(
        prescription: Prescription.preview,
        onComplete: {}
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}

#Preview("Completed Prescription Card") {
    CompletedPrescriptionCard(prescription: Prescription.preview)
        .padding()
        .background(Color(.systemGroupedBackground))
} 
// Updated dashboard with better UI components
// Added quick access shortcuts
