//
//  ChatViewModel.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 24/2/26.
//

import Combine
import Foundation
import SwiftUI

@MainActor
class ChatViewModel: ObservableObject {
    
    // MARK: - Published
    @Published var messages: [ChatMessage] = []
    @Published var messageText: String = ""
    @Published var isLoading: Bool = false
    @Published var isSending: Bool = false
    
    // La tarea a la que pertenece este chat
    let task: Task
    
    // MARK: - Computed
    
    // Agrupa los mensajes por fecha para mostrar separadores
    var messageGroups: [MessageGroup] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: messages) { message in
            calendar.startOfDay(for: message.sentAt)
        }
        return grouped.keys.sorted().map { date in
            MessageGroup(
                id: date,
                label: labelFor(date: date),
                messages: grouped[date]!.sorted { $0.sentAt < $1.sentAt }
            )
        }
    }
    
    var canSend: Bool {
        !messageText.trimmingCharacters(in: .whitespaces).isEmpty && !isSending
    }
    
    // MARK: - Init
    init(task: Task) {
        self.task = task
        loadMessages()
    }
    
    // MARK: - Carga de mensajes
    func loadMessages() {
        isLoading = true
        _Concurrency.Task {
            try? await _Concurrency.Task.sleep(nanoseconds: 300_000_000)
            self.messages = ChatMessage.mockMessages(for: self.task.id)
            self.isLoading = false
        }
        // Cuando conectes Firebase, esto será:
        // db.collection("tasks/\(task.id)/messages")
        //   .order(by: "sentAt")
        //   .addSnapshotListener { ... }  ← actualización en tiempo real
    }
    
    // MARK: - Enviar mensaje
    func sendMessage() {
        let text = messageText.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        
        isSending = true
        messageText = ""    // Limpia el campo inmediatamente (optimistic UI)
        
        let newMessage = ChatMessage(
            senderID: "user_1",
            senderName: "John Doe",     // Después vendrá de AuthViewModel
            text: text,
            sentAt: Date()
        )
        
        // Agrega el mensaje localmente de inmediato (sin esperar al servidor)
        // Esto se llama "optimistic update" — la UI responde al instante
        messages.append(newMessage)
        isSending = false
        
        // Aquí después: ChatService.sendMessage(newMessage, taskID: task.id)
    }
    
    // MARK: - Helpers de fecha
    private func labelFor(date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return "Today" }
        if calendar.isDateInYesterday(date) { return "Yesterday" }
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
    }
}
