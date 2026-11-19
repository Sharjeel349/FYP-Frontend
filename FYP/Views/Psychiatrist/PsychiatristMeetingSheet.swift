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
    
    @State private var title: String = "In-Person Counseling & Wellbeing Check-In"
    @State private var meetingTime: String = "Tomorrow at 11:00 AM"
    @State private var location: String = "Student Counseling Office (Wellness Center)"
    @State private var message: String = ""
    
    @State private var isSending: Bool = false
    @State private var errorMessage: String? = nil
    @State private var successAlert: Bool = false
    
    private var psychiatristName: String {
        let stored = UserDefaults.standard.string(forKey: "user_name") ?? ""
        return stored.isEmpty ? "University Psychiatrist" : stored
    }
    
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
                    TextField("Title", text: $title)
                    
                    HStack {
                        Image(systemName: "clock.fill")
                            .foregroundColor(Color(red: 0.07, green: 0.42, blue: 0.45))
                        TextField("Meeting Time (e.g. Tomorrow at 11:00 AM)", text: $meetingTime)
                    }
                    
                    HStack {
                        Image(systemName: "mappin.and.ellipse")
                            .foregroundColor(.red)
                        TextField("Office / Room Location", text: $location)
                    }
                }
                
                Section(header: Text("Supportive Message")) {
                    TextEditor(text: $message)
                        .frame(minHeight: 100)
                }
                
                if let error = errorMessage {
                    Section {
                        Text(error)
                            .font(.footnote)
                            .foregroundColor(.red)
                    }
                }
                
                Section {
                    Button(action: sendMeetingInvite) {
                        if isSending {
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
                    .disabled(
                        isSending ||
                        title.trimmingCharacters(in: .whitespaces).isEmpty ||
                        message.trimmingCharacters(in: .whitespaces).isEmpty
                    )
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
                if message.isEmpty {
                    message = "Hi \(studentName), I noticed elevated stress indicators in your recent sessions and would like to meet with you in person for a confidential check-in and support."
                }
            }
            .alert("Invitation Sent", isPresented: $successAlert) {
                Button("OK") { dismiss() }
            } message: {
                Text("An in-person meeting notification has been sent to \(studentName).")
            }
        }
    }
    
    private func sendMeetingInvite() {
        isSending = true
        errorMessage = nil
        
        Task {
            do {
                _ = try await NotificationService.shared.sendNotification(
                    studentId: studentId,
                    teacherId: nil,
                    teacherName: psychiatristName,
                    title: title.trimmingCharacters(in: .whitespaces),
                    message: message.trimmingCharacters(in: .whitespaces),
                    notificationType: "meeting",
                    meetingTime: meetingTime.trimmingCharacters(in: .whitespaces),
                    location: location.trimmingCharacters(in: .whitespaces)
                )
                await MainActor.run {
                    isSending = false
                    successAlert = true
                }
            } catch {
                await MainActor.run {
                    isSending = false
                    errorMessage = "Failed to send invitation: \(error.localizedDescription)"
                }
            }
        }
    }
}
