//
//  TeamModels.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 11/3/26.
//

import Foundation

// MARK: - Roles

enum MemberRole: String, Codable, CaseIterable {
    case owner  = "owner"
    case editor = "editor"
    case viewer = "viewer"
    
    var label: String { rawValue.capitalized }
    
    // Permisos por rol
    var canEditTasks: Bool    { self == .owner || self == .editor }
    var canAssignSubtasks: Bool { self == .owner || self == .editor }
    var canInviteMembers: Bool  { self == .owner || self == .editor }
    var canDeleteTasks: Bool    { self == .owner }
}

// MARK: - TeamMember

struct TeamMember: Identifiable, Codable, Hashable {
    let id: String          // Mismo ID que User.id
    var fullName: String
    var email: String
    var role: MemberRole
    var sharedTasksCount: Int
    
    var initials: String {
        let parts = fullName.split(separator: " ")
        return parts.compactMap { $0.first }.prefix(2)
            .map(String.init).joined().uppercased()
    }
    
    var isCurrentUser: Bool { id == "user_1" } // Después vendrá de AuthViewModel
}

// MARK: - PendingInvite

struct PendingInvite: Identifiable, Codable {
    let id: UUID
    var email: String
    var invitedAt: Date
    var taskID: UUID?       // Si la invitación es a una tarea específica
    
    var formattedDate: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return "Invited \(formatter.localizedString(for: invitedAt, relativeTo: Date()))"
    }
}

// MARK: - Invite Link

struct InviteLink: Codable {
    let token: String
    let url: String
    let expiresAt: Date
    
    var isExpired: Bool { Date() > expiresAt }
    
    var expiryLabel: String {
        let hours = Calendar.current.dateComponents([.hour], from: Date(), to: expiresAt).hour ?? 0
        return "Expires in \(hours) hours"
    }
    
    // Genera un link mock — Firebase lo hará real
    static func generate(for taskID: UUID? = nil) -> InviteLink {
        let token = String(UUID().uuidString.prefix(7))
        return InviteLink(
            token: token,
            url: "tasks.app/invite/\(token)",
            expiresAt: Calendar.current.date(byAdding: .hour, value: 24, to: Date())!
        )
    }
}

// MARK: - Mock Data

extension TeamMember {
    static let mockMembers: [TeamMember] = [
        TeamMember(id: "user_1", fullName: "John Doe",    email: "john@example.com",  role: .owner,  sharedTasksCount: 0),
        TeamMember(id: "user_2", fullName: "Sarah Miller",email: "sarah@example.com", role: .editor, sharedTasksCount: 5),
        TeamMember(id: "user_3", fullName: "Mike Johnson", email: "mike@example.com",  role: .viewer, sharedTasksCount: 3),
        TeamMember(id: "user_4", fullName: "Anna Lee",    email: "anna@example.com",  role: .viewer, sharedTasksCount: 2)
    ]
    
    static let mockPendingInvites: [PendingInvite] = [
        PendingInvite(
            id: UUID(),
            email: "david@example.com",
            invitedAt: Calendar.current.date(byAdding: .day, value: -2, to: Date())!
        )
    ]
}
