import Foundation
import Combine

@MainActor
class PolicyViewModel: ObservableObject {
    @Published private(set) var policies: [UniversityPolicy] = []
    @Published private(set) var isLoading = false
    @Published private(set) var isSaving = false
    @Published private(set) var loadError: String?
    @Published var search = ""

    private let service = PolicyService()

    var filteredPolicies: [UniversityPolicy] {
        let term = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return policies.filter {
            term.isEmpty || $0.title.localizedCaseInsensitiveContains(term)
                || $0.content.localizedCaseInsensitiveContains(term)
                || $0.romanUrdu.localizedCaseInsensitiveContains(term)
        }
    }

    func load() async {
        guard !isLoading, !isSaving else { return }
        isLoading = true
        loadError = nil
        defer { isLoading = false }
        do {
            policies = try await service.fetchPolicies()
        } catch {
            if !Task.isCancelled {
                loadError = error.localizedDescription
            }
        }
    }

    func publish(_ draft: UniversityPolicy) async throws {
        guard !isSaving, !isLoading else { throw URLError(.resourceUnavailable) }
        guard draft.isValid else {
            throw NSError(domain: "Policies", code: 422, userInfo: [
                NSLocalizedDescriptionKey: "Enter a title and English text within the character limits."
            ])
        }
        isSaving = true
        defer { isSaving = false }
        let saved = try await service.publish(draft)
        policies.removeAll { $0.id == saved.id }
        policies.insert(saved, at: 0)
        search = ""
    }
}
