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

    var body: some View {
        HStack(alignment: .top) {
            if message.isCurrentUser { Spacer() }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(LocalizedStringKey(message.text))
                    .font(.system(size: 16))
                    // FIX: Use the computed actualColor property here
                    .foregroundColor(message.isCurrentUser ? message.actualColor : .black)
                    .fixedSize(horizontal: false, vertical: true)
                
                HStack {
                    // Only show the speaker button if there is a voice file
                    if let path = message.voiceFile {
                        Button {
                            playMessageAudio(path: path)
                        } label: {
                            Image(systemName: "speaker.wave.2.fill")
                                .font(.title3)
                                .foregroundColor(message.isCurrentUser ? .white.opacity(0.8) : .blue)
                        }
                    }
                    
                    Spacer()
                    
                    Text(message.time)
                        .font(.caption2)
                        .foregroundColor(message.isCurrentUser ? .white.opacity(0.9) : .black)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(message.isCurrentUser ?
                          Gradient(colors: [Color.gradientend, Color.gradientStart]) :
                          Gradient(colors: [Color.white, Color.gray.opacity(0.1)]))
                    .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
            )
            .frame(maxWidth: bubbleWidth, alignment: message.isCurrentUser ? .trailing : .leading)
            
            if !message.isCurrentUser { Spacer() }
        }
    }

    private func playMessageAudio(path: String) {
        let network = NetworkManager()
//        let fullURLString = network.baseURL + path
        guard let base = URL(string: network.baseURL) else { return }
        let url = base.appendingPathComponent(path)
        
        //guard let url = URL(string: fullURLString) else { return }
        
        let playerItem = AVPlayerItem(url: url)
        self.player = AVPlayer(playerItem: playerItem)
        self.player?.play()
    }
}
