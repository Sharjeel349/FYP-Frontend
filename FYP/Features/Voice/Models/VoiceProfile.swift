//
//  VoiceProfile.swift
//  FYP
//
//  Created for University AI Advisor Voice Settings.
//

import Foundation

struct VoiceListResponse: Codable {
    let status: String
    let total: Int
    let defaultVoice: String
    let defaultSampleText: String
    let recommendedVoices: [VoiceProfile]
    let allVoices: [VoiceProfile]
    
    enum CodingKeys: String, CodingKey {
        case status, total
        case defaultVoice = "default_voice"
        case defaultSampleText = "default_sample_text"
        case recommendedVoices = "recommended_voices"
        case allVoices = "all_voices"
    }
}

struct VoiceProfile: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let displayName: String
    let language: String
    let locale: String
    let gender: String
    let isRecommended: Bool
    let category: String
    let sampleUrl: String
    
    enum CodingKeys: String, CodingKey {
        case id, name, language, locale, gender, category
        case displayName = "display_name"
        case isRecommended = "is_recommended"
        case sampleUrl = "sample_url"
    }
}
