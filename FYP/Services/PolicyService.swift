import Foundation

class PolicyService {
    private let network = NetworkManager()
    private let path = "/admin/policies"
    private let decoder = JSONDecoder()

    init() {
        decoder.keyDecodingStrategy = .convertFromSnakeCase
    }

    func fetchPolicies() async throws -> [UniversityPolicy] {
        let data = try await network.request(
            url: path, method: "GET", bearerToken: AuthService.shared.advisorToken
        )
        return try decoder.decode([UniversityPolicy].self, from: data)
    }

    func publish(_ policy: UniversityPolicy) async throws -> UniversityPolicy {
        var body: [String: Any] = [
            "title": policy.title,
            "content": policy.content,
            "roman_urdu": policy.romanUrdu
        ]
        if !policy.isNew {
            body["revision"] = policy.revision
        }
        let data = try await network.request(
            url: policy.isNew ? path : "\(path)/\(policy.id)",
            method: policy.isNew ? "POST" : "PUT",
            body: body,
            bearerToken: AuthService.shared.advisorToken
        )
        return try decoder.decode(UniversityPolicy.self, from: data)
    }
}
