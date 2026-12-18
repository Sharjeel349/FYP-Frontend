import Foundation

struct CognitiveHealthViewModel {
    let totalCount: Int
    let records: [CognitiveTelemetryItem]
    let stressedRecords: [CognitiveTelemetryItem]
    let observationText: String
    let dominant: String
    let dominantPercent: Double
    let calm: Double
    let focused: Double
    let neutral: Double
    let mildStress: Double
    let moderateStress: Double
    let severeStress: Double

    init(analytics: CognitiveAnalytics?) {
        totalCount = analytics?.totalEvaluations ?? 0
        records = analytics?.recentEegRecords ?? []
        stressedRecords = records.filter { $0.state.lowercased().contains("stress") }

        let insights = analytics?.insights ?? []
        observationText = insights.isEmpty
            ? "Cognitive telemetry is actively recording student chat and learning engagement states."
            : insights.joined(separator: " ")

        let percentages = analytics?.mindStatePercentages ?? [:]
        calm = percentages["Calm"] ?? 0
        focused = percentages["Focused"] ?? 0
        neutral = percentages["Neutral"] ?? 0
        mildStress = percentages["Mild Stress"] ?? 0
        moderateStress = percentages["Moderate Stress"] ?? 0
        severeStress = percentages["Severe Stress"] ?? percentages["Stressed"] ?? 0

        dominant = analytics?.dominantState ?? "Neutral"
        let highest = max(calm, focused, neutral, mildStress, moderateStress, severeStress)
        dominantPercent = percentages[dominant] ?? highest
    }
}
