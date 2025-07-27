//
//  MedBuddy.swift
//  MedBuddy
//
//  Created by Guest User on 2025-08-22.
//

import WidgetKit
import SwiftUI

// MARK: - Widget Data Models
struct MedicationReminder {
    let name: String
    let time: String
    let dosage: String
    let isTaken: Bool
    let icon: String
}

struct PrescriptionInfo {
    let totalMedications: Int
    let nextDose: String
    let refillDate: String?
    let emergencyContact: String
}

// MARK: - Sample Data
struct SampleData {
    static let medications = [
        MedicationReminder(name: "Paracetamol", time: "9:00 AM", dosage: "500mg", isTaken: true, icon: "pills.fill"),
        MedicationReminder(name: "Vitamin C", time: "12:00 PM", dosage: "1000mg", isTaken: false, icon: "leaf.fill"),
        MedicationReminder(name: "Omeprazole", time: "8:00 PM", dosage: "20mg", isTaken: false, icon: "capsule.fill")
    ]
    
    static let prescriptionInfo = PrescriptionInfo(
        totalMedications: 3,
        nextDose: "12:00 PM",
        refillDate: "Dec 15, 2024",
        emergencyContact: "Mom - +94 77 123 4567"
    )
}

// MARK: - Timeline Provider
struct Provider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), configuration: ConfigurationAppIntent())
    }

    func snapshot(for configuration: ConfigurationAppIntent, in context: Context) async -> SimpleEntry {
        SimpleEntry(date: Date(), configuration: configuration)
    }
    
    func timeline(for configuration: ConfigurationAppIntent, in context: Context) async -> Timeline<SimpleEntry> {
        var entries: [SimpleEntry] = []

        // Generate a timeline with entries every 4 hours to show medication updates
        let currentDate = Date()
        for hourOffset in 0 ..< 6 {
            let entryDate = Calendar.current.date(byAdding: .hour, value: hourOffset * 4, to: currentDate)!
            let entry = SimpleEntry(date: entryDate, configuration: configuration)
            entries.append(entry)
        }

        return Timeline(entries: entries, policy: .atEnd)
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let configuration: ConfigurationAppIntent
}

// MARK: - Main Widget View
struct MedBuddyEntryView : View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

// MARK: - Small Widget View
struct SmallWidgetView: View {
    let entry: SimpleEntry
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color.blue.opacity(0.8), Color.purple.opacity(0.6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            VStack(spacing: 8) {
                // Header
                HStack {
                    Image(systemName: "pills.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text("MedBuddy")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white.opacity(0.9))
                }
                
                Spacer()
                
                // Next medication
                VStack(spacing: 4) {
                    Text("Next Dose")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text(SampleData.prescriptionInfo.nextDose)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Vitamin C")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                        .lineLimit(1)
                }
                
                Spacer()
                
                // Medication count
                HStack {
                    Image(systemName: "pills")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text("\(SampleData.prescriptionInfo.totalMedications) Meds")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            .padding(12)
        }
    }
}

// MARK: - Medium Widget View
struct MediumWidgetView: View {
    let entry: SimpleEntry
    
    var body: some View {
        ZStack {
            // Background
            Color(.systemBackground)
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "pills.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.blue)
                        
                        Text("MediBuddy")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                    
                    Text(entry.date, style: .time)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                
                Divider()
                    .padding(.horizontal, 16)
                
                // Content
                HStack(spacing: 16) {
                    // Left side - Next medication
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Next Dose")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Text(SampleData.prescriptionInfo.nextDose)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.primary)
                        
                        Text("Vitamin C - 1000mg")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.blue)
                        
                        Button("Mark Taken") {
                            // Widget action
                        }
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.green)
                        .cornerRadius(8)
                    }
                    
                    // Right side - Quick info
                    VStack(alignment: .leading, spacing: 8) {
                        InfoRow(icon: "pills", title: "Total Meds", value: "\(SampleData.prescriptionInfo.totalMedications)")
                        InfoRow(icon: "calendar", title: "Refill", value: SampleData.prescriptionInfo.refillDate ?? "N/A")
                        InfoRow(icon: "phone", title: "Emergency", value: "Mom")
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
    }
}

// MARK: - Large Widget View
struct LargeWidgetView: View {
    let entry: SimpleEntry
    
    var body: some View {
        ZStack {
            // Background
            Color(.systemBackground)
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "pills.fill")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.blue)
                        
                        Text("Medication Dashboard")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                    
                    Text(entry.date, style: .date)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                Divider()
                    .padding(.horizontal, 20)
                
                // Today's Schedule
                VStack(alignment: .leading, spacing: 12) {
                    Text("Today's Schedule")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                        .padding(.horizontal, 20)
                    
                    ForEach(SampleData.medications, id: \.name) { medication in
                        MedicationRow(medication: medication)
                    }
                }
                .padding(.vertical, 12)
                
                Divider()
                    .padding(.horizontal, 20)
                
                // Quick Actions
                VStack(alignment: .leading, spacing: 12) {
                    Text("Quick Actions")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                        .padding(.horizontal, 20)
                    
                    HStack(spacing: 12) {
                        QuickActionButton(
                            icon: "plus.circle.fill",
                            title: "Add Med",
                            color: .blue
                        )
                        
                        QuickActionButton(
                            icon: "phone.circle.fill",
                            title: "Emergency",
                            color: .red
                        )
                        
                        QuickActionButton(
                            icon: "calendar.circle.fill",
                            title: "Schedule",
                            color: .green
                        )
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.vertical, 12)
            }
        }
    }
}

// MARK: - Supporting Views
struct InfoRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(.blue)
                .frame(width: 16)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
            }
        }
    }
}

struct MedicationRow: View {
    let medication: MedicationReminder
    
    var body: some View {
        HStack(spacing: 12) {
            // Status indicator
            Circle()
                .fill(medication.isTaken ? Color.green : Color.orange)
                .frame(width: 8, height: 8)
            
            // Medication icon
            Image(systemName: medication.icon)
                .font(.system(size: 16))
                .foregroundColor(.blue)
                .frame(width: 24)
            
            // Medication info
            VStack(alignment: .leading, spacing: 2) {
                Text(medication.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text("\(medication.dosage) • \(medication.time)")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Status
            Text(medication.isTaken ? "Taken" : "Due")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(medication.isTaken ? .green : .orange)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(medication.isTaken ? Color.green.opacity(0.1) : Color.orange.opacity(0.1))
                .cornerRadius(6)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
    }
}

struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .medium))
                .foregroundColor(color)
            
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Widget Configuration
struct MedBuddy: Widget {
    let kind: String = "MedBuddy"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: ConfigurationAppIntent.self, provider: Provider()) { entry in
            MedBuddyEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("MedBuddy")
        .description("Track your medications and health information")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - Preview
#Preview(as: .systemSmall) {
    MedBuddy()
} timeline: {
    SimpleEntry(date: .now, configuration: ConfigurationAppIntent())
}

#Preview(as: .systemMedium) {
    MedBuddy()
} timeline: {
    SimpleEntry(date: .now, configuration: ConfigurationAppIntent())
}

#Preview(as: .systemLarge) {
    MedBuddy()
} timeline: {
    SimpleEntry(date: .now, configuration: ConfigurationAppIntent())
}
