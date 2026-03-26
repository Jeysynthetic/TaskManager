//
//  ProfileView.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 11/3/26.
//

import Foundation
import Combine
import SwiftUI

// MARK: - ProfileViewModel

@MainActor
class ProfileViewModel: ObservableObject {
    
    @Published var user: User? = nil
    @Published var isLoading = false
    @Published var showAppearanceOptions = false
    
    // Stats de la semana
    @Published var weekTasksCompleted: Int = 47
    @Published var weekFocusSeconds: Int = 18 * 3600
    @Published var completionRate: Int = 92
    @Published var dayStreak: Int = 5
    
    // Reporte semanal (imagen 11)
    @Published var weeklyReport: WeeklyReport? = nil
    @Published var showWeeklyReport = false
    
    var weekFocusFormatted: String {
        let h = weekFocusSeconds / 3600
        return "\(h)h"
    }
    
    init() { loadProfile() }
    
    func loadProfile() {
        isLoading = true
        _Concurrency.Task {
            try? await _Concurrency.Task.sleep(nanoseconds: 300_000_000)
            self.user = User(
                id: "user_1",
                fullName: "John Doe",
                email: "john.doe@example.com",
                isPro: true,
                createdAt: Date()
            )
            self.weeklyReport = WeeklyReport.mock
            self.isLoading = false
        }
    }
    
    func signOut(authViewModel: AuthViewModel) {
        authViewModel.signOut()
    }
}

// MARK: - WeeklyReport Model

struct WeeklyReport: Identifiable {
    let id = UUID()
    let weekStart: Date
    let weekEnd: Date
    let tasksDone: Int
    let tasksInProgress: Int
    let focusSeconds: Int
    let memberPerformance: [MemberStat]
    
    var focusFormatted: String {
        let h = focusSeconds / 3600
        return "\(h)h"
    }
    
    var weekRangeLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        let start = formatter.string(from: weekStart)
        let end = formatter.string(from: weekEnd)
        return "\(start) - \(end)"
    }
    
    struct MemberStat: Identifiable {
        let id = UUID()
        let name: String
        let initials: String
        let tasksCount: Int
        let focusMinutes: Int
        let progress: Double  // 0.0 a 1.0
        
        var focusLabel: String {
            "\(tasksCount) tasks · \(focusMinutes / 60)h \(focusMinutes % 60)m focus"
        }
    }
    
    static let mock = WeeklyReport(
        weekStart: Calendar.current.date(byAdding: .day, value: -7, to: Date())!,
        weekEnd: Date(),
        tasksDone: 24,
        tasksInProgress: 8,
        focusSeconds: 12 * 3600,
        memberPerformance: [
            .init(name: "Sarah Johnson", initials: "SJ", tasksCount: 12, focusMinutes: 210, progress: 0.85),
            .init(name: "Mike Chen",     initials: "MC", tasksCount: 8,  focusMinutes: 255, progress: 0.65),
            .init(name: "Alex Rivera",   initials: "AR", tasksCount: 4,  focusMinutes: 135, progress: 0.35)
        ]
    )
}

// MARK: - ProfileView

struct ProfileView: View {
    
    @StateObject private var viewModel = ProfileViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    
                    // MARK: Header
                    HStack {
                        Text("PROFILE")
                            .font(.system(size: 42, weight: .black))
                        Spacer()
                        Button {
                            // Settings generales
                        } label: {
                            Image(systemName: "gearshape")
                                .font(.system(size: 20))
                                .foregroundColor(.primary)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 24)
                    
                    if let user = viewModel.user {
                        
                        // MARK: User info
                        UserInfoView(user: user)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 24)
                        
                        // MARK: Stats de la semana
                        WeekStatsView(viewModel: viewModel)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 32)
                        
                        // MARK: Weekly Report
                        if let report = viewModel.weeklyReport {
                            WeeklyReportButton(report: report) {
                                viewModel.showWeeklyReport = true
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 32)
                        }
                        
                        // MARK: Settings
                        SettingsListView(
                            viewModel: viewModel,
                            onSignOut: { viewModel.signOut(authViewModel: authViewModel) }
                        )
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $viewModel.showWeeklyReport) {
                if let report = viewModel.weeklyReport {
                    WeeklyReportView(report: report)
                }
            }
        }
    }
}

// MARK: - User Info

private struct UserInfoView: View {
    let user: User
    
    var body: some View {
        HStack(spacing: 16) {
            AvatarView(initials: user.avatarInitials, size: 64)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(user.fullName)
                    .font(.system(size: 20, weight: .bold))
                
                Text(user.email)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                if user.isPro {
                    Text("PRO")
                        .font(.system(size: 10, weight: .black))
                        .tracking(1.5)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.black)
                        .foregroundColor(.white)
                        .cornerRadius(4)
                }
            }
        }
    }
}

// MARK: - Week Stats

private struct WeekStatsView: View {
    @ObservedObject var viewModel: ProfileViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("THIS WEEK")
                .font(.caption)
                .fontWeight(.semibold)
                .tracking(1.5)
                .foregroundColor(.secondary)
            
            // Grid 2x2 de stats
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                StatCard(value: "\(viewModel.weekTasksCompleted)", label: "Tasks completed", highlighted: true)
                StatCard(value: viewModel.weekFocusFormatted, label: "Focus time", highlighted: false)
                StatCard(value: "\(viewModel.completionRate)%", label: "Completion rate", highlighted: false)
                StatCard(value: "\(viewModel.dayStreak)", label: "Day streak", highlighted: false)
            }
        }
    }
}

private struct StatCard: View {
    let value: String
    let label: String
    let highlighted: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.system(size: 32, weight: .black))
                .foregroundColor(highlighted ? .white : .primary)
            Text(label)
                .font(.caption)
                .foregroundColor(highlighted ? Color.white.opacity(0.7) : .secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(highlighted ? Color.black : Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Weekly Report Button

private struct WeeklyReportButton: View {
    let report: WeeklyReport
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("WEEKLY REPORT")
                        .font(.system(size: 13, weight: .bold))
                        .tracking(1)
                        .foregroundColor(.primary)
                    Text(report.weekRangeLabel)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(.primary)
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(16)
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Settings List

private struct SettingsListView: View {
    @ObservedObject var viewModel: ProfileViewModel
    let onSignOut: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("SETTINGS")
                .font(.caption)
                .fontWeight(.semibold)
                .tracking(1.5)
                .foregroundColor(.secondary)
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
            
            VStack(spacing: 0) {
                SettingsRow(icon: "bell", title: "Notifications") { }
                Divider().padding(.leading, 56)
                SettingsRow(icon: "folder", title: "Categories") { }
                Divider().padding(.leading, 56)
                SettingsRow(icon: "timer", title: "Timer Settings") { }
                Divider().padding(.leading, 56)
                SettingsRow(icon: "paintbrush", title: "Appearance") { }
                Divider().padding(.leading, 56)
                
                // Sign out en rojo
                Button(action: onSignOut) {
                    HStack(spacing: 16) {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .frame(width: 24)
                            .foregroundColor(.red)
                        Text("Log out")
                            .font(.system(size: 16))
                            .foregroundColor(.red)
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                }
            }
        }
    }
}

private struct SettingsRow: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .frame(width: 24)
                    .foregroundColor(.secondary)
                Text(title)
                    .font(.system(size: 16))
                    .foregroundColor(.primary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - WeeklyReportView (imagen 11)

struct WeeklyReportView: View {
    let report: WeeklyReport
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    
                    // Semana
                    VStack(spacing: 4) {
                        Text(report.weekRangeLabel)
                            .font(.system(size: 18, weight: .bold))
                        Text("This Week")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    
                    // Overview cards
                    HStack(spacing: 10) {
                        MiniStatCard(value: "\(report.tasksDone)", label: "Tasks Done")
                        MiniStatCard(value: "\(report.tasksInProgress)", label: "In Progress")
                        MiniStatCard(value: report.focusFormatted, label: "Focus Time")
                    }
                    
                    // Member performance
                    VStack(alignment: .leading, spacing: 16) {
                        Text("MEMBER PERFORMANCE")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .tracking(1.5)
                            .foregroundColor(.secondary)
                        
                        ForEach(report.memberPerformance) { stat in
                            MemberStatRow(stat: stat)
                        }
                    }
                    
                    Spacer(minLength: 20)
                }
                .padding(20)
            }
            .navigationTitle("WEEKLY REPORT")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    ShareLink(item: "Weekly report: \(report.tasksDone) tasks done!") {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.large])
    }
}

private struct MiniStatCard: View {
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 28, weight: .black))
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

private struct MemberStatRow: View {
    let stat: WeeklyReport.MemberStat
    
    var body: some View {
        HStack(spacing: 14) {
            AvatarView(initials: stat.initials, size: 40, backgroundColor: Color(.systemGray3))
            
            VStack(alignment: .leading, spacing: 6) {
                Text(stat.name)
                    .font(.system(size: 15, weight: .semibold))
                Text(stat.focusLabel)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                // Barra de progreso
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color(.systemGray5))
                            .frame(height: 5)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.black)
                            .frame(width: geo.size.width * stat.progress, height: 5)
                    }
                }
                .frame(height: 5)
            }
        }
    }
}
