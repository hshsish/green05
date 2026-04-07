//
//  AlarmRowView.swift
//  green05
//
//  Created by Karina Kazbekova on 06.04.2026.
//

import SwiftUI

struct AlarmRowView: View {
    let alarm: Alarm; let onToggle: () -> Void
    var body: some View {
        HStack(spacing: 16) { timeAndLabelSection; Spacer(); toggleSwitch }.padding(.vertical, 4)
    }
    private var timeAndLabelSection: some View { VStack(alignment: .leading, spacing: 4) { timeText; labelText; repeatText } }
    private var timeText: some View { Text(String(format: "%02d:%02d", alarm.hour, alarm.minute)).font(.system(size: 34, weight: .regular)).foregroundColor(AlarmTheme.text.opacity(alarm.isEnabled ? 1.0 : 0.5)) }
    private var labelText: some View { Text(alarm.label).font(.subheadline).foregroundColor(AlarmTheme.textSecondary) }
    private var repeatText: some View {
        Group {
            if alarm.repeatDays.isEmpty { Text("Does not repeat").font(.caption).foregroundColor(AlarmTheme.textSecondary) }
            else { Text(alarm.repeatDays.sorted { $0.sortOrder < $1.sortOrder }.map { $0.shortName }.joined(separator: ", ")).font(.caption).foregroundColor(AlarmTheme.accent) }
        }
    }
    private var toggleSwitch: some View { Toggle("", isOn: Binding(get: { alarm.isEnabled }, set: { _ in onToggle() })).labelsHidden().toggleStyle(SwitchToggleStyle(tint: AlarmTheme.accent)) }
}
