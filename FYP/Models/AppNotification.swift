//
//  AppNotification.swift
//  FYP
//
//  Created for Academic Advisor & Student In-App Notification System.
//

import Foundation
import SwiftUI

struct AppNotification: Identifiable, Codable {
    let id: Int
    let studentId: String?
    let teacherId: Int?
    let teacherName: String?
    let title: String
    let message: String
    let notificationType: String
    let meetingTime: String?
    let location: String?
    let createdAt: String
    var isRead: Bool
    
    enum CodingKeys: String, CodingKey {
        case id = "notification_id"
        case studentId = "student_id"
        case teacherId = "teacher_id"
        case teacherName = "teacher_name"
        case title
        case message
        case notificationType = "notification_type"
        case meetingTime = "meeting_time"
        case location
        case createdAt = "created_at"
        case isRead = "is_read"
    }
    
    var iconName: String {
        switch notificationType.lowercased() {
        case "meeting":
            return "calendar.badge.clock"
        case "note":
            return "note.text"
        case "broadcast":
            return "megaphone.fill"
        default:
            return "bell.fill"
        }
    }
    
    var badgeLabel: String {
        switch notificationType.lowercased() {
        case "meeting":
            return "Meeting"
        case "note":
            return "Advisor Note"
        case "broadcast":
            return "Announcement"
        default:
            return "Notice"
        }
    }
    
    var badgeColor: Color {
        switch notificationType.lowercased() {
        case "meeting":
            return Color(red: 0.18, green: 0.44, blue: 0.88)
        case "note":
            return Color(red: 0.88, green: 0.45, blue: 0.12)
        case "broadcast":
            return Color(red: 0.55, green: 0.25, blue: 0.82)
        default:
            return Color(red: 0.2, green: 0.6, blue: 0.4)
        }
    }
    
    var formattedDate: String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: createdAt) {
            let df = DateFormatter()
            df.dateStyle = .medium
            df.timeStyle = .short
            return df.string(from: date)
        }
        let clean = createdAt.prefix(16).replacingOccurrences(of: "T", with: " ")
        return String(clean)
    }
}

struct UnreadNotificationCountResponse: Codable {
    let unreadCount: Int
    
    enum CodingKeys: String, CodingKey {
        case unreadCount = "unread_count"
    }
}

struct NotificationActionResponse: Codable {
    let success: Bool
    let message: String
}

