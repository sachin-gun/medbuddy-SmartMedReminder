//
//  Persistence.swift
//  Prescibe Scanner
//
//  Created by Guest User on 2025-07-29.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        for i in 0..<5 {
            let newItem = Prescription(context: viewContext)
            newItem.id = UUID()
            newItem.name = "Sample Prescription \(i + 1)"
            newItem.dosage = "\(10 + i * 5)mg daily"
            newItem.schedule = Date().addingTimeInterval(Double(i * 86400))
            newItem.isActive = true
            newItem.isCompleted = i % 2 == 0
            if newItem.isCompleted {
                newItem.completedDate = Date().addingTimeInterval(-Double(i * 3600))
            }
        }
        do {
            try viewContext.save()
        } catch {
            // Replace this implementation with code to handle the error appropriately.
            // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "Prescibe_Scanner")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.

                /*
                 Typical reasons for an error here include:
                 * The parent directory does not exist, cannot be created, or disallows writing.
                 * The persistent store is not accessible, due to permissions or data protection when the device is locked.
                 * The device is out of space.
                 * The store could not be migrated to the current model version.
                 Check the error message to determine what the actual problem was.
                 */
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}

// MARK: - Preview Extensions
extension Prescription {
    static var preview: Prescription {
        let context = PersistenceController.preview.container.viewContext
        let prescription = Prescription(context: context)
        prescription.id = UUID()
        prescription.name = "Sample Prescription"
        prescription.dosage = "100mg daily"
        prescription.schedule = Date()
        prescription.isActive = true
        prescription.isCompleted = false
        prescription.notes = "Take with food"
        prescription.repeatDays = 1
        prescription.repeatHours = 0
        return prescription
    }
    
    static var previewCompleted: Prescription {
        let context = PersistenceController.preview.container.viewContext
        let prescription = Prescription(context: context)
        prescription.id = UUID()
        prescription.name = "Completed Prescription"
        prescription.dosage = "50mg twice daily"
        prescription.schedule = Date().addingTimeInterval(-86400)
        prescription.isActive = true
        prescription.isCompleted = true
        prescription.completedDate = Date().addingTimeInterval(-3600)
        prescription.notes = "Completed successfully"
        prescription.repeatDays = 0
        prescription.repeatHours = 0
        return prescription
    }
    
    static var previewDelayed: Prescription {
        let context = PersistenceController.preview.container.viewContext
        let prescription = Prescription(context: context)
        prescription.id = UUID()
        prescription.name = "Delayed Prescription"
        prescription.dosage = "200mg daily"
        prescription.schedule = Date().addingTimeInterval(-86400) // Yesterday
        prescription.isActive = true
        prescription.isCompleted = false
        prescription.notes = "Overdue - take immediately"
        prescription.repeatDays = 1
        prescription.repeatHours = 0
        return prescription
    }
}

extension User {
    static var preview: User {
        let context = PersistenceController.preview.container.viewContext
        let user = User(context: context)
        user.id = UUID()
        user.name = "John Doe"
        user.age = 30
        return user
    }
}
// Core Data persistence improvements
// Database optimization
