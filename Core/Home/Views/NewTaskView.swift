//
//  NewTaskView.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 8/3/26.
//

import SwiftUI
import Combine
import Foundation

struct NewTaskView: View {
    
    @StateObject private var viewModel = NewTaskViewModel()
    @Environment(\.dismiss) var dismiss
    
    // Callback para notificar al HomeViewModel que se creó una tarea
    let onTaskCreated: (Task) -> Void
    
    // Estado local para sheets de opciones
    @State private var showRepeatPicker = false
    @State private var showReminderPicker = false
    @FocusState private var focusedField: Field?
    
    enum Field { case title, description }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    
                    // MARK: Título de pantalla
                    Text("NEW TASK")
                        .font(.system(size: 42, weight: .black))
                        .tracking(-0.5)
                        .padding(.top, 8)
                    
                    // MARK: Nombre de la tarea
                    TaskNameSection(viewModel: viewModel, focusedField: $focusedField)
                    
                    // MARK: Descripción
                    DescriptionSection(viewModel: viewModel, focusedField: $focusedField)
                    
                    // MARK: Fecha y Hora
                    DateTimeSection(viewModel: viewModel)
                    
                    // MARK: Duración
                    DurationSection(viewModel: viewModel)
                    
                    // MARK: Prioridad
                    PrioritySection(viewModel: viewModel)
                    
                    // MARK: Categoría
                    CategorySection(viewModel: viewModel)
                    
                    // MARK: Settings
                    SettingsSection(
                        viewModel: viewModel,
                        showReminderPicker: $showReminderPicker,
                        showRepeatPicker: $showRepeatPicker
                    )
                    
                    // Error si existe
                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                    
                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 20)
            }
            .toolbar {
                // Cancel — izquierda
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("CANCEL") {
                        dismiss()
                    }
                    .font(.system(size: 13, weight: .semibold))
                    .tracking(1)
                    .foregroundColor(.primary)
                }
                
                // Save — derecha
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        _Concurrency.Task {
                            // "user_1" es el ID del usuario actual — después vendrá de AuthViewModel
                            if let task = await viewModel.save(ownerID: "user_1") {
                                onTaskCreated(task)
                                dismiss()
                            }
                        }
                    } label: {
                        Group {
                            if viewModel.isSaving {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle())
                                    .scaleEffect(0.8)
                            } else {
                                Text("SAVE")
                                    .font(.system(size: 13, weight: .bold))
                                    .tracking(1)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(viewModel.isFormValid ? Color.black : Color(.systemGray4))
                                    .foregroundColor(.white)
                                    .cornerRadius(8)
                            }
                        }
                    }
                    .disabled(!viewModel.isFormValid || viewModel.isSaving)
                }
            }
            // Sheet de repeat
            .sheet(isPresented: $showRepeatPicker) {
                PickerSheet(
                    title: "Repeat",
                    options: viewModel.repeatOptions,
                    selected: viewModel.repeatRule ?? "Never"
                ) { selected in
                    viewModel.repeatRule = selected == "Never" ? nil : selected
                }
            }
            // Sheet de reminder
            .sheet(isPresented: $showReminderPicker) {
                ReminderSheet(viewModel: viewModel)
            }
            // Sheet de duración custom
            .sheet(isPresented: $viewModel.showDurationPicker) {
                CustomDurationSheet(viewModel: viewModel)
            }
        }
        // Cierra el teclado al tocar fuera
        .onTapGesture {
            focusedField = nil
        }
    }
}

// MARK: - Secciones del formulario

// Nombre de la tarea
private struct TaskNameSection: View {
    @ObservedObject var viewModel: NewTaskViewModel
    var focusedField: FocusState<NewTaskView.Field?>.Binding
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel("TASK NAME")
            
            TextField("Enter task name...", text: $viewModel.title)
                .font(.system(size: 16))
                .focused(focusedField, equals: .title)
                .padding(14)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                // Borde rojo si está vacío y el usuario tocó save
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(
                            viewModel.errorMessage != nil && viewModel.title.isEmpty
                                ? Color.red.opacity(0.6) : Color.clear,
                            lineWidth: 1.5
                        )
                )
        }
    }
}

// Descripción
private struct DescriptionSection: View {
    @ObservedObject var viewModel: NewTaskViewModel
    var focusedField: FocusState<NewTaskView.Field?>.Binding
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel("DESCRIPTION")
            
            ZStack(alignment: .topLeading) {
                // Placeholder manual porque TextEditor no lo tiene nativo
                if viewModel.description.isEmpty {
                    Text("Add description...")
                        .font(.system(size: 16))
                        .foregroundColor(Color(.placeholderText))
                        .padding(.horizontal, 14)
                        .padding(.top, 14)
                }
                
                TextEditor(text: $viewModel.description)
                    .font(.system(size: 16))
                    .focused(focusedField, equals: .description)
                    .frame(minHeight: 90)
                    .padding(10)
                    .scrollContentBackground(.hidden)
            }
            .background(Color(.systemGray6))
            .cornerRadius(10)
        }
    }
}

// Fecha y Hora
private struct DateTimeSection: View {
    @ObservedObject var viewModel: NewTaskViewModel
    
    var body: some View {
        HStack(spacing: 12) {
            // Fecha
            VStack(alignment: .leading, spacing: 8) {
                SectionLabel("DATE")
                
                DatePicker(
                    "",
                    selection: $viewModel.selectedDate,
                    displayedComponents: .date
                )
                .labelsHidden()
                .datePickerStyle(.compact)
                .padding(12)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                // Estira para ocupar el ancho disponible
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            // Hora
            VStack(alignment: .leading, spacing: 8) {
                SectionLabel("TIME")
                
                DatePicker(
                    "",
                    selection: $viewModel.selectedTime,
                    displayedComponents: .hourAndMinute
                )
                .labelsHidden()
                .datePickerStyle(.compact)
                .padding(12)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

// Duración
private struct DurationSection: View {
    @ObservedObject var viewModel: NewTaskViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel("DURATION")
            
            HStack(spacing: 8) {
                ForEach(viewModel.durationOptions, id: \.minutes) { option in
                    Button {
                        if option.minutes == -1 {
                            // Abre el custom picker
                            viewModel.showDurationPicker = true
                        } else {
                            viewModel.durationMinutes = option.minutes
                        }
                    } label: {
                        // Si es CUSTOM y está seleccionado, muestra la duración real
                        let isSelected = viewModel.durationMinutes == option.minutes
                        let label = (option.minutes == -1 && isSelected)
                            ? viewModel.durationLabel
                            : option.label
                        
                        Text(label)
                            .font(.system(size: 13, weight: .semibold))
                            .tracking(0.5)
                            .frame(maxWidth: .infinity)
                            .frame(height: 40)
                            .background(isSelected ? Color.black : Color(.systemGray6))
                            .foregroundColor(isSelected ? .white : .primary)
                            .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

// Prioridad
private struct PrioritySection: View {
    @ObservedObject var viewModel: NewTaskViewModel
    
    let options: [(label: String, value: TaskPriority)] = [
        ("LOW", .low),
        ("MEDIUM", .medium),
        ("HIGH", .high)
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel("PRIORITY")
            
            HStack(spacing: 8) {
                ForEach(options, id: \.label) { option in
                    Button {
                        viewModel.priority = option.value
                    } label: {
                        Text(option.label)
                            .font(.system(size: 13, weight: .semibold))
                            .tracking(0.5)
                            .frame(maxWidth: .infinity)
                            .frame(height: 40)
                            .background(viewModel.priority == option.value ? Color.black : Color(.systemGray6))
                            .foregroundColor(viewModel.priority == option.value ? .white : .primary)
                            .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

// Categoría
private struct CategorySection: View {
    @ObservedObject var viewModel: NewTaskViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel("CATEGORY")
            
            // ScrollView horizontal para las categorías
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(TaskCategory.allCases, id: \.self) { category in
                        Button {
                            viewModel.category = category
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: category.icon)
                                    .font(.system(size: 13))
                                Text(category.rawValue)
                                    .font(.system(size: 13, weight: .semibold))
                            }
                            .padding(.horizontal, 14)
                            .frame(height: 38)
                            .background(viewModel.category == category ? Color.black : Color(.systemGray6))
                            .foregroundColor(viewModel.category == category ? .white : .primary)
                            .cornerRadius(8)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

// Settings
private struct SettingsSection: View {
    @ObservedObject var viewModel: NewTaskViewModel
    @Binding var showReminderPicker: Bool
    @Binding var showRepeatPicker: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionLabel("SETTINGS")
                .padding(.bottom, 12)
            
            VStack(spacing: 0) {
                // Reminder
                Button {
                    showReminderPicker = true
                } label: {
                    SettingRow(
                        icon: "bell",
                        title: "Reminder",
                        value: viewModel.reminderLabel
                    )
                }
                .buttonStyle(.plain)
                
                Divider().padding(.leading, 44)
                
                // Repeat
                Button {
                    showRepeatPicker = true
                } label: {
                    SettingRow(
                        icon: "repeat",
                        title: "Repeat",
                        value: viewModel.repeatLabel
                    )
                }
                .buttonStyle(.plain)
                
                Divider().padding(.leading, 44)
                
                // Track time toggle
                HStack {
                    Image(systemName: "timer")
                        .frame(width: 24)
                        .foregroundColor(.secondary)
                    Text("Track time")
                        .font(.system(size: 16))
                    Spacer()
                    Toggle("", isOn: $viewModel.trackTime)
                        .labelsHidden()
                        .tint(.black)
                }
                .padding(.vertical, 14)
                
                Divider().padding(.leading, 44)
                
                // Auto-complete toggle
                HStack {
                    Image(systemName: "sparkles")
                        .frame(width: 24)
                        .foregroundColor(.secondary)
                    Text("Auto-complete")
                        .font(.system(size: 16))
                    Spacer()
                    Toggle("", isOn: $viewModel.autoComplete)
                        .labelsHidden()
                        .tint(.black)
                }
                .padding(.vertical, 14)
            }
        }
    }
}

// MARK: - Componentes auxiliares

// Label de sección con estilo consistente
private struct SectionLabel: View {
    let text: String
    init(_ text: String) { self.text = text }
    
    var body: some View {
        Text(text)
            .font(.caption)
            .fontWeight(.semibold)
            .tracking(1.5)
            .foregroundColor(.secondary)
    }
}

// Fila de setting genérica
private struct SettingRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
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
}

// MARK: - Sheets de opciones

// Sheet genérico para elegir de una lista (Repeat)
private struct PickerSheet: View {
    let title: String
    let options: [String]
    let selected: String
    let onSelect: (String) -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            List(options, id: \.self) { option in
                Button {
                    onSelect(option)
                    dismiss()
                } label: {
                    HStack {
                        Text(option)
                            .foregroundColor(.primary)
                        Spacer()
                        if option == selected {
                            Image(systemName: "checkmark")
                                .foregroundColor(.primary)
                                .fontWeight(.semibold)
                        }
                    }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// Sheet de Reminder con toggle on/off
private struct ReminderSheet: View {
    @ObservedObject var viewModel: NewTaskViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Toggle("Enable Reminder", isOn: $viewModel.reminderEnabled)
                        .tint(.black)
                }
                
                if viewModel.reminderEnabled {
                    Section("WHEN") {
                        ForEach(viewModel.reminderOptions, id: \.minutes) { option in
                            Button {
                                viewModel.reminderMinutes = option.minutes
                            } label: {
                                HStack {
                                    Text(option.label)
                                        .foregroundColor(.primary)
                                    Spacer()
                                    if viewModel.reminderMinutes == option.minutes {
                                        Image(systemName: "checkmark")
                                            .foregroundColor(.primary)
                                            .fontWeight(.semibold)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// Sheet de duración personalizada con Stepper
private struct CustomDurationSheet: View {
    @ObservedObject var viewModel: NewTaskViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                
                // Display de la duración
                VStack(spacing: 4) {
                    Text(formattedDuration)
                        .font(.system(size: 52, weight: .black, design: .monospaced))
                    Text("duration")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 20)
                
                // Stepper de minutos (incrementos de 5)
                Stepper(
                    "Minutes: \(viewModel.customDurationMinutes)",
                    value: $viewModel.customDurationMinutes,
                    in: 5...480,     // 5 min a 8 horas
                    step: 5
                )
                .padding(.horizontal, 20)
                
                // Botón confirmar
                Button {
                    viewModel.durationMinutes = -1  // Marca como custom
                    dismiss()
                } label: {
                    Text("CONFIRM")
                        .font(.system(size: 15, weight: .bold))
                        .tracking(1)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color.black)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 20)
                
                Spacer()
            }
            .navigationTitle("Custom Duration")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }
    
    private var formattedDuration: String {
        let h = viewModel.customDurationMinutes / 60
        let m = viewModel.customDurationMinutes % 60
        if h > 0 && m > 0 { return "\(h)h \(m)m" }
        if h > 0 { return "\(h)h" }
        return "\(m)m"
    }
}
