import SwiftUI

struct HomeView: View {
    
    @StateObject private var viewModel = HomeViewModel()
    // Cuando el usuario toca una tarea, guardamos cuál para abrir el detalle
    @State private var selectedTask: Task? = nil
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                
                // MARK: Header fijo
                HeaderView(viewModel: viewModel)
                
                // MARK: Contenido scrollable
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        
                        // Strip de días de la semana
                        WeekStripView(viewModel: viewModel)
                            .padding(.horizontal, 20)
                            .padding(.top, 8)
                            .padding(.bottom, 24)
                        
                        // Sección de tareas del día
                        TasksSectionView(
                            viewModel: viewModel,
                            selectedTask: $selectedTask
                        )
                    }
                }
                
                // MARK: Botón Add Task fijo al fondo
                AddTaskButton {
                    // Aquí abriremos el sheet de nueva tarea más adelante
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                
            }
            // Navegación al detalle cuando se selecciona una tarea
            .navigationDestination(item: $selectedTask) { task in
                // TaskDetailView(task: task) — lo construimos en el siguiente módulo
                TaskDetailView(task: task)
            }
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Header

private struct HeaderView: View {
    @ObservedObject var viewModel: HomeViewModel
    
    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text("TASKS")
                    .font(.system(size: 42, weight: .black))
                    .tracking(-0.5)
                
                Text(viewModel.fullDateText)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Campana de notificaciones
            Button {
                // NotificationsView — lo construimos después
            } label: {
                Image(systemName: "bell")
                    .font(.system(size: 20))
                    .foregroundColor(.primary)
            }
            .padding(.top, 8)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }
}

// MARK: - Week Strip

private struct WeekStripView: View {
    @ObservedObject var viewModel: HomeViewModel
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(viewModel.weekDays, id: \.self) { date in
                DayCell(
                    dayLetter: viewModel.dayLetter(for: date),
                    dayNumber: viewModel.dayNumber(for: date),
                    isSelected: viewModel.isSelected(date),
                    isToday: viewModel.isToday(date),
                    hasTasks: viewModel.hasTasksOn(date)
                ) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        viewModel.selectDate(date)
                    }
                }
                
                if date != viewModel.weekDays.last {
                    Spacer()
                }
            }
        }
    }
}

// Celda individual de un día en el strip
private struct DayCell: View {
    let dayLetter: String
    let dayNumber: String
    let isSelected: Bool
    let isToday: Bool
    let hasTasks: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                // Número del día dentro del cuadrado
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isSelected ? Color.black : Color.clear)
                        .frame(width: 36, height: 36)
                    
                    Text(dayNumber)
                        .font(.system(size: 15, weight: isSelected ? .bold : .regular))
                        .foregroundColor(isSelected ? .white : .primary)
                }
                
                // Letra del día
                Text(dayLetter)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(isSelected ? .primary : .secondary)
                
                // Punto indicador de que ese día tiene tareas
                Circle()
                    .fill(hasTasks ? Color.black : Color.clear)
                    .frame(width: 4, height: 4)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Tasks Section

private struct TasksSectionView: View {
    @ObservedObject var viewModel: HomeViewModel
    @Binding var selectedTask: Task?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            
            // Header de la sección con contador
            HStack {
                Text(viewModel.sectionTitle)
                    .font(.system(size: 22, weight: .black))
                    .tracking(-0.3)
                
                Spacer()
                
                Text(viewModel.progressText)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
            
            // Lista de tareas
            if viewModel.isLoading {
                LoadingTasksView()
            } else if viewModel.tasksForSelectedDate.isEmpty {
                EmptyTasksView()
            } else {
                LazyVStack(spacing: 0) {
                    ForEach(viewModel.tasksForSelectedDate) { task in
                        VStack(spacing: 0) {
                            TaskRowView(
                                task: task,
                                collaboratorInitials: resolveInitials(for: task),
                                onToggleComplete: {
                                    viewModel.toggleTaskCompletion(task)
                                }
                            )
                            .padding(.horizontal, 20)
                            .contentShape(Rectangle()) // Toda la fila es tappable
                            .onTapGesture {
                                selectedTask = task
                            }
                            
                            // Separador entre filas (excepto el último)
                            if task.id != viewModel.tasksForSelectedDate.last?.id {
                                Divider()
                                    .padding(.leading, 70) // Alineado con el texto, no el ícono
                            }
                        }
                    }
                }
            }
        }
    }
    
    // Resuelve las iniciales de los colaboradores a partir de sus IDs
    // Por ahora usa datos mock — después consultará un UserService
    private func resolveInitials(for task: Task) -> [String] {
        let mockInitials: [String: String] = [
            "user_1": "JD",
            "user_2": "SM",
            "user_3": "MJ",
            "user_4": "AL"
        ]
        return ([task.ownerID] + task.collaboratorIDs)
            .compactMap { mockInitials[$0] }
    }
}

// MARK: - Empty & Loading states

private struct EmptyTasksView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.circle")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            Text("No tasks for this day")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text("Tap + ADD TASK to get started")
                .font(.subheadline)
                .foregroundColor(Color(.systemGray3))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }
}

private struct LoadingTasksView: View {
    var body: some View {
        VStack(spacing: 16) {
            ForEach(0..<4, id: \.self) { _ in
                HStack(spacing: 14) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(.systemGray5))
                        .frame(width: 36, height: 36)
                    
                    VStack(alignment: .leading, spacing: 6) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(.systemGray5))
                            .frame(width: 140, height: 14)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(.systemGray6))
                            .frame(width: 100, height: 11)
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                .redacted(reason: .placeholder) // Efecto shimmer nativo de SwiftUI
            }
        }
        .padding(.top, 8)
    }
}

// MARK: - Add Task Button

private struct AddTaskButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .bold))
                Text("ADD TASK")
                    .font(.system(size: 15, weight: .bold))
                    .tracking(1.2)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(Color.black)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
    }
}

// MARK: - Tab Bar

// La Tab Bar principal que contiene Home, Calendar, Timer y Profile
struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house")
                }
                .tag(0)
            
            // Placeholder hasta construir cada módulo
            Text("Calendar")
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
                }
                .tag(1)
            
            Text("Timer")
                .tabItem {
                    Label("Timer", systemImage: "timer")
                }
                .tag(2)
            
            Text("Profile")
                .tabItem {
                    Label("Profile", systemImage: "person")
                }
                .tag(3)
        }
        .accentColor(.black) // Color del tab seleccionado
    }
}


#Preview {
    ContentView()
}
