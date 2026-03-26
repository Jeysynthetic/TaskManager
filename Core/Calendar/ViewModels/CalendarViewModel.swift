//
//  CalendarViewModel.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 11/3/26.
//

import Foundation
import Combine
import SwiftUI

@MainActor
class CalendarViewModel: ObservableObject {
    
    // MARK: - Published
    @Published var selectedDate: Date = Date()
    @Published var displayedMonth: Date = Date()
    @Published var tasks: [Task] = []
    @Published var isLoading = false
    
    // MARK: - Computed
    
    // Días del mes en display (incluye días vacíos al inicio para alinear con lunes)
    var calendarDays: [Date?] {
        let calendar = Calendar.current
        
        guard let monthStart = calendar.date(
            from: calendar.dateComponents([.year, .month], from: displayedMonth)
        ) else { return [] }
        
        guard let range = calendar.range(of: .day, in: .month, for: monthStart) else { return [] }
        
        // Día de la semana del primer día (1=Dom, 2=Lun... ajustamos para empezar en Lunes)
        let firstWeekday = calendar.component(.weekday, from: monthStart)
        let offset = (firstWeekday + 5) % 7   // Convierte a 0=Lun, 1=Mar... 6=Dom
        
        var days: [Date?] = Array(repeating: nil, count: offset)   // Espacios vacíos
        
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: monthStart) {
                days.append(date)
            }
        }
        
        return days
    }
    
    // Tareas del día seleccionado, ordenadas por hora
    var tasksForSelectedDate: [Task] {
        let calendar = Calendar.current
        return tasks
            .filter { calendar.isDate($0.date, inSameDayAs: selectedDate) }
            .sorted { $0.date < $1.date }
    }
    
    // Título del mes mostrado: "FEBRUARY 2026"
    var monthTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: displayedMonth).uppercased()
    }
    
    // Título corto del día seleccionado: "FEB 23"
    var selectedDateTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: selectedDate).uppercased()
    }
    
    var selectedDateTaskCount: Int { tasksForSelectedDate.count }
    
    // MARK: - Init
    init() { loadTasks() }
    
    // MARK: - Acciones
    func loadTasks() {
        isLoading = true
        _Concurrency.Task {
            try? await _Concurrency.Task.sleep(nanoseconds: 300_000_000)
            self.tasks = Task.mockTasks
            self.isLoading = false
        }
    }
    
    func selectDate(_ date: Date) {
        withAnimation(.easeInOut(duration: 0.15)) {
            selectedDate = date
        }
    }
    
    func previousMonth() {
        withAnimation(.easeInOut(duration: 0.2)) {
            displayedMonth = Calendar.current.date(
                byAdding: .month, value: -1, to: displayedMonth
            ) ?? displayedMonth
        }
    }
    
    func nextMonth() {
        withAnimation(.easeInOut(duration: 0.2)) {
            displayedMonth = Calendar.current.date(
                byAdding: .month, value: 1, to: displayedMonth
            ) ?? displayedMonth
        }
    }
    
    // MARK: - Helpers
    func isToday(_ date: Date) -> Bool { Calendar.current.isDateInToday(date) }
    func isSelected(_ date: Date) -> Bool { Calendar.current.isDate(date, inSameDayAs: selectedDate) }
    
    func hasTasksOn(_ date: Date) -> Bool {
        tasks.contains { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }
    
    func dayNumber(_ date: Date) -> String {
        "\(Calendar.current.component(.day, from: date))"
    }
}
