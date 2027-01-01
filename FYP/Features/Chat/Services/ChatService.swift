//
//  ChatService.swift
//  FYP
//
//  Created by Sharjeel Ahmed on 01/04/2026.
//

import Foundation
struct NewSessionResponse: Codable {
    let session_id: Int
    let title: String?
}

class ChatService {
    static let shared = ChatService()
    private let network = NetworkManager()
    
    func fetchChatSessions(studentId: String) async throws -> [ChatSession] {
        let data = try await network.request(url: "/student/\(studentId)/chat-sessions", method: "GET")
        return try JSONDecoder().decode([ChatSession].self, from: data)
    }
    
    func fetchMessages(for sessionId: Int) async throws -> [ChatMessage] {
        let data = try await network.request(url: "/chat/\(sessionId)/messages", method: "GET")
        let apiMessages = try JSONDecoder().decode([APIChatMessage].self, from: data)
        
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "hh:mm a"
        
        var uiMessages: [ChatMessage] = []
        
        for msg in apiMessages {
            let isUser = (msg.sender == "User")
            let text = msg.message_text ?? ""
            let emotion = msg.emotion
            
            var timeString = ""
            if let timeRaw = msg.timestamp,
               let cleanRaw = timeRaw.components(separatedBy: ".").first,
               let date = inputFormatter.date(from: cleanRaw) {
                timeString = outputFormatter.string(from: date)
            }
            
            let chatBubble = ChatMessage(
                text: text,
                time: timeString,
                isCurrentUser: isUser,
                textColor: Self.emotionToColorName(emotion),
                voiceFile: msg.voice_file
            )
            uiMessages.append(chatBubble)
        }
        return uiMessages
    }

    static func emotionToColorName(_ emotion: String) -> String {
        let norm = emotion.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        switch norm {
        case "calm": return "green"
        case "focused": return "cyan"
        case "mild stress": return "yellow"
        case "moderate stress": return "orange"
        case "severe stress", "stressed": return "red"
        case "neutral": return "blue"
        default: return "black"
        }
    }
    
    func createNewSession(studentId: String) async throws -> Int {
        let requestBody: [String: Any] = [
            "student_id": studentId,
            "title": "New Advisor Session"
        ]
        let data = try await network.request(url: "/chat-sessions", method: "POST", body: requestBody)
        let newSession = try JSONDecoder().decode(NewSessionResponse.self, from: data)
        return newSession.session_id
    }

    func sendTextMessage(sessionId: Int, message: String, emotion: String = "Neutral", studentId: String? = nil) async throws -> VoiceResponse {
        var body: [String: Any] = [
            "message": message,
            "emotion": emotion
        ]
        if let studentId = studentId {
            body["student_id"] = studentId
        }
        let data = try await network.request(url: "/\(sessionId)/text", method: "POST", body: body,
                                             bearerToken: AuthService.shared.advisorToken)
        return try JSONDecoder().decode(VoiceResponse.self, from: data)
    }
}
