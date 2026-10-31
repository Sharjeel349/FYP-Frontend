//
//  NotificationBellView.swift
//  FYP
//
//  Bell icon with unread red dot indicator badge for student top appbar.
//

import SwiftUI

struct NotificationBellView: View {
    let studentId: String
    @State private var unreadCount: Int = 0
    @State private var showSheet: Bool = false
    
    var body: some View {
        Button(action: {
            showSheet = true
        }) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: "bell.fill")
                    .font(.system(size: 20))
                    .foregroundColor(Color(red: 0.14, green: 0.36, blue: 0.58))
                    .padding(6)
                
                if unreadCount > 0 {
                    ZStack {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 10, height: 10)
                        
                        // Subtle pulsing effect for attention
                        Circle()
                            .stroke(Color.white, lineWidth: 1.5)
                            .frame(width: 10, height: 10)
                    }
                    .offset(x: -2, y: 2)
                    .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .sheet(isPresented: $showSheet, onDismiss: {
            refreshUnreadCount()
        }) {
            NotificationsSheet(studentId: studentId, unreadCount: $unreadCount)
        }
        .task {
            refreshUnreadCount()
        }
    }
    
    private func refreshUnreadCount() {
        Task {
            do {
                let count = try await NotificationService.shared.fetchUnreadCount(studentId: studentId)
                await MainActor.run {
                    withAnimation {
                        self.unreadCount = count
                    }
                }
            } catch {
                // Silently ignore or retry later
            }
        }
    }
}
