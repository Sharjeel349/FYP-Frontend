import Foundation
import Combine

@MainActor
class NotificationFormViewModel: ObservableObject {
    enum FormKind {
        case advisor, broadcast, psychiatrist
    }

    @Published var title = ""
    @Published var message = ""
    @Published var notificationType = "meeting"
    @Published var meetingTime = ""
    @Published var location = ""
    @Published var isSending = false
    @Published var errorMessage: String?
    @Published var successAlert = false

    private let kind: FormKind
    private let failureMessage: String

    init(kind: FormKind) {
        self.kind = kind
        switch kind {
        case .advisor:
            failureMessage = "Failed to send notification"
            title = "Advising Session & Progress Review"
            meetingTime = "Tomorrow at 10:30 AM"
            location = "Faculty Office (Room 204)"
            message = "Please meet with me to review your degree audit and course prerequisites."
        case .broadcast:
            failureMessage = "Failed to broadcast notification"
            notificationType = "broadcast"
        case .psychiatrist:
            failureMessage = "Failed to send invitation"
            title = "In-Person Counseling & Wellbeing Check-In"
            meetingTime = "Tomorrow at 11:00 AM"
            location = "Student Counseling Office (Wellness Center)"
        }
    }

    var canSend: Bool {
        !isSending &&
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        !message.trimmingCharacters(in: .whitespaces).isEmpty
    }

    func prepareInvitation(studentName: String) {
        if message.isEmpty {
            message = "Hi \(studentName), I noticed elevated stress indicators in your recent sessions and would like to meet with you in person for a confidential check-in and support."
        }
    }

    func send(to studentId: String? = nil) {
        guard canSend else { return }
        if kind != .broadcast && (studentId ?? "").isEmpty {
            errorMessage = "No student ID found."
            return
        }

        isSending = true
        errorMessage = nil
        Task {
            defer { isSending = false }
            do {
                var teacherId: Int?
                var senderName: String?
                if kind == .psychiatrist {
                    senderName = AuthService.shared.psychiatristName
                } else {
                    teacherId = try AuthService.shared.requireTeacherId()
                }

                let isMeeting = notificationType == "meeting"
                _ = try await NotificationService.shared.sendNotification(
                    studentId: studentId,
                    teacherId: teacherId,
                    teacherName: senderName,
                    title: title.trimmingCharacters(in: .whitespaces),
                    message: message.trimmingCharacters(in: .whitespaces),
                    notificationType: notificationType,
                    meetingTime: isMeeting ? meetingTime.trimmingCharacters(in: .whitespaces) : nil,
                    location: isMeeting ? location.trimmingCharacters(in: .whitespaces) : nil
                )
                successAlert = true
            } catch {
                errorMessage = "\(failureMessage): \(error.localizedDescription)"
            }
        }
    }
}
