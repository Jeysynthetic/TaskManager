//
//  TaskDetailView.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 24/2/26.
//

import SwiftUI

struct TaskDetailView: View {
    
    // El ViewModel se crea aquí y posee el TimerService
    @StateObject private var viewModel: TaskDetailViewModel
    @Environment(\.dismiss) var dismiss
    
    // Estado local para el sheet de nuevo comentario/chat
    @State private var showChat = false
    @State private var showAddSubtask = false
    @State private var newSubtaskTitle = ""
    
    init(task: Task) {
        // StateObject con ViewModel inicializado con la tarea
        _viewModel = StateObject(wrappedValue: TaskDetailViewModel(task: task))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                
                // MARK: Back + Shared badge
                TopBarView(
                    isShared: viewModel.isShared,
                    onBack: { dismiss() }
                )
                .padding(.bottom, 16)
                
                // MARK: Header — Título, fecha, estado
                DetailHeaderView(viewModel: viewModel)
                    .padding(.bottom, 24)
                
                // MARK: Timer (solo si la tarea tiene tracking activo)
                if viewModel.task.isTrackingTime {
                    TimerSectionView(viewModel: viewModel)
                        .padding(.bottom, 32)
                }
                
                // MARK: Colaboradores (si es tarea compartida)
                if viewModel.isShared {
                    CollaboratorsSectionView(viewModel: viewModel)
                        .padding(.bottom, 28)
                }
                
                // MARK: Subtareas
                SubtasksSectionView(
                    viewModel: viewModel,
                    showAddSubtask: $showAddSubtask,
                    newSubtaskTitle: $newSubtaskTitle
                )
                .padding(.bottom, 32)
                
                // MARK: Activity (si es compartida)
                if viewModel.isShared {
                    ActivitySectionView(viewModel: viewModel)
                        .padding(.bottom, 32)
                }
                
                // MARK: Opciones
                OptionsSectionView(viewModel: viewModel)
                    .padding(.bottom, 100) // Espacio para el botón fijo de abajo
            }
            .padding(.horizontal, 20)
        }
        // MARK: Botón Mark Complete fijo al fondo
        .safeAreaInset(edge: .bottom) {
            BottomBarView(viewModel: viewModel, showChat: $showChat)
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showChat) {
            // ChatView(task: viewModel.task) — lo construimos en el módulo de Chat
            Text("Chat — Coming soon")
                .presentationDetents([.large])
        }
        .confirmationDialog(
            "Delete this task?",
            isPresented: $viewModel.showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                viewModel.deleteTask()
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This action cannot be undone.")
        }
    }
}

// MARK: - Top Bar

private struct TopBarView: View {
    let isShared: Bool
    let onBack: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onBack) {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.left")
                    Text("BACK")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .tracking(1.2)
                }
                .foregroundColor(.primary)
            }
            
            Spacer()
            
            // Badge "SHARED" cuando hay colaboradores
            if isShared {
                HStack(spacing: 5) {
                    Image(systemName: "person.2.fill")
                        .font(.caption)
                    Text("SHARED")
                        .font(.caption)
                        .fontWeight(.bold)
                        .tracking(1)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color(.systemGray5))
                .cornerRadius(20)
            }
        }
    }
}

// MARK: - Detail Header

private struct DetailHeaderView: View {
    @ObservedObject var viewModel: TaskDetailViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            
            // Título grande como en el diseño
            Text(viewModel.task.title.uppercased())
                .font(.system(size: 32, weight: .black))
                .tracking(-0.5)
                .lineLimit(3)
            
            // Fecha + duración
            Text("\(viewModel.headerDateText)  ·  \(viewModel.task.formattedDuration)")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            // Badge de estado
            HStack(spacing: 6) {
                Image(systemName: viewModel.statusIcon)
                    .font(.system(size: 14))
                Text(viewModel.statusLabel)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .foregroundColor(viewModel.statusColor)
        }
    }
}

// MARK: - Timer Section

private struct TimerSectionView: View {
    @ObservedObject var viewModel: TaskDetailViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.black)
                
                VStack(spacing: 20) {
                    // Label
                    Text("TIME ELAPSED")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .tracking(2)
                        .foregroundColor(Color(.systemGray3))
                    
                    // Tiempo en formato HH:MM:SS
                    // Observamos directamente el timerService para updates cada segundo
                    Text(viewModel.timerService.formattedTime)
                        .font(.system(size: 52, weight: .black, design: .monospaced))
                        .foregroundColor(.white)
                    
                    // Botones Pause/Resume y Reset
                    HStack(spacing: 12) {
                        Button {
                            viewModel.toggleTimer()
                        } label: {
                            Text(viewModel.timerService.isRunning ? "PAUSE" : "RESUME")
                                .font(.system(size: 13, weight: .bold))
                                .tracking(1.2)
                                .frame(width: 100, height: 36)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6)
                                        .stroke(Color.white, lineWidth: 1.5)
                                )
                                .foregroundColor(.white)
                        }
                        
                        Button {
                            viewModel.resetTimer()
                        } label: {
                            Text("RESET")
                                .font(.system(size: 13, weight: .bold))
                                .tracking(1.2)
                                .frame(width: 100, height: 36)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6)
                                        .stroke(Color(.systemGray3), lineWidth: 1.5)
                                )
                                .foregroundColor(Color(.systemGray3))
                        }
                    }
                }
                .padding(.vertical, 28)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Collaborators Section

private struct CollaboratorsSectionView: View {
    @ObservedObject var viewModel: TaskDetailViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("COLLABORATORS")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .tracking(1.5)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Button {
                    // InviteView — lo construimos en el módulo Team
                } label: {
                    Text("+ ADD")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                }
            }
            
            // Avatares de owner + colaboradores
            HStack(spacing: 12) {
                CollaboratorAvatarView(
                    initials: viewModel.initials(for: viewModel.task.ownerID),
                    role: "OWNER"
                )
                
                ForEach(viewModel.task.collaboratorIDs, id: \.self) { userID in
                    CollaboratorAvatarView(
                        initials: viewModel.initials(for: userID),
                        role: "EDITOR"
                    )
                }
            }
        }
    }
}

// Avatar con rol debajo (para la sección de colaboradores)
private struct CollaboratorAvatarView: View {
    let initials: String
    let role: String
    
    var body: some View {
        VStack(spacing: 4) {
            AvatarView(initials: initials, size: 44)
            Text(role)
                .font(.system(size: 9, weight: .bold))
                .tracking(0.8)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Subtasks Section

private struct SubtasksSectionView: View {
    @ObservedObject var viewModel: TaskDetailViewModel
    @Binding var showAddSubtask: Bool
    @Binding var newSubtaskTitle: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            
            // Header con contador y progress bar
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("SUBTASKS")
                        .font(.system(size: 22, weight: .black))
                    Spacer()
                    Text(viewModel.subtaskProgressText)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.secondary)
                }
                
                // Barra de progreso
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color(.systemGray5))
                            .frame(height: 4)
                        
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.black)
                            .frame(
                                width: geo.size.width * viewModel.subtaskProgress,
                                height: 4
                            )
                            .animation(.easeInOut(duration: 0.3), value: viewModel.subtaskProgress)
                    }
                }
                .frame(height: 4)
                .padding(.bottom, 4)
            }
            .padding(.bottom, 16)
            
            // Lista de subtareas
            if viewModel.task.subtasks.isEmpty {
                Text("No subtasks yet")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.bottom, 12)
            } else {
                VStack(spacing: 0) {
                    ForEach(viewModel.task.subtasks) { subtask in
                        SubtaskRowView(
                            subtask: subtask,
                            assigneeInitials: subtask.assignedToID.map {
                                viewModel.initials(for: $0)
                            },
                            onToggle: {
                                viewModel.toggleSubtask(subtask)
                            }
                        )
                        
                        if subtask.id != viewModel.task.subtasks.last?.id {
                            Divider().padding(.leading, 36)
                        }
                    }
                }
            }
            
            // Campo para agregar subtarea
            if showAddSubtask {
                HStack(spacing: 12) {
                    Circle()
                        .strokeBorder(Color(.systemGray3), lineWidth: 2)
                        .frame(width: 24, height: 24)
                    
                    TextField("Subtask name...", text: $newSubtaskTitle)
                        .font(.system(size: 15))
                        .onSubmit {
                            viewModel.addSubtask(title: newSubtaskTitle)
                            newSubtaskTitle = ""
                            showAddSubtask = false
                        }
                    
                    Button {
                        showAddSubtask = false
                        newSubtaskTitle = ""
                    } label: {
                        Image(systemName: "xmark")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 10)
            }
            
            // Botón + ADD SUBTASK
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showAddSubtask = true
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                    Text("ADD SUBTASK")
                        .font(.system(size: 13, weight: .semibold))
                        .tracking(0.8)
                }
                .foregroundColor(.primary)
                .padding(.top, 12)
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Activity Section

private struct ActivitySectionView: View {
    @ObservedObject var viewModel: TaskDetailViewModel
    
    // Mock de actividad — después vendrá de Firestore
    private let activities: [(icon: String, text: String, time: String)] = [
        ("person.fill", "Sarah started working on \"Review with team\"", "2 min ago"),
        ("checkmark.circle.fill", "You completed \"Prepare slides\"", "1 hour ago"),
        ("person.badge.plus", "You added Sarah as collaborator", "2 hours ago")
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("ACTIVITY")
                .font(.system(size: 22, weight: .black))
                .padding(.bottom, 4)
            
            ForEach(activities, id: \.text) { activity in
                HStack(alignment: .top, spacing: 12) {
                    // Ícono del actor
                    ZStack {
                        Circle()
                            .fill(Color(.systemGray5))
                            .frame(width: 30, height: 30)
                        Image(systemName: activity.icon)
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(activity.text)
                            .font(.subheadline)
                            .foregroundColor(.primary)
                        Text(activity.time)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }
}

// MARK: - Options Section

private struct OptionsSectionView: View {
    @ObservedObject var viewModel: TaskDetailViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("OPTIONS")
                .font(.system(size: 22, weight: .black))
                .padding(.bottom, 16)
            
            VStack(spacing: 0) {
                // Repeat
                OptionRow(
                    icon: "repeat",
                    title: "Repeat",
                    value: viewModel.task.repeatRule ?? "Never"
                ) { }
                
                Divider().padding(.leading, 44)
                
                // Reminder
                OptionRow(
                    icon: "bell",
                    title: "Reminder",
                    value: viewModel.task.reminder != nil ? "15 min before" : "None"
                ) { }
                
                Divider().padding(.leading, 44)
                
                // Auto-complete toggle
                HStack {
                    Image(systemName: "sparkles")
                        .frame(width: 24)
                        .foregroundColor(.secondary)
                    
                    Text("Auto-complete")
                        .font(.system(size: 16))
                    
                    Spacer()
                    
                    Toggle("", isOn: Binding(
                        get: { viewModel.task.autoComplete },
                        set: { viewModel.task.autoComplete = $0 }
                    ))
                    .labelsHidden()
                    .tint(.black)
                }
                .padding(.vertical, 14)
            }
        }
    }
}

// Fila genérica de opción con chevron
private struct OptionRow: View {
    let icon: String
    let title: String
    let value: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .frame(width: 24)
                    .foregroundColor(.secondary)
                
                Text(title)
                    .font(.system(size: 16))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Text(value)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Bottom Bar (Mark Complete + Chat/Delete)

private struct BottomBarView: View {
    @ObservedObject var viewModel: TaskDetailViewModel
    @Binding var showChat: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            // Mark Complete (o "Completed" si ya está hecha)
            Button {
                if viewModel.task.status != .completed {
                    viewModel.markComplete()
                }
            } label: {
                HStack(spacing: 8) {
                    if viewModel.isMarkingComplete {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Text(viewModel.task.status == .completed ? "COMPLETED ✓" : "MARK COMPLETE")
                            .font(.system(size: 14, weight: .bold))
                            .tracking(0.8)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(viewModel.task.status == .completed ? Color.green : Color.black)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(viewModel.task.status == .completed)
            
            // Botón de chat (si es compartida) o delete
            if viewModel.isShared {
                Button {
                    showChat = true
                } label: {
                    Image(systemName: "bubble.left")
                        .font(.system(size: 18))
                        .foregroundColor(.primary)
                        .frame(width: 52, height: 52)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                }
            } else {
                Button {
                    viewModel.showDeleteConfirmation = true
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 18))
                        .foregroundColor(.red)
                        .frame(width: 52, height: 52)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            Color(.systemBackground)
                .shadow(color: .black.opacity(0.06), radius: 12, y: -4)
        )
    }
}
