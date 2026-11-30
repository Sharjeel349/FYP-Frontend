//
//  Message.swift
//  FYP
//
//  Created by Sharjeel Ahmed on 12/02/2026.
//

import Foundation
import SwiftUI

struct ChatMessage: Identifiable, Codable {
    let id = UUID()
    let text: String
    let time: String
    let isCurrentUser: Bool
    let textColor: String
    let voiceFile: String?

    enum CodingKeys: String, CodingKey {
        case text, time, isCurrentUser, textColor, voiceFile
    }
    
    var actualColor: Color {
        switch textColor.lowercased().trimmingCharacters(in: .whitespacesAndNewlines) {
        case "green", "calm":
            return Color(red: 0.06, green: 0.73, blue: 0.51) // Emerald Green
        case "cyan", "teal", "focused":
            return Color(red: 0.04, green: 0.71, blue: 0.85) // Bright Cyan / Focused
        case "yellow", "amber", "mild stress":
            return Color(red: 0.96, green: 0.75, blue: 0.10) // Amber Yellow / Mild Stress
        case "orange", "moderate stress":
            return Color(red: 0.98, green: 0.55, blue: 0.15) // Vibrant Orange / Moderate Stress
        case "red", "severe stress", "stressed":
            return Color(red: 0.94, green: 0.27, blue: 0.27) // Crimson Red / Severe Stress
        case "blue", "neutral":
            return Color(red: 0.23, green: 0.51, blue: 0.96) // Blue / Neutral
        default:
            return Color(red: 0.23, green: 0.51, blue: 0.96) // Blue / Neutral fallback
        }
    }
}

struct APIChatMessage: Codable {
    let message_id: Int
    let sender: String
    let message_text: String?
    let voice_file: String?
    let timestamp: String?
    let emotion: String
}
