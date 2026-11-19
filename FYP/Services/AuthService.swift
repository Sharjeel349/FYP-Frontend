import Foundation

class AuthService {
    static let shared = AuthService()
    private let network = NetworkManager()
    
    func login(email: String, password: String) async throws -> AuthResponse {
        let body: [String: Any] = [
            "email": email,
            "password": password
        ]
        let data = try await network.request(url: "/auth/login", method: "POST", body: body)
        let authResponse = try JSONDecoder().decode(AuthResponse.self, from: data)
        
        UserDefaults.standard.set(authResponse.userId, forKey: "user_id")
        UserDefaults.standard.set(authResponse.role, forKey: "user_role")
        UserDefaults.standard.set(authResponse.name, forKey: "user_name")
        
        if let studentId = authResponse.studentId {
            UserDefaults.standard.set(studentId, forKey: "student_id")
        }
        if let teacherId = authResponse.teacherId {
            UserDefaults.standard.set(teacherId, forKey: "teacher_id")
        }
        
        return authResponse
    }
}
