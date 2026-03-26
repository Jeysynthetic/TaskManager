import Foundation
import Combine

@MainActor
class HomeViewModel: ObservableObject {
    
    // MARK: - Published (lo que la View observa)
    
    @Published var tasks: [Task] = []
    @Published var selectedDate: Date = Date()
    @Published var isLoading: Bool = false
    
    // MARK: - Computed properties (derivadas de tasks + selectedDate)
    
    // Días visibles en el strip de la semana (lunes a domingo de la semana actual)
    var weekDays: [Date] {
        let calendar = Calendar.current
        // Encuentra el lunes de la semana actual
        let startOfWeek = calendar.date(
            from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: selectedDate)
        ) ?? selectedDate
        
        return (0..<7).compactMap {
            calendar.date(byAdding: .day, value: $0, to: startOfWeek)
        }
    }
    
    // Tareas filtradas para el día seleccionado
    var tasksForSelectedDate: [Task] {
        let calendar = Calendar.current
        return tasks.filter {
            calendar.isDate($0.date, inSameDayAs: selectedDate)
        }
        // Ordenadas por hora
        .sorted { $0.date < $1.date }
    }
    
    // Contador de completadas / total para el día seleccionado
    var completedCount: Int {
        tasksForSelectedDate.filter { $0.status == .completed }.count
    }
    
    var totalCount: Int {
        tasksForSelectedDate.count
    }
    
    // Texto del contador: "3/5"
    var progressText: String {
        "\(completedCount)/\(totalCount)"
    }
    
    // MARK: - Init
    
    init() {
        loadTasks()
    }
    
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
        selectedDate = date
    }
    
    func toggleTaskCompletion(_ task: Task) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        let newStatus: TaskStatus = tasks[index].status == .completed ? .pending : .completed
        tasks[index].status = newStatus
        // Aquí después llamarás a TaskService.updateTask(...)
    }
    
    // MARK: - Helpers de fecha
    
    // Número del día para mostrar en el strip (ej: "23")
    func dayNumber(for date: Date) -> String {
        let calendar = Calendar.current
        return "\(calendar.component(.day, from: date))"
    }
    
    // Inicial del día de la semana (ej: "M", "T", "W")
    func dayLetter(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEEE" // Una sola letra
        return formatter.string(from: date).uppercased()
    }
    
    // Si una fecha tiene tareas (para mostrar el punto indicador)
    func hasTasksOn(_ date: Date) -> Bool {
        let calendar = Calendar.current
        return tasks.contains {
            calendar.isDate($0.date, inSameDayAs: date)
        }
    }
    
    // Si la fecha es hoy
    func isToday(_ date: Date) -> Bool {
        Calendar.current.isDateInToday(date)
    }
    
    // Si la fecha es la seleccionada
    func isSelected(_ date: Date) -> Bool {
        Calendar.current.isDate(date, inSameDayAs: selectedDate)
    }
    
    // Texto del header de la sección ("TODAY'S TASKS" o "FEB 23 TASKS")
    var sectionTitle: String {
        if Calendar.current.isDateInToday(selectedDate) {
            return "TODAY'S TASKS"
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return "\(formatter.string(from: selectedDate).uppercased())'S TASKS"
    }
    
    // Texto de la fecha completa bajo el strip (ej: "Today, February 23")
    var fullDateText: String {
        if Calendar.current.isDateInToday(selectedDate) {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMMM d"
            return "Today, \(formatter.string(from: selectedDate))"
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: selectedDate)
    }
}

extension HomeViewModel {
    func addTask(_ task: Task) {
        // Inserta la nueva tarea y selecciona su fecha automáticamente
        tasks.append(task)
        selectedDate = task.date
        // Aquí después: TaskService.createTask(task)
    }
}
