import Foundation
import Combine

@MainActor
class TeacherStrictnessViewModel: ObservableObject {
    @Published var searchText = ""
    @Published private(set) var courses: [CourseOption] = []
    @Published private(set) var selectedCourse: CourseOption?
    @Published private(set) var teachers: [TeacherStrictness] = []
    @Published private(set) var isLoading = true
    @Published private(set) var errorMessage: String?

    private let service = TeacherStrictnessService.shared

    var matches: [CourseOption] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard !query.isEmpty else { return courses }

        let code = query.filter { $0.isLetter || $0.isNumber }
        var suggestions: [CourseOption] = []
        var otherMatches: [CourseOption] = []
        for course in courses {
            let title = course.title.uppercased()
            let courseId = course.courseId.uppercased().replacingOccurrences(of: "-", with: "")
            if title.hasPrefix(query) || course.abbreviation.hasPrefix(query) || courseId == code {
                suggestions.append(course)
            } else if (query.count > 1 && title.contains(query)) || (!code.isEmpty && courseId.contains(code)) {
                otherMatches.append(course)
            }
        }
        return suggestions + otherMatches
    }

    func select(_ course: CourseOption?) {
        teachers = []
        errorMessage = nil
        isLoading = course != nil
        selectedCourse = course
    }

    func load() async {
        let course = selectedCourse
        if course == nil && !courses.isEmpty { return }
        isLoading = true
        errorMessage = nil

        do {
            if let course {
                let report = try await service.fetchStrictness(for: course)
                guard !Task.isCancelled, course.id == selectedCourse?.id else { return }
                guard report.courseId == course.id else { throw URLError(.badServerResponse) }
                teachers = report.teachers
            } else {
                let catalog = try await service.fetchCourses()
                guard !Task.isCancelled else { return }
                courses = catalog
            }
        } catch {
            guard !Task.isCancelled, course?.id == selectedCourse?.id else { return }
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
