//
//  ChatMessage.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 24/2/26.
//

import Foundation

// MARK: - ChatMessage Model

struct ChatMessage: Identifiable, Codable, Hashable {
    let id: UUID
    let senderID: String
    let senderName: String
    let text: String
    let sentAt: Date
    
    // Si el mensaje es del usuario actual
    var isFromCurrentUser: Bool { senderID == "user_1" }
    
    // Iniciales del sender para el avatar
    var senderInitials: String {
        let parts = senderName.split(separator: " ")
        return parts.compactMap { $0.first }.prefix(2)
            .map(String.init).joined().uppercased()
    }
    
    // Hora formateada "10:25 AM"
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: sentAt)
    }
    
    // Inicializador con valores por defecto
    init(
        id: UUID = UUID(),
        senderID: String,
        senderName: String,
        text: String,
        sentAt: Date = Date()
    ) {
        self.id = id
        self.senderID = senderID
        self.senderName = senderName
        self.text = text
        self.sentAt = sentAt
    }
}

// MARK: - Agrupación por fecha para mostrar separadores "TODAY", "YESTERDAY", etc.

struct MessageGroup: Identifiable {
    let id: Date        // La fecha del grupo
    let label: String   // "Today", "Yesterday", "Feb 23"
    let messages: [ChatMessage]
}

// MARK: - Mock Data

extension ChatMessage {
    static func mockMessages(for taskID: UUID) -> [ChatMessage] {
        let base = Date()
        return [
            ChatMessage(
                senderID: "user_2",
                senderName: "Sarah Miller",
                text: "I've started working on the review section. Should we schedule a call to discuss the main points?",
                sentAt: Calendar.current.date(byAdding: .minute, value: -10, to: base)!
            ),
            ChatMessage(
                senderID: "user_1",
                senderName: "John Doe",
                text: "Sure! Let's do it at 2pm. I'll share my screen.",
                sentAt: Calendar.current.date(byAdding: .minute, value: -5, to: base)!
            ),
            ChatMessage(
                senderID: "user_2",
                senderName: "Sarah Miller",
                text: "Perfect! 👍 See you then.",
                sentAt: Calendar.current.date(byAdding: .minute, value: -2, to: base)!
            )
        ]
    }
}
