//
//  PsychiatristMeetingSheet.swift
//  FYP
//
//  Allows the psychiatrist to send an in-person counseling meeting notification to a student.
//

import SwiftUI

struct PsychiatristMeetingSheet: View {
    let studentId: String
    let studentName: String
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var viewModel = NotificationFormViewModel(kind: .psychiatrist)

    private let clinicalGradient = LinearGradient(
        colors: [
            Color(red: 0.07, green: 0.42, blue: 0.45),
            Color(red: 0.04, green: 0.19, blue: 0.25)
        ],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Student")) {
                    HStack(spacing: 12) {
                        Image(systemName: "heart.text.square.fill")
                            .font(.title2)
                            .foregroundColor(Color(red: 0.07, green: 0.42, blue: 0.45))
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
                
                Section(header: Text("In-Person Appointment Details")) {
                    TextField("Title", text: $viewModel.title)
                    
                    HStack {
                        Image(systemName: "clock.fill")
                            .foregroundColor(Color(red: 0.07, green: 0.42, blue: 0.45))
                        TextField("Meeting Time (e.g. Tomorrow at 11:00 AM)", text: $viewModel.meetingTime)
                    }
                    
                    HStack {
                        Image(systemName: "mappin.and.ellipse")
                            .foregroundColor(.red)
                        TextField("Office / Room Location", text: $viewModel.location)
                    }
                }
                
                Section(header: Text("Supportive Message")) {
                    TextEditor(text: $viewModel.message)
                        .frame(minHeight: 100)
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
                                Text("Sending Invitation...")
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                Spacer()
                            }
                        } else {
                            HStack {
                                Spacer()
                                Image(systemName: "paperplane.fill")
                                Text("Send In-Person Meeting Invite")
                                    .fontWeight(.bold)
                                Spacer()
                            }
                            .foregroundColor(.white)
                        }
                    }
                    .disabled(!viewModel.canSend)
                    .listRowBackground(clinicalGradient)
                }
            }
            .navigationTitle("Schedule In-Person Meeting")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear {
                viewModel.prepareInvitation(studentName: studentName)
            }
            .alert("Invitation Sent", isPresented: $viewModel.successAlert) {
                Button("OK") { dismiss() }
            } message: {
                Text("An in-person meeting notification has been sent to \(studentName).")
            }
        }
    }
}
