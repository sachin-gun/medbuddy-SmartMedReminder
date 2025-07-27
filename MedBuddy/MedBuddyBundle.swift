//
//  MedBuddyBundle.swift
//  MedBuddy
//
//  Created by Guest User on 2025-08-22.
//

import WidgetKit
import SwiftUI

@main
struct MedBuddyBundle: WidgetBundle {
    var body: some Widget {
        MedBuddy()
        MedBuddyEmergency()
        MedBuddyOverview()
    }
}

// MARK: - Emergency Widget
struct MedBuddyEmergency: Widget {
    let kind: String = "MedBuddyEmergency"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: ConfigurationAppIntent.self, provider: Provider()) { entry in
            EmergencyWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Emergency Contacts")
        .description("Quick access to emergency contacts and medical services")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Overview Widget
struct MedBuddyOverview: Widget {
    let kind: String = "MedBuddyOverview"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: ConfigurationAppIntent.self, provider: Provider()) { entry in
            OverviewWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Health Overview")
        .description("Summary of your health and medication status")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

// MARK: - Emergency Widget View
struct EmergencyWidgetView: View {
    let entry: SimpleEntry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        if family == .systemSmall {
            SmallEmergencyWidget(entry: entry)
        } else {
            MediumEmergencyWidget(entry: entry)
        }
    }
}

struct SmallEmergencyWidget: View {
    let entry: SimpleEntry
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color.red.opacity(0.8), Color.orange.opacity(0.6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            VStack(spacing: 8) {
                // Header
                HStack {
                    Image(systemName: "phone.circle.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text("Emergency")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white.opacity(0.9))
                }
                
                Spacer()
                
                // Emergency number
                VStack(spacing: 4) {
                    Text("Emergency")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text("1990")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("National")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                }
                
                Spacer()
                
                // Contact info
                HStack {
                    Image(systemName: "person.2.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text("Mom")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            .padding(12)
        }
    }
}

struct MediumEmergencyWidget: View {
    let entry: SimpleEntry
    
    var body: some View {
        ZStack {
            Color(.systemBackground)
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "phone.circle.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.red)
                        
                        Text("Emergency Contacts")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                    
                    Text("24/7")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.red)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(8)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                
                Divider()
                    .padding(.horizontal, 16)
                
                // Emergency numbers grid
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    EmergencyNumberCard(number: "1990", title: "Emergency", color: .red)
                    EmergencyNumberCard(number: "119", title: "Police", color: .blue)
                    EmergencyNumberCard(number: "110", title: "Ambulance", color: .red)
                    EmergencyNumberCard(number: "111", title: "Fire", color: .orange)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
    }
}

struct EmergencyNumberCard: View {
    let number: String
    let title: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 6) {
            Text(number)
                .font(.system(size: 16, weight: .bold))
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

// MARK: - Overview Widget View
struct OverviewWidgetView: View {
    let entry: SimpleEntry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        if family == .systemMedium {
            MediumOverviewWidget(entry: entry)
        } else {
            LargeOverviewWidget(entry: entry)
        }
    }
}

struct MediumOverviewWidget: View {
    let entry: SimpleEntry
    
    var body: some View {
        ZStack {
            Color(.systemBackground)
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.pink)
                        
                        Text("Health Overview")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                    
                    Text("Today")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                
                Divider()
                    .padding(.horizontal, 16)
                
                // Health stats
                HStack(spacing: 16) {
                    HealthStatCard(
                        icon: "pills.fill",
                        title: "Medications",
                        value: "3",
                        color: .blue
                    )
                    
                    HealthStatCard(
                        icon: "checkmark.circle.fill",
                        title: "Taken Today",
                        value: "1/3",
                        color: .green
                    )
                    
                    HealthStatCard(
                        icon: "calendar",
                        title: "Next Refill",
                        value: "Dec 15",
                        color: .orange
                    )
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
    }
}

struct LargeOverviewWidget: View {
    let entry: SimpleEntry
    
    var body: some View {
        ZStack {
            Color(.systemBackground)
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.pink)
                        
                        Text("Health Dashboard")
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
                
                // Health summary
                VStack(alignment: .leading, spacing: 16) {
                    Text("Today's Summary")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                        .padding(.horizontal, 20)
                    
                    HStack(spacing: 20) {
                        VStack(spacing: 8) {
                            Image(systemName: "pills.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.blue)
                            
                            Text("3")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.primary)
                            
                            Text("Medications")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                        }
                        
                        VStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.green)
                            
                            Text("1/3")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.primary)
                            
                            Text("Taken")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                        }
                        
                        VStack(spacing: 8) {
                            Image(systemName: "clock.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.orange)
                            
                            Text("2")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.primary)
                            
                            Text("Due")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.vertical, 12)
                
                Divider()
                    .padding(.horizontal, 20)
                
                // Quick health tips
                VStack(alignment: .leading, spacing: 8) {
                    Text("Health Tip")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.primary)
                        .padding(.horizontal, 20)
                    
                    Text("Stay hydrated and take your medications with food when possible.")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 20)
                        .lineLimit(2)
                }
                .padding(.vertical, 12)
            }
        }
    }
}

struct HealthStatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.primary)
            
            Text(title)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}
