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
    @Published private(set) var features: AdvisorDashboardFeatures?
    @Published private(set) var featureError: String?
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
        guard !isLoading else { return }
        features = nil
        featureError = nil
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
            do {
                features = try await service.dashboardFeatures(teacherId: teacherId)
            } catch {
                featureError = "Could not load dashboard options. " + error.localizedDescription
            }
            let flags = features
            async let atRisk = flags?.atRiskRadar == true
                ? try? service.fetchAtRiskStudents(teacherId: teacherId) : nil
            async let analytics = flags?.cognitiveHealth == true
                ? try? service.fetchCognitiveAnalytics(teacherId: teacherId) : nil
            async let offerings = flags?.courseAnalytics == true
                ? try? service.fetchTeacherCourses(teacherId: teacherId) : nil
            async let stress = flags?.courseAnalytics == true
                ? try? service.fetchSubjectStress(teacherId: teacherId) : nil

            teacherProfile = await profile
            if !sections.contains(selectedSection) { selectedSection = "All" }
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
        var seen = Set<String>()
        return ["All"] + (teacherProfile?.advisedSections ?? []).filter { seen.insert($0).inserted }
    }

    var filteredAdvisees: [AdviseeStudent] {
        if selectedSection == "All" {
            return advisees
        }
        return advisees.filter {
            selectedSection == "\($0.sectionCode) (\($0.semester))" || selectedSection == $0.sectionCode
        }
    }
}
