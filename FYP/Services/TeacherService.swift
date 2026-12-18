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
    
    func fetchTeacherCourses(teacherId: Int) async throws -> [CourseOfferingItem] {
        let data = try await network.request(url: "/teacher/\(teacherId)/courses", method: "GET")
        return try JSONDecoder().decode([CourseOfferingItem].self, from: data)
    }

    func fetchSubjectStress(teacherId: Int, courseId: String? = nil, scope: String = "advisees") async throws -> [SubjectStressItem] {
        var endpoint = "/teacher/\(teacherId)/subject-stress?scope=\(scope)"
        if let cid = courseId, !cid.isEmpty,
           let encoded = cid.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) {
            endpoint += "&course_id=\(encoded)"
        }
        let data = try await network.request(url: endpoint, method: "GET")
        return try JSONDecoder().decode([SubjectStressItem].self, from: data)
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
        let data = try await network.request(url: "/teacher/advisory-notes", method: "POST", body: body)
        return try JSONDecoder().decode(AdvisoryNoteItem.self, from: data)
    }
}
