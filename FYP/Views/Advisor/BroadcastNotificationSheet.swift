//
//  BroadcastNotificationSheet.swift
//  FYP
//
//  Allows teacher/advisor to send a broadcast in-app notification to all students.
//

import SwiftUI

struct BroadcastNotificationSheet: View {
    let teacherId: Int
    @Environment(\.dismiss) private var dismiss
    
    @State private var title: String = ""
    @State private var message: String = ""
    @State private var isSending: Bool = false
    @State private var errorMessage: String? = nil
    @State private var successAlert: Bool = false
    
    let broadcastGradient = LinearGradient(
        colors: [Color(red: 0.55, green: 0.25, blue: 0.82), Color(red: 0.35, green: 0.12, blue: 0.65)],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Broadcast Audience")) {
                    HStack(spacing: 12) {
                        Image(systemName: "megaphone.fill")
                            .font(.title2)
                            .foregroundColor(Color(red: 0.55, green: 0.25, blue: 0.82))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("All Students")
                                .font(.headline)
                                .fontWeight(.bold)
                            Text("This announcement will appear in every student's in-app notification center.")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                Section(header: Text("Announcement Details")) {
                    TextField("Title (e.g. Midterm Registration Deadline)", text: $title)
                }
                
                Section(header: Text("Announcement Message")) {
                    TextEditor(text: $message)
                        .frame(minHeight: 120)
                }
                
                if let error = errorMessage {
                    Section {
                        Text(error)
                            .font(.footnote)
                            .foregroundColor(.red)
                    }
                }
                
                Section {
                    Button(action: sendBroadcast) {
                        if isSending {
                            HStack {
                                Spacer()
                                ProgressView()
                                    .tint(.white)
                                Text("Dispatching Announcement...")
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                Spacer()
                            }
                        } else {
                            HStack {
                                Spacer()
                                Image(systemName: "paperplane.fill")
                                Text("Broadcast to All Students")
                                    .fontWeight(.bold)
                                Spacer()
                            }
                            .foregroundColor(.white)
                        }
                    }
                    .disabled(isSending || title.trimmingCharacters(in: .whitespaces).isEmpty || message.trimmingCharacters(in: .whitespaces).isEmpty)
                    .listRowBackground(broadcastGradient)
                }
            }
            .navigationTitle("New Broadcast")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .alert("Broadcast Sent", isPresented: $successAlert) {
                Button("OK") { dismiss() }
            } message: {
                Text("Your announcement has been sent to all students successfully.")
            }
        }
    }
    
    private func sendBroadcast() {
        isSending = true
        errorMessage = nil
        
        Task {
            do {
                _ = try await NotificationService.shared.sendNotification(
                    studentId: nil, // null indicates broadcast to all students
                    teacherId: teacherId,
                    title: title.trimmingCharacters(in: .whitespaces),
                    message: message.trimmingCharacters(in: .whitespaces),
                    notificationType: "broadcast"
                )
                await MainActor.run {
                    isSending = false
                    successAlert = true
                }
            } catch {
                await MainActor.run {
                    isSending = false
                    errorMessage = "Failed to broadcast notification: \(error.localizedDescription)"
                }
            }
        }
    }
}

