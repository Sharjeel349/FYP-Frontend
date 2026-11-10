//
//  VoiceResponse.swift
//  FYP
//
//  Created by Sharjeel Ahmed on 22/04/2026.
//

import Foundation
import Combine
import SwiftUI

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
enum Emotion: String {
    case neutral = "Neutral"
    case calm = "Calm"
    case focused = "Focused"
    case mildStress = "Mild Stress"
    case moderateStress = "Moderate Stress"
    case severeStress = "Severe Stress"
    
    // Legacy uppercase fallbacks
    case calmLegacy = "CALM"
    case stressedLegacy = "STRESSED"
}

func getColor(for emotion: String) -> UIColor {
    let normalized = emotion.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    switch normalized {
    case "calm":
        // Green
        return UIColor(red: 0.06, green: 0.73, blue: 0.51, alpha: 1.0)
    case "focused":
        // Cyan / Bright Teal
        return UIColor(red: 0.04, green: 0.71, blue: 0.85, alpha: 1.0)
    case "mild stress":
        // Amber / Yellow
        return UIColor(red: 0.96, green: 0.75, blue: 0.10, alpha: 1.0)
    case "moderate stress":
        // Vibrant Orange
        return UIColor(red: 0.98, green: 0.55, blue: 0.15, alpha: 1.0)
    case "severe stress", "stressed":
        // Crimson Red
        return UIColor(red: 0.94, green: 0.27, blue: 0.27, alpha: 1.0)
    default:
        // Neutral / Balanced (System Blue)
        return UIColor(red: 0.23, green: 0.51, blue: 0.96, alpha: 1.0)
    }
}
