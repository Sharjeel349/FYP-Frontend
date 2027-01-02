//
//  TeacherService.swift
//  FYP
//
//  Networking service for Academic Advisor & Teacher APIs.
//

import Foundation

class TeacherService {
    static let shared = TeacherService()
    private let network = NetworkManager()
    
    func fetchTeacherProfile(teacherId: Int) async throws -> TeacherProfile {
        let data = try await network.request(url: "/teacher/\(teacherId)/profile", method: "GET")
        return try JSONDecoder().decode(TeacherProfile.self, from: data)
    }
    
    func fetchAdvisees(teacherId: Int) async throws -> [AdviseeStudent] {
        let data = try await network.request(url: "/teacher/\(teacherId)/advisees", method: "GET")
        return try JSONDecoder().decode([AdviseeStudent].self, from: data)
    }
    
    func fetchAtRiskStudents(teacherId: Int) async throws -> [AtRiskStudent] {
        let data = try await network.request(url: "/teacher/\(teacherId)/at-risk-students", method: "GET")
        return try JSONDecoder().decode([AtRiskStudent].self, from: data)
    }
    
    func fetchCognitiveAnalytics(teacherId: Int) async throws -> CognitiveAnalytics {
        let data = try await network.request(url: "/teacher/\(teacherId)/cognitive-analytics", method: "GET")
        return try JSONDecoder().decode(CognitiveAnalytics.self, from: data)
    }
    
    private func courseReport(_ path: String) async throws -> Data {
        let auth = AuthService.shared
        guard let token = auth.advisorToken else {
            throw NSError(domain: "Login", code: 401, userInfo: [
                NSLocalizedDescriptionKey: "Please log in again to view this report."
            ])
        }
        let data = try await network.request(url: path, method: "GET", bearerToken: token)
        guard auth.advisorToken == token else { throw CancellationError() }
        return data
    }

    func transferOptions() async throws -> AdvisorTransferOptions {
        let teacherId = try AuthService.shared.requireTeacherId()
        let data = try await courseReport("/teacher/\(teacherId)/advisor-transfer")
        return try JSONDecoder().decode(AdvisorTransferOptions.self, from: data)
    }

    func transferAdvisor(sectionId: Int, newTeacherId: Int) async throws {
        let auth = AuthService.shared
        let teacherId = try auth.requireTeacherId()
        guard let token = auth.advisorToken else { throw URLError(.userAuthenticationRequired) }
        _ = try await network.request(
            url: "/teacher/\(teacherId)/advisor-transfer", method: "POST",
            body: ["section_id": sectionId, "new_teacher_id": newTeacherId], bearerToken: token
        )
        guard auth.advisorToken == token else { throw CancellationError() }
    }

    func dashboardFeatures(teacherId: Int) async throws -> AdvisorDashboardFeatures {
        let data = try await courseReport("/teacher/\(teacherId)/dashboard-features")
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(AdvisorDashboardFeatures.self, from: data)
    }

    func emotionReport<T: Decodable>(_ suffix: String = "") async throws -> T {
        let teacherId = try AuthService.shared.requireTeacherId()
        let data = try await courseReport("/teacher/\(teacherId)/emotions\(suffix)")
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(T.self, from: data)
    }

    func advisorEEG(studentId: String) async throws -> [StudentEEGSession] {
        let teacherId = try AuthService.shared.requireTeacherId()
        let data = try await courseReport("/teacher/\(teacherId)/emotions/\(studentId)/eeg")
        return try JSONDecoder().decode([StudentEEGSession].self, from: data)
    }

    func fetchTeacherCourses(teacherId: Int) async throws -> [CourseOfferingItem] {
        let data = try await courseReport("/teacher/\(teacherId)/courses")
        return try JSONDecoder().decode([CourseOfferingItem].self, from: data)
    }

    func fetchSubjectStress(teacherId: Int, courseId: String? = nil, scope: String = "advisees") async throws -> [SubjectStressItem] {
        var endpoint = "/teacher/\(teacherId)/subject-stress?scope=\(scope)"
        if let cid = courseId, !cid.isEmpty,
           let encoded = cid.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) {
            endpoint += "&course_id=\(encoded)"
        }
        let data = try await courseReport(endpoint)
        return try JSONDecoder().decode([SubjectStressItem].self, from: data)
    }

    func fetchChatUsage(start: Date, end: Date) async throws -> [ChatUsageRow] {
        let format = DateFormatter()
        format.locale = Locale(identifier: "en_US_POSIX")
        format.calendar = Calendar(identifier: .gregorian)
        format.timeZone = .current
        format.dateFormat = "yyyy-MM-dd"
        let data = try await courseReport("/teacher/chat-usage?start_date=\(format.string(from: start))&end_date=\(format.string(from: end))")
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode([ChatUsageRow].self, from: data)
    }

    func fetchOverallSubjectStress(period: TrendPeriod) async throws -> [SubjectStressSummary] {
        let data = try await courseReport("/teacher/subject-stress?\(period.query)")
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode([SubjectStressSummary].self, from: data)
    }

    func fetchQuestionTrends(scope: TrendScope, period: TrendPeriod) async throws -> QuestionTrends {
        let auth = AuthService.shared
        let teacherId = scope == .advisees ? try auth.requireTeacherId() : nil
        let base = teacherId.map { "/teacher/\($0)" } ?? "/teacher"
        let path = "\(base)/query-trends?scope=\(scope.rawValue)&\(period.query)"
        let token = scope == .overall ? auth.advisorToken : nil
        let data = try await network.request(url: path, method: "GET", bearerToken: token)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .formatted(TrendPeriod.dateFormat)
        let report = try decoder.decode(QuestionTrends.self, from: data)
        // Older advisor responses omit scope.
        guard (report.scope ?? .advisees) == scope, report.teacherId == teacherId else {
            throw URLError(.badServerResponse)
        }
        return report
    }

    func fetchSuggestiveQuestions(scope: TrendScope, period: TrendPeriod) async throws -> [SuggestiveQuestion] {
        let auth = AuthService.shared
        let teacherId = scope == .advisees ? try auth.requireTeacherId() : nil
        guard let token = auth.advisorToken else {
            throw NSError(domain: "Login", code: 401, userInfo: [
                NSLocalizedDescriptionKey: "Please log in again to view questions."
            ])
        }
        let base = teacherId.map { "/teacher/\($0)" } ?? "/teacher"
        let path = "\(base)/suggestive-questions?\(period.query)"
        let data = try await network.request(url: path, method: "GET", bearerToken: token)
        guard token == auth.advisorToken else { throw CancellationError() }
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode([SuggestiveQuestion].self, from: data)
    }

    func fetchStudentDossier(studentId: String) async throws -> StudentAcademicDossier {
        let data = try await network.request(url: "/teacher/student/\(studentId)/brief", method: "GET")
        return try JSONDecoder().decode(StudentAcademicDossier.self, from: data)
    }
    
    func fetchAdvisoryNotes(studentId: String) async throws -> [AdvisoryNoteItem] {
        let data = try await network.request(url: "/teacher/student/\(studentId)/advisory-notes", method: "GET")
        return try JSONDecoder().decode([AdvisoryNoteItem].self, from: data)
    }

    func saveAdvisoryNote(studentId: String, noteText: String, actionPlan: String) async throws -> AdvisoryNoteItem {
        let teacherId = try AuthService.shared.requireTeacherId()
        let body: [String: Any] = [
            "teacher_id": teacherId,
            "student_id": studentId,
            "note_text": noteText,
            "action_plan": actionPlan
        ]
        let data = try await network.request(
            url: "/teacher/advisory-notes", method: "POST", body: body, bearerToken: AuthService.shared.advisorToken
        )
        return try JSONDecoder().decode(AdvisoryNoteItem.self, from: data)
    }
}
