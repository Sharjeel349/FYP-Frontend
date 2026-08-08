//
//  VoiceBar.swift
//  FYP
//
//  Created by Sharjeel Ahmed on 12/02/2026.
//



import SwiftUI
import Combine

struct VoiceInputBar: View {
    // Moved outside of 'body' so it doesn't get destroyed on UI updates
    @StateObject private var vm = VoiceViewModel()
    //@ObservedObject var museManager = MuseManager.shared
    @Binding var sessionId: Int?
    @Binding var messages: [ChatMessage]
    
    var body: some View {
        VStack(spacing: 5) {
            HStack {
                Button(action: {
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 24))
                            .foregroundColor(.green)
                    }
                    .padding(.leading, 30) // Kept your original padding
                }
                Spacer()
                
                // Mic Button (Centered)
                Button {
                    vm.toggleRecording()
                } label: {
                    ZStack {
                        Circle()
                            .fill(vm.isRecording ? Color.red : Color.white)
                            .frame(width: 60, height: 60)
                            .shadow(radius: 4)
                        
                        Image(systemName: vm.isRecording ? "stop.fill" : "mic")
                            .font(.title2)
                            .foregroundColor(vm.isRecording ? .white : .black)
                    }
                }
                .disabled(vm.isUploading)
                .opacity(vm.isUploading ? 0.6 : 1)
                .offset(y: 0) // Slight pop-up effect
                
                Spacer()
                
                // Empty view to balance the layout centered
                Color.clear
                    .frame(width: 24, height: 24)
                    .padding(.trailing, 30)
            }
            .frame(height: 80)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.gradientStart, Color.gradientend]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            )
            
            // Dynamic Status Display Below the Bar
            if vm.isRecording {
                // Show Timer while recording
                Text(String(format: "%02d:%02d", vm.secondsElapsed / 60, vm.secondsElapsed % 60))
                    .font(.system(.caption, design: .monospaced))
                    .foregroundColor(.black)
                    .padding(.bottom, 5)
            } else if vm.isUploading {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        ProgressView()
                            .progressViewStyle(
                                CircularProgressViewStyle(tint: .black)
                            )
                        Text(vm.statusText.isEmpty ? "Processing..." : vm.statusText)
                            .font(.caption)
                            .foregroundColor(.black)
                    }

                    if !vm.liveTranscript.isEmpty {
                        Text("You: \(vm.liveTranscript)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }

                    if !vm.liveReply.isEmpty {
                        Text(vm.liveReply)
                            .font(.callout)
                            .foregroundColor(.black)
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.white.opacity(0.7))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 5)
            } else if let error = vm.lastError {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(.bottom, 5)
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 5)
        .padding(.top)
        .background(
            Rectangle()
                .fill(Color.main)
        )
        .shadow(radius: 2, x: 0, y: -2)
        // 1. Pass the initial ID when the view loads
        .onAppear {
                    vm.sessionId = sessionId
                }
        .onChange(of: vm.newVoiceResponse) {
                    // Read directly from the ViewModel!
                    guard let response = vm.newVoiceResponse else { return }
                    
                    // Grab the current time
                    let formatter = DateFormatter()
                    formatter.dateFormat = "hh:mm a"
                    let timeStr = formatter.string(from: Date())
            
                    let emotion = response.emotion.uppercased()
                    let bubbleColor = (emotion == "CALM") ? "green" : (emotion == "STRESSED" ? "red" : "black")
                    
                    // Create the User Bubble
                    let userMessage = ChatMessage(
                        text: response.userText,
                        time: timeStr,
                        isCurrentUser: true,
                        textColor: bubbleColor,
                        voiceFile: response.userAudioUrl)
                    
                    // Create the Bot Bubble
                        let botMessage = ChatMessage(text: response.botText, time: timeStr, isCurrentUser: false, textColor: "black",voiceFile: response.botAudioUrl)
                    
                    // Push them to the screen instantly!
                    withAnimation {
                        messages.append(userMessage)
                        messages.append(botMessage)
                    }
                    vm.clearLivePreview()
                }
        
        .onChange(of: sessionId) {
                    if vm.sessionId != sessionId {
                        vm.sessionId = sessionId
                    }
                }
                
                // 4. Update the main screen if ViewModel creates a session (0 arguments)
                .onChange(of: vm.sessionId) {
                    if sessionId != vm.sessionId {
                        sessionId = vm.sessionId
                    }
                }
    }
}


