import Foundation

struct AuthResponse: Codable {
    let userId: Int
    let studentId: String?
    let teacherId: Int?
    let name: String
    let role: String
    let message: String
    let advisorToken: String?
    
    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case studentId = "student_id"
        case teacherId = "teacher_id"
        case name, role, message
        case advisorToken = "advisor_token"
    }
}
