import AudioToolbox
import Foundation
import UserNotifications

@MainActor
protocol UmrahAlertNotifying {
    func requestAuthorizationIfNeeded()
    func notifyYemeniCorner(roundNumber: Int)
    func clearYemeniCornerNotification()
}

/// Delivers unmistakable local notifications (foreground banner + vibration + subtle system sound
/// when not muted) when the magnetometer detects the Yemeni Corner on Rounds 2–7, and cancels
/// them immediately when the round completes.
final class IOSUmrahAlertNotifier: NSObject, UmrahAlertNotifying, UNUserNotificationCenterDelegate {
    private let notificationId = "com.muzam2.umrahguide.yemeni_corner"
    private var hasRequestedAuth = false

    override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    @MainActor
    func requestAuthorizationIfNeeded() {
        guard !hasRequestedAuth else { return }
        hasRequestedAuth = true
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    @MainActor
    func notifyYemeniCorner(roundNumber: Int) {
        // Always trigger real system vibration (felt even in pocket / unlike light UIImpactFeedback)
        AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
        }

        let content = UNMutableNotificationContent()
        content.title = "Yemeni Corner — Round \(roundNumber) of 7"
        content.subtitle = "Recite Rabbana atina until the Black Stone"
        content.body = "رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ"
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: notificationId,
            content: content,
            trigger: nil // Deliver immediately
        )
        UNUserNotificationCenter.current().add(request)
    }

    @MainActor
    func clearYemeniCornerNotification() {
        let center = UNUserNotificationCenter.current()
        center.removeDeliveredNotifications(withIdentifiers: [notificationId])
        center.removePendingNotificationRequests(withIdentifiers: [notificationId])
    }

    // Show top banner + sound even while the app is open in the foreground!
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .list])
    }
}
