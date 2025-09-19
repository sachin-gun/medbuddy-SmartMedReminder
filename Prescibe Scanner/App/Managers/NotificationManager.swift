import Foundation
import UserNotifications
import UIKit

class NotificationManager: NSObject, ObservableObject {
    static let shared = NotificationManager()
    
    @Published var isAuthorized = false
    
    override init() {
        super.init()
        checkAuthorizationStatus()
    }
    
    func checkAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge, .provisional]) { granted, error in
            DispatchQueue.main.async {
                self.isAuthorized = granted
                if granted {
                    print("Notification permission granted")

                    DispatchQueue.main.async {
                        UIApplication.shared.registerForRemoteNotifications()
                    }
                } else {
                    print("Notification permission denied: \(error?.localizedDescription ?? "Unknown error")")
                }
            }
        }
    }
    
    func scheduleNotification(for prescription: Prescription) {
        guard let id = prescription.id?.uuidString, 
              let name = prescription.name, 
              let date = prescription.schedule else { 
            print("Cannot schedule notification: missing prescription data")
            return 
        }
        

        cancelNotification(for: prescription)
        
        let content = UNMutableNotificationContent()
        content.title = "Prescription Reminder"
        content.body = "It's time to take: \(name)"
        content.sound = .default
        content.badge = 1
        content.categoryIdentifier = "PRESCRIPTION_REMINDER"

        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error.localizedDescription)")
            } else {
                print("Notification scheduled successfully for: \(name) at \(date)")
            }
        }
    }
    
    func scheduleRepeatingNotification(for prescription: Prescription) {
        guard let id = prescription.id?.uuidString, 
              let name = prescription.name, 
              let date = prescription.schedule else { 
            print("Cannot schedule repeating notification: missing prescription data")
            return 
        }
        

        cancelNotification(for: prescription)
        
        let content = UNMutableNotificationContent()
        content.title = "Prescription Reminder"
        content.body = "It's time to take: \(name)"
        content.sound = .default
        content.badge = 1
        content.categoryIdentifier = "PRESCRIPTION_REMINDER"
        

        let components = Calendar.current.dateComponents([.hour, .minute], from: date)
        

         let repeatDays = prescription.repeatDays
        if repeatDays > 0 {

            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request = UNNotificationRequest(identifier: "\(id)_repeating", content: content, trigger: trigger)
            
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Error scheduling repeating notification: \(error.localizedDescription)")
                } else {
                    print("Repeating notification scheduled successfully for: \(name)")
                }
            }
        } else {

            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
            
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Error scheduling notification: \(error.localizedDescription)")
                } else {
                    print("Notification scheduled successfully for: \(name)")
                }
            }
        }
    }
    
    func cancelNotification(for prescription: Prescription) {
        guard let id = prescription.id?.uuidString else { return }
        
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id, "\(id)_repeating"])
        print("Cancelled notifications for prescription: \(id)")
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        print("Cancelled all pending notifications")
    }
    
    func getPendingNotifications(completion: @escaping ([UNNotificationRequest]) -> Void) {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            completion(requests)
        }
    }
    

    func handleForegroundNotification(_ notification: UNNotification) {
        print("Received foreground notification: \(notification.request.content.title)")

    }
} 
