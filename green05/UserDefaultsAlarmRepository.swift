//
//  UserDefaultsAlarmRepository.swift
//  green05
//
//  Created by Karina Kazbekova on 06.04.2026.
//

import SwiftUI

class UserDefaultsAlarmRepository: AlarmRepository {
    private let storageKey = "green05_alarms"
    
    func fetchAlarms() async throws -> [Alarm] {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            let defaults = defaultAlarms(); try? saveSync(defaults); return defaults
        }
        do {
            let alarms = try JSONDecoder().decode([Alarm].self, from: data)
            return alarms.isEmpty ? defaultAlarms() : alarms
        } catch { print("Decode error: \(error)"); return defaultAlarms() }
    }
    
    private func saveSync(_ alarms: [Alarm]) throws {
        let data = try JSONEncoder().encode(alarms)
        UserDefaults.standard.set(data, forKey: storageKey); UserDefaults.standard.synchronize()
    }
    
    func toggleAlarm(_ alarm: Alarm) async throws {
        var alarms = try await fetchAlarms()
        guard let index = alarms.firstIndex(where: { $0.id == alarm.id }) else { return }
        alarms[index].isEnabled.toggle(); try saveSync(alarms)
        if alarms[index].isEnabled { AlarmNotificationManager.shared.scheduleAlarm(alarms[index]) }
        else { AlarmNotificationManager.shared.cancelAlarm(id: alarm.id) }
    }
    
    func deleteAlarm(id: UUID) async throws {
        var alarms = try await fetchAlarms(); alarms.removeAll { $0.id == id }; try saveSync(alarms)
        AlarmNotificationManager.shared.cancelAlarm(id: id)
    }
    
    func addAlarm(_ alarm: Alarm) async throws {
        var alarms = try await fetchAlarms(); alarms.append(alarm); try saveSync(alarms)
        if alarm.isEnabled { AlarmNotificationManager.shared.scheduleAlarm(alarm) }
    }
    
    func updateAlarm(_ alarm: Alarm) async throws {
        var alarms = try await fetchAlarms()
        if let index = alarms.firstIndex(where: { $0.id == alarm.id }) {
            alarms[index] = alarm; try saveSync(alarms)
            if alarm.isEnabled { AlarmNotificationManager.shared.scheduleAlarm(alarm) }
            else { AlarmNotificationManager.shared.cancelAlarm(id: alarm.id) }
        }
    }
    
    private func defaultAlarms() -> [Alarm] {
        [
            Alarm(id: UUID(), hour: 7, minute: 30, isEnabled: true, label: "Wake up", repeatDays: [.mon, .tue, .wed, .thu, .fri], sound: "Relax.caf", snoozeEnabled: true),
            Alarm(id: UUID(), hour: 9, minute: 0, isEnabled: false, label: "Weekend", repeatDays: [.sat, .sun], sound: "Dreaming.caf", snoozeEnabled: false)
        ]
    }
}
