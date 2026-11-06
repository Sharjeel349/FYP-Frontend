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
    @ObservedObject var museManager = MuseManager.shared
    @Binding var sessionId: Int?
    @Binding var messages: [ChatMessage]
    
    var body: some View {
        VStack(spacing: 5) {
            HStack(spacing: 8) {
                // Brain Profile Button (Left) - Connects/Disconnects Muse Headset
                Button(action: {
                    if museManager.isConnected {
                        museManager.disconnectHeadset()
                    } else if !museManager.isConnecting {
                        museManager.connectHeadset()
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.95))
                            .frame(width: 36, height: 36)
                            .shadow(color: .black.opacity(0.08), radius: 2, x: 0, y: 1)

                        if museManager.isConnecting {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .orange))
                                .scaleEffect(0.7)
                        } else {
                            Image(systemName: "brain.head.profile")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(
                                    museManager.isConnected ? .green : Color.gray.opacity(0.6)
                                )
                        }
                    }
                }
                .padding(.leading, 8)
                .animation(.easeInOut(duration: 0.25), value: museManager.isConnected)
                .animation(.easeInOut(duration: 0.25), value: museManager.isConnecting)

                if vm.isRecording {
                    // MARK: - Recording Active Mode
                    HStack(spacing: 10) {
                        Button(action: {
                            withAnimation(.spring()) {
                                vm.cancelRecording()
                            }
                        }) {
                            Image(systemName: "xmark")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 30, height: 30)
                                .background(Color.black.opacity(0.35))
                                .clipShape(Circle())
                        }

                        HStack(spacing: 6) {
                            Circle()
                                .fill(Color.red)
                                .frame(width: 9, height: 9)

                            Text("Recording...")
                                .font(.subheadline)
                                .foregroundColor(.white)
                                .fontWeight(.medium)

                            Text(String(format: "%02d:%02d", vm.secondsElapsed / 60, vm.secondsElapsed % 60))
                                .font(.system(.subheadline, design: .monospaced))
                                .foregroundColor(.white)
                                .fontWeight(.bold)
                        }

                        Spacer()

                        Button {
                            withAnimation(.spring()) {
                                vm.toggleRecording()
                            }
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(Color.red)
                                    .frame(width: 44, height: 44)
                                    .shadow(radius: 3)

                                Image(systemName: "stop.fill")
                                    .font(.title3)
                                    .foregroundColor(.white)
                            }
                        }
                        .disabled(vm.isUploading)
                        .padding(.trailing, 8)
                    }
                    .frame(height: 52)
                } else {
                    // MARK: - Normal Text & Voice Mode
                    HStack(spacing: 8) {
                        // Text Field for Typing Messages
                        TextField("Ask advisor or type message...", text: $vm.inputText)
                            .font(.system(size: 15))
                            .foregroundColor(.black)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.gray.opacity(0.25), lineWidth: 1)
                            )
                            .disabled(vm.isUploading)
                            .onSubmit {
                                if !vm.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                    vm.sendTextMessage()
                                }
                            }

                        // Mic Button (Tap to record voice)
                        Button {
                            withAnimation(.spring()) {
                                vm.toggleRecording()
                            }
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 40, height: 40)
                                    .shadow(color: .black.opacity(0.12), radius: 2, x: 0, y: 1)

                                Image(systemName: "mic.fill")
                                    .font(.system(size: 17))
                                    .foregroundColor(.blue)
                            }
                        }
                        .disabled(vm.isUploading)
                        .opacity(vm.isUploading ? 0.5 : 1)

                        // Send Button (Only shown when text is entered)
                        if !vm.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            Button {
                                vm.sendTextMessage()
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(Color.blue)
                                        .frame(width: 40, height: 40)
                                        .shadow(color: .black.opacity(0.15), radius: 3, x: 0, y: 1)

                                    Image(systemName: "arrow.up")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                            .disabled(vm.isUploading)
                            .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .padding(.trailing, 8)
                }
            }
            .frame(minHeight: 64)
            .padding(.vertical, 4)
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
            } else if museManager.isConnecting {
                HStack(spacing: 6) {
                    ProgressView()
                        .scaleEffect(0.6)
                    Text("Connecting to Muse headband...")
                        .font(.caption2)
                        .foregroundColor(.orange)
                }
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
            museManager.activeSessionId = sessionId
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
            museManager.activeSessionId = sessionId
        }
        
        // 4. Update the main screen if ViewModel creates a session (0 arguments)
        .onChange(of: vm.sessionId) {
            if sessionId != vm.sessionId {
                sessionId = vm.sessionId
            }
            museManager.activeSessionId = vm.sessionId
        }
    }
}


