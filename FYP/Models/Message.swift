//
//  Message.swift
//  FYP
//
//  Created by Sharjeel Ahmed on 12/02/2026.
//

import Foundation
import SwiftUI
import Combine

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
            switch textColor.lowercased() {
            case "red": return .red
            case "green": return .green
            default: return .black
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
