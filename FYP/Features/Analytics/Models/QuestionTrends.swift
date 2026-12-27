import Foundation

enum TrendScope: String, Decodable {
    case advisees
    case overall
}

struct TrendPeriod: Equatable {
    var days = 30
    var endDate = Date()

    // The backend uses calendar days, without a time or timezone.
    static let dateFormat: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    var query: String {
        "days=\(days)&end_date=\(Self.dateFormat.string(from: endDate))"
    }
}

struct QuestionTrends: Decodable {
    let teacherId: Int?
    let scope: TrendScope?
    let startDate: Date
    let endDate: Date
    let previousStartDate: Date
    let previousEndDate: Date
    let totalQuestions: Int
    let uniqueStudents: Int
    let suggestiveQuestions: Int
    let informationalQuestions: Int
    let pendingQuestions: Int
    let dates: [Date]
    let topics: [QuestionTopic]
}

struct QuestionTopic: Decodable, Identifiable {
    let topic: String
    let source: String
    let questions: Int
    let uniqueStudents: Int
    let stressQuestions: Int
    let suggestiveQuestions: Int
    let informationalQuestions: Int
    let pendingQuestions: Int
    let previousQuestions: Int
    let changePercent: Double?
    let dailyCounts: [Int]

    var id: String { source + "-" + topic }
}

struct SuggestiveQuestion: Decodable {
    let topic: String
    let text: String
    let studentId: String?
}
