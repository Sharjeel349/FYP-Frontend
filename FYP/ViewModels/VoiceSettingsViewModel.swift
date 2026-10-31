//
//  VoiceSettingsViewModel.swift
//  FYP
//
//  ViewModel for Voice Settings bottom sheet preview & persistence.
//

import Foundation
import SwiftUI
import AVFoundation
import Combine

@MainActor
class VoiceSettingsViewModel: ObservableObject {
    @Published var voices: [VoiceProfile] = []
    @Published var selectedVoice: VoiceProfile?
    @Published var selectedSpeed: String = "1.0x"
    @Published var isLoading: Bool = false
    @Published var isPlaying: Bool = false
    @Published var currentTimeText: String = "0:00"
    @Published var durationText: String = "0:08"
    @Published var errorMessage: String?
    @Published var isSaved: Bool = false
    
    private var player: AVPlayer?
    private var timeObserver: Any?
    
    let sampleText = "Hi, I'm your university advisor. How can I help you? Assalamu alaikum, mein ap ka university advisor hon, mein ap ki kaisy madad kr sakta ho"
    
    init() {
        loadVoices()
    }
    
    deinit {
        if let observer = timeObserver {
            player?.removeTimeObserver(observer)
        }
    }
    
    func loadVoices() {
        isLoading = true
        guard let url = URL(string: "\(NetworkManager.baseURL)/voices") else { return }
        
        Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                let decoded = try JSONDecoder().decode(VoiceListResponse.self, from: data)
                self.voices = decoded.recommendedVoices
                
                let savedVoiceName = UserDefaults.standard.string(forKey: "preferred_voice") ?? decoded.defaultVoice
                self.selectedVoice = self.voices.first { $0.name == savedVoiceName } ?? self.voices.first
                self.isLoading = false
            } catch {
                self.errorMessage = "Failed to load voices"
                self.isLoading = false
            }
        }
    }
    
    func togglePlayAudio() {
        guard let voice = selectedVoice else { return }
        
        if isPlaying {
            player?.pause()
            isPlaying = false
            return
        }
        
        guard let audioUrl = URL(string: "\(NetworkManager.baseURL)/voices/preview?voice=\(voice.name)") else { return }
        
        player = AVPlayer(url: audioUrl)
        setupTimeObserver()
        
        let rateFloat: Float = selectedSpeed == "0.9x" ? 0.9 : (selectedSpeed == "1.2x" ? 1.2 : 1.0)
        player?.play()
        player?.rate = rateFloat
        isPlaying = true
        
        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: player?.currentItem,
            queue: .main
        ) { [weak self] _ in
            self?.isPlaying = false
            self?.currentTimeText = "0:00"
            self?.player?.seek(to: .zero)
        }
    }
    
    private func setupTimeObserver() {
        let interval = CMTime(seconds: 0.5, preferredTimescale: 600)
        timeObserver = player?.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self = self else { return }
            let currentSec = Int(time.seconds)
            self.currentTimeText = String(format: "0:%02d", currentSec)
            
            if let duration = self.player?.currentItem?.duration.seconds, !duration.isNaN {
                self.durationText = String(format: "0:%02d", Int(duration))
            }
        }
    }
    
    func savePreference(onSuccess: @escaping () -> Void) {
        guard let voice = selectedVoice else { return }
        UserDefaults.standard.set(voice.name, forKey: "preferred_voice")
        
        let studentId = UserDefaults.standard.string(forKey: "student_id") ?? "2023-ARID-0274"
        guard let url = URL(string: "\(NetworkManager.baseURL)/student/\(studentId)/voice-preference") else {
            onSuccess()
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: ["preferred_voice": voice.name])
        
        Task {
            _ = try? await URLSession.shared.data(for: request)
            self.isSaved = true
            try? await Task.sleep(nanoseconds: 400_000_000)
            onSuccess()
        }
    }
}
