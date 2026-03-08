//
//  SubtaskRowView.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 24/2/26.
//

import SwiftUI

struct SubtaskRowView: View {
    let subtask: Subtask
    let assigneeInitials: String?     // Iniciales del usuario asignado
    let onToggle: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            
            // Círculo de estado (tappable)
            Button(action: onToggle) {
                ZStack {
                    Circle()
                        .strokeBorder(borderColor, lineWidth: 2)
                        .frame(width: 24, height: 24)
                    
                    if subtask.status == .completed {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 24, height: 24)
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    } else if subtask.status == .inProgress {
                        Circle()
                            .fill(Color.orange)
                            .frame(width: 14, height: 14)
                    }
                }
            }
            .buttonStyle(.plain)
            
            // Texto de la subtarea
            VStack(alignment: .leading, spacing: 2) {
                Text(subtask.title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(subtask.status == .completed ? .secondary : .primary)
                    .strikethrough(subtask.status == .completed)
                
                // Duración y estado en subtítulo
                HStack(spacing: 4) {
                    Text("\(subtask.durationMinutes) min")
                    Text("·")
                    Text(subtask.status.label)
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Avatar del asignado (si existe)
            if let initials = assigneeInitials {
                AvatarView(initials: initials, size: 28)
            } else {
                // Sin asignar — círculo vacío con ícono de persona
                ZStack {
                    Circle()
                        .fill(Color(.systemGray5))
                        .frame(width: 28, height: 28)
                    Image(systemName: "person")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 8)
        // Opacidad para pending (sutil feedback visual)
        .opacity(subtask.status == .pending ? 0.7 : 1.0)
    }
    
    private var borderColor: Color {
        switch subtask.status {
        case .completed:  return .green
        case .inProgress: return .orange
        case .pending:    return Color(.systemGray3)
        }
    }
}
