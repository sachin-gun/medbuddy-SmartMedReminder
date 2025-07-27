import Foundation
import LocalAuthentication
import FirebaseAuth
import FirebaseFirestore
import FirebaseCore
import CoreData

class LoginManager: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: FirebaseAuth.User?
    @Published var coreDataUser: User?
    @Published var isBiometricsAvailable = false
    @Published var isLoading = false
    @Published var errorMessage = ""
    
    private let db = Firestore.firestore()
    private let persistenceController = PersistenceController.shared
    
    init() {
        checkBiometricsAvailability()
        setupFirebase()
    }
    
    // MARK: - Firebase Setup
    private func setupFirebase() {
        // Firebase is configured in the app delegate
        // Check if user is already signed in
        if let user = Auth.auth().currentUser {
            DispatchQueue.main.async {
                self.currentUser = user
                self.isAuthenticated = true
            }
        }
    }
    
    // MARK: - Biometric Authentication
    func checkBiometricsAvailability() {
        let context = LAContext()
        var error: NSError?
        isBiometricsAvailable = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }
    
    // Check if user has previously logged in with email/password
    func hasPreviouslyLoggedIn() -> Bool {
        return UserDefaults.standard.bool(forKey: "hasLoggedInWithEmail")
    }
    
    // Mark that user has logged in with email/password
    private func markAsLoggedInWithEmail() {
        UserDefaults.standard.set(true, forKey: "hasLoggedInWithEmail")
    }
    
    func authenticate() {
        // Only allow biometric authentication if user has previously logged in with email/password
        guard hasPreviouslyLoggedIn() else {
            print("Biometric authentication blocked: User has not previously logged in with email/password")
            return
        }
        
        let context = LAContext()
        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            let reason = "Authenticate to access your prescriptions."
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, _ in
                DispatchQueue.main.async {
                    self.isAuthenticated = success
                }
            }
        } else {
            // No biometrics, fallback to passcode or allow access
            DispatchQueue.main.async {
                self.isAuthenticated = true
            }
        }
    }
    
    // MARK: - Firebase Email/Password Authentication
    func signIn(email: String, password: String, completion: @escaping (Bool, String?) -> Void = { _, _ in }) {
        isLoading = true
        errorMessage = ""
        
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    completion(false, error.localizedDescription)
                    return
                }
                
                guard let user = result?.user else {
                    self?.errorMessage = "Sign-in failed"
                    completion(false, "Sign-in failed")
                    return
                }
                
                self?.currentUser = user
                self?.isAuthenticated = true
                
                // Mark that user has logged in with email/password
                self?.markAsLoggedInWithEmail()
                
                // Fetch user data from Firestore and save to Core Data
                self?.fetchAndSaveUserData(userId: user.uid) { success, error in
                    if !success {
                        print("Failed to fetch user data: \(error ?? "Unknown error")")
                    }
                }
                
                completion(true, nil)
            }
        }
    }
    
    func signUp(email: String, password: String, userData: UserHealthData, completion: @escaping (Bool, String?) -> Void = { _, _ in }) {
        isLoading = true
        errorMessage = ""
        
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.isLoading = false
                    self?.errorMessage = error.localizedDescription
                    completion(false, error.localizedDescription)
                    return
                }
                
                guard let user = result?.user else {
                    self?.isLoading = false
                    self?.errorMessage = "Sign-up failed"
                    completion(false, "Sign-up failed")
                    return
                }
                
                // Save user health data to Firestore and Core Data
                self?.saveUserHealthData(userId: user.uid, userData: userData) { success, error in
                    DispatchQueue.main.async {
                        self?.isLoading = false
                        
                        if success {
                            self?.currentUser = user
                            self?.isAuthenticated = true
                            
                            // Mark that user has logged in with email/password
                            self?.markAsLoggedInWithEmail()
                            
                            completion(true, nil)
                        } else {
                            self?.errorMessage = error ?? "Failed to save user data"
                            completion(false, error)
                        }
                    }
                }
            }
        }
    }
    
    private func saveUserHealthData(userId: String, userData: UserHealthData, completion: @escaping (Bool, String?) -> Void) {
        let userRef = db.collection("users").document(userId)
        
        let data: [String: Any] = [
            "email": userData.email,
            "name": userData.name,
            "age": userData.age,
            "gender": userData.gender.rawValue,
            "height": userData.height,
            "weight": userData.weight,
            "bloodType": userData.bloodType.rawValue,
            "allergies": userData.allergies,
            "medicalConditions": userData.medicalConditions,
            "emergencyContact": [
                "name": userData.emergencyContact.name,
                "phone": userData.emergencyContact.phone,
                "relationship": userData.emergencyContact.relationship
            ],
            "createdAt": FieldValue.serverTimestamp(),
            "updatedAt": FieldValue.serverTimestamp()
        ]
        
        userRef.setData(data) { [weak self] error in
            if let error = error {
                completion(false, error.localizedDescription)
            } else {
                // Also save to Core Data
                self?.saveUserToCoreData(userId: userId, userData: userData) { success, error in
                    completion(success, error)
                }
            }
        }
    }
    
    private func saveUserToCoreData(userId: String, userData: UserHealthData, completion: @escaping (Bool, String?) -> Void) {
        let context = persistenceController.container.viewContext
        
        // Check if user already exists
        let fetchRequest: NSFetchRequest<User> = User.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "firebaseUID == %@", userId)
        
        do {
            let existingUsers = try context.fetch(fetchRequest)
            let user: User
            
            if let existingUser = existingUsers.first {
                user = existingUser
            } else {
                user = User(context: context)
                user.id = UUID()
                user.firebaseUID = userId
            }
            
            // Update user data
            user.email = userData.email
            user.name = userData.name
            // Ensure age is within reasonable bounds (0 to 150)
            let clampedAge = max(0, min(150, userData.age))
            user.age = Int64(clampedAge)
            user.gender = userData.gender.rawValue
            user.height = userData.height
            user.weight = userData.weight
            user.bloodType = userData.bloodType.rawValue
            user.allergies = userData.allergies.joined(separator: ", ")
            user.medicalConditions = userData.medicalConditions.joined(separator: ", ")
            user.emergencyContactName = userData.emergencyContact.name
            user.emergencyContactPhone = userData.emergencyContact.phone
            user.emergencyContactRelationship = userData.emergencyContact.relationship
            
            try context.save()
            completion(true, nil)
        } catch {
            completion(false, error.localizedDescription)
        }
    }
    
    private func fetchAndSaveUserData(userId: String, completion: @escaping (Bool, String?) -> Void) {
        let userRef = db.collection("users").document(userId)
        
        userRef.getDocument { [weak self] document, error in
            if let error = error {
                completion(false, error.localizedDescription)
                return
            }
            
            guard let document = document, document.exists,
                  let data = document.data() else {
                completion(false, "User data not found")
                return
            }
            
            // Convert Firestore data to UserHealthData
            let userData = self?.convertFirestoreDataToUserHealthData(data: data)
            
            if let userData = userData {
                self?.saveUserToCoreData(userId: userId, userData: userData) { success, error in
                    completion(success, error)
                }
            } else {
                completion(false, "Failed to parse user data")
            }
        }
    }
    
    private func convertFirestoreDataToUserHealthData(data: [String: Any]) -> UserHealthData? {
        guard let email = data["email"] as? String,
              let name = data["name"] as? String,
              let age = data["age"] as? Int,
              let genderString = data["gender"] as? String,
              let gender = Gender(rawValue: genderString),
              let height = data["height"] as? Double,
              let weight = data["weight"] as? Double,
              let bloodTypeString = data["bloodType"] as? String,
              let bloodType = BloodType(rawValue: bloodTypeString),
              let emergencyContactData = data["emergencyContact"] as? [String: Any],
              let emergencyContactName = emergencyContactData["name"] as? String,
              let emergencyContactPhone = emergencyContactData["phone"] as? String,
              let emergencyContactRelationship = emergencyContactData["relationship"] as? String else {
            return nil
        }
        
        let allergies = data["allergies"] as? [String] ?? []
        let medicalConditions = data["medicalConditions"] as? [String] ?? []
        
        return UserHealthData(
            email: email,
            name: name,
            age: age,
            gender: gender,
            height: height,
            weight: weight,
            bloodType: bloodType,
            allergies: allergies,
            medicalConditions: medicalConditions,
            emergencyContact: EmergencyContactData(
                name: emergencyContactName,
                phone: emergencyContactPhone,
                relationship: emergencyContactRelationship
            )
        )
    }
    
    func signOut() {
        do {
            try Auth.auth().signOut()
            DispatchQueue.main.async {
                self.currentUser = nil
                self.isAuthenticated = false
                
                // Clear the login state to require email/password login again
                UserDefaults.standard.removeObject(forKey: "hasLoggedInWithEmail")
            }
        } catch {
            print("Error signing out: \(error)")
        }
    }
    
    func revokeAccess() {
        // For Google Sign-In, this would revoke access
        // For now, just sign out
        signOut()
        
        // Clear the login state to require email/password login again
        UserDefaults.standard.removeObject(forKey: "hasLoggedInWithEmail")
    }
    
    // MARK: - User Profile
    var userProfile: UserProfile? {
        guard let user = currentUser else { return nil }
        
        return UserProfile(
            id: user.uid,
            email: user.email ?? "",
            name: user.displayName ?? "",
            givenName: "",
            familyName: "",
            pictureURL: user.photoURL
        )
    }
}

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
