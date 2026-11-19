//
//  VoiceResponse.swift
//  FYP
//
//  Created by Sharjeel Ahmed on 22/04/2026.
//

import Foundation

// 1. Create a model to decode the API response
struct VoiceResponse: Codable ,Equatable{
    let userText: String
    let botText: String
    let userAudioUrl: String?
    let botAudioUrl: String?
    let emotion: String
    
    // Map the Swift variables to your Python JSON keys
    enum CodingKeys: String, CodingKey {
        case userText = "user_text"
        case botText = "bot_text"
        case userAudioUrl = "user_audio_url"
        case botAudioUrl = "bot_audio_url"
        case emotion = "user_emotion"
    }
}

struct VoiceStreamEvent: Decodable {
    let type: String
    let message: String?
    let text: String?
    let detectedLanguage: String?
    let responseLanguage: String?
    let data: VoiceResponse?

    enum CodingKeys: String, CodingKey {
        case type, message, text, data
        case detectedLanguage = "detected_language"
        case responseLanguage = "response_language"
    }
}
