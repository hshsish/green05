//
//  WheelDatePicker.swift
//  green05
//
//  Created by Karina Kazbekova on 06.04.2026.
//

import SwiftUI
import UIKit

struct WheelDatePicker: UIViewRepresentable {
    @Binding var selection: Date
    var textColor: UIColor
    var accentColor: UIColor
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    func makeUIView(context: Context) -> UIDatePicker {
        let picker = UIDatePicker()
        picker.datePickerMode = .time
        picker.preferredDatePickerStyle = .wheels
        picker.setValue(textColor, forKey: "textColor")
        picker.setValue(accentColor, forKey: "tintColor")
        picker.addTarget(
            context.coordinator,
            action: #selector(Coordinator.dateChanged),
            for: .valueChanged
        )
        return picker
    }
    
    func updateUIView(_ uiView: UIDatePicker, context: Context) {
        if uiView.date != selection {
            uiView.date = selection
        }
    }
    
    class Coordinator: NSObject {
        let parent: WheelDatePicker
        
        init(_ parent: WheelDatePicker) {
            self.parent = parent
        }
        
        @objc func dateChanged(_ sender: UIDatePicker) {
            parent.selection = sender.date
        }
    }
}
