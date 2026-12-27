//
//  TeacherDashboardViewModel.swift
//  FYP
//
//  ViewModel for Teacher Advisor Dashboard, loaded through TeacherService.
//

import Foundation
import Combine

@MainActor
class TeacherDashboardViewModel: ObservableObject {
    @Published var teacherProfile: TeacherProfile?
    @Published var advisees: [AdviseeStudent] = []
    @Published var atRiskStudents: [AtRiskStudent] = []
    @Published var cognitiveAnalytics: CognitiveAnalytics?
    @Published var courses: [CourseOfferingItem] = []
    @Published var subjectStress: [SubjectStressItem] = []
    @Published var selectedSection: String = "All"
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    init() {
        loadDashboardData()
    }
    
    func loadDashboardData() {
        isLoading = true
        errorMessage = nil
        
        let teacherId: Int
        do {
            teacherId = try AuthService.shared.requireTeacherId()
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            return
        }

        Task {
            // Start the independent requests together, then publish the results.
            let service = TeacherService.shared
            async let profile = try? service.fetchTeacherProfile(teacherId: teacherId)
            async let students = try? service.fetchAdvisees(teacherId: teacherId)
            async let atRisk = try? service.fetchAtRiskStudents(teacherId: teacherId)
            async let analytics = try? service.fetchCognitiveAnalytics(teacherId: teacherId)
            async let offerings = try? service.fetchTeacherCourses(teacherId: teacherId)
            async let stress = try? service.fetchSubjectStress(teacherId: teacherId)

            teacherProfile = await profile
            advisees = await students ?? []
            atRiskStudents = await atRisk ?? []
            cognitiveAnalytics = await analytics
            courses = await offerings ?? []
            subjectStress = await stress ?? []
            isLoading = false

            if teacherProfile == nil && advisees.isEmpty {
                self.errorMessage = "Could not connect to academic server. Tap refresh to retry."
            }
        }
    }
    
    var sections: [String] {
        ["All"] + (teacherProfile?.advisedSections ?? [])
    }

    var filteredAdvisees: [AdviseeStudent] {
        if selectedSection == "All" {
            return advisees
        }
        return advisees.filter { $0.sectionCode.contains(selectedSection) || selectedSection.contains($0.sectionCode) }
    }
}
