//
//  Alarm.swift
//  green05
//
//  Created by Karina Kazbekova on 06.04.2026.
//

import SwiftUI

struct Alarm: Identifiable, Equatable, Hashable, Codable {
    let id: UUID;
    var hour: Int;
    var minute: Int;
    var isEnabled: Bool;
    var label: String
    var repeatDays: [Weekday];
    var sound: String;
    var snoozeEnabled: Bool
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id); hasher.combine(sound);
        hasher.combine(snoozeEnabled) }
}
