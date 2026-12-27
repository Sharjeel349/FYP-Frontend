import Foundation

// The Admin response contains only these four course-level fields.
struct SubjectStressSummary: Decodable, Identifiable {
    let courseId: String
    let courseTitle: String
    let stressedStudentsCount: Int
    let stressMessagesCount: Int

    var id: String { courseId }
}

extension SubjectStressItem {
    var summary: SubjectStressSummary {
        SubjectStressSummary(
            courseId: courseId, courseTitle: courseTitle,
            stressedStudentsCount: stressedStudentsCount, stressMessagesCount: stressMessagesCount
        )
    }
}
