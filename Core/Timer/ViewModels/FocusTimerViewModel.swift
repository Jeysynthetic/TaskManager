//
//  FocusTimerViewModel.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 11/3/26.
//

import Foundation
import Combine

enum FocusMode {
    case focus
    case shortBreak
    case longBreak
    
    var label: String {
        switch self {
        case .focus:      return "FOCUS"
        case .shortBreak: return "SHORT BREAK"
        case .longBreak:  return "LONG BREAK"
        }
    }
    
    // Duración en segundos por defecto
    var defaultSeconds: Int {
        switch self {
        case .focus:      return 25 * 60   // 25 minutos
        case .shortBreak: return 5 * 60    // 5 minutos
        case .longBreak:  return 15 * 60   // 15 minutos
        }
    }
}

@MainActor
class FocusTimerViewModel: ObservableObject {
    
    // MARK: - Published
    @Published var currentMode: FocusMode = .focus
    @Published var secondsRemaining: Int = FocusMode.focus.defaultSeconds
    @Published var isRunning: Bool = false
    @Published var currentSession: Int = 1
    @Published var totalSessions: Int = 4
    @Published var todaySessions: Int = 0
    @Published var todayFocusSeconds: Int = 0
    @Published var currentTask: Task? = nil
    
    // MARK: - Private
    private var timer: AnyCancellable?
    private let sessionsBeforeLongBreak = 4
    
    // MARK: - Computed
    
    // Tiempo formateado "25:00"
    var formattedTime: String {
        let minutes = secondsRemaining / 60
        let seconds = secondsRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    // Progreso del timer (0.0 a 1.0) para la barra visual
    var progress: Double {
        let total = currentMode.defaultSeconds
        return Double(total - secondsRemaining) / Double(total)
    }
    
    // "Focus Session 1 of 4"
    var sessionLabel: String {
        "Focus Session \(currentSession) of \(totalSessions)"
    }
    
    // Stats del día formateadas
    var todayFocusFormatted: String {
        let hours = todayFocusSeconds / 3600
        let minutes = (todayFocusSeconds % 3600) / 60
        return hours > 0 ? "\(hours)h \(minutes)m" : "\(minutes)m"
    }
    
    // Tasa de foco (mock por ahora)
    var focusRate: Int { todaySessions > 0 ? min(85 + todaySessions, 99) : 0 }
    
    // MARK: - Init
    init() {
        // Carga las sesiones del día (después vendrá de persistence)
        todaySessions = 12
        todayFocusSeconds = 4 * 3600 + 32 * 60  // 4h 32m mock
    }
    
    // MARK: - Acciones del timer
    
    func toggleTimer() {
        isRunning ? pause() : start()
    }
    
    func start() {
        isRunning = true
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                if self.secondsRemaining > 0 {
                    self.secondsRemaining -= 1
                    if self.currentMode == .focus {
                        self.todayFocusSeconds += 1
                    }
                } else {
                    self.sessionCompleted()
                }
            }
    }
    
    func pause() {
        isRunning = false
        timer?.cancel()
        timer = nil
    }
    
    func skipToNext() {
        pause()
        sessionCompleted()
    }
    
    func restart() {
        pause()
        secondsRemaining = currentMode.defaultSeconds
    }
    
    func switchMode(_ mode: FocusMode) {
        pause()
        currentMode = mode
        secondsRemaining = mode.defaultSeconds
    }
    
    // MARK: - Lógica de sesiones
    
    private func sessionCompleted() {
        pause()
        
        switch currentMode {
        case .focus:
            todaySessions += 1
            // Después de 4 sesiones de foco, long break. Si no, short break
            if currentSession % sessionsBeforeLongBreak == 0 {
                switchMode(.longBreak)
            } else {
                switchMode(.shortBreak)
            }
            currentSession += 1
            
        case .shortBreak, .longBreak:
            // Después del break, vuelve a focus
            switchMode(.focus)
        }
        
        // Auto-start del siguiente período (opcional, se podría hacer configurable)
        // start()
    }
    
    deinit { timer?.cancel() }
}
