import UserNotifications
import Foundation

class NotificationService {
    static let shared = NotificationService()

    func requestPermission() async -> Bool {
        let result = try? await UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge])
        return result ?? false
    }

    func scheduleMealReminder(timing: MealTiming, workoutHour: Int, profile: UserProfile) {
        let center = UNUserNotificationCenter.current()
        let content = UNMutableNotificationContent()
        content.sound = .default

        switch timing {
        case .preWorkout:
            content.title = "Antrenman öncesi öğünün zamanı! 💪"
            content.body = "\(profile.name), \(Int(profile.weightKg)) kg gücünü bu öğünle şarj et."
            let hour = max(workoutHour - 2, 6)
            scheduleDailyNotification(id: "pre_workout", content: content, hour: hour, minute: 0)

        case .postWorkout:
            content.title = "Protein penceresi açık! ⚡️"
            content.body = "Antrenman bitti — ilk 45 dakika kritik. Ne yiyeceğini hazırla."
            scheduleDailyNotification(id: "post_workout", content: content, hour: workoutHour + 1, minute: 0)

        case .breakfast:
            content.title = "Güne yakıt yükle 🌅"
            content.body = "FuelFit bugünkü planını hazırladı. Haydi başlayalım."
            scheduleDailyNotification(id: "breakfast", content: content, hour: 7, minute: 30)

        default:
            break
        }

        _ = center
    }

    func scheduleStreakReminder(currentStreak: Int) {
        let center = UNUserNotificationCenter.current()
        let content = UNMutableNotificationContent()
        content.title = "\(currentStreak) günlük streak! 🔥"
        content.body = "Bugün planına uy, serini kır."
        content.sound = .default

        scheduleDailyNotification(id: "streak_reminder", content: content, hour: 20, minute: 0)
        _ = center
    }

    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    private func scheduleDailyNotification(id: String, content: UNMutableNotificationContent, hour: Int, minute: Int) {
        var components = DateComponents()
        components.hour = min(max(hour, 0), 23)
        components.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }
}
