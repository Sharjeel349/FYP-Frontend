import Foundation

// All three cards use the same grade counts for the selected course.
struct CourseAnalyticsViewModel {
    let course: CourseOfferingItem
    let gradeA: Int
    let gradeB: Int
    let gradeC: Int
    let gradeD: Int
    let gradeF: Int

    init(course: CourseOfferingItem) {
        self.course = course
        let grades = course.gradeDistribution ?? [:]
        gradeA = grades["A"] ?? 0
        gradeB = grades["B"] ?? 0
        gradeC = grades["C"] ?? 0
        gradeD = grades["D"] ?? 0
        gradeF = grades["F"] ?? 0
    }

    var totalGraded: Int { gradeA + gradeB + gradeC + gradeD + gradeF }
    var enrolled: Int { course.enrolledCount ?? totalGraded }
    var largestCount: Int { max(gradeA, gradeB, gradeC, gradeD, gradeF, 1) }
    var atRisk: Int { gradeD + gradeF }
    var stressed: Int { course.stressedStudentsCount ?? 0 }
    var needsSupport: Bool { atRisk > 0 || stressed > 0 }

    var averageGPA: Double {
        guard totalGraded > 0 else { return 0 }
        let points = gradeA * 4 + gradeB * 3 + gradeC * 2 + gradeD
        return Double(points) / Double(totalGraded)
    }

    func percentage(_ count: Int) -> Int {
        guard totalGraded > 0 else { return 0 }
        return Int(round(Double(count) / Double(totalGraded) * 100))
    }

    var passRate: Int {
        totalGraded > 0 ? percentage(totalGraded - gradeF) : 100
    }

    var gradeLabel: String {
        let gpa = averageGPA
        if gpa >= 3.67 { return "Grade: A" }
        if gpa >= 3.00 { return "Grade: B" }
        if gpa >= 2.00 { return "Grade: C" }
        if gpa >= 1.00 { return "Grade: D" }
        return "Grade: F"
    }

    var supportSummary: String {
        let title = course.courseTitle ?? "this course"
        var parts: [String] = []
        if atRisk > 0 {
            parts.append("\(atRisk) students have D or F grades in \(title).")
        }
        if stressed > 0 {
            parts.append("\(stressed) student(s) flagged with academic stress in chat.")
        }
        if parts.isEmpty {
            return "All enrolled students have satisfactory passing grades in \(title)."
        }
        return parts.joined(separator: " ")
    }
}
