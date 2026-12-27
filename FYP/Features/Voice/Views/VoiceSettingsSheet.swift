//
//  VoiceSettingsSheet.swift
//  FYP
//
//  Created for University AI Advisor Voice Settings bottom sheet.
//

import SwiftUI

struct VoiceSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = VoiceSettingsViewModel()
    
    let cardGradient = LinearGradient(
        gradient: Gradient(colors: [
            Color(red: 0.14, green: 0.36, blue: 0.58),
            Color(red: 0.04, green: 0.11, blue: 0.18)
        ]),
        startPoint: .top,
        endPoint: .bottom
    )
    
    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color.gray.opacity(0.3))
                .frame(width: 44, height: 5)
                .padding(.top, 12)
                .padding(.bottom, 16)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    // MARK: - 1. Title & Header
                    HStack {
                        Text("Advisor Voice Settings")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                        
                        HStack(spacing: 4) {
                            Image(systemName: "wand.and.stars")
                                .font(.caption2)
                            Text("AI TTS")
                                .font(.caption2)
                                .fontWeight(.bold)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.1))
                        .foregroundColor(.blue)
                        .cornerRadius(12)
                        
                        Spacer()
                        
                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.gray)
                                .padding(8)
                                .background(Color.gray.opacity(0.12))
                                .clipShape(Circle())
                        }
                    }
                    
                    Text("Select your preferred AI advisor voice for speech responses")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    // MARK: - 2. Voice Profiles Header
                    HStack {
                        Text("AVAILABLE VOICE PROFILES")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.gray)
                        Spacer()
                        Text("\(viewModel.voices.count) Available")
                            .font(.caption)
                            .foregroundColor(Color(red: 0.14, green: 0.36, blue: 0.58))
                            .fontWeight(.semibold)
                    }
                    .padding(.top, 4)
                    
                    // Horizontal Voice Cards
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(viewModel.voices) { voice in
                                voiceProfileCard(voice)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    
                    // MARK: - 3. Audition Speech Sample Card
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Circle()
                                .fill(Color.blue)
                                .frame(width: 8, height: 8)
                            Text("Audition Speech Sample")
                                .font(.subheadline)
                                .fontWeight(.bold)
                            
                            Spacer()
                            
                            if let selected = viewModel.selectedVoice {
                                Text("\(selected.name) (\(selected.language.prefix(12)))")
                                    .font(.caption2)
                                    .foregroundColor(.blue)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.blue.opacity(0.1))
                                    .cornerRadius(8)
                            }
                        }
                        
                        // Quote Box with Icon
                        HStack(alignment: .top, spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Color(red: 0.14, green: 0.36, blue: 0.58))
                                    .frame(width: 32, height: 32)
                                Image(systemName: "graduationcap.fill")
                                    .foregroundColor(.white)
                                    .font(.system(size: 14))
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text(viewModel.sampleText)
                                    .font(.footnote)
                                    .foregroundColor(.black.opacity(0.85))
                                    .lineSpacing(3)
                                
                                HStack {
                                    Text("Tone: Professional & Empathetic")
                                        .font(.caption2)
                                        .foregroundColor(.gray)
                                    Spacer()
                                    Text("Speed: \(viewModel.selectedSpeed) • Pitch: Natural")
                                        .font(.caption2)
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                        .padding(14)
                        .background(Color.blue.opacity(0.04))
                        .cornerRadius(12)
                        
                        // Waveform Player Bar
                        HStack(spacing: 16) {
                            Button(action: {
                                viewModel.togglePlayAudio()
                            }) {
                                ZStack {
                                    Circle()
                                        .fill(cardGradient)
                                        .frame(width: 44, height: 44)
                                    Image(systemName: viewModel.isPlaying ? "pause.fill" : "play.fill")
                                        .foregroundColor(.white)
                                        .font(.system(size: 18))
                                }
                            }
                            
                            waveformAnimation
                            
                            Spacer()
                            
                            Text("\(viewModel.currentTimeText)  /  \(viewModel.durationText)")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.gray)
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
                    }
                    .padding(16)
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
                    
                    // MARK: - 4. Speech Rate Selector
                    HStack {
                        Image(systemName: "slider.horizontal.3")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Text("Speech Rate")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        
                        Spacer()
                        
                        HStack(spacing: 8) {
                            ForEach(["0.9x", "1.0x", "1.2x"], id: \.self) { speed in
                                Button(action: {
                                    viewModel.selectedSpeed = speed
                                }) {
                                    Text(speed)
                                        .font(.caption)
                                        .fontWeight(viewModel.selectedSpeed == speed ? .bold : .medium)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(
                                            viewModel.selectedSpeed == speed
                                            ? cardGradient
                                            : LinearGradient(colors: [Color.gray.opacity(0.1)], startPoint: .top, endPoint: .bottom)
                                        )
                                        .foregroundColor(viewModel.selectedSpeed == speed ? .white : .black)
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(Color.white)
                    .cornerRadius(12)
                    
                    // MARK: - 5. Primary Save Button
                    Button(action: {
                        viewModel.savePreference {
                            dismiss()
                        }
                    }) {
                        HStack {
                            Image(systemName: "checkmark")
                                .font(.system(size: 14, weight: .bold))
                            Text(viewModel.isSaved ? "Saved!" : "Save as Preferred Voice")
                                .fontWeight(.bold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(cardGradient)
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 4)
                    }
                    
                    Button(action: { dismiss() }) {
                        Text("Cancel")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity)
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .background(Color(red: 0.95, green: 0.96, blue: 0.98))
    }
    
    @ViewBuilder
    private func voiceProfileCard(_ voice: VoiceProfile) -> some View {
        let isSelected = viewModel.selectedVoice?.id == voice.id
        
        Button(action: {
            viewModel.selectedVoice = voice
        }) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(isSelected ? Color.white.opacity(0.2) : Color.gray.opacity(0.15))
                        .frame(width: 38, height: 38)
                    Image(systemName: "person.fill")
                        .foregroundColor(isSelected ? .white : .gray)
                        .font(.system(size: 16))
                }
                
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 4) {
                        Text(voice.name)
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(isSelected ? .white : .black)
                        
                        if voice.isRecommended {
                            Image(systemName: "star.fill")
                                .font(.system(size: 10))
                                .foregroundColor(.yellow)
                        }
                    }
                    
                    Text(voice.category.prefix(16))
                        .font(.caption2)
                        .foregroundColor(isSelected ? .white.opacity(0.8) : .gray)
                }
                
                if isSelected {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 8, height: 8)
                        .padding(.leading, 6)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                isSelected ? cardGradient : LinearGradient(colors: [.white], startPoint: .top, endPoint: .bottom)
            )
            .cornerRadius(24)
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(isSelected ? Color.clear : Color.gray.opacity(0.2), lineWidth: 1)
            )
            .shadow(color: .black.opacity(isSelected ? 0.1 : 0.03), radius: 4, x: 0, y: 2)
        }
    }
    
    private var waveformAnimation: some View {
        HStack(spacing: 3) {
            ForEach(0..<18) { index in
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color(red: 0.14, green: 0.36, blue: 0.58).opacity(viewModel.isPlaying ? 0.9 : 0.4))
                    .frame(
                        width: 3,
                        height: viewModel.isPlaying
                        ? CGFloat([12, 24, 18, 30, 14, 26, 20, 16, 28, 22, 14, 25, 18, 30, 12, 20, 15, 22][index % 18])
                        : 8
                    )
            }
        }
    }
}
