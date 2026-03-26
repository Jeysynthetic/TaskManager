//
//  PermissionsAndAssignViews.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 11/3/26.
//

import SwiftUI

// MARK: - PermissionsView

// Pantalla de permisos granulares por tarea (imagen 9)
struct PermissionsView: View {
    
    let task: Task
    @ObservedObject var viewModel: TeamViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                // Header de la tarea
                Section {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color(.systemGray5))
                                .frame(width: 40, height: 40)
                            Image(systemName: task.category.icon)
                                .foregroundColor(.secondary)
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(task.title)
                                .font(.system(size: 15, weight: .semibold))
                            Text("\(task.collaboratorIDs.count + 1) collaborators")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                // Permisos por miembro (excluye al owner)
                Section("TEAM ROLES") {
                    ForEach(viewModel.members.filter { !$0.isCurrentUser }) { member in
                        MemberPermissionsRow(
                            member: member,
                            canManage: viewModel.currentUserRole == .owner,
                            onRoleChange: { newRole in
                                viewModel.updateRole(for: member, to: newRole)
                            }
                        )
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("PERMISSIONS")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.large])
    }
}

// Fila de permisos de un miembro con toggles
private struct MemberPermissionsRow: View {
    let member: TeamMember
    let canManage: Bool
    let onRoleChange: (MemberRole) -> Void
    
    @State private var isExpanded = true
    
    // Estado local de los toggles (deriva del rol)
    @State private var canEdit: Bool
    @State private var canAssign: Bool
    @State private var canInvite: Bool
    @State private var canDelete: Bool
    
    init(member: TeamMember, canManage: Bool, onRoleChange: @escaping (MemberRole) -> Void) {
        self.member = member
        self.canManage = canManage
        self.onRoleChange = onRoleChange
        // Inicializa los toggles según el rol actual
        _canEdit   = State(initialValue: member.role.canEditTasks)
        _canAssign = State(initialValue: member.role.canAssignSubtasks)
        _canInvite = State(initialValue: member.role.canInviteMembers)
        _canDelete = State(initialValue: member.role.canDeleteTasks)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header del miembro con chevron de expansión
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack(spacing: 12) {
                    AvatarView(
                        initials: member.initials,
                        size: 38,
                        backgroundColor: Color(.systemGray3)
                    )
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(member.fullName)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.primary)
                        RoleBadgeSmall(role: member.role)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .rotationEffect(.degrees(isExpanded ? 0 : -90))
                }
                .padding(.vertical, 8)
            }
            .buttonStyle(.plain)
            
            // Toggles de permisos (expandible)
            if isExpanded {
                VStack(spacing: 0) {
                    PermissionToggle(
                        label: "Can edit tasks",
                        isOn: $canEdit,
                        disabled: !canManage
                    )
                    PermissionToggle(
                        label: "Can assign subtasks",
                        isOn: $canAssign,
                        disabled: !canManage
                    )
                    PermissionToggle(
                        label: "Can invite members",
                        isOn: $canInvite,
                        disabled: !canManage
                    )
                    PermissionToggle(
                        label: "Can delete tasks",
                        isOn: $canDelete,
                        disabled: !canManage
                    )
                }
                .padding(.leading, 50)
            }
        }
    }
}

// Toggle individual de permiso
private struct PermissionToggle: View {
    let label: String
    @Binding var isOn: Bool
    let disabled: Bool
    
    var body: some View {
        Toggle(isOn: $isOn) {
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(disabled ? .secondary : .primary)
        }
        .toggleStyle(SwitchToggleStyle(tint: .black))
        .disabled(disabled)
        .padding(.vertical, 6)
    }
}

// Badge de rol compacto para usar dentro de listas
private struct RoleBadgeSmall: View {
    let role: MemberRole
    
    var body: some View {
        Text(role.label.uppercased())
            .font(.system(size: 9, weight: .bold))
            .tracking(0.8)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(badgeBg)
            .foregroundColor(badgeFg)
            .cornerRadius(4)
    }
    
    private var badgeBg: Color {
        role == .editor ? Color.blue.opacity(0.12) : Color(.systemGray5)
    }
    private var badgeFg: Color {
        role == .editor ? .blue : .secondary
    }
}


// MARK: - AssignSubtaskView

// Bottom sheet para asignar una subtarea a un miembro (imagen 10)
struct AssignSubtaskView: View {
    
    let subtask: Subtask
    let task: Task
    @ObservedObject var viewModel: TeamViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedMemberID: String? = nil
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                
                // Handle bar del sheet
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color(.systemGray4))
                    .frame(width: 40, height: 5)
                    .padding(.top, 12)
                    .padding(.bottom, 20)
                
                // Header
                HStack {
                    Text("ASSIGN SUBTASK")
                        .font(.system(size: 20, weight: .black))
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
                
                // Info de la subtarea
                VStack(alignment: .leading, spacing: 4) {
                    Text("SUBTASK")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .tracking(1.5)
                        .foregroundColor(.secondary)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(subtask.title)
                            .font(.system(size: 15, weight: .semibold))
                        Text("Due: \(formattedDue)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
                
                // Lista de miembros para asignar
                VStack(alignment: .leading, spacing: 8) {
                    Text("ASSIGN TO")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .tracking(1.5)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 20)
                    
                    ScrollView {
                        VStack(spacing: 0) {
                            ForEach(viewModel.members) { member in
                                AssignMemberRow(
                                    member: member,
                                    isSelected: selectedMemberID == member.id
                                ) {
                                    selectedMemberID = member.id
                                }
                                
                                if member.id != viewModel.members.last?.id {
                                    Divider().padding(.leading, 72)
                                }
                            }
                        }
                    }
                }
                
                Spacer()
                
                // Botón de confirmar asignación
                Button {
                    if let memberID = selectedMemberID,
                       let member = viewModel.member(for: memberID) {
                        viewModel.assignSubtask(subtask, in: task, to: member)
                        dismiss()
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "person.badge.plus")
                        Text(assignButtonLabel)
                            .font(.system(size: 14, weight: .bold))
                            .tracking(0.8)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(selectedMemberID != nil ? Color.black : Color(.systemGray4))
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .disabled(selectedMemberID == nil)
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.hidden) // Usamos el nuestro manual
    }
    
    private var assignButtonLabel: String {
        guard let id = selectedMemberID,
              let member = viewModel.member(for: id) else {
            return "SELECT A MEMBER"
        }
        return "ASSIGN TO \(member.fullName.split(separator: " ").first?.uppercased() ?? "")"
    }
    
    private var formattedDue: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, h:mm a"
        return formatter.string(from: task.date)
    }
}

// Fila de miembro en el sheet de asignación
private struct AssignMemberRow: View {
    let member: TeamMember
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 14) {
                AvatarView(
                    initials: member.initials,
                    size: 44,
                    backgroundColor: isSelected ? .black : Color(.systemGray3)
                )
                
                VStack(alignment: .leading, spacing: 3) {
                    Text(member.fullName)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.primary)
                    Text(member.role.label)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Checkmark cuando está seleccionado
                ZStack {
                    Circle()
                        .strokeBorder(isSelected ? Color.black : Color(.systemGray3), lineWidth: 2)
                        .frame(width: 24, height: 24)
                    if isSelected {
                        Circle().fill(Color.black).frame(width: 24, height: 24)
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(isSelected ? Color(.systemGray6) : Color.clear)
        }
        .buttonStyle(.plain)
    }
}
