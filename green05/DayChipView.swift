//
//  DayChipView.swift
//  green05
//
//  Created by Karina Kazbekova on 06.04.2026.
//

import SwiftUI

struct DayChipView: View {
    let day: Weekday
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(day.shortName)
                .font(.system(size: 13, weight: .medium))
                .frame(width: 32, height: 32)
                .background(
                    Circle()
                        .fill(isSelected ? AlarmTheme.accent : AlarmTheme.gradientStart)
                )
                .foregroundColor(isSelected ? .white : AlarmTheme.text)
                .overlay(
                    Circle()
                        .stroke(AlarmTheme.text.opacity(0.3), lineWidth: 1)
                        .opacity(isSelected ? 0 : 1)
                )
        }
        .buttonStyle(.plain)
    }
}
