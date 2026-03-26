//
//  TeamViewModel.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 24/2/26.
//


import Combine
import Foundation
import SwiftUI

@MainActor
class TeamViewModel: ObservableObject {
    
    // MARK: - Published
    @Published var members: [TeamMember] = []
    @Published var pendingInvites: [PendingInvite] = []
    @Published var sharedTasks: [Task] = []
    @Published var inviteLink: InviteLink? = nil
    @Published var isLoading = false
    @Published var isSendingInvite = false
    @Published var inviteEmailSent = false
    @Published var errorMessage: String? = nil
    
    // MARK: - Computed
    
    var currentUserRole: MemberRole {
        members.first(where: { $0.isCurrentUser })?.role ?? .viewer
    }
    
    var canInvite: Bool { currentUserRole.canInviteMembers }
    
    // Tarea seleccionada para el sheet de permisos
    @Published var selectedTaskForPermissions: Task? = nil
    // Subtarea seleccionada para asignación
    @Published var selectedSubtaskForAssign: (task: Task, subtask: Subtask)? = nil
    
    // MARK: - Init
    init() { loadTeam() }
    
    // MARK: - Carga
    func loadTeam() {
        isLoading = true
        _Concurrency.Task {
            try? await _Concurrency.Task.sleep(nanoseconds: 400_000_000)
            self.members = TeamMember.mockMembers
            self.pendingInvites = TeamMember.mockPendingInvites
            self.sharedTasks = Task.mockTasks.filter { !$0.collaboratorIDs.isEmpty }
            self.isLoading = false
        }
    }
    
    // MARK: - Invitación por link/QR
    func generateInviteLink() {
        inviteLink = InviteLink.generate()
    }
    
    func sendInviteByEmail(_ email: String) async {
        guard !email.isEmpty else {
            errorMessage = "Enter a valid email"
            return
        }
        isSendingInvite = true
        // Simula envío
        try? await _Concurrency.Task.sleep(nanoseconds: 800_000_000)
        
        let newInvite = PendingInvite(
            id: UUID(),
            email: email,
            invitedAt: Date()
        )
        pendingInvites.append(newInvite)
        isSendingInvite = false
        inviteEmailSent = true
        // Aquí después: InviteService.sendInvite(email: email)
    }
    
    func resendInvite(_ invite: PendingInvite) {
        // Aquí después: InviteService.resendInvite(invite.id)
        print("Resending invite to \(invite.email)")
    }
    
    // MARK: - Gestión de roles
    func updateRole(for member: TeamMember, to role: MemberRole) {
        guard currentUserRole == .owner else { return }
        guard let index = members.firstIndex(where: { $0.id == member.id }) else { return }
        members[index].role = role
        // Aquí después: TeamService.updateMemberRole(memberID: member.id, role: role)
    }
    
    func removeMember(_ member: TeamMember) {
        guard currentUserRole == .owner else { return }
        members.removeAll { $0.id == member.id }
        // Aquí después: TeamService.removeMember(memberID: member.id)
    }
    
    // MARK: - Asignación de subtareas
    func assignSubtask(_ subtask: Subtask, in task: Task, to member: TeamMember) {
        // Aquí después: TaskService.assignSubtask(subtask.id, to: member.id, in: task.id)
        print("Assigned \(subtask.title) to \(member.fullName)")
        selectedSubtaskForAssign = nil
    }
    
    // MARK: - Helpers
    func initials(for userID: String) -> String {
        members.first(where: { $0.id == userID })?.initials ?? "?"
    }
    
    func member(for userID: String) -> TeamMember? {
        members.first(where: { $0.id == userID })
    }
}
