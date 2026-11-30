////
////  MessageBubble.swift
////  FYP
////
////  Created by Sharjeel Ahmed on 12/02/2026.
////
//
//import SwiftUI
//
//struct MessageBubble: View {
//    var message: ChatMessage
//    var bubbleWidth: CGFloat
//    
//    var body: some View {
//        HStack(alignment: .top) {
//            if message.isCurrentUser { Spacer() }
//            
//            VStack(alignment: .leading, spacing: 8) {
//                Text(LocalizedStringKey(message.text))
//                    .font(.system(size: 16))
//                    .foregroundColor(message.isCurrentUser ? message.actualColor : .black)
//                    .fixedSize(horizontal: false, vertical: true)
//                
//                HStack {
//                    if let voicePath = message.voiceFile {
//                        Button {
//                            playBotAudio(path: voicePath)
//                        } label: {
//                            Image(systemName: "speaker.wave.2.fill")
//                                .font(.title3)
//                                .foregroundColor(message.isCurrentUser ? .white.opacity(0.8) : .gradientStart)
//                        }
//                    }
//                    
//                    Spacer()
//                    
//                    Text(message.time)
//                        .font(.caption2)
//                        .foregroundColor(message.isCurrentUser ? .white.opacity(0.9) : .black)
//                }
//            }
//            .padding(16)
//            .background(
//                RoundedRectangle(cornerRadius: 12)
//                    .fill( Gradient(colors: message.isCurrentUser ?  [Color.gradientend, Color.gradientStart] : [Color.white, Color.gray.opacity(0.8)]))
//                    .shadow(color: .black.opacity(0.05),
//                        radius: 5, x: 0, y: 2)
//                           
//            )
//            .frame(maxWidth: bubbleWidth, alignment: message.isCurrentUser ? .trailing : .leading)
//            
//            if !message.isCurrentUser { Spacer() }
//        }
//    }
//    
//    private func playBotAudio(path: String) {
//       
//        let network = NetworkManager()
//        let fullURLString = network.baseURL + path
//        
//        guard let url = URL(string: fullURLString) else { return }
//        
//        let playerItem = AVPlayerItem(url: url)
//        audioPlayer = AVPlayer(playerItem: playerItem)
//        audioPlayer?.play()
////    }
//}
//
//
//
import SwiftUI
import Foundation
import AVFoundation

struct MessageBubble: View {
    var message: ChatMessage
    var bubbleWidth: CGFloat
    @State private var player: AVPlayer? // Local player for this bubble
    @State private var isPlaying: Bool = false

    var body: some View {
        HStack(alignment: .top) {
            if message.isCurrentUser { Spacer() }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(LocalizedStringKey(message.text))
                    .font(.system(size: 16))
                    .foregroundColor(.black)
                    .fixedSize(horizontal: false, vertical: true)
                
                HStack {
                    // Only show the speaker button if there is a voice file
                    if let path = message.voiceFile {
                        Button {
                            toggleAudio(path: path)
                        } label: {
                            Image(systemName: isPlaying ? "stop.circle.fill" : "speaker.wave.2.fill")
                                .font(.title3)
                                .foregroundColor(isPlaying ? .red : .blue)
                        }
                    }
                    
                    Spacer()
                    
                    Text(message.time)
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
                    .overlay(
                        Group {
                            if message.isCurrentUser {
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(message.actualColor, lineWidth: 4)
                            }
                        }
                    )
                    .shadow(color: message.isCurrentUser ? message.actualColor.opacity(0.15) : Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
            )
            .frame(maxWidth: bubbleWidth, alignment: message.isCurrentUser ? .trailing : .leading)
            .onDisappear {
                stopAudio()
            }
            
            if !message.isCurrentUser { Spacer() }
        }
    }

    private func toggleAudio(path: String) {
        if isPlaying {
            stopAudio()
            return
        }

        let network = NetworkManager()
        guard let base = URL(string: network.baseURL) else { return }
        let url = base.appendingPathComponent(path)

        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)

        let playerItem = AVPlayerItem(url: url)
        self.player = AVPlayer(playerItem: playerItem)

        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: playerItem,
            queue: .main
        ) { _ in
            self.isPlaying = false
            self.player = nil
        }

        self.player?.play()
        self.isPlaying = true
    }

    private func stopAudio() {
        self.player?.pause()
        self.player = nil
        self.isPlaying = false
    }
}
