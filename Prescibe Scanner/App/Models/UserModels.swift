//
//  UserModels.swift
//  Prescibe Scanner
//
//  Created by Sachin on 2025-07-10.
//

import Foundation


struct UserProfile {
    let id: String
    let email: String
    let name: String
    let givenName: String
    let familyName: String
    let pictureURL: URL?
}


struct UserHealthData {
    let email: String
    let name: String
    let age: Int
    let gender: Gender
    let height: Double
    let weight: Double
    let bloodType: BloodType
    let allergies: [String]
    let medicalConditions: [String]
    let emergencyContact: EmergencyContactData
}


enum Gender: String, CaseIterable {
    case male = "male"
    case female = "female"
    
    var displayName: String {
        switch self {
        case .male: return "Male"
        case .female: return "Female"
        }
    }
}

enum BloodType: String, CaseIterable {
    case aPositive = "A+"
    case aNegative = "A-"
    case bPositive = "B+"
    case bNegative = "B-"
    case abPositive = "AB+"
    case abNegative = "AB-"
    case oPositive = "O+"
    case oNegative = "O-"
    case unknown = "Unknown"
    
    var displayName: String {
        return self.rawValue
    }
}


struct EmergencyContactData {
    let name: String
    let phone: String
    let relationship: String
}
