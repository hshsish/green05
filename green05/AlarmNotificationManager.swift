//
//  AlarmNotificationManager.swift
//  green05
//
//  Created by Karina Kazbekova on 06.04.2026.
//

import SwiftUI

class AlarmNotificationManager {
    static let shared = AlarmNotificationManager()
    private init() {}
    
    func requestAuthorization(completion: @escaping (Bool, Error?) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .sound, .badge]
        ) { granted, error in
            DispatchQueue.main.async { completion(granted, error) }
        }
    }
    
    func scheduleAlarm(_ alarm: Alarm) {
        cancelAlarm(id: alarm.id)
        
        let daysToSchedule = alarm.repeatDays.isEmpty ? [] : alarm.repeatDays
        let isOnce = alarm.repeatDays.isEmpty
        
        if isOnce {
            scheduleDay(weekday: nil, hour: alarm.hour, minute: alarm.minute, repeats: false, alarm: alarm, identifierSuffix: "once")
        } else {
            for weekday in daysToSchedule {
                scheduleDay(weekday: weekday, hour: alarm.hour, minute: alarm.minute, repeats: true, alarm: alarm, identifierSuffix: weekday.rawValue)
            }
        }
        print("Scheduled \(isOnce ? 1 : daysToSchedule.count) notification(s) for \(alarm.label)")
    }
    
    private func scheduleDay(weekday: Weekday?, hour: Int, minute: Int, repeats: Bool, alarm: Alarm, identifierSuffix: String) {
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        if let wd = weekday { dateComponents.weekday = weekdayToCalendarValue(wd) }
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: repeats)
        let content = UNMutableNotificationContent()
        content.title = "\(alarm.label)"
        content.body = repeats ? "Пора просыпаться!" : "Будильник сработал!"
        content.sound = getNotificationSound(for: alarm.sound)
        content.userInfo = ["alarmId": alarm.id.uuidString, "weekday": identifierSuffix]
        
        let identifier = "alarm_\(alarm.id.uuidString)_\(identifierSuffix)"
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error { print("Failed to schedule \(identifierSuffix): \(error)") }
        }
    }
    
    func cancelAlarm(id: UUID) {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            let identifiersToRemove = requests.filter { $0.identifier.contains(id.uuidString) }.map { $0.identifier }
            if !identifiersToRemove.isEmpty {
                UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiersToRemove)
                print("Cancelled \(identifiersToRemove.count) notifications for alarm: \(id)")
            }
        }
    }
    
    func cancelAllAlarms() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    private func getNotificationSound(for soundName: String) -> UNNotificationSound {
        let name = soundName.replacingOccurrences(of: ".caf", with: "").replacingOccurrences(of: ".mp3", with: "")
        return UNNotificationSound(named: UNNotificationSoundName(rawValue: "\(name).caf")) ?? .default
    }
    
    private func weekdayToCalendarValue(_ weekday: Weekday) -> Int {
        switch weekday {
        case .sun: return 1; case .mon: return 2; case .tue: return 3
        case .wed: return 4; case .thu: return 5; case .fri: return 6; case .sat: return 7
        }
    }
}
