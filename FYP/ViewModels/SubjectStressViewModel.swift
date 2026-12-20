import Foundation
import Combine

@MainActor
class SubjectStressViewModel: ObservableObject {
    @Published var period: TrendPeriod
    @Published private(set) var subjects: [SubjectStressSummary]?
    @Published private(set) var errorMessage: String?

    init(period: TrendPeriod) {
        self.period = period
    }

    func load() async {
        let requested = period
        subjects = nil
        errorMessage = nil
        do {
            let result = try await TeacherService.shared.fetchOverallSubjectStress(period: requested)
            guard !Task.isCancelled, requested == period else { return }
            subjects = result
        } catch {
            guard !Task.isCancelled, requested == period else { return }
            errorMessage = error.localizedDescription
        }
    }
}
