//
//  TeacherDashboardViewModel.swift
//  FYP
//
//  ViewModel for Teacher Advisor Dashboard, loaded directly from database.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class TeacherDashboardViewModel: ObservableObject {
    @Published var teacherProfile: TeacherProfile?
    @Published var advisees: [AdviseeStudent] = []
    @Published var atRiskStudents: [AtRiskStudent] = []
    @Published var cognitiveAnalytics: CognitiveAnalytics?
    @Published var courses: [CourseOfferingItem] = []
    @Published var selectedSection: String = "All"
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    var teacherCourses: [CourseOfferingItem] { courses }
    
    var teacherId: Int {
        let id = UserDefaults.standard.integer(forKey: "teacher_id")
        return id == 0 ? 15 : id
    }
    
    init() {
        loadDashboardData()
    }
    
    func loadDashboardData() {
        isLoading = true
        errorMessage = nil
        
        Task {
            // Fetch each endpoint directly from DB asynchronously
            async let profTask = try? await TeacherService.shared.fetchTeacherProfile(teacherId: teacherId)
            async let advTask = try? await TeacherService.shared.fetchAdvisees(teacherId: teacherId)
            async let atRiskTask = try? await TeacherService.shared.fetchAtRiskStudents(teacherId: teacherId)
            async let cogTask = try? await TeacherService.shared.fetchCognitiveAnalytics(teacherId: teacherId)
            async let crsTask = try? await TeacherService.shared.fetchTeacherCourses(teacherId: teacherId)
            
            let (p, a, r, c, cr) = await (profTask, advTask, atRiskTask, cogTask, crsTask)
            
            self.teacherProfile = p
            self.advisees = a ?? []
            self.atRiskStudents = r ?? []
            self.cognitiveAnalytics = c
            self.courses = cr ?? []
            self.isLoading = false
            
            // If completely empty due to network issue, capture error message
            if p == nil && (a == nil || a?.isEmpty == true) {
                self.errorMessage = "Could not connect to academic server. Tap refresh to retry."
            }
        }
    }
    
    var filteredAdvisees: [AdviseeStudent] {
        if selectedSection == "All" {
            return advisees
        }
        return advisees.filter { $0.sectionCode.contains(selectedSection) || selectedSection.contains($0.sectionCode) }
    }
}
