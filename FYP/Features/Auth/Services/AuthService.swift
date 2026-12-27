import Foundation

class AuthService {
    static let shared = AuthService()
    private let network = NetworkManager()
    private(set) var advisorToken: String?
    
    func login(email: String, password: String) async throws -> AuthResponse {
        let body: [String: Any] = [
            "email": email,
            "password": password
        ]
        let data = try await network.request(url: "/auth/login", method: "POST", body: body)
        let authResponse = try JSONDecoder().decode(AuthResponse.self, from: data)
        
        advisorToken = authResponse.advisorToken
        UserDefaults.standard.set(authResponse.userId, forKey: "user_id")
        UserDefaults.standard.set(authResponse.role, forKey: "user_role")
        UserDefaults.standard.set(authResponse.name, forKey: "user_name")
        
        if let studentId = authResponse.studentId {
            UserDefaults.standard.set(studentId, forKey: "student_id")
        }
        if authResponse.role.lowercased() == "teacher", let teacherId = authResponse.teacherId, teacherId > 0 {
            UserDefaults.standard.set(teacherId, forKey: "teacher_id")
        } else {
            UserDefaults.standard.removeObject(forKey: "teacher_id")
        }
        
        return authResponse
    }

    func logout() {
        if let token = advisorToken {
            advisorToken = nil
            Task {
                _ = try? await network.request(url: "/auth/logout", method: "POST", bearerToken: token)
            }
        }
        let defaults = UserDefaults.standard
        for key in ["user_id", "user_role", "user_name", "student_id", "teacher_id"] {
            defaults.removeObject(forKey: key)
        }
    }

    func requireTeacherId() throws -> Int {
        let defaults = UserDefaults.standard
        let teacherId = defaults.integer(forKey: "teacher_id")
        guard defaults.string(forKey: "user_role")?.lowercased() == "teacher", teacherId > 0 else {
            throw NSError(domain: "Login", code: 1, userInfo: [
                NSLocalizedDescriptionKey: "No teacher ID found. Please log in again."
            ])
        }
        return teacherId
    }

    var psychiatristName: String {
        let stored = UserDefaults.standard.string(forKey: "user_name") ?? ""
        return stored.isEmpty ? "University Psychiatrist" : stored
    }
}
