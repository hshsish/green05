//
//  green05App.swift
//  green05
//
//  Created by Karina Kazbekova on 05.04.2026.
//

import SwiftUI
import UserNotifications

@main
struct green05App: App {
    @StateObject private var viewModel = AlarmViewModel(
        repository: UserDefaultsAlarmRepository()
    )
    
    init() {
        // ✅ Set up notification delegate
        UNUserNotificationCenter.current().delegate = NotificationHandler.shared
    }

    var body: some Scene {
        WindowGroup {
            AlarmListView()
                .environmentObject(viewModel)
        }
    }
}

// ✅ Handle notification tap to open specific alarm
class NotificationHandler: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationHandler()
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // ✅ Show notification even when app is in foreground
        completionHandler([.banner, .sound, .badge])
    }
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        // ✅ Handle tap on notification
        if let alarmId = response.notification.request.content.userInfo["alarmId"] as? String,
           let uuid = UUID(uuidString: alarmId) {
            print("🔔 Notification tapped for alarm: \(uuid)")
            // You can navigate to specific alarm here if needed
        }
        completionHandler()
    }
}
