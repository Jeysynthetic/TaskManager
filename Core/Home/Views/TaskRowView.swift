import SwiftUI

struct TaskRowView: View {
    let task: Task
    // Las iniciales de los colaboradores vienen del ViewModel
    // (el row no sabe cómo resolver IDs a usuarios)
    let collaboratorInitials: [String]
    let onToggleComplete: () -> Void
    
    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            
            // Ícono de categoría
            CategoryIconView(category: task.category, status: task.status)
            
            // Texto central
            VStack(alignment: .leading, spacing: 3) {
                Text(task.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(task.status == .completed ? .secondary : .primary)
                    .strikethrough(task.status == .completed)
                
                // Subtítulo: "10:00 AM — 2h · In progress"
                HStack(spacing: 4) {
                    Text(task.formattedTime)
                    Text("—")
                    Text(task.formattedDuration)
                    Text("·")
                    Text(task.status.label)
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Lado derecho: avatares + círculo de estado
            HStack(spacing: 8) {
                if !collaboratorInitials.isEmpty {
                    AvatarStackView(initials: collaboratorInitials, size: 26)
                }
                
                StatusCircleView(status: task.status, onTap: onToggleComplete)
            }
        }
        .padding(.vertical, 10)
        // Opacidad reducida para tareas pending (feedback visual sutil)
        .opacity(task.status == .pending ? 0.65 : 1.0)
    }
}

// MARK: - Subcomponentes privados del row

// Ícono cuadrado redondeado de la categoría
private struct CategoryIconView: View {
    let category: TaskCategory
    let status: TaskStatus
    
    // Color de fondo según categoría
    private var backgroundColor: Color {
        switch category {
        case .health:   return Color.green.opacity(0.12)
        case .work:     return Color.blue.opacity(0.10)
        case .learning: return Color.purple.opacity(0.10)
        case .shopping: return Color.orange.opacity(0.10)
        case .social:   return Color.pink.opacity(0.10)
        }
    }
    
    private var iconColor: Color {
        switch category {
        case .health:   return .green
        case .work:     return .blue
        case .learning: return .purple
        case .shopping: return .orange
        case .social:   return .pink
        }
    }
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(backgroundColor)
                .frame(width: 36, height: 36)
            
            Image(systemName: category.icon)
                .font(.system(size: 16))
                .foregroundColor(iconColor)
        }
    }
}

// Círculo de estado que el usuario puede tocar para completar
private struct StatusCircleView: View {
    let status: TaskStatus
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                Circle()
                    .strokeBorder(borderColor, lineWidth: 2)
                    .frame(width: 28, height: 28)
                
                // Relleno según estado
                if status == .completed {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 28, height: 28)
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                } else if status == .inProgress {
                    Circle()
                        .fill(Color.orange)
                        .frame(width: 18, height: 18)
                }
            }
        }
        .buttonStyle(.plain)
    }
    
    private var borderColor: Color {
        switch status {
        case .completed:  return .green
        case .inProgress: return .orange
        case .pending:    return Color(.systemGray3)
        }
    }
}
