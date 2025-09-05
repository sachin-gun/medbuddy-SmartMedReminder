import Foundation
import EventKit

class CalendarManager {
    static let shared = CalendarManager()
    private let eventStore = EKEventStore()
    private init() {}
    
    func requestAccess(completion: @escaping (Bool) -> Void) {
        eventStore.requestAccess(to: .event) { granted, error in
            completion(granted)
        }
    }
    
    func addEvent(for prescription: Prescription, completion: @escaping (Bool) -> Void) {
        guard let name = prescription.name, let date = prescription.schedule else {
            completion(false)
            return
        }
        requestAccess { granted in
            guard granted else { completion(false); return }
            let event = EKEvent(eventStore: self.eventStore)
            event.title = "Take: \(name)"
            event.startDate = date
            event.endDate = date.addingTimeInterval(60 * 10) // 10 min duration
            event.calendar = self.eventStore.defaultCalendarForNewEvents
            do {
                try self.eventStore.save(event, span: .thisEvent)
                completion(true)
            } catch {
                completion(false)
            }
        }
    }
} // Calendar integration improvements
// Medication scheduling enhancements
