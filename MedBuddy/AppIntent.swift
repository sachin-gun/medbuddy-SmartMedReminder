//
//  AppIntent.swift
//  MedBuddy
//
//  Created by Guest User on 2025-08-22.
//

import WidgetKit
import AppIntents

struct ConfigurationAppIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource { "MedBuddy Configuration" }
    static var description: IntentDescription { "Configure your medication widget preferences" }

    // Widget display mode
    @Parameter(title: "Display Mode", default: "medications")
    var displayMode: String
    
    // Emergency contact priority
    @Parameter(title: "Emergency Contact", default: "primary")
    var emergencyContact: String
    
    // Medication reminder style
    @Parameter(title: "Reminder Style", default: "detailed")
    var reminderStyle: String
}

extension ConfigurationAppIntent {
    static var medications: ConfigurationAppIntent {
        let intent = ConfigurationAppIntent()
        intent.displayMode = "medications"
        intent.emergencyContact = "primary"
        intent.reminderStyle = "detailed"
        return intent
    }
    
    static var emergency: ConfigurationAppIntent {
        let intent = ConfigurationAppIntent()
        intent.displayMode = "emergency"
        intent.emergencyContact = "primary"
        intent.reminderStyle = "simple"
        return intent
    }
    
    static var overview: ConfigurationAppIntent {
        let intent = ConfigurationAppIntent()
        intent.displayMode = "overview"
        intent.emergencyContact = "all"
        intent.reminderStyle = "summary"
        return intent
    }
}
