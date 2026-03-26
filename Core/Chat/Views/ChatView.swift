//
//  ChatView.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 24/2/26.
//

import SwiftUI

struct ChatView: View {
    
    @StateObject private var viewModel: ChatViewModel
    @Environment(\.dismiss) var dismiss
    @FocusState private var isInputFocused: Bool
    
    // Para hacer scroll automático al último mensaje
    @State private var scrollProxy: ScrollViewProxy? = nil
    
    init(task: Task) {
        _viewModel = StateObject(wrappedValue: ChatViewModel(task: task))
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                
                // MARK: Header
                ChatHeaderView(task: viewModel.task, onBack: { dismiss() })
                
                Divider()
                
                // MARK: Mensajes
                if viewModel.isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else if viewModel.messages.isEmpty {
                    EmptyChatView(taskTitle: viewModel.task.title)
                } else {
                    // ScrollView con ID en el último mensaje para auto-scroll
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 0) {
                                ForEach(viewModel.messageGroups) { group in
                                    
                                    // Separador de fecha
                                    DateSeparatorView(label: group.label)
                                    
                                    // Mensajes del grupo
                                    ForEach(group.messages) { message in
                                        MessageBubbleView(message: message)
                                            .id(message.id)
                                    }
                                }
                            }
                            .padding(.vertical, 16)
                        }
                        .onAppear {
                            scrollProxy = proxy
                            scrollToBottom(proxy: proxy, animated: false)
                        }
                        // Scroll al recibir nuevo mensaje
                        .onChange(of: viewModel.messages.count) {
                            scrollToBottom(proxy: proxy, animated: true)
                        }
                        // Scroll cuando aparece el teclado
                        .onChange(of: isInputFocused) {
                            if isInputFocused {
                                scrollToBottom(proxy: proxy, animated: true)
                            }
                        }
                    }
                }
                
                // MARK: Input field fijo al fondo
                MessageInputView(
                    text: $viewModel.messageText,
                    isFocused: $isInputFocused,
                    canSend: viewModel.canSend,
                    onSend: { viewModel.sendMessage() }
                )
            }
            .navigationBarHidden(true)
        }
    }
    
    private func scrollToBottom(proxy: ScrollViewProxy, animated: Bool) {
        guard let lastMessage = viewModel.messageGroups.last?.messages.last else { return }
        if animated {
            withAnimation(.easeOut(duration: 0.3)) {
                proxy.scrollTo(lastMessage.id, anchor: .bottom)
            }
        } else {
            proxy.scrollTo(lastMessage.id, anchor: .bottom)
        }
    }
}

// MARK: - Header

private struct ChatHeaderView: View {
    let task: Task
    let onBack: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Back button
            Button(action: onBack) {
                Image(systemName: "arrow.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
            }
            
            // Info de la tarea
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.system(size: 16, weight: .bold))
                    .lineLimit(1)
                
                Text("\(task.collaboratorIDs.count + 1) collaborators")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Avatares compactos de colaboradores
            AvatarStackView(
                initials: resolveInitials(task: task),
                maxVisible: 2,
                size: 28
            )
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(Color(.systemBackground))
    }
    
    // Mock hasta tener UserService
    private func resolveInitials(task: Task) -> [String] {
        let mock = ["user_1": "JD", "user_2": "SM", "user_3": "MJ", "user_4": "AL"]
        return ([task.ownerID] + task.collaboratorIDs).compactMap { mock[$0] }
    }
}

// MARK: - Message Bubble

private struct MessageBubbleView: View {
    let message: ChatMessage
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            
            if message.isFromCurrentUser {
                Spacer(minLength: 60)   // Empuja la burbuja a la derecha
            } else {
                // Avatar del remitente (solo mensajes de otros)
                AvatarView(
                    initials: message.senderInitials,
                    size: 28,
                    backgroundColor: Color(.systemGray3)
                )
            }
            
            VStack(alignment: message.isFromCurrentUser ? .trailing : .leading, spacing: 4) {
                
                // Nombre del remitente (solo en mensajes de otros)
                if !message.isFromCurrentUser {
                    Text(message.senderName.split(separator: " ").first.map(String.init) ?? "")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                        .padding(.leading, 4)
                }
                
                // Burbuja del mensaje
                Text(message.text)
                    .font(.system(size: 15))
                    .foregroundColor(message.isFromCurrentUser ? .white : .primary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        message.isFromCurrentUser ? Color.black : Color(.systemGray6)
                    )
                    .cornerRadius(18, corners: bubbleCorners)
                
                // Hora del mensaje
                Text(message.formattedTime)
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 4)
            }
            
            if !message.isFromCurrentUser {
                Spacer(minLength: 60)   // Empuja la burbuja a la izquierda
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 3)
    }
    
    // Esquinas redondeadas asimétricas según el remitente
    private var bubbleCorners: UIRectCorner {
        message.isFromCurrentUser
            ? [.topLeft, .topRight, .bottomLeft]
            : [.topLeft, .topRight, .bottomRight]
    }
}

// MARK: - Date Separator

private struct DateSeparatorView: View {
    let label: String
    
    var body: some View {
        HStack {
            Rectangle()
                .fill(Color(.systemGray5))
                .frame(height: 1)
            
            Text(label.uppercased())
                .font(.system(size: 10, weight: .semibold))
                .tracking(1.2)
                .foregroundColor(.secondary)
                .fixedSize()
            
            Rectangle()
                .fill(Color(.systemGray5))
                .frame(height: 1)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}

// MARK: - Empty Chat

private struct EmptyChatView: View {
    let taskTitle: String
    
    var body: some View {
        VStack(spacing: 12) {
            Spacer()
            
            Image(systemName: "bubble.left.and.bubble.right")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            Text("No messages yet")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text("Start the conversation about\n\"\(taskTitle)\"")
                .font(.subheadline)
                .foregroundColor(Color(.systemGray3))
                .multilineTextAlignment(.center)
            
            Spacer()
        }
    }
}

// MARK: - Message Input

private struct MessageInputView: View {
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding
    let canSend: Bool
    let onSend: () -> Void
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 12) {
            
            // Botón de adjuntar (placeholder por ahora)
            Button {
                // Adjuntar imagen/archivo — futura feature
            } label: {
                Image(systemName: "paperclip")
                    .font(.system(size: 20))
                    .foregroundColor(.secondary)
            }
            .padding(.bottom, 10)
            
            // Campo de texto expandible
            TextField("Type a message...", text: $text, axis: .vertical)
                .font(.system(size: 15))
                .lineLimit(1...5)       // Crece hasta 5 líneas
                .focused(isFocused)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color(.systemGray6))
                .cornerRadius(20)
            
            // Botón enviar
            Button(action: onSend) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 36, height: 36)
                    .background(canSend ? Color.black : Color(.systemGray4))
                    .clipShape(Circle())
            }
            .disabled(!canSend)
            .animation(.easeInOut(duration: 0.15), value: canSend)
            .padding(.bottom, 2)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            Color(.systemBackground)
                .shadow(color: .black.opacity(0.05), radius: 8, y: -2)
        )
    }
}

// MARK: - Extensión para esquinas redondeadas asimétricas

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCornerShape(radius: radius, corners: corners))
    }
}

private struct RoundedCornerShape: Shape {
    let radius: CGFloat
    let corners: UIRectCorner
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
