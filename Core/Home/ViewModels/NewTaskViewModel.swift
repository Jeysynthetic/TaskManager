//
//  NewTaskViewModel.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 8/3/26.
//

import Combine
import Foundation
import SwiftUI

@MainActor
class NewTaskViewModel: ObservableObject {
    
    // MARK: - Campos del formulario (cada uno es @Published para feedback en tiempo real)
    @Published var title: String = ""
    @Published var description: String = ""
    @Published var category: TaskCategory = .work
    @Published var selectedDate: Date = Date()
    @Published var selectedTime: Date = Date()
    @Published var durationMinutes: Int = 15
    @Published var priority: TaskPriority = .medium
    
    // Settings
    @Published var reminderEnabled: Bool = false
    @Published var reminderMinutes: Int = 15
    @Published var repeatRule: String? = nil
    @Published var trackTime: Bool = false
    @Published var autoComplete: Bool = false
    
    // UI state
    @Published var isSaving: Bool = false
    @Published var errorMessage: String? = nil
    @Published var showDurationPicker: Bool = false   // Para el custom duration
    @Published var customDurationMinutes: Int = 60
    
    // MARK: - Opciones predefinidas de duración
    let durationOptions: [(label: String, minutes: Int)] = [
        ("15 MIN", 15),
        ("30 MIN", 30),
        ("1 HOUR", 60),
        ("CUSTOM", -1)   // -1 = custom, abre picker
    ]
    
    // MARK: - Opciones de repeat
    let repeatOptions = ["Never", "Daily", "Weekly", "Monthly"]
    
    // MARK: - Opciones de reminder
    let reminderOptions: [(label: String, minutes: Int)] = [
        ("5 min before", 5),
        ("15 min before", 15),
        ("30 min before", 30),
        ("1 hour before", 60)
    ]
    
    // MARK: - Validación
    var isFormValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    // Duración efectiva (custom o seleccionada)
    var effectiveDuration: Int {
        durationMinutes == -1 ? customDurationMinutes : durationMinutes
    }
    
    // Label de duración seleccionada para mostrar en el picker custom
    var durationLabel: String {
        if durationMinutes == -1 {
            return customDurationMinutes >= 60
                ? "\(customDurationMinutes / 60)h \(customDurationMinutes % 60 > 0 ? "\(customDurationMinutes % 60)min" : "")"
                : "\(customDurationMinutes) min"
        }
        return durationOptions.first(where: { $0.minutes == durationMinutes })?.label ?? "15 MIN"
    }
    
    // Label de reminder para la fila de opciones
    var reminderLabel: String {
        guard reminderEnabled else { return "Off" }
        return reminderOptions.first(where: { $0.minutes == reminderMinutes })?.label ?? "15 min before"
    }
    
    // Label de repeat
    var repeatLabel: String { repeatRule ?? "Never" }
    
    // MARK: - Combina fecha y hora en un solo Date
    private var combinedDateTime: Date {
        let calendar = Calendar.current
        let dateComponents = calendar.dateComponents([.year, .month, .day], from: selectedDate)
        let timeComponents = calendar.dateComponents([.hour, .minute], from: selectedTime)
        
        var combined = DateComponents()
        combined.year = dateComponents.year
        combined.month = dateComponents.month
        combined.day = dateComponents.day
        combined.hour = timeComponents.hour
        combined.minute = timeComponents.minute
        
        return calendar.date(from: combined) ?? selectedDate
    }
    
    // MARK: - Acción de guardar
    // Devuelve la AppTask creada para que la View pueda cerrar el sheet
    func save(ownerID: String) async -> Task? {
        guard isFormValid else {
            errorMessage = "Task name is required"
            return nil
        }
        
        isSaving = true
        errorMessage = nil
        
        // Simula delay de red
        try? await _Concurrency.Task.sleep(nanoseconds: 500_000_000)
        
        let newTask = Task(
            title: title.trimmingCharacters(in: .whitespaces),
            description: description,
            category: category,
            date: combinedDateTime,
            durationMinutes: effectiveDuration,
            priority: priority,
            status: .pending,
            ownerID: ownerID,
            reminder: reminderEnabled
                ? Calendar.current.date(
                    byAdding: .minute,
                    value: -reminderMinutes,
                    to: combinedDateTime
                  )
                : nil,
            repeatRule: repeatRule,
            isTrackingTime: trackTime,
            autoComplete: autoComplete
        )
        
        isSaving = false
        // Aquí después: try await TaskService.createTask(newTask)
        return newTask
    }
}
