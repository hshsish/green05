//
//  AlarmTheme.swift
//  green05
//
//  Created by Karina Kazbekova on 06.04.2026.
//


import SwiftUI

struct AlarmTheme {
    static let accent = Color(hex: "f79cc2")
    static let text = Color(hex: "9c6d82")
    static let textSecondary = Color(hex: "9c6d82").opacity(0.6)
    static let gradientStart = Color(hex: "f7a6c9")
    static let gradientEnd = Color.white
    
    static let backgroundGradient: LinearGradient = LinearGradient(
        colors: [gradientStart, gradientEnd],
        startPoint: .top,
        endPoint: .bottom
    )
}