//
//  PsychiatristDashboardViewModel.swift
//  FYP
//
//  ViewModel for Psychiatrist Dashboard (only displays students with recorded stress).
//

import Foundation
import Combine

@MainActor
class PsychiatristDashboardViewModel: ObservableObject {
    @Published var summary: PsychiatristDashboardResponse?
    @Published var students: [StressedStudentItem] = []
    @Published var selectedFilter: String = "All"
    @Published var searchText: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    var psychiatristName: String {
        AuthService.shared.psychiatristName
    }

    func logout() {
        UserDefaults.standard.removeObject(forKey: "user_role")
        UserDefaults.standard.removeObject(forKey: "user_name")
    }

    var filteredStudents: [StressedStudentItem] {
        var list = students
        if selectedFilter != "All" {
            list = list.filter { $0.peakStressLevel.caseInsensitiveCompare(selectedFilter) == .orderedSame }
        }
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !query.isEmpty {
            list = list.filter {
                $0.name.lowercased().contains(query) ||
                $0.studentId.lowercased().contains(query) ||
                $0.sectionCode.lowercased().contains(query)
            }
        }
        return list
    }
    
    init() {
        loadDashboard()
    }
    
    func loadDashboard() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let response = try await PsychiatristService.shared.fetchDashboard()
                self.summary = response
                self.students = response.students
                self.isLoading = false
            } catch {
                self.isLoading = false
                self.errorMessage = "Could not load stressed student records: \(error.localizedDescription)"
            }
        }
    }
}
