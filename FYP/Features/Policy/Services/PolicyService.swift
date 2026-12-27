import Foundation
import PDFKit

private struct IndexStatus: Decodable { let indexed: Bool }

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

    func importDocument(_ url: URL) async throws -> Bool {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        let text: String
        if url.pathExtension.lowercased() == "pdf" {
            text = PDFDocument(url: url)?.string ?? ""
        } else {
            text = try String(contentsOf: url, encoding: .utf8)
        }
        let data = try await network.request(url: path + "/documents", method: "POST",
                                             body: ["filename": url.lastPathComponent, "text": text],
                                             bearerToken: AuthService.shared.advisorToken)
        return try decoder.decode(IndexStatus.self, from: data).indexed
    }

    func rebuildIndex() async throws -> Bool {
        let data = try await network.request(url: path + "/documents/reindex", method: "POST",
                                             bearerToken: AuthService.shared.advisorToken)
        return try decoder.decode(IndexStatus.self, from: data).indexed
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
