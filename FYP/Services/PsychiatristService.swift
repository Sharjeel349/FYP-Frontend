//
//  PsychiatristService.swift
//  FYP
//
//  Networking service for the Psychiatrist & Mental Health Portal.
//

import Foundation

class PsychiatristService {
    static let shared = PsychiatristService()
    private let network = NetworkManager()
    
    func fetchDashboard() async throws -> PsychiatristDashboardResponse {
        let data = try await network.request(url: "/psychiatrist/dashboard", method: "GET")
        return try JSONDecoder().decode(PsychiatristDashboardResponse.self, from: data)
    }
    
    func fetchStudentEEGSessions(studentId: String) async throws -> [StudentEEGSession] {
        let data = try await network.request(
            url: "/psychiatrist/student/\(studentId)/eeg-sessions",
            method: "GET"
        )
        return try JSONDecoder().decode([StudentEEGSession].self, from: data)
    }
    
    func fetchStudentStressedMessages(studentId: String) async throws -> [StressedMessageItem] {
        let data = try await network.request(
            url: "/psychiatrist/student/\(studentId)/stressed-messages",
            method: "GET"
        )
        return try JSONDecoder().decode([StressedMessageItem].self, from: data)
    }
}
