import SwiftUI
import Charts

struct QuestionTrendsView: View {
    @StateObject private var viewModel: QuestionTrendsViewModel
    @State private var showSuggestive = false
    @State private var followUp: FollowUp?
    @State private var noteSaved = false

    private struct FollowUp: Identifiable {
        enum Kind { case note, meeting }
        let id = UUID()
        let studentId: String
        let kind: Kind
    }

    private let navy = Color(red: 0.14, green: 0.36, blue: 0.58)

    init(scope: TrendScope = .advisees) {
        _viewModel = StateObject(wrappedValue: QuestionTrendsViewModel(scope: scope))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if viewModel.scope == .overall {
                    NavigationLink {
                        PolicyListView()
                    } label: {
                        adminLink("University Policies", icon: "books.vertical")
                    }
                    NavigationLink {
                        ChatUsageView()
                    } label: {
                        adminLink("Chatbot Usage", icon: "person.3")
                    }
                    NavigationLink {
                        SubjectStressView(period: viewModel.period)
                    } label: {
                        adminLink("Stress by Subject", icon: "chart.bar")
                    }
                    NavigationLink {
                        SemesterStressView()
                    } label: {
                        adminLink("Stress by Semester", icon: "chart.bar.xaxis")
                    }
                    NavigationLink {
                        SemesterStressView(settingsOnly: true)
                    } label: {
                        adminLink("Semester Settings", icon: "calendar")
                    }
                }
                ReportPeriodPicker(scope: viewModel.scope, period: $viewModel.period)
                if let report = viewModel.report {
                    summary(report)
                    Picker("Report", selection: $showSuggestive) {
                        Text("Trend analysis").tag(false)
                        Text("Suggestive (\(report.suggestiveQuestions))").tag(true)
                    }
                    .pickerStyle(.segmented)

                    if showSuggestive {
                        suggestiveQuestions
                            .task { await viewModel.loadQuestions() }
                    } else {
                        trends(report)
                    }
                } else if let error = viewModel.errorMessage {
                    errorView(error)
                } else {
                    ProgressView("Loading trends…").padding()
                }
            }
            .padding()
        }
        .background(Color(red: 0.94, green: 0.95, blue: 0.97))
        .navigationTitle(viewModel.scope == .overall ? "Overall Question Trends" : "Question Trends")
        .navigationBarTitleDisplayMode(.inline)
        .tint(navy)
        .toolbar {
            Button("Refresh", systemImage: "arrow.clockwise") {
                Task { await viewModel.load() }
            }
            .disabled(viewModel.report == nil && viewModel.errorMessage == nil)
        }
        .task(id: viewModel.period) { await viewModel.load() }
        .sheet(item: $followUp) { action in
            switch action.kind {
            case .note:
                AdvisoryNoteSheet(studentId: action.studentId) {
                    noteSaved = true
                }
            case .meeting:
                SendMeetingSheet(studentId: action.studentId, studentName: "Advisee")
            }
        }
        .alert("Advisory note saved", isPresented: $noteSaved) {
            Button("OK", role: .cancel) { }
        }
    }

    private func adminLink(_ title: String, icon: String) -> some View {
        HStack {
            Label(title, systemImage: icon).font(.headline)
            Spacer()
            Image(systemName: "chevron.right").font(.caption.bold())
        }
        .padding()
        .background(.background, in: RoundedRectangle(cornerRadius: 14))
    }

    private func summary(_ report: QuestionTrends) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(dateRange(report.startDate, report.endDate))
                .font(.caption)
            HStack(alignment: .firstTextBaseline) {
                Text("^[\(report.totalQuestions) question](inflect: true)")
                    .font(.title2.bold())
                Spacer()
                Text("^[\(report.uniqueStudents) student](inflect: true)")
                    .font(.subheadline)
            }
            Divider().overlay(.white.opacity(0.4))
            breakdown(report.suggestiveQuestions, report.informationalQuestions, report.pendingQuestions)
        }
        .foregroundStyle(.white)
        .padding()
        .background(LinearGradient(colors: [navy, Color(red: 0.04, green: 0.11, blue: 0.18)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 16))
    }

    private func breakdown(_ suggestive: Int, _ informational: Int, _ pending: Int) -> some View {
        HStack(spacing: 6) {
            metric("Suggestive", suggestive)
            metric("Informational", informational)
            metric("Pending", pending)
        }
    }

    private func metric(_ title: String, _ count: Int) -> some View {
        VStack(spacing: 3) {
            Text(count, format: .number).font(.headline)
            Text(title).font(.caption)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func trends(_ report: QuestionTrends) -> some View {
        if report.totalQuestions == 0 {
            ContentUnavailableView("No questions in this period", systemImage: "chart.bar",
                                   description: Text("Choose another date or a longer period."))
        } else {
            VStack(alignment: .leading, spacing: 10) {
                Text("Daily questions").font(.headline)
                dailyChart(viewModel.dailyActivity())
            }
            .trendCard()
        }

        if !report.topics.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text("Topics by question count").font(.headline)
                Text("Compared with \(dateRange(report.previousStartDate, report.previousEndDate))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            ForEach(report.topics) { topic in
                topicCard(topic, total: report.totalQuestions)
            }
        }
    }

    private func topicCard(_ topic: QuestionTopic, total: Int) -> some View {
        DisclosureGroup {
            VStack(alignment: .leading, spacing: 14) {
                Divider()
                breakdown(topic.suggestiveQuestions, topic.informationalQuestions, topic.pendingQuestions)
                HStack {
                    Text("^[\(topic.uniqueStudents) student](inflect: true)")
                    Spacer()
                    Text("Stress flags · \(topic.stressQuestions)")
                }
                .font(.caption)
                if topic.questions > 0 {
                    dailyChart(viewModel.dailyActivity(for: topic))
                }
            }
            .padding(.top, 8)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(topic.topic).font(.subheadline.bold()).foregroundStyle(.primary)
                    Spacer()
                    Text(topic.questions, format: .number).font(.headline).foregroundStyle(navy)
                }
                ProgressView(value: Double(topic.questions), total: Double(max(total, 1)))
                    .accessibilityLabel("Share of all questions")
                HStack {
                    Text("Previously \(topic.previousQuestions)")
                    if topic.source == "discovered" { Text("· Auto-detected") }
                    Spacer()
                    Text(viewModel.changeLabel(for: topic)).bold().foregroundStyle(navy)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            .padding(.trailing, 4)
        }
        .trendCard()
    }

    private func dailyChart(_ days: [QuestionDay]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if let peak = days.max(by: { $0.count < $1.count }) {
                Text("Peak of \(peak.count) on \(peak.date.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Chart(days) { day in
                BarMark(x: .value("Day", day.date, unit: .day), y: .value("Questions", day.count))
                    .foregroundStyle(navy)
                    .cornerRadius(3)
            }
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 4)) {
                    AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                }
            }
            .frame(height: 145)
        }
    }

    private var suggestiveQuestions: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Suggestive Questions").font(.headline)
            Text(viewModel.scope == .overall
                 ? "Students asking for advice. Registered names and student IDs are masked."
                 : "Tap a student ID to log a note or invite that student to a meeting.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            if let error = viewModel.questionError {
                errorView(error)
            } else if let questions = viewModel.questions {
                if questions.isEmpty {
                    ContentUnavailableView("No suggestive questions", systemImage: "bubble.left.and.bubble.right",
                                           description: Text("Try a different period or refresh once pending questions are classified."))
                } else {
                    let filtered = viewModel.filteredQuestions
                    HStack {
                        Text("\(filtered.count) · Newest first").font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        Picker("Topic", selection: $viewModel.selectedTopic) {
                            Text("All topics").tag(nil as String?)
                            ForEach(viewModel.questionTopics, id: \.self) { topic in
                                Text(topic).tag(topic as String?)
                            }
                        }
                        .pickerStyle(.menu)
                        .labelsHidden()
                    }
                    LazyVStack(spacing: 12) {
                        ForEach(filtered.indices, id: \.self) { index in
                            questionCard(filtered[index])
                        }
                    }
                }
            } else {
                ProgressView("Loading questions…").frame(maxWidth: .infinity)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func questionCard(_ question: SuggestiveQuestion) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(question.topic)
                .font(.caption.bold())
                .foregroundStyle(navy)
            Text(verbatim: question.text)
                .fixedSize(horizontal: false, vertical: true)

            if viewModel.scope == .advisees, let id = question.studentId, !id.isEmpty {
                Divider()
                Menu {
                    Button("Log advisory note", systemImage: "square.and.pencil") {
                        followUp = FollowUp(studentId: id, kind: .note)
                    }
                    Button("Invite to meeting", systemImage: "calendar.badge.clock") {
                        followUp = FollowUp(studentId: id, kind: .meeting)
                    }
                } label: {
                    HStack {
                        Label(id, systemImage: "person.crop.circle")
                        Spacer()
                        Image(systemName: "chevron.down")
                    }
                    .font(.subheadline.bold())
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .accessibilityHint("Log an advisory note or invite this student to a meeting")
            }
        }
        .trendCard()
    }

    private func errorView(_ message: String) -> some View {
        ContentUnavailableView {
            Label("Couldn’t load report", systemImage: "exclamationmark.circle")
        } description: {
            Text(message)
        } actions: {
            Button("Try again") { Task { await viewModel.load() } }
        }
    }

    private func dateRange(_ start: Date, _ end: Date) -> String {
        start.formatted(date: .abbreviated, time: .omitted) + " – " + end.formatted(date: .abbreviated, time: .omitted)
    }
}

private extension View {
    func trendCard() -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(.white, in: RoundedRectangle(cornerRadius: 14))
    }
}
