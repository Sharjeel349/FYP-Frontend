import Foundation
import Combine

struct QuestionDay: Identifiable {
    let date: Date
    let count: Int
    var id: Date { date }
}

@MainActor
class QuestionTrendsViewModel: ObservableObject {
    @Published var period = TrendPeriod()
    @Published private(set) var report: QuestionTrends?
    @Published private(set) var errorMessage: String?

    @Published var selectedTopic: String?
    @Published private(set) var questions: [SuggestiveQuestion]?
    @Published private(set) var questionError: String?

    let scope: TrendScope
    private let service = TeacherService.shared

    init(scope: TrendScope = .advisees) {
        self.scope = scope
    }

    func load() async {
        let requested = period
        report = nil
        errorMessage = nil
        questions = nil
        questionError = nil
        selectedTopic = nil

        do {
            let result = try await service.fetchQuestionTrends(scope: scope, period: requested)
            guard !Task.isCancelled, period == requested else { return }
            report = result
        } catch {
            guard !Task.isCancelled, period == requested else { return }
            errorMessage = error.localizedDescription
        }
    }

    // Fetch question text only when the Suggestive tab is open.
    func loadQuestions() async {
        let requested = period
        questions = nil
        questionError = nil
        selectedTopic = nil

        do {
            let result = try await service.fetchSuggestiveQuestions(scope: scope, period: requested)
            guard !Task.isCancelled, period == requested else { return }
            questions = result
        } catch {
            guard !Task.isCancelled, period == requested else { return }
            questionError = error.localizedDescription
        }
    }

    var questionTopics: [String] {
        Array(Set((questions ?? []).map(\.topic))).sorted()
    }

    var filteredQuestions: [SuggestiveQuestion] {
        guard let questions else { return [] }
        guard let selectedTopic else { return questions }
        return questions.filter { $0.topic == selectedTopic }
    }

    func dailyActivity(for topic: QuestionTopic? = nil) -> [QuestionDay] {
        guard let report else { return [] }
        var counts = Array(repeating: 0, count: report.dates.count)
        for item in report.topics where topic == nil || item.id == topic?.id {
            for index in counts.indices where index < item.dailyCounts.count {
                counts[index] += item.dailyCounts[index]
            }
        }
        return zip(report.dates, counts).map { QuestionDay(date: $0, count: $1) }
    }

    func changeLabel(for topic: QuestionTopic) -> String {
        guard let change = topic.changePercent else { return "New" }
        let number = change.formatted(.number.precision(.fractionLength(0...1)))
        return (change > 0 ? "+" : "") + number + "%"
    }
}
