//
//  PsychiatristModels.swift
//  FYP
//
//  Data models for the Psychiatrist & Student Mental Health Portal.
//

import Foundation
import SwiftUI

struct PsychiatristDashboardResponse: Codable {
    let totalStressedStudents: Int
    let severeStressStudents: Int
    let moderateStressStudents: Int
    let mildStressStudents: Int
    let totalStressEvents: Int
    let students: [StressedStudentItem]
    
    enum CodingKeys: String, CodingKey {
        case totalStressedStudents = "total_stressed_students"
        case severeStressStudents = "severe_stress_students"
        case moderateStressStudents = "moderate_stress_students"
        case mildStressStudents = "mild_stress_students"
        case totalStressEvents = "total_stress_events"
        case students
    }
}

struct StressedStudentItem: Codable, Identifiable {
    var id: String { studentId }
    let studentId: String
    let name: String
    let email: String?
    let semester: String
    let sectionCode: String
    let cgpa: Double?
    let stressEventsCount: Int
    let eegStressCount: Int
    let chatStressCount: Int
    let peakStressLevel: String
    let latestStressState: String
    let latestStressAt: String?
    let latestStressTimeAgo: String
    let eegSessionsCount: Int
    
    enum CodingKeys: String, CodingKey {
        case studentId = "student_id"
        case name, email, semester
        case sectionCode = "section_code"
        case cgpa
        case stressEventsCount = "stress_events_count"
        case eegStressCount = "eeg_stress_count"
        case chatStressCount = "chat_stress_count"
        case peakStressLevel = "peak_stress_level"
        case latestStressState = "latest_stress_state"
        case latestStressAt = "latest_stress_at"
        case latestStressTimeAgo = "latest_stress_time_ago"
        case eegSessionsCount = "eeg_sessions_count"
    }
}

struct EEGDataPoint: Codable, Identifiable {
    var id: Int { eegDataId }
    let eegDataId: Int
    let timestamp: String?
    let elapsedSeconds: Double
    let alphaPower: Double
    let betaPower: Double
    let thetaPower: Double
    let ratio: Double
    let mindState: String
    
    enum CodingKeys: String, CodingKey {
        case eegDataId = "eeg_data_id"
        case timestamp
        case elapsedSeconds = "elapsed_seconds"
        case alphaPower = "alpha_power"
        case betaPower = "beta_power"
        case thetaPower = "theta_power"
        case ratio
        case mindState = "mind_state"
    }
}

struct EEGEpochState: Codable, Identifiable {
    var id: Int { eegStateId }
    let eegStateId: Int
    let mindState: String
    let timestamp: String?
    
    enum CodingKeys: String, CodingKey {
        case eegStateId = "eeg_state_id"
        case mindState = "mind_state"
        case timestamp
    }
}

struct StudentEEGSession: Codable, Identifiable {
    var id: Int { sessionId }
    let sessionId: Int
    let title: String
    let startTime: String?
    let totalPoints: Int
    let stressPoints: Int
    let avgRatio: Double
    let peakRatio: Double
    let dominantState: String
    let dataPoints: [EEGDataPoint]
    let epochStates: [EEGEpochState]
    
    enum CodingKeys: String, CodingKey {
        case sessionId = "session_id"
        case title
        case startTime = "start_time"
        case totalPoints = "total_points"
        case stressPoints = "stress_points"
        case avgRatio = "avg_ratio"
        case peakRatio = "peak_ratio"
        case dominantState = "dominant_state"
        case dataPoints = "data_points"
        case epochStates = "epoch_states"
    }
}

struct StressedMessageItem: Codable, Identifiable {
    var id: Int { messageId }
    let messageId: Int
    let sessionId: Int
    let sessionTitle: String
    let sender: String
    let messageText: String
    let emotion: String
    let timestamp: String?
    let timeAgo: String
    
    enum CodingKeys: String, CodingKey {
        case messageId = "message_id"
        case sessionId = "session_id"
        case sessionTitle = "session_title"
        case sender
        case messageText = "message_text"
        case emotion
        case timestamp
        case timeAgo = "time_ago"
    }
}

// MARK: - Shared Stress State Styling Helper
enum StressColorHelper {
    static func color(for state: String) -> Color {
        let upper = state.uppercased()
        if upper.contains("SEVERE") || upper == "STRESSED" {
            return Color(red: 0.90, green: 0.22, blue: 0.25) // Crimson Red
        } else if upper.contains("MODERATE") {
            return Color(red: 0.95, green: 0.48, blue: 0.12) // Orange
        } else if upper.contains("MILD") {
            return Color(red: 0.92, green: 0.68, blue: 0.08) // Amber
        } else if upper.contains("FOCUS") {
            return Color(red: 0.04, green: 0.68, blue: 0.82) // Cyan
        } else if upper.contains("CALM") {
            return Color(red: 0.06, green: 0.70, blue: 0.48) // Emerald
        }
        return Color(red: 0.42, green: 0.48, blue: 0.56) // Slate
    }
    
    static func shortDate(from iso: String?) -> String {
        guard let iso = iso, !iso.isEmpty else { return "" }
        // Handle formats like "2026-11-07T19:44:20.707084"
        let trimmed = iso.components(separatedBy: ".").first ?? iso
        let inFmt = DateFormatter()
        inFmt.locale = Locale(identifier: "en_US_POSIX")
        inFmt.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        if let date = inFmt.date(from: trimmed) {
            let outFmt = DateFormatter()
            outFmt.dateFormat = "MMM d, h:mm a"
            return outFmt.string(from: date)
        }
        return String(iso.prefix(16)).replacingOccurrences(of: "T", with: " ")
    }
}
