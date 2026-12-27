import Foundation

class TeacherStrictnessService {
    static let shared = TeacherStrictnessService()
    private let network = NetworkManager()

    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }()

    func fetchCourses() async throws -> [CourseOption] {
        let data = try await network.request(url: "/teacher/courses", method: "GET")
        return try decoder.decode([CourseOption].self, from: data)
    }

    func fetchStrictness(for course: CourseOption) async throws -> CourseStrictness {
        let path = "/teacher/courses/\(course.courseId)/strictness"
        let data = try await network.request(url: path, method: "GET")
        return try decoder.decode(CourseStrictness.self, from: data)
    }
}
