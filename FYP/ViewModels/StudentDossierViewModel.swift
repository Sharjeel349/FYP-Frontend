import Foundation
import Combine

@MainActor
class StudentDossierViewModel: ObservableObject {
    @Published var dossier: StudentAcademicDossier?
    @Published var advisoryNotes: [AdvisoryNoteItem] = []
    @Published var isLoading = true
    @Published var loadErrorMessage: String?

    @Published var newNoteText = ""
    @Published var newActionPlan = ""
    @Published var isSavingNote = false
    @Published var saveErrorMessage: String?

    private let service = TeacherService.shared

    var canSaveNote: Bool {
        !isSavingNote && !newNoteText.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var cgpa: Double { dossier?.cgpa ?? 0 }
    var hasWarning: Bool { cgpa < 2.50 }
    var showProfileWarning: Bool { dossier?.cgpa != nil && hasWarning }
    var cgpaProgress: Double { min(1, cgpa / 4) }
    var completedCredits: Int { dossier?.completedCredits ?? 0 }
    var remainingCredits: Int { max(0, 130 - completedCredits) }
    var meetsGraduationGPA: Bool { cgpa >= 2.00 }

    var summaryText: String {
        guard let summary = dossier?.aiAdvisorSummary, !summary.isEmpty else {
            return "Student degree audit completed with no flags recorded."
        }
        return summary
    }

    var failedCourses: [FailedCourseBrief] {
        dossier?.failedCourses ?? []
    }

    var progressAdvice: String {
        if failedCourses.isEmpty {
            return "Student is maintaining satisfactory academic progress across all enrolled departments."
        }
        let titles = failedCourses.map { $0.title }.joined(separator: ", ")
        return "Schedule repeat registration for failed courses (\(titles)) to unblock advanced milestones."
    }

    func loadDossier(studentId: String) async {
        isLoading = true
        loadErrorMessage = nil
        defer { isLoading = false }

        do {
            dossier = try await service.fetchStudentDossier(studentId: studentId)
            advisoryNotes = (try? await service.fetchAdvisoryNotes(studentId: studentId)) ?? []
        } catch {
            loadErrorMessage = error.localizedDescription
        }
    }

    func saveNote(studentId: String) async -> Bool {
        guard canSaveNote else { return false }
        isSavingNote = true
        saveErrorMessage = nil
        defer { isSavingNote = false }

        do {
            let savedNote = try await service.saveAdvisoryNote(
                studentId: studentId, noteText: newNoteText, actionPlan: newActionPlan
            )
            // The note is already saved even if refreshing the timeline fails.
            if dossier != nil, let notes = try? await service.fetchAdvisoryNotes(studentId: studentId) {
                advisoryNotes = notes
            } else {
                advisoryNotes.insert(savedNote, at: 0)
            }
            newNoteText = ""
            newActionPlan = ""
            return true
        } catch {
            saveErrorMessage = error.localizedDescription
            return false
        }
    }

    func formatCreatedAt(_ raw: String?) -> String {
        guard let raw = raw else { return "Recently" }
        if raw.contains("T") {
            let p = raw.components(separatedBy: "T")
            return p.first ?? raw
        }
        if raw.contains(" ") {
            let p = raw.components(separatedBy: " ")
            return p.first ?? raw
        }
        return raw
    }
}
