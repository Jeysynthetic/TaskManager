import Foundation

// MARK: - Enums auxiliares

enum TaskStatus: String, Codable {
    case pending    = "pending"
    case inProgress = "inProgress"
    case completed  = "completed"
    
    // Texto legible para mostrar en UI
    var label: String {
        switch self {
        case .pending:    return "Pending"
        case .inProgress: return "In progress"
        case .completed:  return "Completed"
        }
    }
}

enum TaskPriority: String, Codable {
    case low    = "low"
    case medium = "medium"
    case high   = "high"
}

enum TaskCategory: String, Codable, CaseIterable {
    case work     = "Work"
    case health   = "Health"
    case learning = "Learning"
    case shopping = "Shopping"
    case social   = "Social"
    
    // Icono SF Symbol correspondiente a cada categoría
    var icon: String {
        switch self {
        case .work:     return "briefcase"
        case .health:   return "heart"
        case .learning: return "graduationcap"
        case .shopping: return "cart"
        case .social:   return "person.2"
        }
    }
}

// MARK: - Subtask Model

struct Subtask: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var status: TaskStatus
    var assignedToID: String?       // ID del usuario asignado (opcional)
    var durationMinutes: Int        // Duración estimada en minutos
    
    // Initializer con valores por defecto para facilitar la creación
    init(
        id: UUID = UUID(),
        title: String,
        status: TaskStatus = .pending,
        assignedToID: String? = nil,
        durationMinutes: Int = 30
    ) {
        self.id = id
        self.title = title
        self.status = status
        self.assignedToID = assignedToID
        self.durationMinutes = durationMinutes
    }
}

// MARK: - Task Model

struct Task: Identifiable, Codable, Hashable{
    let id: UUID
    var title: String
    var description: String
    var category: TaskCategory
    var date: Date
    var durationMinutes: Int
    var priority: TaskPriority
    var status: TaskStatus
    
    var ownerID: String
    var collaboratorIDs: [String]   // Solo IDs — los objetos User se resuelven en el ViewModel
    
    var subtasks: [Subtask]
    
    // Opcionales — pueden no estar configurados
    var reminder: Date?
    var repeatRule: String?
    var isTrackingTime: Bool
    var trackedSeconds: Int         // Tiempo acumulado del timer
    var autoComplete: Bool
    
    // MARK: - Computed properties (derivadas, no almacenadas)
    
    // Porcentaje de subtareas completadas (0.0 a 1.0)
    var completionProgress: Double {
        guard !subtasks.isEmpty else { return status == .completed ? 1.0 : 0.0 }
        let completedCount = subtasks.filter { $0.status == .completed }.count
        return Double(completedCount) / Double(subtasks.count)
    }
    
    // Texto formateado de la hora (ej: "10:00 AM")
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }
    
    // Texto legible de duración (ej: "45 min" o "2h")
    var formattedDuration: String {
        if durationMinutes < 60 {
            return "\(durationMinutes) min"
        } else {
            let hours = durationMinutes / 60
            let minutes = durationMinutes % 60
            return minutes > 0 ? "\(hours)h \(minutes)min" : "\(hours)h"
        }
    }
    
    // MARK: - Initializer
    
    init(
        id: UUID = UUID(),
        title: String,
        description: String = "",
        category: TaskCategory = .work,
        date: Date = Date(),
        durationMinutes: Int = 30,
        priority: TaskPriority = .medium,
        status: TaskStatus = .pending,
        ownerID: String,
        collaboratorIDs: [String] = [],
        subtasks: [Subtask] = [],
        reminder: Date? = nil,
        repeatRule: String? = nil,
        isTrackingTime: Bool = false,
        trackedSeconds: Int = 0,
        autoComplete: Bool = false
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.category = category
        self.date = date
        self.durationMinutes = durationMinutes
        self.priority = priority
        self.status = status
        self.ownerID = ownerID
        self.collaboratorIDs = collaboratorIDs
        self.subtasks = subtasks
        self.reminder = reminder
        self.repeatRule = repeatRule
        self.isTrackingTime = isTrackingTime
        self.trackedSeconds = trackedSeconds
        self.autoComplete = autoComplete
    }
}

// MARK: - Mock Data (para desarrollo sin Firebase)

extension Task {
    static let mockTasks: [Task] = [
        Task(
            title: "Morning workout",
            description: "Daily exercise routine",
            category: .health,
            date: Calendar.current.date(bySettingHour: 6, minute: 30, second: 0, of: Date())!,
            durationMinutes: 45,
            priority: .medium,
            status: .completed,
            ownerID: "user_1",
            collaboratorIDs: ["user_2"]
        ),
        Task(
            title: "Project presentation",
            description: "Q1 results presentation for stakeholders",
            category: .work,
            date: Calendar.current.date(bySettingHour: 10, minute: 0, second: 0, of: Date())!,
            durationMinutes: 120,
            priority: .high,
            status: .inProgress,
            ownerID: "user_1",
            collaboratorIDs: ["user_2", "user_3"],
            subtasks: [
                Subtask(title: "Prepare slides", status: .completed, assignedToID: "user_2", durationMinutes: 45),
                Subtask(title: "Review with team", status: .inProgress, assignedToID: "user_3", durationMinutes: 30),
                Subtask(title: "Final rehearsal", status: .pending, durationMinutes: 45)
            ],
            isTrackingTime: true,
            trackedSeconds: 5025
        ),
        Task(
            title: "Team meeting",
            description: "Weekly sync with the team",
            category: .work,
            date: Calendar.current.date(bySettingHour: 14, minute: 0, second: 0, of: Date())!,
            durationMinutes: 60,
            priority: .medium,
            status: .pending,
            ownerID: "user_1",
            collaboratorIDs: ["user_2", "user_3", "user_4"],
            subtasks: [
                Subtask(title: "Prepare agenda", status: .pending, durationMinutes: 15),
                Subtask(title: "Send invites", status: .completed, durationMinutes: 5),
                Subtask(title: "Write notes", status: .pending, durationMinutes: 20)
            ]
        ),
        Task(
            title: "Review documents",
            description: "Review and sign contracts",
            category: .work,
            date: Calendar.current.date(bySettingHour: 16, minute: 30, second: 0, of: Date())!,
            durationMinutes: 30,
            priority: .low,
            status: .pending,
            ownerID: "user_1",
            collaboratorIDs: ["user_3"]
        )
    ]
}
