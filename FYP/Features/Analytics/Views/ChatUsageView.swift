import SwiftUI

struct ChatUsageRow: Decodable {
    let discipline: String
    let semester: String
    let activeStudents: Int
    let flaggedStudents: Int
    let flaggedPercentage: Double
}

struct ChatUsageView: View {
    @State private var start = Calendar.current.date(byAdding: .day, value: -29, to: Date()) ?? Date()
    @State private var end = Date()
    @State private var rows: [ChatUsageRow]?
    @State private var errorMessage: String?
    @State private var retry = false

    @State private var selectedDiscipline: String?

    private struct Request: Equatable {
        let start: Date
        let end: Date
        let retry: Bool
    }

    var body: some View {
        List {
            Section("Date range") {
                DatePicker("From", selection: $start, in: ...end, displayedComponents: .date)
                DatePicker("Through", selection: $end, in: start...Date(), displayedComponents: .date)
                Text("Counts students who sent a message. The percentage shows how many had at least one message flagged for stress.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            if let rows {
                if rows.isEmpty { Text("No student messages in this date range.") }
                let disciplines = Set(rows.map(\.discipline)).sorted()
                if let discipline = disciplines.first(where: { $0 == selectedDiscipline }) ?? disciplines.first {
                    Section("Discipline") {
                        ScrollView(.horizontal) {
                            HStack(spacing: 8) {
                                ForEach(disciplines, id: \.self) { option in
                                    let selected = option == discipline
                                    Button {
                                        selectedDiscipline = option
                                    } label: {
                                        Text(option)
                                            .font(.subheadline.weight(.semibold))
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 8)
                                            .foregroundStyle(selected ? Color.white : Color.primary)
                                            .background(selected ? Color.indigo : Color.secondary.opacity(0.12), in: Capsule())
                                            .frame(minHeight: 44)
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityAddTraits(selected ? .isSelected : [])
                                }
                            }
                        }
                        .scrollIndicators(.hidden)
                    }
                    Section(discipline) {
                        ForEach(rows.filter { $0.discipline == discipline }.sorted {
                            $0.semester.localizedStandardCompare($1.semester) == .orderedAscending
                        }, id: \.semester) { row in
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Semester \(row.semester)").font(.headline)
                                Text("Active students: \(row.activeStudents)")
                                Text("Flagged for stress: \(row.flaggedStudents) (\(row.flaggedPercentage.formatted())%)")
                            }
                        }
                    }
                }
            } else if let errorMessage {
                Text(errorMessage)
                Button("Try again") { retry.toggle() }
            } else {
                ProgressView("Loading usage…")
            }
        }
        .navigationTitle("Chatbot Usage")
        .task(id: Request(start: start, end: end, retry: retry)) {
            rows = nil
            errorMessage = nil
            do {
                let result = try await TeacherService.shared.fetchChatUsage(start: start, end: end)
                try Task.checkCancellation()
                rows = result
            } catch {
                if !Task.isCancelled { errorMessage = error.localizedDescription }
            }
        }
    }
}
