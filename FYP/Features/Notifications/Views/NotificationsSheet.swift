//
//  NotificationsSheet.swift
//  FYP
//
//  Student in-app notification center. Unread notifications are displayed,
//  and once read, they do not appear again.
//

import SwiftUI

struct NotificationsSheet: View {
    let studentId: String
    @Binding var unreadCount: Int
    @Environment(\.dismiss) private var dismiss
    
    @State private var notifications: [AppNotification] = []
    @State private var isLoading: Bool = true
    @State private var errorMessage: String? = nil
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.95, green: 0.96, blue: 0.98).ignoresSafeArea()
                
                if isLoading {
                    VStack(spacing: 12) {
                        ProgressView()
                            .scaleEffect(1.2)
                        Text("Checking notifications...")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                } else if let error = errorMessage {
                    VStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 36))
                            .foregroundColor(.orange)
                        Text(error)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                        Button("Retry") {
                            loadNotifications()
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                    .padding()
                } else if notifications.isEmpty {
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(Color.blue.opacity(0.1))
                                .frame(width: 80, height: 80)
                            Image(systemName: "bell.slash.fill")
                                .font(.system(size: 34))
                                .foregroundColor(.blue)
                        }
                        Text("You're all caught up!")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                        Text("No unread notifications or meeting invites right now.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    .padding()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 14) {
                            ForEach(notifications) { item in
                                notificationCard(for: item)
                                    .transition(.asymmetric(
                                        insertion: .identity,
                                        removal: .opacity.combined(with: .scale(scale: 0.9))
                                    ))
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if !notifications.isEmpty {
                        Button("Mark All Read") {
                            markAllRead()
                        }
                        .font(.subheadline)
                        .foregroundColor(.blue)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .task {
            loadNotifications()
        }
    }
    
    // MARK: - Notification Card
    private func notificationCard(for item: AppNotification) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header Row: Type Badge + Date + Dismiss
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: item.iconName)
                        .font(.caption)
                    Text(item.badgeLabel.uppercased())
                        .font(.system(size: 11, weight: .bold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(item.badgeColor)
                .cornerRadius(6)
                
                Spacer()
                
                Text(item.formattedDate)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            
            // Title
            Text(item.title)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.black)
            
            // Teacher byline
            if let tname = item.teacherName, !tname.isEmpty {
                HStack(spacing: 4) {
                    Image(systemName: "person.badge.shield.checkmark.fill")
                        .font(.caption2)
                        .foregroundColor(Color(red: 0.14, green: 0.36, blue: 0.58))
                    Text("From: \(tname)")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(Color(red: 0.14, green: 0.36, blue: 0.58))
                }
            }
            
            // Meeting Details Pill (if meeting type)
            if item.notificationType.lowercased() == "meeting" {
                VStack(alignment: .leading, spacing: 6) {
                    if let mtime = item.meetingTime, !mtime.isEmpty {
                        HStack(spacing: 6) {
                            Image(systemName: "clock.fill")
                                .font(.caption)
                                .foregroundColor(.blue)
                            Text("Meeting Time: \(mtime)")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.primary)
                        }
                    }
                    if let loc = item.location, !loc.isEmpty {
                        HStack(spacing: 6) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.caption)
                                .foregroundColor(.red)
                            Text("Location: \(loc)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.blue.opacity(0.08))
                .cornerRadius(8)
            }
            
            // Message Body
            Text(item.message)
                .font(.subheadline)
                .foregroundColor(.black.opacity(0.85))
                .lineSpacing(2)
            
            Divider().padding(.vertical, 2)
            
            // Footer: Mark as Read Action
            HStack {
                Spacer()
                Button(action: {
                    markSingleRead(item: item)
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 13))
                        Text("Mark as Read")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundColor(Color(red: 0.14, green: 0.36, blue: 0.58))
                    .padding(.vertical, 6)
                    .padding(.horizontal, 12)
                    .background(Color(red: 0.14, green: 0.36, blue: 0.58).opacity(0.08))
                    .cornerRadius(8)
                }
            }
        }
        .padding(14)
        .background(Color.white)
        .cornerRadius(14)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
    }
    
    // MARK: - Actions
    private func loadNotifications() {
        isLoading = true
        errorMessage = nil
        Task {
            do {
                let fetched = try await NotificationService.shared.fetchNotifications(studentId: studentId, unreadOnly: true)
                await MainActor.run {
                    self.notifications = fetched
                    self.unreadCount = fetched.count
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Failed to load notifications."
                    self.isLoading = false
                }
            }
        }
    }
    
    private func markSingleRead(item: AppNotification) {
        withAnimation(.easeInOut(duration: 0.25)) {
            notifications.removeAll(where: { $0.id == item.id })
            unreadCount = max(0, unreadCount - 1)
        }
        Task {
            try? await NotificationService.shared.markAsRead(studentId: studentId, notificationId: item.id)
        }
    }
    
    private func markAllRead() {
        withAnimation(.easeInOut(duration: 0.25)) {
            notifications.removeAll()
            unreadCount = 0
        }
        Task {
            try? await NotificationService.shared.markAllAsRead(studentId: studentId)
        }
    }
}

