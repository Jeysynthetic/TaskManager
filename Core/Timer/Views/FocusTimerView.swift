//
//  FocusTimerView.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 11/3/26.
//

import SwiftUI

struct FocusTimerView: View {
    
    @StateObject private var viewModel = FocusTimerViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Fondo negro cuando está en modo focus
                (viewModel.currentMode == .focus ? Color.black : Color(.systemBackground))
                    .ignoresSafeArea()
                    .animation(.easeInOut(duration: 0.4), value: viewModel.currentMode)
                
                VStack(spacing: 0) {
                    
                    // MARK: Header
                    FocusHeaderView(viewModel: viewModel)
                        .padding(.horizontal, 24)
                        .padding(.top, 16)
                    
                    Spacer()
                    
                    // MARK: Tarea actual (si hay una asignada)
                    if let task = viewModel.currentTask {
                        CurrentTaskBadge(taskTitle: task.title, isFocus: viewModel.currentMode == .focus)
                            .padding(.bottom, 20)
                    }
                    
                    // MARK: Timer display
                    TimerDisplayView(viewModel: viewModel)
                    
                    // MARK: Session label
                    if viewModel.currentMode == .focus {
                        Text(viewModel.sessionLabel)
                            .font(.system(size: 13))
                            .foregroundColor(Color(.systemGray3))
                            .padding(.top, 12)
                    }
                    
                    Spacer()
                    
                    // MARK: Controles
                    TimerControlsView(viewModel: viewModel)
                        .padding(.horizontal, 24)
                    
                    // MARK: Selector de modo
                    ModeSelectorView(viewModel: viewModel)
                        .padding(.horizontal, 24)
                        .padding(.top, 28)
                    
                    // MARK: Stats del día
                    DayStatsView(viewModel: viewModel)
                        .padding(.horizontal, 24)
                        .padding(.top, 32)
                        .padding(.bottom, 20)
                }
            }
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Header

private struct FocusHeaderView: View {
    @ObservedObject var viewModel: FocusTimerViewModel
    
    var body: some View {
        HStack {
            Text("FOCUS")
                .font(.system(size: 42, weight: .black))
                .foregroundColor(viewModel.currentMode == .focus ? .white : .primary)
            
            Spacer()
            
            // Settings del timer
            Button {
                // TimerSettingsView — futura feature
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 20))
                    .foregroundColor(viewModel.currentMode == .focus ? .white : .primary)
            }
        }
    }
}

// MARK: - Current Task Badge

private struct CurrentTaskBadge: View {
    let taskTitle: String
    let isFocus: Bool
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "circle.fill")
                .font(.system(size: 6))
            Text(taskTitle)
                .font(.system(size: 13, weight: .medium))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.12))
        .foregroundColor(isFocus ? .white : .primary)
        .cornerRadius(20)
    }
}

// MARK: - Timer Display

private struct TimerDisplayView: View {
    @ObservedObject var viewModel: FocusTimerViewModel
    
    // Color del texto según el modo
    private var textColor: Color {
        viewModel.currentMode == .focus ? .white : .primary
    }
    
    var body: some View {
        VStack(spacing: 16) {
            
            // Tiempo grande
            Text(viewModel.formattedTime)
                .font(.system(size: 80, weight: .black, design: .monospaced))
                .foregroundColor(textColor)
                .contentTransition(.numericText())  // Animación al cambiar el número
                .animation(.easeInOut(duration: 0.3), value: viewModel.secondsRemaining)
            
            // Barra de progreso
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.white.opacity(0.2))
                        .frame(height: 3)
                    
                    RoundedRectangle(cornerRadius: 3)
                        .fill(viewModel.currentMode == .focus ? Color.white : Color.black)
                        .frame(width: geo.size.width * viewModel.progress, height: 3)
                        .animation(.linear(duration: 1), value: viewModel.progress)
                }
            }
            .frame(height: 3)
            .padding(.horizontal, 40)
        }
    }
}

// MARK: - Controls

private struct TimerControlsView: View {
    @ObservedObject var viewModel: FocusTimerViewModel
    
    private var iconColor: Color {
        viewModel.currentMode == .focus ? .white : .primary
    }
    
    var body: some View {
        HStack(spacing: 32) {
            
            // Restart / Previous
            Button { viewModel.restart() } label: {
                Image(systemName: "backward.end.fill")
                    .font(.system(size: 24))
                    .foregroundColor(iconColor.opacity(0.6))
            }
            
            // Play / Pause — botón principal
            Button { viewModel.toggleTimer() } label: {
                ZStack {
                    Circle()
                        .fill(viewModel.currentMode == .focus ? Color.white : Color.black)
                        .frame(width: 72, height: 72)
                    
                    Image(systemName: viewModel.isRunning ? "pause.fill" : "play.fill")
                        .font(.system(size: 28))
                        .foregroundColor(viewModel.currentMode == .focus ? .black : .white)
                        // Offset sutil en el play para centrarlo visualmente
                        .offset(x: viewModel.isRunning ? 0 : 2)
                }
            }
            
            // Skip to next
            Button { viewModel.skipToNext() } label: {
                Image(systemName: "forward.end.fill")
                    .font(.system(size: 24))
                    .foregroundColor(iconColor.opacity(0.6))
            }
        }
    }
}

// MARK: - Mode Selector

private struct ModeSelectorView: View {
    @ObservedObject var viewModel: FocusTimerViewModel
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach([FocusMode.focus, .shortBreak, .longBreak], id: \.label) { mode in
                Button {
                    viewModel.switchMode(mode)
                } label: {
                    Text(mode.label)
                        .font(.system(size: 12, weight: .semibold))
                        .tracking(0.5)
                        .padding(.horizontal, 14)
                        .frame(height: 36)
                        .background(modeBackground(for: mode))
                        .foregroundColor(modeForeground(for: mode))
                        .cornerRadius(8)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    private func modeBackground(for mode: FocusMode) -> Color {
        guard viewModel.currentMode == mode else { return Color.white.opacity(0.1) }
        return viewModel.currentMode == .focus ? Color.white : Color.black
    }
    
    private func modeForeground(for mode: FocusMode) -> Color {
        guard viewModel.currentMode == mode else {
            return viewModel.currentMode == .focus ? Color.white.opacity(0.6) : Color.secondary
        }
        return viewModel.currentMode == .focus ? .black : .white
    }
}

// MARK: - Day Stats

private struct DayStatsView: View {
    @ObservedObject var viewModel: FocusTimerViewModel
    
    private var textColor: Color {
        viewModel.currentMode == .focus ? .white : .primary
    }
    
    private var subtextColor: Color {
        viewModel.currentMode == .focus ? Color(.systemGray3) : .secondary
    }
    
    var body: some View {
        HStack(spacing: 0) {
            StatCell(
                value: viewModel.todayFocusFormatted,
                label: "Today",
                textColor: textColor,
                subtextColor: subtextColor
            )
            
            Divider()
                .frame(height: 32)
                .background(Color.white.opacity(0.2))
                .padding(.horizontal, 24)
            
            StatCell(
                value: "\(viewModel.todaySessions)",
                label: "Sessions",
                textColor: textColor,
                subtextColor: subtextColor
            )
            
            Divider()
                .frame(height: 32)
                .background(Color.white.opacity(0.2))
                .padding(.horizontal, 24)
            
            StatCell(
                value: "\(viewModel.focusRate)%",
                label: "Focus rate",
                textColor: textColor,
                subtextColor: subtextColor
            )
        }
        .frame(maxWidth: .infinity)
    }
}

private struct StatCell: View {
    let value: String
    let label: String
    let textColor: Color
    let subtextColor: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 22, weight: .black))
                .foregroundColor(textColor)
            Text(label)
                .font(.caption)
                .foregroundColor(subtextColor)
        }
        .frame(maxWidth: .infinity)
    }
}
