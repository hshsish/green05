//
//  AlarmRepository.swift
//  green05
//
//  Created by Karina Kazbekova on 06.04.2026.
//

import SwiftUI

protocol AlarmRepository {
    func fetchAlarms() async throws -> [Alarm]
    func toggleAlarm(_ alarm: Alarm) async throws
    func deleteAlarm(id: UUID) async throws
    func addAlarm(_ alarm: Alarm) async throws
    func updateAlarm(_ alarm: Alarm) async throws
}
