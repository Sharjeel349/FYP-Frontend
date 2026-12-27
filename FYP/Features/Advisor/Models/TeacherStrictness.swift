import Foundation

struct CourseOption: Decodable, Identifiable {
    let courseId: String
    let title: String
    let isActive: Bool
    var id: String { courseId }

    // Build initials from the catalog so new subjects work without an app update.
    var abbreviation: String {
        let words = title.uppercased().split { !$0.isLetter && !$0.isNumber }
        let initials = words.filter { !["AND", "OF", "THE", "TO", "IN"].contains($0) }.compactMap(\.first)
        return initials.count > 1 ? String(initials) : ""
    }
}

struct CourseStrictness: Decodable {
    let courseId: String
    let teachers: [TeacherStrictness]
}

struct TeacherStrictness: Decodable, Identifiable {
    let teacherId: Int
    let teacherName: String
    let sections: [String]
    let strictnessLevel: String
    let totalGraded: Int
    let aRate: Double?
    let bRate: Double?
    let cRate: Double?
    let dRate: Double?
    let fRate: Double?
    let dfRate: Double?
    let comparableGrades: Int
    let observedDfRate: Double?
    let expectedDfRate: Double?
    var id: Int { teacherId }
}
