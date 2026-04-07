//
//  AlarmViewModel.swift
//  green05
//
//  Created by Karina Kazbekova on 06.04.2026.
//

import SwiftUI

@MainActor
class AlarmViewModel: ObservableObject {
    private let repository: AlarmRepository
    @Published var alarms: [Alarm] = []; @Published var isLoading = false
    @Published var notificationPermissionGranted = false
    
    init(repository: AlarmRepository) { self.repository = repository; Task { await checkNotificationPermission(); await refresh() } }
    
    private func checkNotificationPermission() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        notificationPermissionGranted = (settings.authorizationStatus == .authorized)
    }
    
    func requestNotificationPermission() {
        AlarmNotificationManager.shared.requestAuthorization { [weak self] granted, error in
            Task { @MainActor in self?.notificationPermissionGranted = granted; if let error = error { print("Permission error: \(error)") } }
        }
    }
    
    func refresh() async {
        isLoading = true;
        do { alarms = try await repository.fetchAlarms()
        } catch {
            print("Load error: \(error)") };
        isLoading = false
    }
    
    func toggle(_ alarm: Alarm) {
        Task {
            do {
                try await repository.toggleAlarm(alarm);
                await refresh()
            } catch { print("Toggle error: \(error)")
            }
        }
    }
    
    func delete(at offsets: IndexSet) {
        let ids = offsets.map {
            alarms[$0].id
        }; Task {
            do { for id in ids {
                try await repository.deleteAlarm(id: id)
            }; await
                refresh()
            } catch {
                print("Delete error: \(error)") } } }
    
    func createAlarm(_ alarm: Alarm) {
        Task {
            do {
                try await repository.addAlarm(alarm)
                await refresh()
            } catch { print("Create error: \(error)") }
        }
    }
    
    func updateAlarm(_ alarm: Alarm) { Task { do { try await repository.updateAlarm(alarm); await refresh() } catch { print("Update error: \(error)") } } }
    func index(of id: UUID) -> Int? { alarms.firstIndex(where: { $0.id == id }) }
}
