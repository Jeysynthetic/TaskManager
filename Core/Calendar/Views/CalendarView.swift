//
//  CalendarView.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 11/3/26.
//

import SwiftUI

struct CalendarView: View {
    
    @StateObject private var viewModel = CalendarViewModel()
    @State private var selectedTask: Task? = nil
    
    // Letras de los días de la semana (empezando en Lunes)
    private let weekdayLabels = ["M", "T", "W", "T", "F", "S", "S"]
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                
                // MARK: Header
                HStack {
                    Text("CALENDAR")
                        .font(.system(size: 42, weight: .black))
                        .tracking(-0.5)
                    Spacer()
                    Button {
                        // NotificationsView
                    } label: {
                        Image(systemName: "bell")
                            .font(.system(size: 20))
                            .foregroundColor(.primary)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 20)
                
                // MARK: Navegación de mes
                MonthNavigationView(viewModel: viewModel)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 16)
                
                // MARK: Labels días semana
                HStack(spacing: 0) {
                    ForEach(weekdayLabels, id: \.self) { label in
                        Text(label)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 8)
                
                // MARK: Grid del calendario
                CalendarGridView(viewModel: viewModel)
                    .padding(.horizontal, 12)
                
                Divider()
                    .padding(.top, 16)
                
                // MARK: Lista de tareas del día seleccionado
                ScrollView {
                    CalendarTaskListView(
                        viewModel: viewModel,
                        selectedTask: $selectedTask
                    )
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(item: $selectedTask) { task in
                TaskDetailView(task: task)
            }
        }
    }
}

// MARK: - Month Navigation

private struct MonthNavigationView: View {
    @ObservedObject var viewModel: CalendarViewModel
    
    var body: some View {
        HStack {
            Button { viewModel.previousMonth() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
            }
            
            Spacer()
            
            Text(viewModel.monthTitle)
                .font(.system(size: 15, weight: .bold))
                .tracking(1)
            
            Spacer()
            
            Button { viewModel.nextMonth() } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
            }
        }
    }
}

// MARK: - Calendar Grid

private struct CalendarGridView: View {
    @ObservedObject var viewModel: CalendarViewModel
    
    // 7 columnas iguales
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(Array(viewModel.calendarDays.enumerated()), id: \.offset) { _, date in
                if let date = date {
                    CalendarDayCell(
                        dayNumber: viewModel.dayNumber(date),
                        isToday: viewModel.isToday(date),
                        isSelected: viewModel.isSelected(date),
                        hasTasks: viewModel.hasTasksOn(date)
                    ) {
                        viewModel.selectDate(date)
                    }
                } else {
                    // Celda vacía para alinear el grid
                    Color.clear.frame(height: 44)
                }
            }
        }
    }
}

private struct CalendarDayCell: View {
    let dayNumber: String
    let isToday: Bool
    let isSelected: Bool
    let hasTasks: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 3) {
                ZStack {
                    // Fondo: negro si seleccionado, gris si hoy
                    if isSelected {
                        Circle().fill(Color.black).frame(width: 36, height: 36)
                    } else if isToday {
                        Circle().fill(Color(.systemGray5)).frame(width: 36, height: 36)
                    }
                    
                    Text(dayNumber)
                        .font(.system(size: 15, weight: isSelected || isToday ? .bold : .regular))
                        .foregroundColor(isSelected ? .white : .primary)
                }
                .frame(height: 36)
                
                // Punto indicador de tareas
                Circle()
                    .fill(hasTasks ? (isSelected ? Color.white : Color.black) : Color.clear)
                    .frame(width: 4, height: 4)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Calendar Task List

private struct CalendarTaskListView: View {
    @ObservedObject var viewModel: CalendarViewModel
    @Binding var selectedTask: Task?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            
            // Header del día seleccionado
            HStack {
                Text(viewModel.selectedDateTitle)
                    .font(.system(size: 22, weight: .black))
                Spacer()
                Text("\(viewModel.selectedDateTaskCount) tasks")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            
            if viewModel.tasksForSelectedDate.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "calendar.badge.checkmark")
                        .font(.system(size: 36))
                        .foregroundColor(.secondary)
                    Text("No tasks this day")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 32)
            } else {
                ForEach(viewModel.tasksForSelectedDate) { task in
                    CalendarTaskRow(task: task)
                        .padding(.horizontal, 20)
                        .contentShape(Rectangle())
                        .onTapGesture { selectedTask = task }
                    
                    if task.id != viewModel.tasksForSelectedDate.last?.id {
                        Divider().padding(.leading, 20)
                    }
                }
            }
        }
        .padding(.bottom, 24)
    }
}

// Fila de tarea simplificada para el calendario
private struct CalendarTaskRow: View {
    let task: Task
    
    var body: some View {
        HStack(spacing: 14) {
            
            // Indicador de estado (checkmark, punto o círculo)
            ZStack {
                if task.status == .completed {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.green)
                } else if task.status == .inProgress {
                    Circle()
                        .fill(Color.orange)
                        .frame(width: 8, height: 8)
                } else {
                    Circle()
                        .strokeBorder(Color(.systemGray3), lineWidth: 1.5)
                        .frame(width: 14, height: 14)
                }
            }
            .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(task.title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(task.status == .completed ? .secondary : .primary)
                    .strikethrough(task.status == .completed)
                
                Text("\(task.formattedTime) — \(task.formattedDuration)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(.vertical, 12)
    }
}
