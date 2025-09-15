//
//  PrescriptionModels.swift
//  Prescibe Scanner
//
//  Created by Sachin on 2025-07-10.
//

import Foundation
import CoreData
import SwiftUI

// MARK: - Prescription Filter Enum
enum PrescriptionFilter: CaseIterable {
    case all
    case active
    case completed
    case delayed
    case upcoming
    
    var displayName: String {
        switch self {
        case .all: return "All"
        case .active: return "Active"
        case .completed: return "Completed"
        case .delayed: return "Delayed"
        case .upcoming: return "Upcoming"
        }
    }
    
    func matches(_ prescription: Prescription) -> Bool {
        let now = Date()
        switch self {
        case .all:
            return true
        case .active:
            return prescription.isActive && !prescription.isCompleted
        case .completed:
            return prescription.isCompleted
        case .delayed:
            return prescription.isActive && !prescription.isCompleted && (prescription.schedule ?? now) < now
        case .upcoming:
            return prescription.isActive && !prescription.isCompleted && (prescription.schedule ?? now) > now
        }
    }
    
    func count(for prescriptions: FetchedResults<Prescription>) -> Int {
        prescriptions.filter { matches($0) }.count
    }
}
