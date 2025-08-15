import SwiftUI
import UIKit

struct UserProfileView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        entity: User.entity(),
        sortDescriptors: [],
        animation: .default)
    private var users: FetchedResults<User>
    
    let loginManager: LoginManager
    
    @State private var name = ""
    @State private var age: Int = 18
    @State private var showingImagePicker = false
    @State private var profileImage: UIImage? = nil
    @State private var showingPrivacyPolicy = false
    @State private var showingHelp = false
    @State private var showingSignOutAlert = false
    @State private var showingImagePickerAlert = false
    @State private var showingSignOutOptions = false
    @State private var isEditing = false
    
    var user: User? { users.first }
    
    init(loginManager: LoginManager) {
        self.loginManager = loginManager
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile Header
                    profileHeaderSection
                    
                    // Google Account Info (if signed in with Google)
                    if let googleProfile = loginManager.userProfile {
                        googleAccountSection(profile: googleProfile)
                    }
                    
                    // User Info Section
                    userInfoSection
                    
                    // Settings Section
                    settingsSection
                    
                    // Support Section
                    supportSection
                    
                    // Sign Out Section
                    signOutSection
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                loadUserData()
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(image: $profileImage)
            }
            .sheet(isPresented: $showingPrivacyPolicy) {
                PrivacyPolicyView()
            }
            .sheet(isPresented: $showingHelp) {
                HelpView()
            }
            .alert("Sign Out", isPresented: $showingSignOutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Sign Out", role: .destructive) {
                    signOut()
                }
            } message: {
                Text("Are you sure you want to sign out?")
            }
            .alert("Profile Picture", isPresented: $showingImagePickerAlert) {
                Button("Camera") {
                    // Handle camera
                }
                Button("Photo Library") {
                    showingImagePicker = true
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Choose how to add a profile picture")
            }
            .actionSheet(isPresented: $showingSignOutOptions) {
                ActionSheet(
                    title: Text("Sign Out Options"),
                    message: Text("Choose how you want to sign out"),
                    buttons: [
                        .default(Text("Sign Out")) {
                            signOut()
                        },
                        .destructive(Text("Sign Out & Revoke Access")) {
                            revokeAccess()
                        },
                        .cancel()
                    ]
                )
            }
        }
    }
    
    // MARK: - Profile Header Section
    private var profileHeaderSection: some View {
        VStack(spacing: 24) {
            // Profile Image
            Button(action: { showingImagePickerAlert = true }) {
                ZStack {
                    if let image = profileImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(Color.blue, lineWidth: 2)
                            )
                    } else {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [.blue.opacity(0.1), .blue.opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 100, height: 100)
                            .overlay(
                                Image(systemName: "person.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(.blue)
                            )
                            .overlay(
                                Circle()
                                    .stroke(Color.blue.opacity(0.3), lineWidth: 1)
                            )
                    }
                    
                    // Edit indicator
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Circle()
                                .fill(Color.blue)
                                .frame(width: 28, height: 28)
                                .overlay(
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.white)
                                )
                        }
                    }
                }
            }
            .buttonStyle(.plain)
            
            // Profile Info
            VStack(spacing: 8) {
                if isEditing {
                    TextField("Enter your name", text: $name)
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)
                        .textFieldStyle(.plain)
                } else {
                    Text(name.isEmpty ? "Add Your Name" : name)
                        .font(.title2.bold())
                        .foregroundColor(name.isEmpty ? .secondary : .primary)
                }
                
                Text("Age: \(age)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 20)
    }
    
    // MARK: - Google Account Section
    private func googleAccountSection(profile: UserProfile) -> some View {
        ModernCard {
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "person.crop.circle.badge.checkmark")
                        .foregroundColor(.green)
                        .font(.system(size: 18, weight: .semibold))
                    Text("Google Account")
                        .font(.headline.bold())
                        .foregroundColor(.green)
                    Spacer()
                }
                
                HStack(spacing: 12) {
                    if let pictureURL = profile.pictureURL {
                        AsyncImage(url: pictureURL) { image in
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: 50, height: 50)
                                .clipShape(Circle())
                        } placeholder: {
                            Circle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Image(systemName: "person.fill")
                                        .foregroundColor(.gray)
                                )
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(profile.name.isEmpty ? "Google User" : profile.name)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        Text(profile.email)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
            }
        }
    }
    
    // MARK: - User Info Section
    private var userInfoSection: some View {
        ModernCard {
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "person.circle")
                        .foregroundColor(.blue)
                        .font(.system(size: 18, weight: .semibold))
                    Text("Personal Information")
                        .font(.headline.bold())
                        .foregroundColor(.primary)
                    Spacer()
                }
                
                VStack(spacing: 12) {
                    if let user = user {
                        InfoRow(title: "Email", value: user.email ?? "Not set")
                        InfoRow(title: "Age", value: "\(user.age) years")
                        if let gender = user.gender, !gender.isEmpty {
                            InfoRow(title: "Gender", value: gender.capitalized)
                        }
                         let height = user.height
                        if height > 0 {
                            InfoRow(title: "Height", value: "\(Int(height)) cm")
                        }
                         let weight = user.weight
                        if weight > 0 {
                            InfoRow(title: "Weight", value: "\(Int(weight)) kg")
                        }
                        if let bloodType = user.bloodType, !bloodType.isEmpty {
                            InfoRow(title: "Blood Type", value: bloodType)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Settings Section
    private var settingsSection: some View {
        ModernCard {
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "gearshape")
                        .foregroundColor(.blue)
                        .font(.system(size: 18, weight: .semibold))
                    Text("Settings")
                        .font(.headline.bold())
                        .foregroundColor(.primary)
                    Spacer()
                }
                
                VStack(spacing: 0) {
                    ModernSettingsRow(
                        icon: "bell",
                        title: "Notifications",
                        subtitle: "Manage your notification preferences",
                        action: {
                            // Handle notifications
                        }
                    )
                    
                    Divider()
                        .padding(.leading, 44)
                    
                    ModernSettingsRow(
                        icon: "lock.shield",
                        title: "Privacy & Security",
                        subtitle: "Manage your privacy settings",
                        action: {
                            // Handle privacy
                        }
                    )
                    
                    Divider()
                        .padding(.leading, 44)
                    
                    ModernSettingsRow(
                        icon: "icloud",
                        title: "Data & Storage",
                        subtitle: "Manage your data and storage",
                        action: {
                            // Handle data
                        }
                    )
                }
            }
        }
    }
    
    // MARK: - Support Section
    private var supportSection: some View {
        ModernCard {
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "questionmark.circle")
                        .foregroundColor(.blue)
                        .font(.system(size: 18, weight: .semibold))
                    Text("Support")
                        .font(.headline.bold())
                        .foregroundColor(.primary)
                    Spacer()
                }
                
                VStack(spacing: 0) {
                    ModernSettingsRow(
                        icon: "questionmark.circle",
                        title: "Help & Support",
                        subtitle: "Get help and contact support",
                        action: {
                            showingHelp = true
                        }
                    )
                    
                    Divider()
                        .padding(.leading, 44)
                    
                    ModernSettingsRow(
                        icon: "doc.text",
                        title: "Privacy Policy",
                        subtitle: "Read our privacy policy",
                        action: {
                            showingPrivacyPolicy = true
                        }
                    )
                    
                    Divider()
                        .padding(.leading, 44)
                    
                    ModernSettingsRow(
                        icon: "info.circle",
                        title: "About",
                        subtitle: "App version and information",
                        action: {
                            // Handle about
                        }
                    )
                }
            }
        }
    }
    
    // MARK: - Sign Out Section
    private var signOutSection: some View {
        ModernCard {
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .foregroundColor(.red)
                        .font(.system(size: 18, weight: .semibold))
                    Text("Account")
                        .font(.headline.bold())
                        .foregroundColor(.primary)
                    Spacer()
                }
                
                VStack(spacing: 0) {
                    ModernSettingsRow(
                        icon: "rectangle.portrait.and.arrow.right",
                        title: "Sign Out",
                        subtitle: "Sign out of your account",
                        isDestructive: true,
                        action: {
                            showingSignOutAlert = true
                        }
                    )
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    private func loadUserData() {
        if let user = user {
            name = user.name ?? ""
            age = Int(user.age)
            if let data = user.profileImage, let img = UIImage(data: data) {
                profileImage = img
            }
        }
    }
    
    private func saveUser() {
        let target = user ?? User(context: viewContext)
        target.id = target.id ?? UUID()
        target.name = name
        target.age = Int64(age)
        if let img = profileImage, let data = img.jpegData(compressionQuality: 0.8) {
            target.profileImage = data
        }
        do {
            try viewContext.save()
        } catch {
            // Handle error
        }
    }
    
    private func signOut() {
        loginManager.signOut()
    }
    
    private func revokeAccess() {
        loginManager.revokeAccess()
    }
}

// MARK: - Modern Components
struct ModernCard<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
            )
    }
}

struct InfoRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.primary)
        }
    }
}

struct ModernSettingsRow: View {
    let icon: String
    let title: String
    let subtitle: String
    var isDestructive: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(isDestructive ? .red : .blue)
                    .frame(width: 20)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(isDestructive ? .red : .primary)
                    
                    Text(subtitle)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 12)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Privacy Policy View
struct PrivacyPolicyView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Privacy Policy")
                        .font(.title.bold())
                        .foregroundColor(.primary)
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Last updated: January 2025")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text("Your privacy is important to us. This privacy policy explains how we collect, use, and protect your personal information.")
                            .font(.body)
                            .foregroundColor(.primary)
                        
                        Text("Information We Collect")
                            .font(.headline.bold())
                            .foregroundColor(.primary)
                        
                        Text("We collect information you provide directly to us, such as when you create an account, update your profile, or contact us for support.")
                            .font(.body)
                            .foregroundColor(.primary)
                        
                        Text("How We Use Your Information")
                            .font(.headline.bold())
                            .foregroundColor(.primary)
                        
                        Text("We use the information we collect to provide, maintain, and improve our services, to communicate with you, and to ensure the security of our platform.")
                            .font(.body)
                            .foregroundColor(.primary)
                        
                        Text("Data Security")
                            .font(.headline.bold())
                            .foregroundColor(.primary)
                        
                        Text("We implement appropriate security measures to protect your personal information against unauthorized access, alteration, disclosure, or destruction.")
                            .font(.body)
                            .foregroundColor(.primary)
                    }
                }
                .padding(20)
            }
            .navigationTitle("Privacy Policy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.blue)
                }
            }
        }
    }
}

// MARK: - Help View
struct HelpView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Help & Support")
                        .font(.title.bold())
                        .foregroundColor(.primary)
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Need help with MediBuddy? We're here to help!")
                            .font(.body)
                            .foregroundColor(.primary)
                        
                        VStack(spacing: 12) {
                            HelpSection(
                                title: "Getting Started",
                                items: [
                                    "Create an account with your email",
                                    "Add your personal and health information",
                                    "Start adding your prescriptions",
                                    "Set up notifications for medication reminders"
                                ]
                            )
                            
                            HelpSection(
                                title: "Managing Prescriptions",
                                items: [
                                    "Add new prescriptions with dosage and schedule",
                                    "Mark medications as taken",
                                    "View your medication history",
                                    "Set up recurring reminders"
                                ]
                            )
                            
                            HelpSection(
                                title: "Emergency Contacts",
                                items: [
                                    "Add emergency contact information",
                                    "Quick access to emergency contacts",
                                    "Share your health information when needed"
                                ]
                            )
                        }
                        
                        VStack(spacing: 12) {
                            Text("Contact Support")
                                .font(.headline.bold())
                                .foregroundColor(.primary)
                            
                            Text("If you need additional help, please contact our support team:")
                                .font(.body)
                                .foregroundColor(.primary)
                            
                            Text("Email: support@prescribescan.com")
                                .font(.body)
                                .foregroundColor(.blue)
                            
                            Text("Phone: +1 (555) 123-4567")
                                .font(.body)
                                .foregroundColor(.blue)
                        }
                    }
                }
                .padding(20)
            }
            .navigationTitle("Help & Support")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.blue)
                }
            }
        }
    }
}

struct HelpSection: View {
    let title: String
    let items: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline.bold())
                .foregroundColor(.primary)
            
            VStack(alignment: .leading, spacing: 4) {
                ForEach(items, id: \.self) { item in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "circle.fill")
                            .font(.system(size: 6))
                            .foregroundColor(.blue)
                            .padding(.top, 6)
                        
                        Text(item)
                            .font(.body)
                            .foregroundColor(.primary)
                    }
                }
            }
        }
    }
}

// MARK: - Image Picker
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) { self.parent = parent }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.image = image
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

// MARK: - Previews
#Preview("User Profile View") {
    UserProfileView(loginManager: LoginManager())
}

#Preview("Privacy Policy View") {
    PrivacyPolicyView()
}

#Preview("Help View") {
    HelpView()
} 
// User profile management
// Settings and preferences
