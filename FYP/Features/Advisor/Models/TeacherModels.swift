//
//  TeacherModels.swift
//  FYP
//
//  Data models for Academic Advisor & Teacher Portal.
//

import Foundation

struct AdvisorDashboardFeatures: Decodable {
    let atRiskRadar: Bool
    let cognitiveHealth: Bool
    let courseAnalytics: Bool
    let semesterStress: Bool
    let questionTrends: Bool
    let studentByEmotion: Bool
    let courseTracking: Bool
    let broadcast: Bool
    let adviseeStudents: Bool
    let reassignAdvisor: Bool?

    var hasQuickActions: Bool {
        atRiskRadar || cognitiveHealth || courseAnalytics || semesterStress || questionTrends || broadcast
    }
}

struct TeacherProfile: Codable {
    let teacherId: Int
    let name: String
    let email: String
    let designation: String
    let department: String?
    let advisorySections: [String]?
    let totalAdviseesCount: Int?
    
    var advisedSections: [String] {
        advisorySections ?? []
    }
    
    enum CodingKeys: String, CodingKey {
        case teacherId = "teacher_id"
        case name, email, designation, department
        case advisorySections = "advisory_sections"
        case totalAdviseesCount = "total_advisees_count"
    }
}

struct AdviseeStudent: Codable, Identifiable {
    var id: String { studentId }
    let studentId: String
    let name: String
    let cgpa: Double?
    let semester: String
    let sectionCode: String
    let warningCount: Int?
    let isAtRisk: Bool?
    let riskReason: String?
    let attendanceRate: Double?
    let preferredVoice: String?
    let academicStatus: String?
    
    enum CodingKeys: String, CodingKey {
        case studentId = "student_id"
        case name, cgpa, semester
        case sectionCode = "section_code"
        case warningCount = "warning_count"
        case isAtRisk = "is_at_risk"
        case riskReason = "risk_reason"
        case attendanceRate = "attendance_rate"
        case preferredVoice = "preferred_voice"
        case academicStatus = "academic_status"
    }
}

struct AtRiskStudent: Codable, Identifiable {
    var id: String { studentId }
    let studentId: String
    let name: String
    let sectionCode: String
    let semester: String
    let cgpa: Double
    let minRequiredCgpa: Double
    let riskFactors: [String]
    let failedCourses: [String]
    let recommendedAction: String
    
    enum CodingKeys: String, CodingKey {
        case studentId = "student_id"
        case name
        case sectionCode = "section_code"
        case semester, cgpa
        case minRequiredCgpa = "min_required_cgpa"
        case riskFactors = "risk_factors"
        case failedCourses = "failed_courses"
        case recommendedAction = "recommended_action"
    }
}

struct CognitiveTelemetryItem: Codable, Identifiable {
    var id: String { "\(studentSid)-\(timeAgo)" }
    let studentName: String
    let studentSid: String
    let course: String
    let timeAgo: String
    let state: String
    let intensity: Int
    
    enum CodingKeys: String, CodingKey {
        case studentName = "student_name"
        case studentSid = "student_sid"
        case course
        case timeAgo = "time_ago"
        case state, intensity
    }
}

struct CognitiveAnalytics: Codable {
    let totalEvaluations: Int
    let dominantState: String
    let mindStatePercentages: [String: Double]
    let recentEegRecords: [CognitiveTelemetryItem]?
    let insights: [String]
    
    enum CodingKeys: String, CodingKey {
        case totalEvaluations = "total_evaluations"
        case dominantState = "dominant_state"
        case mindStatePercentages = "mind_state_percentages"
        case recentEegRecords = "recent_eeg_records"
        case insights
    }
}

struct CourseOfferingItem: Codable, Identifiable {
    var id: Int { offeringId }
    let offeringId: Int
    let courseId: String?
    let courseTitle: String?
    let creditHours: Int?
    let session: String?
    let sectionCode: String?
    let enrolledCount: Int?
    let gradeDistribution: [String: Int]?
    let stressedStudentsCount: Int?
    
    enum CodingKeys: String, CodingKey {
        case offeringId = "offering_id"
        case courseId = "course_id"
        case courseTitle = "course_title"
        case creditHours = "credit_hours"
        case session
        case sectionCode = "section_code"
        case enrolledCount = "enrolled_count"
        case gradeDistribution = "grade_distribution"
        case stressedStudentsCount = "stressed_students_count"
    }
}

struct SubjectStressedStudentItem: Codable, Identifiable {
    var id: String { studentId }
    let studentId: String
    let name: String
    let cgpa: Double?
    let semester: String
    let sectionCode: String
    let latestEmotion: String
    let stressMessagesCount: Int
    let latestStressAt: String?

    enum CodingKeys: String, CodingKey {
        case studentId = "student_id"
        case name, cgpa, semester
        case sectionCode = "section_code"
        case latestEmotion = "latest_emotion"
        case stressMessagesCount = "stress_messages_count"
        case latestStressAt = "latest_stress_at"
    }
}

struct SubjectStressItem: Codable, Identifiable {
    var id: String { courseId }
    let courseId: String
    let courseTitle: String
    let stressedStudentsCount: Int
    let stressMessagesCount: Int
    let latestStressAt: String?
    let students: [SubjectStressedStudentItem]

    enum CodingKeys: String, CodingKey {
        case courseId = "course_id"
        case courseTitle = "course_title"
        case stressedStudentsCount = "stressed_students_count"
        case stressMessagesCount = "stress_messages_count"
        case latestStressAt = "latest_stress_at"
        case students
    }
}

struct EnrolledCourseBrief: Codable, Identifiable {
    var id: String { (courseId ?? code) ?? title }
    let title: String
    let code: String?
    let courseId: String?
    let creditHours: Int?
    let skillCategory: String?
    let teacherName: String?
    let venue: String?
    
    init(title: String, code: String? = nil, courseId: String? = nil, creditHours: Int? = 3, skillCategory: String? = nil, teacherName: String? = nil, venue: String? = nil) {
        self.title = title
        self.code = code
        self.courseId = courseId
        self.creditHours = creditHours
        self.skillCategory = skillCategory
        self.teacherName = teacherName
        self.venue = venue
    }
    
    enum CodingKeys: String, CodingKey {
        case title, code, venue
        case courseId = "course_id"
        case creditHours = "credit_hours"
        case skillCategory = "skill_category"
        case teacherName = "teacher_name"
    }
}

struct FailedCourseBrief: Codable, Identifiable {
    var id: String { (courseId ?? code) ?? title }
    let title: String
    let code: String?
    let courseId: String?
    let grade: String?
    let creditHours: Int?
    let skillCategory: String?
    let session: String?
    let teacherName: String?
    let prerequisiteFor: String?
    
    init(title: String, code: String? = nil, courseId: String? = nil, grade: String? = "F", creditHours: Int? = 3, skillCategory: String? = nil, session: String? = nil, teacherName: String? = nil, prerequisiteFor: String? = nil) {
        self.title = title
        self.code = code
        self.courseId = courseId
        self.grade = grade
        self.creditHours = creditHours
        self.skillCategory = skillCategory
        self.session = session
        self.teacherName = teacherName
        self.prerequisiteFor = prerequisiteFor
    }
    
    enum CodingKeys: String, CodingKey {
        case title, code, grade, session
        case courseId = "course_id"
        case creditHours = "credit_hours"
        case skillCategory = "skill_category"
        case teacherName = "teacher_name"
        case prerequisiteFor = "prerequisite_for"
    }
}

struct PrerequisiteBlockerItem: Codable, Identifiable {
    var id: String { "\(prereqCourseId ?? "")_\(targetCourseId ?? "")" }
    let targetCourseId: String?
    let targetCourseTitle: String?
    let prereqCourseId: String?
    let prereqCourseTitle: String?
    let studentPrereqGrade: String?
    let eligibilityStatus: String?
    
    enum CodingKeys: String, CodingKey {
        case targetCourseId = "target_course_id"
        case targetCourseTitle = "target_course_title"
        case prereqCourseId = "prereq_course_id"
        case prereqCourseTitle = "prereq_course_title"
        case studentPrereqGrade = "student_prereq_grade"
        case eligibilityStatus = "eligibility_status"
    }
}

struct StudentAcademicDossier: Codable {
    let studentId: String
    let name: String
    let cgpa: Double?
    let semester: String
    let sectionCode: String
    let completedCredits: Int?
    let currentEnrolledCourses: [EnrolledCourseBrief]?
    let failedCourses: [FailedCourseBrief]?
    let prerequisiteBlockers: [PrerequisiteBlockerItem]?
    let aiAdvisorSummary: String?
    
    enum CodingKeys: String, CodingKey {
        case studentId = "student_id"
        case name, cgpa, semester
        case sectionCode = "section_code"
        case completedCredits = "completed_credits"
        case currentEnrolledCourses = "current_enrolled_courses"
        case failedCourses = "failed_courses"
        case prerequisiteBlockers = "prerequisite_blockers"
        case aiAdvisorSummary = "ai_advisor_summary"
    }
}

struct AdvisoryNoteItem: Codable, Identifiable {
    var id: Int { noteId ?? 0 }
    let noteId: Int?
    let teacherId: Int?
    let studentId: String?
    let teacherName: String?
    let noteText: String?
    let actionPlan: String?
    let createdAt: String?
    
    enum CodingKeys: String, CodingKey {
        case noteId = "note_id"
        case teacherId = "teacher_id"
        case studentId = "student_id"
        case teacherName = "teacher_name"
        case noteText = "note_text"
        case actionPlan = "action_plan"
        case createdAt = "created_at"
    }
}
