import SwiftUI
import Charts

private struct SemesterReport: Decodable, Identifiable {
    let term_id: Int?
    let name: String
    let current: Bool
    let average: Double?
    let students: [StudentStress]
    var id: Int { term_id ?? 0 }


}

private struct StudentStress: Decodable, Identifiable {
    let sid: String
    let name: String?
    let sessions: Int
    let average: Double?
    var id: String { sid }
}

struct SemesterStressView: View {
    var settingsOnly = false
    var advisorSection: String? = nil
    @State private var reports: [SemesterReport] = []
    @State private var chartStyle: DataChartStyle = .line
    @State private var selectedStudentID: String?
    @State private var draft = ""
    @State private var error: String?
    @State private var busy = false
    private let network = NetworkManager()

    var body: some View {
        List {
            if settingsOnly {
                Section("Semester configuration") {
                    if let current = reports.first(where: \.current) {
                        LabeledContent("Current semester", value: current.name)
                    }
                    TextField("New semester name", text: $draft)
                    Button("Start new semester") {
                        Task { await update(activate: true) }
                    }
                    .disabled(busy || draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                RegistrationConfirmation()
            } else if let advisorSection {
                LabeledContent("Section", value: advisorSection)
            }
            if let error { Text(error).foregroundStyle(.red) }
            if !settingsOnly {
                semesterChart
                Section {
                    ForEach(reports) { term in
                        DisclosureGroup {
                            if term.students.isEmpty { Text("No chat sessions") }
                            ForEach(term.students) { student in
                                VStack(alignment: .leading) {
                                    LabeledContent(student.name ?? student.sid, value: stressSummary(student.average))
                                    Text("\(student.sid) · Sessions: \(student.sessions)").font(.caption)
                                }
                            }
                        } label: {
                            LabeledContent(term.name, value: stressSummary(term.average))
                        }
                    }
                } header: {
                    Text("Student stress by semester")
                } footer: {
                    Text("Each scored session counts equally. Its score is the percentage of labeled student messages marked stressed.")
                }
            }
        }
        .navigationTitle(settingsOnly ? "Semester Settings" : "Stress by Semester")
        .task { await update() }
    }

    // The same student can appear in several terms. Use the registration number
    // as the picker identity so students who share a name stay distinct.
    private var chartStudents: [StudentStress] {
        var seen = Set<String>()
        return reports.flatMap(\.students)
            .filter { seen.insert($0.sid).inserted }
            .sorted { ($0.name ?? "", $0.sid) < ($1.name ?? "", $1.sid) }
    }

    private var semesterChart: some View {
        let terms = reports.filter { $0.term_id != nil }.sorted {
            ($0.name.semesterCalendarOrder ?? Int.max, $0.id) < ($1.name.semesterCalendarOrder ?? Int.max, $1.id)
        }
        return Section("Semester stress trend") {
            Picker("Chart", selection: $chartStyle) {
                Text("Line").tag(DataChartStyle.line)
                Text("Bar").tag(DataChartStyle.bar)
            }
            .pickerStyle(.segmented)

            Picker("Student", selection: $selectedStudentID) {
                Text("All students").tag(nil as String?)
                ForEach(chartStudents) { student in
                    Text(student.name.map { "\($0) · \(student.sid)" } ?? student.sid)
                        .tag(Optional(student.sid))
                }
            }

            // Create one point per semester. Keep missing scores nil so the chart
            // shows a gap when the selected student has no scored sessions.
            let samples = terms.map { term in
                let score: Double?
                if let selectedStudentID {
                    score = term.students.first { $0.sid == selectedStudentID }?.average
                } else {
                    score = term.average
                }
                return ChartSample(x: term.name, y: score, accessibilityText: stressSummary(score))
            }
            DataChart(samples: samples, style: chartStyle, xLabel: "Semester",
                      yLabel: "Average stress (%)", emptyMessage: "No scored semesters yet.")
                .chartXScale(domain: terms.map(\.name))
                .chartYScale(domain: 0...100)
                .frame(height: samples.contains { $0.y != nil } ? 220 : nil)
        }
    }

    private func stressSummary(_ average: Double?) -> String {
        guard let average else { return "Unscored" }
        let label: String
        switch average {
        case 0: label = "No stress flagged"
        case ..<50: label = "Mild stress"
        case ..<75: label = "Moderate stress"
        default: label = "High stress"
        }
        return "\(average.formatted())% · \(label)"
    }

    @MainActor private func update(activate: Bool = false) async {
        guard !busy else { return }
        busy = true
        defer { busy = false }
        error = nil
        let token = AuthService.shared.advisorToken
        do {
            if activate {
                _ = try await network.request(url: "/admin/semesters", method: "POST",
                                              body: ["name": draft], bearerToken: token)
                draft = ""
            }
            var path = "/admin/semesters"
            if let advisorSection {
                path = "/teacher/semesters"
                if advisorSection != "All",
                   let section = advisorSection.addingPercentEncoding(withAllowedCharacters: .alphanumerics) {
                    path += "?section=\(section)"
                }
            }
            let data = try await network.request(url: path, method: "GET", bearerToken: token)
            reports = try JSONDecoder().decode([SemesterReport].self, from: data)
        } catch {
            self.error = error.localizedDescription
        }
    }
}
