import Foundation
import UserNotifications
import Combine

// MARK: - Notification Manager

final class AurumNotificationManager: ObservableObject {
    
    static let shared = AurumNotificationManager()
    
    @Published var isAuthorized: Bool = false
    
    private let center = UNUserNotificationCenter.current()
    
    private init() {}
    
    // MARK: - Permission
    
    func requestPermission() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            await MainActor.run {
                isAuthorized = granted
            }
            return granted
        } catch {
            debugPrint("[AurumNotifications] Permission error: \(error)")
            return false
        }
    }
    
    func checkAuthorizationStatus() async {
        let settings = await center.notificationSettings()
        await MainActor.run {
            isAuthorized = settings.authorizationStatus == .authorized
        }
    }
    
    // MARK: - Morning Reminder
    
    func scheduleMorningReminder(at hour: Int, minute: Int) {
        cancelNotification(id: "aurum-morning")
        
        let content = UNMutableNotificationContent()
        content.title = "Start Your Day ☀️"
        content.body = "Begin your rituals and build your energy."
        content.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "aurum-morning", content: content, trigger: trigger)
        
        center.add(request)
    }
    
    // MARK: - Evening Sleep Reminder
    
    func scheduleEveningSleepReminder(at hour: Int, minute: Int) {
        cancelNotification(id: "aurum-evening-sleep")
        
        let content = UNMutableNotificationContent()
        content.title = "Log Your Sleep 🌙"
        content.body = "Record last night's sleep to earn XP."
        content.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "aurum-evening-sleep", content: content, trigger: trigger)
        
        center.add(request)
    }
    
    // MARK: - Streak Warning
    
    func scheduleStreakWarning(at hour: Int, minute: Int, streakDays: Int) {
        cancelNotification(id: "aurum-streak-warning")
        
        guard streakDays >= 3 else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Don't Lose Your \(streakDays)-Day Streak! 🔥"
        content.body = "Complete a ritual today to keep your streak alive."
        content.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "aurum-streak-warning", content: content, trigger: trigger)
        
        center.add(request)
    }
    
    // MARK: - Ritual Reminder
    
    func scheduleRitualReminder(ritualId: UUID, title: String, at hour: Int, minute: Int) {
        let id = "aurum-ritual-\(ritualId.uuidString)"
        cancelNotification(id: id)
        
        let content = UNMutableNotificationContent()
        content.title = "Ritual Reminder"
        content.body = "Time for: \(title)"
        content.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        
        center.add(request)
    }
    
    func cancelRitualReminder(ritualId: UUID) {
        cancelNotification(id: "aurum-ritual-\(ritualId.uuidString)")
    }
    
    // MARK: - Cancel
    
    func cancelNotification(id: String) {
        center.removePendingNotificationRequests(withIdentifiers: [id])
    }
    
    func cancelAllNotifications() {
        center.removeAllPendingNotificationRequests()
    }
    
    // MARK: - Apply Settings
    
    func applySettings(_ settings: AurumNotificationSettings, streakDays: Int) {
        if settings.morningReminderEnabled {
            scheduleMorningReminder(at: settings.morningReminderHour, minute: settings.morningReminderMinute)
        } else {
            cancelNotification(id: "aurum-morning")
        }
        
        if settings.eveningSleepReminderEnabled {
            scheduleEveningSleepReminder(at: settings.eveningReminderHour, minute: settings.eveningReminderMinute)
        } else {
            cancelNotification(id: "aurum-evening-sleep")
        }
        
        if settings.streakWarningEnabled && streakDays >= 3 {
            scheduleStreakWarning(at: settings.streakWarningHour, minute: settings.streakWarningMinute, streakDays: streakDays)
        } else {
            cancelNotification(id: "aurum-streak-warning")
        }
    }
}
