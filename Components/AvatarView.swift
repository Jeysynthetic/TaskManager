import SwiftUI

// Vista reutilizable del avatar circular con iniciales
// Se usa en TaskRow, TaskDetail, Team, etc.
struct AvatarView: View {
    let initials: String
    var size: CGFloat = 32
    var backgroundColor: Color = .black
    var foregroundColor: Color = .white
    var fontSize: CGFloat? = nil          // nil = calcula automático según size
    
    private var computedFontSize: CGFloat {
        fontSize ?? (size * 0.38)
    }
    
    var body: some View {
        ZStack {
            Circle()
                .fill(backgroundColor)
                .frame(width: size, height: size)
            
            Text(initials)
                .font(.system(size: computedFontSize, weight: .semibold))
                .foregroundColor(foregroundColor)
        }
    }
}

// Grupo de avatares apilados horizontalmente (como en los task rows)
// Muestra hasta maxVisible avatares y luego "+N" si hay más
struct AvatarStackView: View {
    let initials: [String]          // Lista de iniciales de los colaboradores
    var maxVisible: Int = 3
    var size: CGFloat = 28
    var overlap: CGFloat = 10       // Cuántos puntos se superponen
    
    private var visibleInitials: [String] {
        Array(initials.prefix(maxVisible))
    }
    
    private var extraCount: Int {
        max(0, initials.count - maxVisible)
    }
    
    // Colores asignados por posición para diferenciar avatares
    private let colors: [Color] = [.black, Color(.systemGray), Color(.systemGray2)]
    
    var body: some View {
        HStack(spacing: -(overlap)) {
            ForEach(Array(visibleInitials.enumerated()), id: \.offset) { index, initial in
                AvatarView(
                    initials: initial,
                    size: size,
                    backgroundColor: colors[index % colors.count]
                )
                // El borde blanco entre avatares apilados
                .overlay(
                    Circle()
                        .stroke(Color(.systemBackground), lineWidth: 2)
                )
            }
            
            // Badge "+N" cuando hay más colaboradores de los visibles
            if extraCount > 0 {
                ZStack {
                    Circle()
                        .fill(Color(.systemGray5))
                        .frame(width: size, height: size)
                        .overlay(Circle().stroke(Color(.systemBackground), lineWidth: 2))
                    
                    Text("+\(extraCount)")
                        .font(.system(size: size * 0.32, weight: .semibold))
                        .foregroundColor(.secondary)
                }
            }
        }
    }
}
