//
//  AlarmDetailEditorView.swift
//  green05
//
//  Created by Karina Kazbekova on 06.04.2026.
//

import SwiftUI

struct AlarmDetailEditorView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var hour: Int
    @State private var minute: Int
    @State private var label: String
    @State private var repeatDays: [Weekday]
    @State private var isEnabled: Bool
    @State private var sound: String
    @State private var snoozeEnabled: Bool
    
    @StateObject private var audioManager = AudioPlayerManager()
    
    let alarm: Alarm
    let mode: EditorMode
    let onSave: (Alarm) -> Void
    let onCancel: () -> Void
    let onDelete: () -> Void
    
    private let availableSounds = [
        "Relax.caf",
        "Dreaming.caf",
        "Wildflowers.caf",
        "Magic.caf",
        "Sugar.caf"
    ]
    
    init(
        alarm: Alarm,
        mode: EditorMode,
        onSave: @escaping (Alarm) -> Void,
        onCancel: @escaping () -> Void,
        onDelete: @escaping () -> Void
    ) {
        self.alarm = alarm
        self.mode = mode
        self.onSave = onSave
        self.onCancel = onCancel
        self.onDelete = onDelete
        _hour = State(initialValue: alarm.hour)
        _minute = State(initialValue: alarm.minute)
        _label = State(initialValue: alarm.label)
        _repeatDays = State(initialValue: alarm.repeatDays)
        _isEnabled = State(initialValue: alarm.isEnabled)
        _sound = State(initialValue: alarm.sound)
        _snoozeEnabled = State(initialValue: alarm.snoozeEnabled)
    }
    
    private func buildAlarm() -> Alarm {
        Alarm(
            id: alarm.id,
            hour: hour,
            minute: minute,
            isEnabled: isEnabled,
            label: label.isEmpty ? (mode == .create ? "New Alarm" : "Alarm") : label,
            repeatDays: repeatDays,
            sound: sound,
            snoozeEnabled: snoozeEnabled
        )
    }
    
    private func saveAndDismiss() {
        onSave(buildAlarm())
    }
    
    private func cancelAndDismiss() {
        onCancel()
        dismiss()
    }
    
    var body: some View {
        List {
            timeSection
            repeatSection
            labelSection
            soundSection
            snoozeSection
            if mode == .edit {
                deleteSection
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(AlarmTheme.backgroundGradient.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", action: cancelAndDismiss)
                    .foregroundColor(AlarmTheme.text)
                    .font(.custom("FloridaVibes", size: 35, relativeTo: .title))
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(
                    mode == .create ? "Create" : "Save",
                    action: saveAndDismiss
                )
                .foregroundColor(AlarmTheme.text)
                .fontWeight(.semibold)
                .font(.custom("FloridaVibes", size: 35, relativeTo: .title))
            }
        }
        .tint(AlarmTheme.accent)
        .onChange(of: sound) { newSound in
            audioManager.playPreview(soundName: newSound, autoStopAfter: 15.0)
        }
        .navigationTitle(mode == .create ? "New Alarm" : "Edit Alarm")
    }
    
    private var timeSection: some View {
        Section {
            WheelDatePicker(
                selection: timeBinding,
                textColor: UIColor(AlarmTheme.text),
                accentColor: UIColor(AlarmTheme.accent)
            )
            .labelsHidden()
        } header: {
            headerText("TIME")
        }
    }
    
    private var timeBinding: Binding<Date> {
        Binding(
            get: {
                var components = DateComponents()
                components.hour = hour
                components.minute = minute
                return Calendar.current.date(from: components) ?? Date()
            },
            set: { newDate in
                let calendar = Calendar.current
                hour = calendar.component(.hour, from: newDate)
                minute = calendar.component(.minute, from: newDate)
            }
        )
    }
    
    private var repeatSection: some View {
        Section {
            repeatToggle
            if !repeatDays.isEmpty {
                dayChips
            }
        } header: {
            headerText("REPEAT")
        }
    }
    
    private var repeatToggle: some View {
        Toggle("Repeat", isOn: repeatToggleBinding)
            .foregroundColor(AlarmTheme.text)
    }
    
    private var repeatToggleBinding: Binding<Bool> {
        Binding(
            get: { !repeatDays.isEmpty },
            set: { isEnabled in
                repeatDays = isEnabled
                    ? [.mon, .tue, .wed, .thu, .fri]
                    : []
            }
        )
    }
    
    private var dayChips: some View {
        HStack(spacing: 8) {
            ForEach(
                Weekday.allCases.sorted { $0.sortOrder < $1.sortOrder }
            ) { day in
                DayChipView(
                    day: day,
                    isSelected: repeatDays.contains(day),
                    action: { toggleDay(day) }
                )
            }
        }
        .padding(.vertical, 4)
    }
    
    private func toggleDay(_ day: Weekday) {
        if let index = repeatDays.firstIndex(of: day) {
            repeatDays.remove(at: index)
        } else {
            repeatDays.append(day)
            repeatDays.sort { $0.sortOrder < $1.sortOrder }
        }
    }
    
    private var labelSection: some View {
        Section {
            TextField("Label", text: $label)
                .foregroundColor(AlarmTheme.text)
        } header: {
            headerText("LABEL")
        }
    }
    
    private var soundSection: some View {
        Section {
            Picker("Sound", selection: $sound) {
                ForEach(availableSounds, id: \.self) {
                    Text($0.replacingOccurrences(of: ".caf", with: ""))
                }
            }
            .pickerStyle(.menu)
            .foregroundColor(AlarmTheme.text)
        } header: {
            headerText("SOUND")
        }
    }
    
    private var snoozeSection: some View {
        Section {
            snoozeToggle
        } header: {
            headerText("SNOOZE")
        }
    }
    
    private var snoozeToggle: some View {
        Toggle("Snooze", isOn: snoozeBinding)
            .foregroundColor(AlarmTheme.text)
    }
    
    private var snoozeBinding: Binding<Bool> {
        Binding(
            get: { snoozeEnabled },
            set: { snoozeEnabled = $0 }
        )
    }
    
    private var deleteSection: some View {
        Section {
            Button(role: .destructive, action: onDelete) {
                HStack {
                    Spacer()
                    Text("Delete Alarm")
                    Spacer()
                }
                .foregroundColor(AlarmTheme.text)
            }
        }
    }
    
    private func headerText(_ title: String) -> some View {
        Text(title)
            .font(.caption)
            .foregroundColor(AlarmTheme.textSecondary)
            .textCase(.uppercase)
    }
}
