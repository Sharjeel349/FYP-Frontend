//
//  NotificationManager.swift
//  FYP
//
//  Manages real-time notification monitoring, in-app toast banners, and unread counts.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    
    @Published var unreadCount: Int = 0
    @Published var activeBanner: AppNotification? = nil
    @Published var showNotificationsSheet: Bool = false
    
    private var knownNotificationIds: Set<Int> = []
    private var pollingTask: Task<Void, Never>? = nil
    private var bannerDismissTask: Task<Void, Never>? = nil
    private var isFirstCheck: Bool = true
    
    var currentStudentId: String? {
        UserDefaults.standard.string(forKey: "student_id")
    }
    
    private init() {}
    
    /// Starts live monitoring / periodic polling for incoming notifications while the student is in app.
    func startMonitoring() {
        stopMonitoring()
        isFirstCheck = true
        
        pollingTask = Task {
            // Give UI navigation 0.5s to settle after login
            try? await Task.sleep(nanoseconds: 500_000_000)
            if Task.isCancelled { return }
            
            // First check on launch/login
            await checkNotifications(isInitial: true)
            
            // Live background polling every 4 seconds
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 4_000_000_000) // 4 seconds
                if Task.isCancelled { break }
                await checkNotifications(isInitial: false)
            }
        }
    }
    
    func reset() {
        stopMonitoring()
        bannerDismissTask?.cancel()
        bannerDismissTask = nil
        knownNotificationIds.removeAll()
        activeBanner = nil
        unreadCount = 0
        showNotificationsSheet = false
    }

    func resetAndStartMonitoring() {
        reset()
        startMonitoring()
    }
    
    func stopMonitoring() {
        pollingTask?.cancel()
        pollingTask = nil
    }
    
    /// Polls backend for notifications and triggers banner if new/unread available.
    func checkNotifications(isInitial: Bool) async {
        guard let sid = currentStudentId, !sid.isEmpty else { return }
        do {
            let list = try await NotificationService.shared.fetchNotifications(studentId: sid, unreadOnly: true)
            print("[NotificationManager] Fetched \(list.count) unread notifications for student \(sid)")
            
            await MainActor.run {
                guard !Task.isCancelled, self.currentStudentId == sid else { return }
                self.unreadCount = list.count
                let currentIds = Set(list.map { $0.id })
                
                if isInitial {
                    // When student opens / logs in:
                    // If unread notifications exist, show a brief notification banner for ~3.5 seconds
                    if let newest = list.first {
                        print("[NotificationManager] Initial login found unread notification: \(newest.title)")
                        self.triggerBanner(notification: newest, duration: 3.5)
                    }
                    self.knownNotificationIds = currentIds
                    self.isFirstCheck = false
                } else {
                    // While student is actively using the app:
                    // If a teacher logs a note or schedules a meeting or sends broadcast RIGHT NOW:
                    let brandNewList = list.filter { !self.knownNotificationIds.contains($0.id) }
                    if let newestIncoming = brandNewList.first {
                        print("[NotificationManager] Real-time incoming notification: \(newestIncoming.title)")
                        // Immediately show banner for 3.5 seconds!
                        self.triggerBanner(notification: newestIncoming, duration: 3.5)
                    }
                    self.knownNotificationIds = currentIds
                }
            }
        } catch {
            print("[NotificationManager] Error fetching notifications: \(error)")
        }
    }
    
    /// Displays a floating top banner that automatically disappears after specified duration.
    func triggerBanner(notification: AppNotification, duration: Double = 3.5) {
        bannerDismissTask?.cancel()
        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
            self.activeBanner = notification
        }
        
        bannerDismissTask = Task {
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            if !Task.isCancelled {
                await MainActor.run {
                    withAnimation(.easeOut(duration: 0.35)) {
                        self.activeBanner = nil
                    }
                }
            }
        }
    }
    
    func dismissBanner() {
        bannerDismissTask?.cancel()
        withAnimation(.easeOut(duration: 0.25)) {
            self.activeBanner = nil
        }
    }
    
    func openNotificationCenter() {
        dismissBanner()
        showNotificationsSheet = true
    }
}
