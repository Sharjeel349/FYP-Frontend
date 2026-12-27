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
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var viewModel = NotificationFormViewModel(kind: .advisor)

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
                    Picker("Type", selection: $viewModel.notificationType) {
                        Text("Meeting Invitation").tag("meeting")
                        Text("Advising Note").tag("note")
                        Text("Direct Notice").tag("general")
                    }
                    .pickerStyle(.segmented)
                }
                
                Section(header: Text("Details")) {
                    TextField("Title", text: $viewModel.title)
                    
                    if viewModel.notificationType == "meeting" {
                        HStack {
                            Image(systemName: "clock")
                                .foregroundColor(.blue)
                            TextField("Meeting Time (e.g. Tomorrow 10:30 AM)", text: $viewModel.meetingTime)
                        }
                        
                        HStack {
                            Image(systemName: "mappin.and.ellipse")
                                .foregroundColor(.red)
                            TextField("Location / Office / Link", text: $viewModel.location)
                        }
                    }
                }
                
                Section(header: Text("Message / Agenda")) {
                    TextEditor(text: $viewModel.message)
                        .frame(minHeight: 90)
                }
                
                if let error = viewModel.errorMessage {
                    Section {
                        Text(error)
                            .font(.footnote)
                            .foregroundColor(.red)
                    }
                }
                
                Section {
                    Button(action: { viewModel.send(to: studentId) }) {
                        if viewModel.isSending {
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
                    .disabled(!viewModel.canSend)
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
            .alert("Notification Sent", isPresented: $viewModel.successAlert) {
                Button("OK") { dismiss() }
            } message: {
                Text("The in-app notification has been dispatched to \(studentName).")
            }
        }
    }
}
