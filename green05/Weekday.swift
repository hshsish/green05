//
//  Weekday.swift
//  green05
//
//  Created by Karina Kazbekova on 06.04.2026.
//


import Foundation

enum Weekday: String, CaseIterable, Identifiable, Hashable, Codable {
    case mon, tue, wed, thu, fri, sat, sun
    
    var id: Self {
        self
    }
    
    var shortName: String {
        switch self {
        case .mon:
            return "Mo"
        case .tue:
            return "Tu"
        case .wed:
            return "We"
        case .thu:
            return "Th"
        case .fri:
            return "Fr"
        case .sat:
            return "Sa"
        case .sun:
            return "Su"
        }
    }
    
    var sortOrder: Int {
        switch self {
        case .mon:
            return 1
        case .tue:
            return 2
        case .wed:
            return 3
        case .thu:
            return 4
        case .fri:
            return 5
        case .sat:
            return 6
        case .sun:
            return 7
        }
    }
}