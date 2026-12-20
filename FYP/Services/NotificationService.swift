//
//  NotificationService.swift
//  FYP
//
//  Service for managing in-app notifications, meeting invites, advisor notes, and announcements.
//

import Foundation

class NotificationService {
    static let shared = NotificationService()
    private let network = NetworkManager()
    
    /// Fetch notifications for a student. Defaults to unread only.
    func fetchNotifications(studentId: String, unreadOnly: Bool = true) async throws -> [AppNotification] {
        let endpoint = "/notifications/student/\(studentId)?unread_only=\(unreadOnly)"
        let data = try await network.request(url: endpoint, method: "GET")
        return try JSONDecoder().decode([AppNotification].self, from: data)
    }
    
    /// Get the count of unread notifications for badge dot.
    func fetchUnreadCount(studentId: String) async throws -> Int {
        let endpoint = "/notifications/student/\(studentId)/unread-count"
        let data = try await network.request(url: endpoint, method: "GET")
        let response = try JSONDecoder().decode(UnreadNotificationCountResponse.self, from: data)
        return response.unreadCount
    }
    
    /// Mark a single notification as read so it no longer appears.
    func markAsRead(studentId: String, notificationId: Int) async throws {
        let endpoint = "/notifications/student/\(studentId)/read/\(notificationId)"
        _ = try await network.request(url: endpoint, method: "POST")
    }
    
    /// Mark all notifications as read for this student.
    func markAllAsRead(studentId: String) async throws {
        let endpoint = "/notifications/student/\(studentId)/read-all"
        _ = try await network.request(url: endpoint, method: "POST")
    }
    
    /// Create/send an in-app notification (for specific student or broadcast).
    func sendNotification(
        studentId: String?,
        teacherId: Int?,
        teacherName: String? = nil,
        title: String,
        message: String,
        notificationType: String = "general",
        meetingTime: String? = nil,
        location: String? = nil
    ) async throws -> AppNotification {
        var body: [String: Any] = [
            "title": title,
            "message": message,
            "notification_type": notificationType
        ]
        if let sid = studentId, !sid.isEmpty {
            body["student_id"] = sid
        }
        if let tid = teacherId {
            body["teacher_id"] = tid
        }
        if let tname = teacherName, !tname.isEmpty {
            body["teacher_name"] = tname
        }
        if let mtime = meetingTime, !mtime.isEmpty {
            body["meeting_time"] = mtime
        }
        if let loc = location, !loc.isEmpty {
            body["location"] = loc
        }
        
        let token = teacherId != nil && studentId != nil ? AuthService.shared.advisorToken : nil
        let data = try await network.request(url: "/notifications", method: "POST", body: body, bearerToken: token)
        return try JSONDecoder().decode(AppNotification.self, from: data)
    }
}

