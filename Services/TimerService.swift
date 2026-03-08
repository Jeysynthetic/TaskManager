//
//  TimerService.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 7/3/26.
//

import Foundation
import Combine

// TimerService maneja el cronómetro que corre independientemente de la View
// Al separarlo del ViewModel, el timer puede sobrevivir navegación y cambios de estado
class TimerService: ObservableObject {
    
    // MARK: - Published
    @Published var elapsedSeconds: Int = 0
    @Published var isRunning: Bool = false
    
    // MARK: - Private
    private var timer: AnyCancellable?
    private var startDate: Date?
    private var accumulatedSeconds: Int = 0  // Segundos antes de pausar
    
    // MARK: - Interface
    
    // Inicia el timer desde un valor base (para tareas que ya tienen tiempo trackeado)
    func start(from seconds: Int = 0) {
        guard !isRunning else { return }
        accumulatedSeconds = seconds
        elapsedSeconds = seconds
        startDate = Date()
        isRunning = true
        
        // Combine publisher que emite cada segundo en el main thread
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self, let start = self.startDate else { return }
                let secondsSinceStart = Int(Date().timeIntervalSince(start))
                self.elapsedSeconds = self.accumulatedSeconds + secondsSinceStart
            }
    }
    
    func pause() {
        guard isRunning else { return }
        // Guardamos cuánto llevamos antes de pausar
        if let start = startDate {
            accumulatedSeconds += Int(Date().timeIntervalSince(start))
        }
        startDate = nil
        isRunning = false
        timer?.cancel()
        timer = nil
    }
    
    func reset() {
        pause()
        elapsedSeconds = 0
        accumulatedSeconds = 0
    }
    
    // Formato HH:MM:SS para mostrar en pantalla
    var formattedTime: String {
        let hours = elapsedSeconds / 3600
        let minutes = (elapsedSeconds % 3600) / 60
        let seconds = elapsedSeconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
    
    // Limpieza al destruir el servicio
    deinit {
        timer?.cancel()
    }
}
