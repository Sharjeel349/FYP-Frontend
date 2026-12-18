import AVFoundation
import Combine
import Foundation
import SwiftUI


@MainActor
class VoiceViewModel: NSObject, ObservableObject {
    @Published var isRecording = false
    @Published var secondsElapsed = 0
    @Published var isUploading = false
    @Published var statusText = ""
    @Published var liveTranscript = ""
    @Published var liveReply = ""
    @Published var lastError: String?
    @Published var newVoiceResponse: VoiceResponse?
    @Published var inputText: String = ""

    var sessionId: Int?

    private var requestTask: Task<Void, Never>?
    private var audioRecorder: AVAudioRecorder?
    private var timer: Timer?
    private var audioURL: URL?
    private var audioPlayer: AVPlayer?

    func endSession() {
        requestTask?.cancel()
        requestTask = nil
        cancelRecording()
        audioPlayer?.pause()
        audioPlayer = nil
        sessionId = nil
        isUploading = false
    }

    func toggleRecording() {
        isRecording ? stopRecording() : startRecording()
    }

    func cancelRecording() {
        audioRecorder?.stop()
        isRecording = false
        stopTimer()
        clearLivePreview()
    }

    func sendTextMessage(text: String? = nil) {
        let content = (text ?? inputText).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !content.isEmpty else { return }

        inputText = ""
        isUploading = true
        statusText = "Advisor is thinking..."
        liveTranscript = content
        liveReply = ""
        lastError = nil

        requestTask = Task {
            do {
                try Task.checkCancellation()
                var activeId = sessionId
                if activeId == nil {
                    guard let studentId = UserDefaults.standard.string(
                        forKey: "student_id"
                    ) else {
                        throw NSError(
                            domain: "TextChat",
                            code: 1,
                            userInfo: [
                                NSLocalizedDescriptionKey: "No student account is available."
                            ]
                        )
                    }
                    activeId = try await ChatService.shared.createNewSession(
                        studentId: studentId
                    )
                    try Task.checkCancellation()
                    sessionId = activeId
                }

                guard let finalSessionId = activeId else {
                    throw NSError(
                        domain: "TextChat",
                        code: 2,
                        userInfo: [NSLocalizedDescriptionKey: "No chat session is available."]
                    )
                }

                let studentId = UserDefaults.standard.string(forKey: "student_id")
                let response = try await ChatService.shared.sendTextMessage(
                    sessionId: finalSessionId,
                    message: content,
                    studentId: studentId
                )
                try Task.checkCancellation()
                newVoiceResponse = response
                isUploading = false
                statusText = ""
            } catch {
                isUploading = false
                statusText = ""
                lastError = error.localizedDescription
            }
        }
    }

    private func startRecording() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playAndRecord, mode: .default)
        try? session.setActive(true)

        let directory = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]
        audioURL = directory.appendingPathComponent("input.m4a")

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 16_000,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        do {
            guard let audioURL else { return }
            audioRecorder = try AVAudioRecorder(url: audioURL, settings: settings)
            audioRecorder?.record()
            isRecording = true
            lastError = nil
            startTimer()
            if MuseManager.shared.isConnected {
                MuseManager.shared.startStreamingData()
            }
        } catch {
            lastError = "Microphone recording could not start."
        }
    }

    private func stopRecording() {
        audioRecorder?.stop()
        isRecording = false
        stopTimer()
        uploadVoice(emotion: "Neutral")
    }

    private func uploadVoice(emotion: String) {
        guard let audioURL,
              let data = try? Data(contentsOf: audioURL) else {
            lastError = "The recorded audio could not be read."
            return
        }

        isUploading = true
        statusText = "Uploading voice..."
        liveTranscript = ""
        liveReply = ""
        lastError = nil

        requestTask = Task {
            do {
                try Task.checkCancellation()
                var activeId = sessionId
                if activeId == nil {
                    guard let studentId = UserDefaults.standard.string(
                        forKey: "student_id"
                    ) else {
                        throw NSError(
                            domain: "Voice",
                            code: 1,
                            userInfo: [
                                NSLocalizedDescriptionKey: "No student account is available."
                            ]
                        )
                    }
                    activeId = try await ChatService.shared.createNewSession(
                        studentId: studentId
                    )
                    try Task.checkCancellation()
                    sessionId = activeId
                }

                guard let finalSessionId = activeId else {
                    throw NSError(
                        domain: "Voice",
                        code: 2,
                        userInfo: [NSLocalizedDescriptionKey: "No chat session is available."]
                    )
                }

                let response = try await VoiceService.shared.uploadVoice(
                    sessionId: finalSessionId,
                    fileData: data,
                    fileName: "user_voice.m4a",
                    emotion: emotion
                ) { [weak self] event in
                    self?.handleStreamEvent(event)
                }

                try Task.checkCancellation()
                if let botAudioUrl = response.botAudioUrl {
                    playBotAudio(path: botAudioUrl)
                }
                newVoiceResponse = response
                isUploading = false
                statusText = ""
            } catch {
                isUploading = false
                statusText = ""
                lastError = error.localizedDescription
            }
        }
    }

    private func handleStreamEvent(_ event: VoiceStreamEvent) {
        switch event.type {
        case "status":
            statusText = event.message ?? "Processing..."
        case "transcript":
            liveTranscript = event.text ?? ""
            statusText = "Preparing academic advice..."
        case "reply_start":
            liveReply = ""
            statusText = "Advisor is replying..."
        case "token":
            liveReply += event.text ?? ""
        case "reply_complete":
            if let completedText = event.text {
                liveReply = completedText
            }
            statusText = "Preparing voice reply..."
        default:
            break
        }
    }

    func clearLivePreview() {
        liveTranscript = ""
        liveReply = ""
        lastError = nil
    }

    private func playBotAudio(path: String) {
        let fullURLString = NetworkManager().baseURL + path
        guard let url = URL(string: fullURLString) else { return }

        audioPlayer = AVPlayer(playerItem: AVPlayerItem(url: url))
        audioPlayer?.play()
    }

    private func startTimer() {
        secondsElapsed = 0
        timer = Timer.scheduledTimer(
            timeInterval: 1,
            target: self,
            selector: #selector(timerDidFire),
            userInfo: nil,
            repeats: true
        )
    }

    @objc private func timerDidFire() {
        secondsElapsed += 1
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}
