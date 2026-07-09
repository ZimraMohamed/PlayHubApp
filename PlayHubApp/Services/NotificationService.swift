import Foundation
import UserNotifications

class NotificationService {
    static let shared = NotificationService()
    private init() {}
    
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }
    
    func scheduleDailyChallenge(at date: Date) {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        
        var components = Calendar.current.dateComponents([.hour, .minute], from: date)
        components.second = 0
        
        let content = UNMutableNotificationContent()
        content.title = "Daily Challenge Ready!"
        content.body = "Beat your high score in Quiz Rush today!"
        content.sound = .default
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: "dailyChallenge", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func cancelDailyChallenge() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
