import SwiftUI
import Charts

struct ParentView: View {
    let onLogout: () -> Void
    @StateObject private var viewModel = ParentDashboardViewModel()

    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView("Loading children…")
            } else if let error = viewModel.errorMessage {
                Text(error)
            } else if viewModel.profile.isEmpty {
                Text("No children found")
            } else {
                List(viewModel.profile) { child in
                    NavigationLink {
                        ChildMessagesView(child: child)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(child.name).font(.headline)
                            Text(child.registrationNo)
                            Text("Semester: \(child.semester) · CGPA: \(child.cgpa?.formatted() ?? "—")")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("My children")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) { Button("Logout", action: onLogout) }
        }
        .task { await viewModel.loadProfile() }
    }
}

private struct ChildMessagesView: View {
    let child: ParentModel
    @State private var messages: [ChildMessage] = []
    @State private var isLoading = true
    @State private var errorMessage: String?

    var body: some View {
        List {
            Section("Semester stress trend") { ChildSemesterChart(studentId: child.id) }
            Section("Messages") {
            if isLoading {
                ProgressView("Loading messages…")
            } else if let errorMessage {
                Text(errorMessage)
            } else if messages.isEmpty {
                Text("No messages from this child")
            } else {
                ForEach(messages) { message in
                    VStack(alignment: .leading, spacing: 6) {
                        if message.isStressed {
                            Label("Stressed", systemImage: "exclamationmark.circle")
                                .font(.caption.bold())
                                .foregroundStyle(.red)
                        }
                        Text(message.messageText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .overlay {
                        if message.isStressed {
                            RoundedRectangle(cornerRadius: 8).strokeBorder(.red, lineWidth: 2)
                        }
                    }
                }
            }
            }
        }
        .navigationTitle(child.name)
        .task(id: child.id) {
            isLoading = true
            defer { isLoading = false }
            errorMessage = nil
            guard let parentId = UserDefaults.standard.object(forKey: "user_id") as? Int else {
                errorMessage = "Please log in again."
                return
            }
            do {
                messages = try await ParentService.shared.fetchMessages(parentId: parentId, studentId: child.id)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

private struct ChildSemesterChart: View {
    let studentId: String
    @State private var semesters: [ChildSemester]?
    @State private var errorMessage: String?
    @State private var isLoading = true

    var body: some View {
        Group {
            if let errorMessage {
                Text(errorMessage)
            } else if let semesters {
                let ordered = semesters.sorted { ($0.name.semesterCalendarOrder ?? Int.max, $0.termId) < ($1.name.semesterCalendarOrder ?? Int.max, $1.termId) }
                let samples = ordered.map { ChartSample(x: $0.name, y: $0.average) }
                DataChart(samples: samples, style: .line, xLabel: "Semester",
                          yLabel: "Average stress (%)", emptyMessage: "No scored semesters yet.")
                    .chartXScale(domain: ordered.map(\.name))
                    .chartYScale(domain: 0...100)
                    .frame(height: 220)
            } else if isLoading {
                ProgressView("Loading semester stress…")
            } else {
                Text("No semester stress data available.")
            }
        }
        .task(id: studentId) {
            semesters = nil
            isLoading = true
            defer { isLoading = false }
            errorMessage = nil
            guard let parentId = UserDefaults.standard.object(forKey: "user_id") as? Int else {
                errorMessage = "Please log in again."
                return
            }
            do {
                let terms = try await ParentService.shared.fetchSemesters(parentId: parentId, studentId: studentId)
                semesters = terms.sorted {
                    ($0.name.semesterCalendarOrder ?? Int.max, $0.termId) <
                    ($1.name.semesterCalendarOrder ?? Int.max, $1.termId)
                }
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}
