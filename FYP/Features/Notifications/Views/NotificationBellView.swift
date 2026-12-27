//
//  NotificationBellView.swift
//  FYP
//
//  Bell icon with unread red dot indicator badge for student top appbar.
//

import SwiftUI

struct NotificationBellView: View {
    let studentId: String
    @ObservedObject private var manager = NotificationManager.shared
    
    var body: some View {
        Button(action: {
            manager.openNotificationCenter()
        }) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: "bell.fill")
                    .font(.system(size: 20))
                    .foregroundColor(Color(red: 0.14, green: 0.36, blue: 0.58))
                    .padding(6)
                
                if manager.unreadCount > 0 {
                    ZStack {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 10, height: 10)
                        
                        // Subtle white border for crisp contrast
                        Circle()
                            .stroke(Color.white, lineWidth: 1.5)
                            .frame(width: 10, height: 10)
                    }
                    .offset(x: -2, y: 2)
                    .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .sheet(isPresented: $manager.showNotificationsSheet, onDismiss: {
            Task {
                await manager.checkNotifications(isInitial: false)
            }
        }) {
            NotificationsSheet(studentId: studentId, unreadCount: $manager.unreadCount)
        }
    }
}
