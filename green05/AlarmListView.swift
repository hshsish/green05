//
//  AlarmListView.swift
//  green05
//
//  Created by Karina Kazbekova on 06.04.2026.
//

import SwiftUI

struct AlarmListView: View {
    @EnvironmentObject var viewModel: AlarmViewModel
    @State private var selectedAlarm: Alarm?
    @State private var isCreatingNew = false
    
    var body: some View {
        NavigationStack {
            List {
                if !viewModel.notificationPermissionGranted {
                    Section {
                        HStack {
                            Image(systemName: "bell.slash.fill").foregroundColor(.orange)
                            VStack(alignment: .leading) {
                                Text("Notifications Disabled").font(.headline).foregroundColor(AlarmTheme.text)
                                Text("Enable notifications to receive alarms when the app is closed").font(.caption).foregroundColor(AlarmTheme.textSecondary)
                            }
                            Spacer()
                            Button("Enable") { viewModel.requestNotificationPermission() }
                                .font(.caption).foregroundColor(.white).padding(.horizontal, 12).padding(.vertical, 6)
                                .background(AlarmTheme.accent).cornerRadius(8)
                        }.padding(.vertical, 4)
                    }
                }
                
                ForEach(viewModel.alarms) { alarm in
                    AlarmRowView(alarm: alarm, onToggle: { viewModel.toggle(alarm) })
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        .contentShape(Rectangle())
                        .onTapGesture { selectedAlarm = alarm }
                        .contextMenu {
                            Button(role: .destructive) { guard let index = viewModel.index(of: alarm.id) else { return }; viewModel.delete(at: IndexSet(integer: index)) }
                            label: { Label("Delete", systemImage: "trash") }
                        }
                }
                .onDelete(perform: viewModel.delete)
            }
            .listStyle(.insetGrouped).scrollContentBackground(.hidden)
            .background(AlarmTheme.backgroundGradient.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Alarm").font(.custom("FloridaVibes", size: 70, relativeTo: .title))
                        .foregroundColor(AlarmTheme.text).frame(maxWidth: .infinity, alignment: .center)
                        .lineLimit(1).minimumScaleFactor(0.5)
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    EditButton().tint(AlarmTheme.text).font(.custom("FloridaVibes", size: 35, relativeTo: .title))
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { isCreatingNew = true }) {
                        Image(systemName: "plus").foregroundColor(AlarmTheme.text).bold()
                    }
                }
            }
            .tint(AlarmTheme.accent)
            .navigationDestination(item: $selectedAlarm) { alarm in
                AlarmDetailEditorView(
                    alarm: alarm,
                    mode: .edit,
                    onSave: { updated in viewModel.updateAlarm(updated); selectedAlarm = nil },
                    onCancel: { selectedAlarm = nil },
                    onDelete: {
                        guard let index = viewModel.index(of: alarm.id) else { return }
                        viewModel.delete(at: IndexSet(integer: index)); selectedAlarm = nil
                    }
                )
            }
            .navigationDestination(isPresented: $isCreatingNew) {
                AlarmDetailEditorView(
                    alarm: Alarm(
                        id: UUID(), hour: 8, minute: 0, isEnabled: true, label: "",
                        repeatDays: [], sound: "Relax.caf", snoozeEnabled: true
                    ),
                    mode: .create,
                    onSave: { newAlarm in viewModel.createAlarm(newAlarm); isCreatingNew = false },
                    onCancel: { isCreatingNew = false },
                    onDelete: { isCreatingNew = false }  // Delete not used in create mode
                )
            }
            .onAppear { if !viewModel.notificationPermissionGranted { viewModel.requestNotificationPermission() } }
        }
    }
}
