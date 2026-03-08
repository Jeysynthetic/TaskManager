//
//  TaskDetailViewModel.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 24/2/26.
//

import Foundation
import Combine

@MainActor
class TaskDetailViewModel: ObservableObject {
    
    // MARK: - Published
    @Published var task: Task
    @Published var isMarkingComplete: Bool = false
    @Published var showDeleteConfirmation: Bool = false
    
    // El timer vive aquí como servicio separado
    let timerService: TimerService
    
    // MARK: - Computed
    
    // Texto del estado con ícono para el header
    var statusLabel: String { task.status.label }
    
    var statusIcon: String {
        switch task.status {
        case .pending:    return "circle"
        case .inProgress: return "circle.lefthalf.filled"
        case .completed:  return "checkmark.circle.fill"
        }
    }
    
    var statusColor: Color {
        switch task.status {
        case .pending:    return .secondary
        case .inProgress: return .primary
        case .completed:  return .green
        }
    }
    
    // Progreso de subtareas (0.0 a 1.0) para la progress bar
    var subtaskProgress: Double { task.completionProgress }
    
    // Texto "1/3" para el header de subtareas
    var subtaskProgressText: String {
        let completed = task.subtasks.filter { $0.status == .completed }.count
        return "\(completed)/\(task.subtasks.count)"
    }
    
    // Fecha y hora formateadas para el subheader
    var headerDateText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy  h:mm a"
        return formatter.string(from: task.date)
    }
    
    var isShared: Bool { !task.collaboratorIDs.isEmpty }
    
    // MARK: - Init
    
    init(task: Task) {
        self.task = task
        self.timerService = TimerService()
        
        // Si la tarea tenía tiempo trackeado, cargamos ese valor
        if task.isTrackingTime && task.status == .inProgress {
            timerService.start(from: task.trackedSeconds)
        } else {
            timerService.elapsedSeconds = task.trackedSeconds
        }
    }
    
    // MARK: - Acciones del Timer
    
    func toggleTimer() {
        if timerService.isRunning {
            timerService.pause()
            // Sincronizamos los segundos al modelo
            task.trackedSeconds = timerService.elapsedSeconds
        } else {
            timerService.start(from: task.trackedSeconds)
            task.status = .inProgress
        }
        // Aquí después: TaskService.updateTask(task)
    }
    
    func resetTimer() {
        timerService.reset()
        task.trackedSeconds = 0
        // Aquí después: TaskService.updateTask(task)
    }
    
    // MARK: - Acciones de Subtareas
    
    func toggleSubtask(_ subtask: Subtask) {
        guard let index = task.subtasks.firstIndex(where: { $0.id == subtask.id }) else { return }
        
        let newStatus: TaskStatus = task.subtasks[index].status == .completed ? .pending : .completed
        task.subtasks[index].status = newStatus
        
        // Auto-complete: si todas las subtareas están completas, completa la tarea
        if task.autoComplete && task.subtasks.allSatisfy({ $0.status == .completed }) {
            task.status = .completed
        }
        // Aquí después: TaskService.updateTask(task)
    }
    
    func addSubtask(title: String) {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let newSubtask = Subtask(title: title, assignedToID: task.ownerID)
        task.subtasks.append(newSubtask)
        // Aquí después: TaskService.updateTask(task)
    }
    
    // MARK: - Acciones de la Tarea
    
    func markComplete() {
        isMarkingComplete = true
        // Paramos el timer si estaba corriendo
        if timerService.isRunning {
            timerService.pause()
            task.trackedSeconds = timerService.elapsedSeconds
        }
        // Completamos todas las subtareas también
        for index in task.subtasks.indices {
            task.subtasks[index].status = .completed
        }
        task.status = .completed
        isMarkingComplete = false
        // Aquí después: TaskService.updateTask(task)
    }
    
    func deleteTask() {
        // Aquí después: TaskService.deleteTask(task.id)
    }
    
    // MARK: - Initials helper (mock hasta tener UserService)
    func initials(for userID: String) -> String {
        let mock: [String: String] = [
            "user_1": "JD", "user_2": "SM",
            "user_3": "MJ", "user_4": "AL"
        ]
        return mock[userID] ?? "?"
    }
}

// Import necesario para Color en el ViewModel
import SwiftUI
