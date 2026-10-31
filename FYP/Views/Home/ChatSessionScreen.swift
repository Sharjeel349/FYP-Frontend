//
//  ChatSessionScreen.swift
//  FYP
//
//  Created by Sharjeel Ahmed on 12/02/2026.
//
import SwiftUI

struct ChatSessionsScreen: View {
    @State private var showMenu = false
    @State private var activeSessionId: Int? = nil
    @State private var messages: [ChatMessage] = []
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let menuWidth = width * 0.75
            
            ZStack(alignment: .bottom) {
                Color.main.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    appbar
                    
                    ScrollViewReader { proxy in
                        ScrollView {
                            VStack(spacing: 16) {
                                if activeSessionId == nil && messages.isEmpty {
                                    VStack(spacing: 8) {
                                        Image(systemName: "bubble.left.and.bubble.right.fill")
                                            .font(.system(size: 38))
                                            .foregroundColor(.gray.opacity(0.5))
                                        Text("Start a conversation with the Advisor")
                                            .font(.headline)
                                            .foregroundColor(.gray)
                                        Text("Type a message or use voice below")
                                            .font(.caption)
                                            .foregroundColor(.gray.opacity(0.8))
                                    }
                                    .padding(.top, 50)
                                } else {
                                    ForEach(messages) { message in
                                        MessageBubble(message: message, bubbleWidth: geometry.size.width * 0.75)
                                            .id(message.id)
                                    }
                                }
                            }
                            .padding()
                            .padding(.bottom, 20)
                        }
                        .onTapGesture {
                            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                        }
                        .onChange(of: messages.count) {
                            if let lastId = messages.last?.id {
                                withAnimation(.easeOut(duration: 0.3)) {
                                    proxy.scrollTo(lastId, anchor: .bottom)
                                }
                            }
                        }
                    }
                    .task(id: activeSessionId) {
                        guard let sessionId = activeSessionId else {
                            await MainActor.run { self.messages = [] }
                            return
                        }
                        
                        do {
                            let fetched = try await ChatService.shared.fetchMessages(for: sessionId)
                            await MainActor.run {
                                self.messages = fetched
                            }
                        } catch {
                            print("Failed to load messages: \(error)")
                        }
                    }
                    
                    // Note the $ sign here! This allows VoiceBar to update the ID automatically.
                    VoiceInputBar(sessionId: $activeSessionId, messages: $messages)
                }
            }
            
            if showMenu {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.spring()) { showMenu = false }
                    }
                    .zIndex(1)
            }
            
            if showMenu {
                SideMenu { selectedId in
                    // MANUALLY ADD NEW CHAT
                    if let selectedId = selectedId {
                        self.activeSessionId = selectedId
                    } else {
                        // User clicked "New Chat" (which passed nil)
                        startNewChat()
                    }
                    
                    withAnimation(.spring()) {
                        self.showMenu = false
                    }
                }
                .frame(width: menuWidth)
                .transition(.move(edge: .leading))
                .zIndex(2)
            }
        }
        .animation(.spring(), value: showMenu)
    }
    
    // MARK: - Manual Session Creation
    func startNewChat() {
        guard let studentId = UserDefaults.standard.string(forKey: "student_id") else { return }
        
        Task {
            do {
                let newId = try await ChatService.shared.createNewSession(studentId: studentId)
                await MainActor.run {
                    self.activeSessionId = newId
                    self.messages = [] // Clear the screen for the new chat
                }
            } catch {
                print("Failed to start new chat: \(error)")
            }
        }
    }
    
    var currentStudentId: String {
        UserDefaults.standard.string(forKey: "student_id") ?? "2023-ARID-0274"
    }

    // ... Keep your existing appbar variable below here ...
    var appbar : some View {
        HStack {
            Button(action: {
                withAnimation { showMenu.toggle() }
            }) {
                Image(systemName: "line.3.horizontal")
                    .font(.title2)
                    .foregroundColor(.black)
            }
            Spacer()
            Text("University AI Advisor")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.black)
            Spacer()
            
            HStack(spacing: 12) {
                NotificationBellView(studentId: currentStudentId)
                
                NavigationLink(destination: ProfileView()) {
                    Image(systemName: "person.circle")
                        .resizable()
                        .frame(width: 30, height: 30)
                        .foregroundColor(.blue)
                }
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 16)
        .background(Color.main).shadow(radius: 8)
    }
}


