//
//  SendMeetingSheet.swift
//  FYP
//
//  Allows teacher/advisor to schedule a meeting or send a targeted in-app notification to a student.
//

import SwiftUI

struct SendMeetingSheet: View {
    let studentId: String
    let studentName: String
    let teacherId: Int
    @Environment(\.dismiss) private var dismiss
    
    @State private var title: String = "Advising Session & Progress Review"
    @State private var notificationType: String = "meeting"
    @State private var meetingTime: String = "Tomorrow at 10:30 AM"
    @State private var location: String = "Faculty Office (Room 204)"
    @State private var message: String = "Please meet with me to review your degree audit and course prerequisites."
    
    @State private var isSending: Bool = false
    @State private var errorMessage: String? = nil
    @State private var successAlert: Bool = false
    
    let primaryGradient = LinearGradient(
        colors: [Color(red: 0.14, green: 0.36, blue: 0.58), Color(red: 0.04, green: 0.11, blue: 0.18)],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Recipient Student")) {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.title2)
                            .foregroundColor(Color(red: 0.14, green: 0.36, blue: 0.58))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(studentName)
                                .font(.headline)
                            Text("ID: \(studentId)")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                Section(header: Text("Notification Type")) {
                    Picker("Type", selection: $notificationType) {
                        Text("Meeting Invitation").tag("meeting")
                        Text("Advising Note").tag("note")
                        Text("Direct Notice").tag("general")
                    }
                    .pickerStyle(.segmented)
                }
                
                Section(header: Text("Details")) {
                    TextField("Title", text: $title)
                    
                    if notificationType == "meeting" {
                        HStack {
                            Image(systemName: "clock")
                                .foregroundColor(.blue)
                            TextField("Meeting Time (e.g. Tomorrow 10:30 AM)", text: $meetingTime)
                        }
                        
                        HStack {
                            Image(systemName: "mappin.and.ellipse")
                                .foregroundColor(.red)
                            TextField("Location / Office / Link", text: $location)
                        }
                    }
                }
                
                Section(header: Text("Message / Agenda")) {
                    TextEditor(text: $message)
                        .frame(minHeight: 90)
                }
                
                if let error = errorMessage {
                    Section {
                        Text(error)
                            .font(.footnote)
                            .foregroundColor(.red)
                    }
                }
                
                Section {
                    Button(action: sendNotification) {
                        if isSending {
                            HStack {
                                Spacer()
                                ProgressView()
                                    .tint(.white)
                                Text("Sending Notification...")
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                Spacer()
                            }
                        } else {
                            HStack {
                                Spacer()
                                Image(systemName: "paperplane.fill")
                                Text("Send In-App Notification")
                                    .fontWeight(.bold)
                                Spacer()
                            }
                            .foregroundColor(.white)
                        }
                    }
                    .disabled(isSending || title.trimmingCharacters(in: .whitespaces).isEmpty || message.trimmingCharacters(in: .whitespaces).isEmpty)
                    .listRowBackground(primaryGradient)
                }
            }
            .navigationTitle("Notify Student")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .alert("Notification Sent", isPresented: $successAlert) {
                Button("OK") { dismiss() }
            } message: {
                Text("The in-app notification has been dispatched to \(studentName).")
            }
        }
    }
    
    private func sendNotification() {
        isSending = true
        errorMessage = nil
        
        Task {
            do {
                _ = try await NotificationService.shared.sendNotification(
                    studentId: studentId,
                    teacherId: teacherId,
                    title: title.trimmingCharacters(in: .whitespaces),
                    message: message.trimmingCharacters(in: .whitespaces),
                    notificationType: notificationType,
                    meetingTime: notificationType == "meeting" ? meetingTime.trimmingCharacters(in: .whitespaces) : nil,
                    location: notificationType == "meeting" ? location.trimmingCharacters(in: .whitespaces) : nil
                )
                await MainActor.run {
                    isSending = false
                    successAlert = true
                }
            } catch {
                await MainActor.run {
                    isSending = false
                    errorMessage = "Failed to send notification: \(error.localizedDescription)"
                }
            }
        }
    }
}

