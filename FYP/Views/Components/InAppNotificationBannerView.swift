//
//  InAppNotificationBannerView.swift
//  FYP
//
//  Floating in-app toast notification banner that pops up for ~2-3 seconds
//  on login or when a new notification arrives in real-time.
//

import SwiftUI

struct InAppNotificationBannerView: View {
    let notification: AppNotification
    var onDismiss: () -> Void
    var onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Icon Badge
                ZStack {
                    Circle()
                        .fill(notification.badgeColor)
                        .frame(width: 42, height: 42)
                    Image(systemName: notification.iconName)
                        .foregroundColor(.white)
                        .font(.system(size: 18, weight: .semibold))
                }
                
                // Content
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(notification.badgeLabel.uppercased())
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundColor(notification.badgeColor)
                        
                        Text("•")
                            .font(.caption2)
                            .foregroundColor(.gray)
                        
                        Text(notification.teacherName ?? "Advisor Notice")
                            .font(.caption2)
                            .foregroundColor(.gray)
                            .lineLimit(1)
                    }
                    
                    Text(notification.title)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.black)
                        .lineLimit(1)
                    
                    if let meetingTime = notification.meetingTime, !meetingTime.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "clock.fill")
                                .font(.system(size: 10))
                                .foregroundColor(.blue)
                            Text(meetingTime)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(.blue)
                        }
                    } else {
                        Text(notification.message)
                            .font(.system(size: 12))
                            .foregroundColor(.black.opacity(0.7))
                            .lineLimit(2)
                    }
                }
                
                Spacer()
                
                // Dismiss button
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.gray.opacity(0.8))
                        .padding(6)
                        .background(Color.gray.opacity(0.12))
                        .clipShape(Circle())
                }
                .buttonStyle(BorderlessButtonStyle())
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.12), radius: 10, x: 0, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(notification.badgeColor.opacity(0.2), lineWidth: 1)
            )
            .padding(.horizontal, 16)
        }
        .buttonStyle(PlainButtonStyle())
        .gesture(
            DragGesture(minimumDistance: 10)
                .onEnded { value in
                    if value.translation.height < -15 {
                        onDismiss()
                    }
                }
        )
    }
}

