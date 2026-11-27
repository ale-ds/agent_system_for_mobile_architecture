import Foundation
import UserNotifications

@MainActor
public final class NotificationService: NSObject, UNUserNotificationCenterDelegate {
    public static let shared = NotificationService()
    
    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }
    
    public func requestAuthorization(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            Task { @MainActor in
                completion(granted)
            }
        }
    }
    
    public func scheduleVaccineReminder(for record: VaccineRecord, catName: String) {
        guard let nextDose = record.nextDoseDate else { return }
        
        let center = UNUserNotificationCenter.current()
        let identifierBase = record.id.uuidString
        
        // Remove existing notifications for this record
        let identifiers = [
            "\(identifierBase)-30",
            "\(identifierBase)-7",
            "\(identifierBase)-1",
            "\(identifierBase)-0"
        ]
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
        
        let calendar = Calendar.current
        let offsets = [30, 7, 1, 0]
        
        for offset in offsets {
            guard let triggerDate = calendar.date(byAdding: .day, value: -offset, to: nextDose) else { continue }
            
            // Only schedule if trigger date is in the future
            if triggerDate > Date() {
                let content = UNMutableNotificationContent()
                content.title = "Reforço de Vacina - \(catName)"
                if offset == 0 {
                    content.body = "A vacina \(record.vaccineName) vence HOJE!"
                } else if offset == 1 {
                    content.body = "A vacina \(record.vaccineName) vence amanhã!"
                } else {
                    content.body = "A vacina \(record.vaccineName) vence em \(offset) dias."
                }
                content.sound = .default
                
                var dateComponents = calendar.dateComponents([.year, .month, .day], from: triggerDate)
                dateComponents.hour = 9
                dateComponents.minute = 0
                
                let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
                let request = UNNotificationRequest(identifier: "\(identifierBase)-\(offset)", content: content, trigger: trigger)
                
                center.add(request) { error in
                    if let error = error {
                        print("Erro ao agendar notificacao: \(error)")
                    }
                }
            }
        }
    }
    
    public func cancelNotifications(for recordId: UUID) {
        let center = UNUserNotificationCenter.current()
        let identifierBase = recordId.uuidString
        let identifiers = [
            "\(identifierBase)-30",
            "\(identifierBase)-7",
            "\(identifierBase)-1",
            "\(identifierBase)-0"
        ]
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }
    
    // MARK: - UNUserNotificationCenterDelegate
    nonisolated public func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .badge])
    }
}
