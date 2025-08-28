//
//  DoctorModels.swift
//  Prescibe Scanner
//
//  Created by Sachin on 2025-07-10.
//

import Foundation

// MARK: - Doctor Model
struct Doctor {
    let name: String
    let specialty: String
    let hospital: String
    let location: String
    let phone: String
    let experience: String
    let qualifications: String
    let consultationFee: String
    let imageName: String
    
    static let specialties = [
        "Cardiologist",
        "Dermatologist", 
        "Orthopedic Surgeon",
        "Pediatrician",
        "Neurologist",
        "Psychiatrist",
        "Gynecologist",
        "Dentist",
        "Ophthalmologist",
        "ENT Specialist",
        "General Physician",
        "Surgeon"
    ]
    
    static let doctors: [Doctor] = [
        // Cardiologists
        Doctor(name: "Dr. Anura Weerasinghe", specialty: "Cardiologist", hospital: "Asiri Hospital", location: "Colombo", phone: "+94 11 230 0000", experience: "15+ years", qualifications: "MBBS, MD (Cardiology)", consultationFee: "Rs. 3,500", imageName: "doctor1"),
        Doctor(name: "Dr. Priyantha Perera", specialty: "Cardiologist", hospital: "Nawaloka Hospital", location: "Colombo", phone: "+94 11 557 7111", experience: "12+ years", qualifications: "MBBS, MD (Cardiology)", consultationFee: "Rs. 3,200", imageName: "doctor2"),
        
        // Dermatologists
        Doctor(name: "Dr. Nirmala Wijesekara", specialty: "Dermatologist", hospital: "Durdans Hospital", location: "Colombo", phone: "+94 11 214 0000", experience: "18+ years", qualifications: "MBBS, MD (Dermatology)", consultationFee: "Rs. 4,000", imageName: "doctor3"),
        Doctor(name: "Dr. Sunil Fernando", specialty: "Dermatologist", hospital: "Lanka Hospitals", location: "Colombo", phone: "+94 11 553 0000", experience: "14+ years", qualifications: "MBBS, MD (Dermatology)", consultationFee: "Rs. 3,800", imageName: "doctor4"),
        
        // Orthopedic Surgeons
        Doctor(name: "Dr. Rohan Silva", specialty: "Orthopedic Surgeon", hospital: "Asiri Surgical Hospital", location: "Colombo", phone: "+94 11 230 0000", experience: "20+ years", qualifications: "MBBS, MS (Orthopedics)", consultationFee: "Rs. 4,500", imageName: "doctor5"),
        Doctor(name: "Dr. Kamal Jayasuriya", specialty: "Orthopedic Surgeon", hospital: "Nawaloka Hospital", location: "Colombo", phone: "+94 11 557 7111", experience: "16+ years", qualifications: "MBBS, MS (Orthopedics)", consultationFee: "Rs. 4,200", imageName: "doctor6"),
        
        // Pediatricians
        Doctor(name: "Dr. Shanthi Mendis", specialty: "Pediatrician", hospital: "Lady Ridgeway Hospital", location: "Colombo", phone: "+94 11 269 1111", experience: "22+ years", qualifications: "MBBS, MD (Pediatrics)", consultationFee: "Rs. 2,800", imageName: "doctor7"),
        Doctor(name: "Dr. Nimali Karunaratne", specialty: "Pediatrician", hospital: "Asiri Hospital", location: "Colombo", phone: "+94 11 230 0000", experience: "19+ years", qualifications: "MBBS, MD (Pediatrics)", consultationFee: "Rs. 3,000", imageName: "doctor8"),
        
        // Neurologists
        Doctor(name: "Dr. Ajith Weerasinghe", specialty: "Neurologist", hospital: "National Hospital", location: "Colombo", phone: "+94 11 269 1111", experience: "25+ years", qualifications: "MBBS, MD (Neurology)", consultationFee: "Rs. 4,800", imageName: "doctor9"),
        Doctor(name: "Dr. Ranjith Silva", specialty: "Neurologist", hospital: "Lanka Hospitals", location: "Colombo", phone: "+94 11 553 0000", experience: "21+ years", qualifications: "MBBS, MD (Neurology)", consultationFee: "Rs. 4,600", imageName: "doctor10"),
        
        // Psychiatrists
        Doctor(name: "Dr. Harsha Perera", specialty: "Psychiatrist", hospital: "National Institute of Mental Health", location: "Angoda", phone: "+94 11 269 1111", experience: "17+ years", qualifications: "MBBS, MD (Psychiatry)", consultationFee: "Rs. 3,500", imageName: "doctor11"),
        Doctor(name: "Dr. Manjula Fernando", specialty: "Psychiatrist", hospital: "Asiri Hospital", location: "Colombo", phone: "+94 11 230 0000", experience: "15+ years", qualifications: "MBBS, MD (Psychiatry)", consultationFee: "Rs. 3,800", imageName: "doctor12"),
        
        // Gynecologists
        Doctor(name: "Dr. Nirmala Perera", specialty: "Gynecologist", hospital: "De Soysa Hospital", location: "Colombo", phone: "+94 11 269 1111", experience: "23+ years", qualifications: "MBBS, MD (Obstetrics & Gynecology)", consultationFee: "Rs. 3,200", imageName: "doctor13"),
        Doctor(name: "Dr. Shanthi Silva", specialty: "Gynecologist", hospital: "Nawaloka Hospital", location: "Colombo", phone: "+94 11 557 7111", experience: "18+ years", qualifications: "MBBS, MD (Obstetrics & Gynecology)", consultationFee: "Rs. 3,500", imageName: "doctor14"),
        
        // Dentists
        Doctor(name: "Dr. Ramesh Fernando", specialty: "Dentist", hospital: "Dental Institute", location: "Colombo", phone: "+94 11 269 1111", experience: "16+ years", qualifications: "BDS, MDS", consultationFee: "Rs. 2,500", imageName: "doctor15"),
        Doctor(name: "Dr. Priya Mendis", specialty: "Dentist", hospital: "Asiri Dental", location: "Colombo", phone: "+94 11 230 0000", experience: "14+ years", qualifications: "BDS, MDS", consultationFee: "Rs. 2,800", imageName: "doctor16"),
        
        // Ophthalmologists
        Doctor(name: "Dr. Anil Jayasuriya", specialty: "Ophthalmologist", hospital: "Eye Hospital", location: "Colombo", phone: "+94 11 269 1111", experience: "20+ years", qualifications: "MBBS, MD (Ophthalmology)", consultationFee: "Rs. 3,500", imageName: "doctor17"),
        Doctor(name: "Dr. Nimali Karunaratne", specialty: "Ophthalmologist", hospital: "Asiri Eye Center", location: "Colombo", phone: "+94 11 230 0000", experience: "17+ years", qualifications: "MBBS, MD (Ophthalmology)", consultationFee: "Rs. 3,800", imageName: "doctor18"),
        
        // ENT Specialists
        Doctor(name: "Dr. Sunil Perera", specialty: "ENT Specialist", hospital: "ENT Hospital", location: "Colombo", phone: "+94 11 269 1111", experience: "19+ years", qualifications: "MBBS, MS (ENT)", consultationFee: "Rs. 3,200", imageName: "doctor19"),
        Doctor(name: "Dr. Kamal Silva", specialty: "ENT Specialist", hospital: "Nawaloka Hospital", location: "Colombo", phone: "+94 11 557 7111", experience: "15+ years", qualifications: "MBBS, MS (ENT)", consultationFee: "Rs. 3,500", imageName: "doctor20"),
        
        // General Physicians
        Doctor(name: "Dr. Ranjith Mendis", specialty: "General Physician", hospital: "General Hospital", location: "Colombo", phone: "+94 11 269 1111", experience: "12+ years", qualifications: "MBBS, MD (General Medicine)", consultationFee: "Rs. 2,000", imageName: "doctor21"),
        Doctor(name: "Dr. Manjula Jayasuriya", specialty: "General Physician", hospital: "Asiri Hospital", location: "Colombo", phone: "+94 11 230 0000", experience: "10+ years", qualifications: "MBBS, MD (General Medicine)", consultationFee: "Rs. 2,200", imageName: "doctor22"),
        
        // Surgeons
        Doctor(name: "Dr. Ajith Fernando", specialty: "Surgeon", hospital: "National Hospital", location: "Colombo", phone: "+94 11 269 1111", experience: "24+ years", qualifications: "MBBS, MS (Surgery)", consultationFee: "Rs. 4,500", imageName: "doctor23"),
        Doctor(name: "Dr. Harsha Silva", specialty: "Surgeon", hospital: "Nawaloka Hospital", location: "Colombo", phone: "+94 11 557 7111", experience: "20+ years", qualifications: "MBBS, MS (Surgery)", consultationFee: "Rs. 4,200", imageName: "doctor24")
    ]
}

// MARK: - Doctor Specialty Icon Helper
struct DoctorSpecialtyIcon {
    static func getIcon(for specialty: String) -> String {
        switch specialty.lowercased() {
        case "cardiologist":
            return "heart.fill"
        case "dermatologist":
            return "hand.raised.fill"
        case "orthopedic surgeon":
            return "figure.walk"
        case "pediatrician":
            return "figure.and.child.holdinghands"
        case "neurologist":
            return "brain.head.profile"
        case "psychiatrist":
            return "brain"
        case "gynecologist":
            return "person.2.fill"
        case "dentist":
            return "mouth.fill"
        case "ophthalmologist":
            return "eye.fill"
        case "ent specialist":
            return "ear.fill"
        case "general physician":
            return "stethoscope"
        case "surgeon":
            return "scissors"
        default:
            return "stethoscope"
        }
    }
} // Doctor models and data structures
// Medical professional information
