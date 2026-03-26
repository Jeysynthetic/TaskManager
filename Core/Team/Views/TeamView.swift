//
//  TeamView.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 24/2/26.
//

import SwiftUI

struct TeamView: View {
    
    @StateObject private var viewModel = TeamViewModel()
    @State private var showInvite = false
    @State private var showPermissions = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    
                    // MARK: Header
                    HStack {
                        Text("TEAM")
                            .font(.system(size: 42, weight: .black))
                            .tracking(-0.5)
                        
                        Spacer()
                        
                        // Botón INVITE (solo visible si tiene permisos)
                        if viewModel.canInvite {
                            Button {
                                showInvite = true
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "person.badge.plus")
                                        .font(.system(size: 13))
                                    Text("INVITE")
                                        .font(.system(size: 12, weight: .bold))
                                        .tracking(1)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Color.black)
                                .foregroundColor(.white)
                                .cornerRadius(8)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 28)
                    
                    if viewModel.isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding(.top, 60)
                    } else {
                        
                        // MARK: Members
                        MembersSectionView(viewModel: viewModel)
                        
                        // MARK: Pending Invites
                        if !viewModel.pendingInvites.isEmpty {
                            PendingInvitesSectionView(viewModel: viewModel)
                                .padding(.top, 32)
                        }
                        
                        // MARK: Shared Tasks
                        if !viewModel.sharedTasks.isEmpty {
                            SharedTasksSectionView(
                                viewModel: viewModel,
                                showPermissions: $showPermissions
                            )
                            .padding(.top, 32)
                        }
                    }
                    
                    Spacer(minLength: 40)
                }
            }
            .navigationBarHidden(true)
            // Sheet de invitación
            .sheet(isPresented: $showInvite) {
                InviteView(viewModel: viewModel)
            }
            // Sheet de permisos por tarea
            .sheet(item: $viewModel.selectedTaskForPermissions) { task in
                PermissionsView(task: task, viewModel: viewModel)
            }
            // Sheet de asignación de subtarea
            .sheet(isPresented: Binding(
                get: { viewModel.selectedSubtaskForAssign != nil },
                set: { if !$0 { viewModel.selectedSubtaskForAssign = nil } }
            )) {
                if let pair = viewModel.selectedSubtaskForAssign {
                    AssignSubtaskView(
                        subtask: pair.subtask,
                        task: pair.task,
                        viewModel: viewModel
                    )
                }
            }
        }
    }
}

// MARK: - Members Section

private struct MembersSectionView: View {
    @ObservedObject var viewModel: TeamViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader("MEMBERS")
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
            
            VStack(spacing: 0) {
                ForEach(viewModel.members) { member in
                    MemberRowView(
                        member: member,
                        canManage: viewModel.currentUserRole == .owner && !member.isCurrentUser,
                        onRoleChange: { newRole in
                            viewModel.updateRole(for: member, to: newRole)
                        },
                        onRemove: {
                            viewModel.removeMember(member)
                        }
                    )
                    .padding(.horizontal, 20)
                    
                    if member.id != viewModel.members.last?.id {
                        Divider().padding(.leading, 72)
                    }
                }
            }
        }
    }
}

// Fila de un miembro del equipo
private struct MemberRowView: View {
    let member: TeamMember
    let canManage: Bool
    let onRoleChange: (MemberRole) -> Void
    let onRemove: () -> Void
    
    @State private var showRoleMenu = false
    
    var body: some View {
        HStack(spacing: 14) {
            
            // Avatar
            AvatarView(
                initials: member.initials,
                size: 44,
                backgroundColor: member.role == .owner ? .black : Color(.systemGray3)
            )
            
            // Info
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(member.fullName)
                        .font(.system(size: 16, weight: .semibold))
                    
                    // Badge "You" para el usuario actual
                    if member.isCurrentUser {
                        Text("You")
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color(.systemGray5))
                            .cornerRadius(4)
                    }
                }
                
                if member.sharedTasksCount > 0 {
                    Text("\(member.sharedTasksCount) shared tasks")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // Badge de rol — tappable si puede gestionar
            if canManage {
                Menu {
                    ForEach(MemberRole.allCases.filter { $0 != .owner }, id: \.self) { role in
                        Button {
                            onRoleChange(role)
                        } label: {
                            Label(role.label, systemImage: role == .editor ? "pencil" : "eye")
                        }
                    }
                    Divider()
                    Button(role: .destructive) {
                        onRemove()
                    } label: {
                        Label("Remove from team", systemImage: "person.badge.minus")
                    }
                } label: {
                    RoleBadge(role: member.role)
                }
            } else {
                RoleBadge(role: member.role)
            }
        }
        .padding(.vertical, 14)
    }
}

// Badge de rol con colores
private struct RoleBadge: View {
    let role: MemberRole
    
    var body: some View {
        Text(role.label.uppercased())
            .font(.system(size: 10, weight: .bold))
            .tracking(0.8)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(badgeBackground)
            .foregroundColor(badgeForeground)
            .cornerRadius(6)
    }
    
    private var badgeBackground: Color {
        switch role {
        case .owner:  return .black
        case .editor: return Color.blue.opacity(0.12)
        case .viewer: return Color(.systemGray5)
        }
    }
    
    private var badgeForeground: Color {
        switch role {
        case .owner:  return .white
        case .editor: return .blue
        case .viewer: return .secondary
        }
    }
}

// MARK: - Pending Invites Section

private struct PendingInvitesSectionView: View {
    @ObservedObject var viewModel: TeamViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader("PENDING INVITES")
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
            
            VStack(spacing: 0) {
                ForEach(viewModel.pendingInvites) { invite in
                    HStack(spacing: 14) {
                        // Ícono de sobre
                        ZStack {
                            Circle()
                                .fill(Color(.systemGray5))
                                .frame(width: 44, height: 44)
                            Image(systemName: "envelope")
                                .foregroundColor(.secondary)
                        }
                        
                        VStack(alignment: .leading, spacing: 3) {
                            Text(invite.email)
                                .font(.system(size: 15, weight: .medium))
                            Text(invite.formattedDate)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Button {
                            viewModel.resendInvite(invite)
                        } label: {
                            Text("RESEND")
                                .font(.system(size: 11, weight: .bold))
                                .tracking(0.8)
                                .foregroundColor(.primary)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }
            }
        }
    }
}

// MARK: - Shared Tasks Section

private struct SharedTasksSectionView: View {
    @ObservedObject var viewModel: TeamViewModel
    @Binding var showPermissions: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader("SHARED TASKS")
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
            
            VStack(spacing: 0) {
                ForEach(viewModel.sharedTasks) { task in
                    Button {
                        viewModel.selectedTaskForPermissions = task
                    } label: {
                        HStack(spacing: 14) {
                            // Estado de la tarea
                            ZStack {
                                Circle()
                                    .strokeBorder(Color(.systemGray3), lineWidth: 2)
                                    .frame(width: 28, height: 28)
                                if task.status == .inProgress {
                                    Circle().fill(Color.orange).frame(width: 14, height: 14)
                                } else if task.status == .completed {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(.green)
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 3) {
                                Text(task.title)
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(.primary)
                                Text("\(task.collaboratorIDs.count + 1) collaborators")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            // Stack de avatares de colaboradores
                            AvatarStackView(
                                initials: ([task.ownerID] + task.collaboratorIDs)
                                    .compactMap { viewModel.initials(for: $0) },
                                size: 26
                            )
                            
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 14)
                    }
                    .buttonStyle(.plain)
                    
                    if task.id != viewModel.sharedTasks.last?.id {
                        Divider().padding(.leading, 62)
                    }
                }
            }
        }
    }
}

// MARK: - Section Header helper
private struct SectionHeader: View {
    let text: String
    init(_ text: String) { self.text = text }
    
    var body: some View {
        Text(text)
            .font(.caption)
            .fontWeight(.semibold)
            .tracking(1.5)
            .foregroundColor(.secondary)
    }
}
