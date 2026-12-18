//
//  BroadcastNotificationSheet.swift
//  FYP
//
//  Allows teacher/advisor to send a broadcast in-app notification to all students.
//

import SwiftUI

struct BroadcastNotificationSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var viewModel = NotificationFormViewModel(kind: .broadcast)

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
                            Text("My Advised Class")
                                .font(.headline)
                                .fontWeight(.bold)
                            Text("This announcement will appear only for students in your advised class sections.")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                Section(header: Text("Announcement Details")) {
                    TextField("Title (e.g. Midterm Registration Deadline)", text: $viewModel.title)
                }
                
                Section(header: Text("Announcement Message")) {
                    TextEditor(text: $viewModel.message)
                        .frame(minHeight: 120)
                }
                
                if let error = viewModel.errorMessage {
                    Section {
                        Text(error)
                            .font(.footnote)
                            .foregroundColor(.red)
                    }
                }
                
                Section {
                    Button(action: { viewModel.send() }) {
                        if viewModel.isSending {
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
                                Text("Broadcast to My Class")
                                    .fontWeight(.bold)
                                Spacer()
                            }
                            .foregroundColor(.white)
                        }
                    }
                    .disabled(!viewModel.canSend)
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
            .alert("Broadcast Sent", isPresented: $viewModel.successAlert) {
                Button("OK") { dismiss() }
            } message: {
                Text("Your announcement has been sent to your advised class students successfully.")
            }
        }
    }
}
