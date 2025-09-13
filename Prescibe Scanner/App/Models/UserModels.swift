//
//  UserModels.swift
//  Prescibe Scanner
//
//  Created by Sachin on 2025-07-10.
//

import Foundation

// MARK: - User Profile Model
struct UserProfile {
    let id: String
    let email: String
    let name: String
    let givenName: String
    let familyName: String
    let pictureURL: URL?
}

// MARK: - User Health Data Model
struct UserHealthData {
    let email: String
    let name: String
    let age: Int
    let gender: Gender
    let height: Double // in cm
    let weight: Double // in kg
    let bloodType: BloodType
    let allergies: [String]
    let medicalConditions: [String]
    let emergencyContact: EmergencyContactData
}

// MARK: - Gender Enum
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

// MARK: - Blood Type Enum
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

// MARK: - Emergency Contact Data Model
struct EmergencyContactData {
    let name: String
    let phone: String
    let relationship: String
}
