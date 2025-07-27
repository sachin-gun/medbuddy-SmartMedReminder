import SwiftUI
import CoreData

struct QuickAccessView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var showingAddEmergencyContact = false
    @State private var selectedDoctor: Doctor?
    @State private var showingDoctorDetails = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Emergency Contacts Section
                    emergencyContactsSection
                    
                    // Quick Emergency Numbers
                    quickEmergencyNumbersSection
                    
                    // Doctors Section
                    doctorsSection
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Quick Access")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingAddEmergencyContact) {
                AddEmergencyContactView()
            }
            .sheet(isPresented: $showingDoctorDetails) {
                if let doctor = selectedDoctor {
                    DoctorDetailView(doctor: doctor)
                }
            }
        }
    }
    
    // MARK: - Emergency Contacts Section
    private var emergencyContactsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Emergency Contacts")
                    .font(.title2.bold())
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button(action: {
                    showingAddEmergencyContact = true
                }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
            
            // Default Emergency Contact (1990)
            EmergencyContactCard(
                name: "Emergency Services",
                phone: "1990",
                relationship: "National Emergency",
                isDefault: true
            )
            
            // User's Personal Emergency Contact (from signup)
            UserEmergencyContactCard()
            
            // User's Emergency Contacts
            EmergencyContactsList()
        }
    }
    
    // MARK: - Quick Emergency Numbers Section
    private var quickEmergencyNumbersSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Emergency Numbers")
                .font(.title2.bold())
                .foregroundColor(.primary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                QuickEmergencyCard(
                    title: "Police",
                    number: "119",
                    icon: "shield.fill",
                    color: .blue
                )
                
                QuickEmergencyCard(
                    title: "Ambulance",
                    number: "110",
                    icon: "cross.fill",
                    color: .red
                )
                
                QuickEmergencyCard(
                    title: "Fire",
                    number: "111",
                    icon: "flame.fill",
                    color: .orange
                )
                
                QuickEmergencyCard(
                    title: "Coast Guard",
                    number: "112",
                    icon: "water.waves",
                    color: .cyan
                )
            }
        }
    }
    
    // MARK: - Doctors Section
    private var doctorsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Find a Doctor")
                .font(.title2.bold())
                .foregroundColor(.primary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                ForEach(Doctor.specialties, id: \.self) { specialty in
                    DoctorSpecialtyCard(
                        specialty: specialty,
                        doctors: Doctor.doctors.filter { $0.specialty == specialty }
                    ) { doctor in
                        selectedDoctor = doctor
                        showingDoctorDetails = true
                    }
                }
            }
        }
    }
}



// MARK: - Emergency Contacts List
struct EmergencyContactsList: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \EmergencyContact.name, ascending: true)],
        animation: .default)
    private var emergencyContacts: FetchedResults<EmergencyContact>
    
    var body: some View {
        ForEach(emergencyContacts, id: \.id) { contact in
            EmergencyContactCard(
                name: contact.name ?? "",
                phone: contact.phone ?? "",
                relationship: contact.relationship ?? "Emergency Contact",
                isDefault: false
            )
        }
    }
}



// MARK: - Doctor Specialty Card
struct DoctorSpecialtyCard: View {
    let specialty: String
    let doctors: [Doctor]
    let onDoctorSelected: (Doctor) -> Void
    
    var body: some View {
        Button(action: {
            if let firstDoctor = doctors.first {
                onDoctorSelected(firstDoctor)
            }
        }) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "stethoscope")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.blue)
                    
                    Spacer()
                    
                    Text("\(doctors.count)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(specialty)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(2)
                    
                    if let firstDoctor = doctors.first {
                        Text("Dr. \(firstDoctor.name)")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemBackground))
                    .shadow(
                        color: Color.black.opacity(0.08),
                        radius: 6,
                        x: 0,
                        y: 2
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(.systemGray5), lineWidth: 0.5)
            )
        }
        .buttonStyle(.plain)
    }
}



// MARK: - Add Emergency Contact View
struct AddEmergencyContactView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var phone = ""
    @State private var relationship = ""
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Contact Name")
                            .font(.subheadline.bold())
                            .foregroundColor(.primary)
                        
                        TextField("Enter contact name", text: $name)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Phone Number")
                            .font(.subheadline.bold())
                            .foregroundColor(.primary)
                        
                        TextField("Enter phone number", text: $phone)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.phonePad)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Relationship")
                            .font(.subheadline.bold())
                            .foregroundColor(.primary)
                        
                        TextField("e.g., Spouse, Parent, Friend", text: $relationship)
                            .textFieldStyle(.roundedBorder)
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
                
                Button(action: saveEmergencyContact) {
                    Text("Add Contact")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            LinearGradient(
                                colors: [.blue, .blue.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                        .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .disabled(name.isEmpty || phone.isEmpty)
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            .navigationTitle("Add Emergency Contact")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func saveEmergencyContact() {
        let newContact = EmergencyContact(context: viewContext)
        newContact.id = UUID()
        newContact.name = name
        newContact.phone = phone
        newContact.relationship = relationship
        newContact.createdAt = Date()
        
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Error saving emergency contact: \(error)")
        }
    }
}

// MARK: - Doctor Detail View
struct DoctorDetailView: View {
    let doctor: Doctor
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Doctor Header
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [.blue.opacity(0.2), .blue.opacity(0.1)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 100, height: 100)
                                .overlay(
                                    Circle()
                                        .stroke(Color.blue.opacity(0.3), lineWidth: 1)
                                )
                            
                            Image(systemName: "stethoscope")
                                .font(.system(size: 40, weight: .medium))
                                .foregroundColor(.blue)
                        }
                        
                        VStack(spacing: 8) {
                            Text(doctor.name)
                                .font(.title2.bold())
                                .foregroundColor(.primary)
                            
                            Text(doctor.specialty)
                                .font(.headline)
                                .foregroundColor(.blue)
                        }
                    }
                    .padding(.top, 20)
                    
                    // Doctor Details
                    VStack(spacing: 16) {
                        DetailRow(icon: "building.2", title: "Hospital", value: doctor.hospital)
                        DetailRow(icon: "location", title: "Location", value: doctor.location)
                        DetailRow(icon: "phone", title: "Phone", value: doctor.phone)
                        DetailRow(icon: "clock", title: "Experience", value: doctor.experience)
                        DetailRow(icon: "graduationcap", title: "Qualifications", value: doctor.qualifications)
                        DetailRow(icon: "creditcard", title: "Consultation Fee", value: doctor.consultationFee)
                    }
                    .padding(.horizontal, 24)
                    
                    // Action Buttons
                    VStack(spacing: 12) {
                        Button(action: {
                            if let url = URL(string: "tel://\(doctor.phone.replacingOccurrences(of: " ", with: ""))") {
                                UIApplication.shared.open(url)
                            }
                        }) {
                            HStack {
                                Image(systemName: "phone.fill")
                                Text("Call Doctor")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(
                                LinearGradient(
                                    colors: [.green, .green.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                        }
                        
                        Button(action: {
                            // Book appointment functionality
                        }) {
                            HStack {
                                Image(systemName: "calendar.badge.plus")
                                Text("Book Appointment")
                            }
                            .font(.headline)
                            .foregroundColor(.blue)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Doctor Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Detail Row
struct DetailRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.blue)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.subheadline)
                    .foregroundColor(.primary)
            }
            
            Spacer()
        }
        .padding(12)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

// MARK: - User Emergency Contact Card
struct UserEmergencyContactCard: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \User.id, ascending: true)],
        animation: .default)
    private var users: FetchedResults<User>
    
    var userEmergencyContact: (name: String, phone: String, relationship: String)? {
        guard let currentUser = users.first,
              let name = currentUser.emergencyContactName,
              let phone = currentUser.emergencyContactPhone,
              let relationship = currentUser.emergencyContactRelationship,
              !name.isEmpty, !phone.isEmpty else {
            return nil
        }
        return (name: name, phone: phone, relationship: relationship)
    }
    
    var body: some View {
        if let contact = userEmergencyContact {
            EmergencyContactCard(
                name: contact.name,
                phone: contact.phone,
                relationship: contact.relationship,
                isDefault: false
            )
        }
    }
}

// MARK: - Quick Access View Previews
#Preview("Quick Access View") {
    QuickAccessView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

#Preview("Add Emergency Contact") {
    AddEmergencyContactView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

#Preview("Doctor Detail") {
    DoctorDetailView(doctor: Doctor.doctors.first!)
} 
