import SwiftUI
import FirebaseAuth


struct LoginView: View {
    @ObservedObject var loginManager: LoginManager
    @State private var showingSignUp = false
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var showingEmergencyContacts = false
    @State private var showingDoctorFinder = false
    @State private var showingMedicalServices = false
    
    var body: some View {
        ZStack {
            // Clean background
            Color(.systemBackground)
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header Section
                VStack(spacing: 32) {
                Spacer()
                
                    // Logo and Title
                    VStack(spacing: 24) {
                        // App Icon
                    ZStack {
                            RoundedRectangle(cornerRadius: 24)
                                .fill(
                                    LinearGradient(
                                        colors: [.blue, .blue.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 80, height: 80)
                                .shadow(color: .blue.opacity(0.3), radius: 12, x: 0, y: 6)
                        
                        Image(systemName: "pills.fill")
                                .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    VStack(spacing: 8) {
                        Text("MediBuddy")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                        
                        Text("Manage your prescriptions with ease")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                
                Spacer()
                }
                .padding(.horizontal, 32)
                
                // Quick Access Section
                VStack(spacing: 20) {
                    // Quick Access Actions
                    VStack(spacing: 12) {
                        
                        VStack(spacing: 8) {
                            QuickAccessActionButton(
                                icon: "phone.circle.fill",
                                title: "Emergency Contacts",
                                subtitle: "View all emergency contacts",
                                color: .red
                            ) {
                                showingEmergencyContacts = true
                            }
                            
                            QuickAccessActionButton(
                                icon: "stethoscope",
                                title: "Find Doctors",
                                subtitle: "Browse all medical specialties",
                                color: .blue
                            ) {
                                showingDoctorFinder = true
                            }
                            
                            QuickAccessActionButton(
                                icon: "cross.circle.fill",
                                title: "Medical Services",
                                subtitle: "Hospitals and clinics",
                                color: .green
                            ) {
                                showingMedicalServices = true
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                // Authentication Options
                VStack(spacing: 16) {
                    // Face ID Button
                    if loginManager.isBiometricsAvailable {
                        ModernAuthButton(
                            icon: "faceid",
                            title: "Sign in with Face ID",
                            subtitle: loginManager.hasPreviouslyLoggedIn() ? "Quick and secure biometric authentication" : "Sign in with email first to enable biometric authentication",
                            action: {
                        loginManager.authenticate()
                            }
                        )
                        .opacity(loginManager.hasPreviouslyLoggedIn() ? 1.0 : 0.6)
                    }
                    
                    // Email Sign In Button
                    ModernAuthButton(
                        icon: "envelope.fill",
                        title: "Sign in with Email",
                        subtitle: "Secure email and password authentication",
                        action: {
                        showingSignUp = true
                        }
                    )
                }
                .padding(.horizontal, 24)
                
                Spacer()
                
                // Footer
                VStack(spacing: 16) {
                    Text("By signing in, you agree to our")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 24) {
                        Button("Privacy Policy") {
                            // Handle privacy policy
                        }
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.blue)
                        
                        Button("Terms of Service") {
                            // Handle terms of service
                        }
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.blue)
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            // Auto-authenticate with Face ID if available and user has previously logged in
            if loginManager.isBiometricsAvailable && loginManager.hasPreviouslyLoggedIn() {
                loginManager.authenticate()
            }
        }
        .alert("Sign In Error", isPresented: $showingAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
        .sheet(isPresented: $showingSignUp) {
            AuthenticationSheet(loginManager: loginManager)
        }
        .sheet(isPresented: $showingEmergencyContacts) {
            EmergencyContactsSheet()
        }
        .sheet(isPresented: $showingDoctorFinder) {
            DoctorFinderSheet()
        }
        .sheet(isPresented: $showingMedicalServices) {
            MedicalServicesSheet()
        }
    }
}

// MARK: - Modern Auth Button Component
struct ModernAuthButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.blue.opacity(0.1))
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.blue)
                }
                
                // Text Content
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Arrow
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemGray6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color(.systemGray4), lineWidth: 0.5)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Authentication Sheet
struct AuthenticationSheet: View {
    @ObservedObject var loginManager: LoginManager
    @Environment(\.dismiss) private var dismiss
    @State private var isSignUp = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 24) {
                    Image(systemName: isSignUp ? "person.crop.circle.badge.plus" : "person.crop.circle")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                    
                    VStack(spacing: 8) {
                        Text(isSignUp ? "Create Account" : "Sign In")
                            .font(.title2.bold())
                            .foregroundColor(.primary)
                        
                        Text(isSignUp ? "Join us to manage your prescriptions" : "Welcome back! Please sign in to continue")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.top, 40)
                .padding(.horizontal, 32)
                
                // Form
                ScrollView {
                    VStack(spacing: 24) {
                        if isSignUp {
                            // Sign Up Form
                            SignUpForm(loginManager: loginManager, dismiss: dismiss)
                        } else {
                            // Sign In Form
                            SignInForm(loginManager: loginManager, dismiss: dismiss)
                        }
                    }
                    .padding(.horizontal, 32)
                    .padding(.top, 40)
                }
                
                Spacer()
                
                // Toggle between Sign In and Sign Up
                HStack {
                    Text(isSignUp ? "Already have an account?" : "Don't have an account?")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Button(isSignUp ? "Sign In" : "Sign Up") {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isSignUp.toggle()
                        }
                    }
                    .font(.subheadline.bold())
                    .foregroundColor(.blue)
                }
                .padding(.bottom, 40)
            }
        }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                }
                .foregroundColor(.blue)
            }
        }
    }
}

// MARK: - Sign In Form
struct SignInForm: View {
    @ObservedObject var loginManager: LoginManager
    let dismiss: DismissAction
    
    @State private var email = ""
    @State private var password = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        VStack(spacing: 20) {
                // Email Field
            ModernTextField(
                title: "Email",
                text: $email,
                placeholder: "Enter your email",
                icon: "envelope"
            )
            
            // Password Field
            ModernSecureField(
                title: "Password",
                text: $password,
                placeholder: "Enter your password",
                icon: "lock"
            )
            
            // Sign In Button
            Button(action: signIn) {
                HStack {
                    if loginManager.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Text("Sign In")
                            .font(.system(size: 16, weight: .semibold))
                    }
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.blue)
                )
            }
            .disabled(loginManager.isLoading || email.isEmpty || password.isEmpty)
            .opacity((email.isEmpty || password.isEmpty) ? 0.6 : 1.0)
        }
        .alert("Sign In Error", isPresented: $showingAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func signIn() {
        loginManager.signIn(email: email, password: password) { success, error in
            if success {
                dismiss()
            } else {
                alertMessage = error ?? "Sign in failed"
                showingAlert = true
            }
        }
    }
}

// MARK: - Sign Up Form
struct SignUpForm: View {
    @ObservedObject var loginManager: LoginManager
    let dismiss: DismissAction
    
    @State private var currentStep = 0
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var name = ""
    @State private var age = ""
    @State private var selectedGender = Gender.male
    @State private var height = ""
    @State private var weight = ""
    @State private var selectedBloodType = BloodType.unknown
    @State private var allergies = ""
    @State private var medicalConditions = ""
    @State private var emergencyContactName = ""
    @State private var emergencyContactPhone = ""
    @State private var emergencyContactRelationship = ""
    
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        VStack(spacing: 20) {
            // Progress Indicator
            ProgressView(value: Double(currentStep), total: 4)
                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                .padding(.horizontal, 32)
            
            // Form Steps
            Group {
                    switch currentStep {
                    case 0:
                    accountStep
                    case 1:
                    personalInfoStep
                    case 2:
                    healthInfoStep
                case 3:
                        emergencyContactStep
                    default:
                        EmptyView()
                    }
                }
            .animation(.easeInOut(duration: 0.3), value: currentStep)
            
            // Navigation Buttons
            HStack(spacing: 16) {
                if currentStep > 0 {
                    Button("Back") {
                        withAnimation {
                            currentStep -= 1
                        }
                    }
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray5))
                    )
                }
                
                Button(action: {
                    print("Button tapped! Current step: \(currentStep), canProceed: \(canProceedToNextStep)")
                    if currentStep == 3 {
                        createAccount()
                    } else {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentStep += 1
                        }
                    }
                }) {
                    HStack {
                        if loginManager.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(0.8)
                        } else {
                            Text(currentStep == 3 ? "Create Account" : "Next")
                                .font(.system(size: 16, weight: .semibold))
                        }
                    }
                    .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                }
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(canProceedToNextStep ? Color.blue : Color.gray)
                )
                .disabled(!canProceedToNextStep || loginManager.isLoading)
                .opacity(canProceedToNextStep ? 1.0 : 0.6)
            }
        }
        .alert("Sign Up Error", isPresented: $showingAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private var canProceedToNextStep: Bool {
        switch currentStep {
        case 0:
            let isValid = !email.isEmpty && !password.isEmpty && password == confirmPassword && password.count >= 6
            print("Step 0 validation: email=\(!email.isEmpty), password=\(!password.isEmpty), match=\(password == confirmPassword), length=\(password.count >= 6), valid=\(isValid)")
            return isValid
        case 1:
            let ageValid = !age.isEmpty && Int(age) != nil
            let isValid = !name.isEmpty && ageValid
            print("Step 1 validation: name=\(!name.isEmpty), age=\(age), ageValid=\(ageValid), valid=\(isValid)")
            return isValid
        case 2:
            let heightValid = !height.isEmpty && Double(height) != nil
            let weightValid = !weight.isEmpty && Double(weight) != nil
            let isValid = heightValid && weightValid
            print("Step 2 validation: height=\(height), heightValid=\(heightValid), weight=\(weight), weightValid=\(weightValid), valid=\(isValid)")
            return isValid
        case 3:
            let isValid = !emergencyContactName.isEmpty && !emergencyContactPhone.isEmpty
            print("Step 3 validation: name=\(!emergencyContactName.isEmpty), phone=\(!emergencyContactPhone.isEmpty), valid=\(isValid)")
            return isValid
        default:
            return false
        }
    }
    
    private var accountStep: some View {
        VStack(spacing: 20) {
            ModernTextField(
                title: "Email",
                text: $email,
                placeholder: "Enter your email",
                icon: "envelope"
            )
            
            ModernSecureField(
                title: "Password",
                text: $password,
                placeholder: "Enter your password",
                icon: "lock"
            )
            
            ModernSecureField(
                title: "Confirm Password",
                text: $confirmPassword,
                placeholder: "Confirm your password",
                icon: "lock"
            )
            
            // Validation messages
            if !password.isEmpty && password != confirmPassword {
                Text("Passwords do not match")
                    .font(.caption)
                    .foregroundColor(.red)
            }
            
            if !password.isEmpty && password.count < 6 {
                Text("Password must be at least 6 characters")
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
    }
    
    private var personalInfoStep: some View {
        VStack(spacing: 20) {
            ModernTextField(
                title: "Full Name",
                text: $name,
                placeholder: "Enter your full name",
                icon: "person"
            )
            
            ModernTextField(
                title: "Age",
                text: $age,
                placeholder: "Enter your age",
                icon: "calendar"
            )
                    .keyboardType(.numberPad)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Gender")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
                
                HStack(spacing: 12) {
                    ForEach(Gender.allCases, id: \.self) { gender in
                        Button(action: {
                            selectedGender = gender
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: selectedGender == gender ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 16))
                                    .foregroundColor(selectedGender == gender ? .blue : .secondary)
                                
                                Text(gender.displayName)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(selectedGender == gender ? .blue : .primary)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(selectedGender == gender ? Color.blue.opacity(0.1) : Color(.systemGray6))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            
            // Validation message
            if !age.isEmpty && Int(age) == nil {
                Text("Please enter a valid age")
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
    }
    
    private var healthInfoStep: some View {
        VStack(spacing: 20) {
            ModernTextField(
                title: "Height (cm)",
                text: $height,
                placeholder: "Enter your height in cm",
                icon: "ruler"
            )
            .keyboardType(.decimalPad)
            
            ModernTextField(
                title: "Weight (kg)",
                text: $weight,
                placeholder: "Enter your weight in kg",
                icon: "scalemass"
            )
                        .keyboardType(.decimalPad)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Blood Type")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
                
                Picker("Blood Type", selection: $selectedBloodType) {
                    ForEach(BloodType.allCases, id: \.self) { bloodType in
                        Text(bloodType.displayName).tag(bloodType)
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(.systemGray6))
                )
            }
            
            ModernTextField(
                title: "Allergies (optional)",
                text: $allergies,
                placeholder: "List any allergies",
                icon: "exclamationmark.triangle"
            )
            
            ModernTextField(
                title: "Medical Conditions (optional)",
                text: $medicalConditions,
                placeholder: "List any medical conditions",
                icon: "heart"
            )
            
            // Validation messages
            if !height.isEmpty && Double(height) == nil {
                Text("Please enter a valid height")
                    .font(.caption)
                    .foregroundColor(.red)
            }
            
            if !weight.isEmpty && Double(weight) == nil {
                Text("Please enter a valid weight")
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
    }
    
    private var emergencyContactStep: some View {
        VStack(spacing: 20) {
            ModernTextField(
                title: "Emergency Contact Name",
                text: $emergencyContactName,
                placeholder: "Enter emergency contact name",
                icon: "person.2"
            )
            
            ModernTextField(
                title: "Emergency Contact Phone",
                text: $emergencyContactPhone,
                placeholder: "Enter emergency contact phone",
                icon: "phone"
            )
                    .keyboardType(.phonePad)
            
            ModernTextField(
                title: "Relationship",
                text: $emergencyContactRelationship,
                placeholder: "e.g., Spouse, Parent, Friend",
                icon: "heart"
            )
        }
    }
    
    private func createAccount() {
        guard let ageInt = Int(age),
              let heightDouble = Double(height),
              let weightDouble = Double(weight) else { return }
        
        let userData = UserHealthData(
            email: email,
            name: name,
            age: ageInt,
            gender: selectedGender,
            height: heightDouble,
            weight: weightDouble,
            bloodType: selectedBloodType,
            allergies: allergies.isEmpty ? [] : allergies.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) },
            medicalConditions: medicalConditions.isEmpty ? [] : medicalConditions.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) },
            emergencyContact: EmergencyContactData(
                name: emergencyContactName,
                phone: emergencyContactPhone,
                relationship: emergencyContactRelationship
            )
        )
        
        loginManager.signUp(email: email, password: password, userData: userData) { success, error in
            if success {
                dismiss()
            } else {
                alertMessage = error ?? "Sign up failed"
                showingAlert = true
            }
        }
    }
}

// MARK: - Modern Text Field Component
struct ModernTextField: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
            
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(.blue)
                    .frame(width: 20)
                
                TextField(placeholder, text: $text)
                    .font(.system(size: 16))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
            )
        }
    }
}

// MARK: - Modern Secure Field Component
struct ModernSecureField: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
            
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(.blue)
                    .frame(width: 20)
                
                SecureField(placeholder, text: $text)
                    .font(.system(size: 16))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
            )
        }
    }
}

// MARK: - Quick Access Action Button
struct QuickAccessActionButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(color.opacity(0.1))
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(color)
                }
                
                // Text Content
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Arrow
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemGray6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color(.systemGray4), lineWidth: 0.5)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Emergency Contacts Sheet
struct EmergencyContactsSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    let emergencyServices = [
        EmergencyContactData(name: "Emergency Services", phone: "1990", relationship: "National Emergency"),
        EmergencyContactData(name: "Police", phone: "119", relationship: "Emergency"),
        EmergencyContactData(name: "Ambulance", phone: "110", relationship: "Emergency"),
        EmergencyContactData(name: "Fire", phone: "111", relationship: "Emergency"),
        EmergencyContactData(name: "Coast Guard", phone: "112", relationship: "Emergency"),
        EmergencyContactData(name: "Poison Control", phone: "1-800-222-1222", relationship: "Emergency"),
        EmergencyContactData(name: "Suicide Prevention", phone: "988", relationship: "Emergency"),
        EmergencyContactData(name: "Domestic Violence", phone: "1-800-799-7233", relationship: "Emergency"),
        EmergencyContactData(name: "Mental Health Crisis", phone: "1-800-273-8255", relationship: "Emergency")
    ]
    
    var body: some View {
        NavigationView {
            List {
                Section("Emergency Services") {
                    ForEach(emergencyServices, id: \.name) { contact in
                        EmergencyContactDataRow(contact: contact)
                    }
                }
            }
            .navigationTitle("Emergency Contacts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Doctor Finder Sheet
struct DoctorFinderSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedSpecialty: String = "All"
    @State private var searchText = ""
    
    var filteredDoctors: [Doctor] {
        let filtered = Doctor.doctors.filter { doctor in
            let matchesSpecialty = selectedSpecialty == "All" || doctor.specialty == selectedSpecialty
            let matchesSearch = searchText.isEmpty || 
                doctor.name.localizedCaseInsensitiveContains(searchText) ||
                doctor.hospital.localizedCaseInsensitiveContains(searchText) ||
                doctor.specialty.localizedCaseInsensitiveContains(searchText)
            return matchesSpecialty && matchesSearch
        }
        return filtered
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search and Filter Section
                VStack(spacing: 16) {
                    // Search bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        
                        TextField("Search doctors, hospitals, or specialties", text: $searchText)
                            .textFieldStyle(PlainTextFieldStyle())
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                    
                    // Specialty filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(["All"] + Doctor.specialties, id: \.self) { specialty in
                                Button(action: {
                                    selectedSpecialty = specialty
                                }) {
                                    Text(specialty)
                                        .font(.system(size: 14, weight: .medium))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(selectedSpecialty == specialty ? Color.blue : Color.blue.opacity(0.1))
                                        .foregroundColor(selectedSpecialty == specialty ? .white : .blue)
                                        .cornerRadius(16)
                                }
                            }
                        }
                        .padding(.horizontal, 4)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                // Doctors list
                List {
                    ForEach(filteredDoctors, id: \.name) { doctor in
                        DoctorRow(doctor: doctor)
                    }
                }
            }
            .navigationTitle("Find Doctors")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Medical Services Sheet
struct MedicalServicesSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    let medicalServices = [
        MedicalService(name: "Asiri Hospital", type: "Private Hospital", location: "Colombo", phone: "+94 11 230 0000", rating: "4.5"),
        MedicalService(name: "Nawaloka Hospital", type: "Private Hospital", location: "Colombo", phone: "+94 11 557 7111", rating: "4.3"),
        MedicalService(name: "Durdans Hospital", type: "Private Hospital", location: "Colombo", phone: "+94 11 214 0000", rating: "4.4"),
        MedicalService(name: "Lanka Hospitals", type: "Private Hospital", location: "Colombo", phone: "+94 11 553 0000", rating: "4.2"),
        MedicalService(name: "National Hospital", type: "Government Hospital", location: "Colombo", phone: "+94 11 269 1111", rating: "4.0"),
        MedicalService(name: "Lady Ridgeway Hospital", type: "Children's Hospital", location: "Colombo", phone: "+94 11 269 1111", rating: "4.6"),
        MedicalService(name: "Eye Hospital", type: "Specialized Hospital", location: "Colombo", phone: "+94 11 269 1111", rating: "4.4"),
        MedicalService(name: "ENT Hospital", type: "Specialized Hospital", location: "Colombo", phone: "+94 11 269 1111", rating: "4.1")
    ]
    
    var body: some View {
        NavigationView {
            List {
                ForEach(medicalServices, id: \.name) { service in
                    MedicalServiceRow(service: service)
                }
            }
            .navigationTitle("Medical Services")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Doctor Row Component
struct DoctorRow: View {
    let doctor: Doctor
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(doctor.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text(doctor.specialty)
                        .font(.system(size: 14))
                        .foregroundColor(.blue)
                    
                    Text(doctor.hospital)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(doctor.consultationFee)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.green)
                    
                    Text(doctor.experience)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }
            
            HStack {
                Button(action: {
                    if let url = URL(string: "tel:\(doctor.phone.replacingOccurrences(of: " ", with: ""))") {
                        UIApplication.shared.open(url)
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "phone.fill")
                        .font(.system(size: 12))
                        
                        Text("Call")
                        .font(.system(size: 12, weight: .medium))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
                
                Spacer()
                
                Text(doctor.location)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Medical Service Row Component
struct MedicalServiceRow: View {
    let service: MedicalService
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(service.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text(service.type)
                        .font(.system(size: 14))
                        .foregroundColor(.blue)
                    
                    Text(service.location)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.yellow)
                        
                        Text(service.rating)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.primary)
                    }
                }
            }
            
            HStack {
                Button(action: {
                    if let url = URL(string: "tel:\(service.phone.replacingOccurrences(of: " ", with: ""))") {
                        UIApplication.shared.open(url)
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "phone.fill")
                        .font(.system(size: 12))
                        
                        Text("Call")
                        .font(.system(size: 12, weight: .medium))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
                
                Spacer()
                
                Button("View Details") {
                    // Navigate to service details
                }
                .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.blue)
            }
        }
        .padding(.vertical, 8)
    }
}



// MARK: - Emergency Contact Data Row Component
struct EmergencyContactDataRow: View {
    let contact: EmergencyContactData
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(contact.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(contact.relationship)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: {
                if let url = URL(string: "tel:\(contact.phone)") {
                    UIApplication.shared.open(url)
                }
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "phone.fill")
                        .font(.system(size: 12))
                    
                    Text("Call")
                        .font(.system(size: 12, weight: .medium))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.red)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Medical Service Model
struct MedicalService {
    let name: String
    let type: String
    let location: String
    let phone: String
    let rating: String
}

// MARK: - Login View Previews
#Preview("Login View") {
    LoginView(loginManager: LoginManager())
}

#Preview("Authentication Sheet") {
    AuthenticationSheet(loginManager: LoginManager())
} 
// Enhanced login functionality
// TODO: Add biometric authentication
