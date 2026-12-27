import SwiftUI
import Charts

struct SubjectStressChart: View {
    let subjects: [SubjectStressSummary]
    @State private var showMessages = false

    private func count(_ subject: SubjectStressSummary) -> Int {
        showMessages ? subject.stressMessagesCount : subject.stressedStudentsCount
    }

    private var topSubjects: [SubjectStressSummary] {
        Array(subjects.sorted { count($0) > count($1) }.prefix(6))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("Compare subjects by", selection: $showMessages) {
                Text("Students").tag(false)
                Text("Messages").tag(true)
            }
            .pickerStyle(.segmented)

            let rows = topSubjects
            if subjects.count > rows.count {
                Text("Top \(rows.count) subjects").font(.caption.bold())
            }
            Chart(rows) { subject in
                BarMark(
                    x: .value(showMessages ? "Messages" : "Students", count(subject)),
                    y: .value("Subject", subject.courseId)
                )
                .foregroundStyle(showMessages ? Color.teal : Color(red: 0.14, green: 0.36, blue: 0.58))
                .cornerRadius(4)
                .annotation(position: .trailing) {
                    Text("\(count(subject))").font(.caption.bold()).monospacedDigit()
                }
                .accessibilityLabel(Text(subject.courseTitle))
                .accessibilityValue(Text(showMessages ? "\(count(subject)) messages" : "\(count(subject)) students"))
            }
            .chartXAxis(.hidden)
            .chartXScale(range: .plotDimension(endPadding: 44))
            .chartYAxis {
                AxisMarks(position: .leading, values: rows.map(\.courseId)) {
                    AxisValueLabel()
                }
            }
            .frame(height: CGFloat(rows.count * 34))
            Text("Each student counts once per subject. Messages count every student message tagged with a stress signal for that subject.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
