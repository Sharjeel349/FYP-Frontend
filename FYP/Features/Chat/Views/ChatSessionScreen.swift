//
//  ChatSessionScreen.swift
//  FYP
//
//  Created by Sharjeel Ahmed on 12/02/2026.
//
import SwiftUI

struct ChatSessionsScreen: View {
    let onLogout: () -> Void
    @StateObject private var voiceViewModel = VoiceViewModel()
    @State private var showMenu = false
    @State private var activeSessionId: Int? = nil
    @State private var messages: [ChatMessage] = []
    @State private var showSearch = false
    @State private var searchText = ""

    private var visibleMessages: [ChatMessage] {
        let term = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard showSearch, !term.isEmpty else { return messages }
        return messages.filter { $0.text.localizedCaseInsensitiveContains(term) }
    }
    @ObservedObject private var notificationManager = NotificationManager.shared
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let menuWidth = width * 0.75
            
            ZStack(alignment: .top) {
                // 1. Main Chat Interface
                ZStack(alignment: .bottom) {
                    Color.main.ignoresSafeArea()
                    
                    VStack(spacing: 0) {
                        appbar
                        if showSearch {
                            StudentChatSearch(query: $searchText) {
                                showSearch = false
                                searchText = ""
                            }
                        }
                        
                        ScrollViewReader { proxy in
                            ScrollView {
                                VStack(spacing: 16) {
                                    if showSearch && !searchText.isEmpty && visibleMessages.isEmpty {
                                        Text("No matching messages in this chat")
                                    } else if activeSessionId == nil && messages.isEmpty {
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
                                        ForEach(visibleMessages) { message in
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
                            .onChange(of: messages.last?.id) {
                                if !showSearch, let lastId = messages.last?.id {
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
                                try Task.checkCancellation()
                                await MainActor.run {
                                    self.messages = fetched
                                }
                            } catch {
                                print("Failed to load messages: \(error)")
                            }
                        }
                        
                        // Note the $ sign here! This allows VoiceBar to update the ID automatically.
                        VoiceInputBar(vm: voiceViewModel, sessionId: $activeSessionId, messages: $messages)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // 2. Dimmed Overlay when menu is open
                if showMenu {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(.spring()) { showMenu = false }
                        }
                        .zIndex(20)
                }
                
                // 3. Side Menu Drawer (Anchored to Left / Leading Edge)
                if showMenu {
                    HStack(spacing: 0) {
                        SideMenu(onLogout: logout) { selectedId in
                            // MANUALLY ADD NEW CHAT
                            showSearch = false
                            searchText = ""
                            if selectedId != activeSessionId { messages = [] }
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
                        
                        Spacer(minLength: 0)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                    .transition(.move(edge: .leading))
                    .zIndex(25)
                }
                
                // 4. Floating In-App Toast Notification Banner (Centered at Top)
                if let bannerItem = notificationManager.activeBanner {
                    InAppNotificationBannerView(
                        notification: bannerItem,
                        onDismiss: {
                            notificationManager.dismissBanner()
                        },
                        onTap: {
                            notificationManager.openNotificationCenter()
                        }
                    )
                    .padding(.top, 56)
                    .transition(.asymmetric(
                        insertion: .move(edge: .top).combined(with: .opacity),
                        removal: .move(edge: .top).combined(with: .opacity)
                    ))
                    .zIndex(30)
                }
            }
            .animation(.spring(), value: showMenu)
            .animation(.spring(), value: notificationManager.activeBanner?.id)
            .onAppear {
                notificationManager.startMonitoring()
            }
            .onDisappear {
                notificationManager.stopMonitoring()
            }
        }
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
    
    private func logout() {
        voiceViewModel.endSession()
        MuseManager.shared.endSession()
        onLogout()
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
                Button { showSearch = true } label: { Image(systemName: "magnifyingglass") }
                    .accessibilityLabel("Search chats")
                if let studentId = notificationManager.currentStudentId {
                    NotificationBellView(studentId: studentId)
                }
                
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


