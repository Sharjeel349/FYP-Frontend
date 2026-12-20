import SwiftUI

struct SubjectStressView: View {
    @StateObject private var viewModel: SubjectStressViewModel

    init(period: TrendPeriod) {
        _viewModel = StateObject(wrappedValue: SubjectStressViewModel(period: period))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ReportPeriodPicker(scope: .overall, period: $viewModel.period)

                if let subjects = viewModel.subjects {
                    if subjects.isEmpty {
                        ContentUnavailableView(
                            "No stress signals", systemImage: "chart.bar",
                            description: Text("No student messages with a subject and a stress signal were recorded in this period.")
                        )
                    } else {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Stress signals by subject").font(.headline)
                            SubjectStressChart(subjects: subjects)
                        }
                        .padding()
                        .background(.background, in: RoundedRectangle(cornerRadius: 14))
                        Text("All reported subjects (\(subjects.count))").font(.headline)
                        LazyVStack(spacing: 12) {
                            ForEach(subjects) { subject in
                                subjectRow(subject)
                            }
                        }
                    }
                } else if let error = viewModel.errorMessage {
                    ContentUnavailableView {
                        Label("Couldn’t load report", systemImage: "exclamationmark.circle")
                    } description: {
                        Text(error)
                    } actions: {
                        Button("Try again") { Task { await viewModel.load() } }
                    }
                } else {
                    ProgressView("Loading subjects…")
                        .frame(maxWidth: .infinity)
                        .padding()
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Stress by Subject")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button("Refresh", systemImage: "arrow.clockwise") {
                Task { await viewModel.load() }
            }
            .disabled(viewModel.subjects == nil && viewModel.errorMessage == nil)
        }
        .task(id: viewModel.period) { await viewModel.load() }
    }

    private func subjectRow(_ subject: SubjectStressSummary) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(subject.courseId).font(.caption.bold()).foregroundStyle(.secondary)
            if subject.courseTitle != subject.courseId {
                Text(subject.courseTitle).font(.subheadline.bold())
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 18) { counts(subject) }
                VStack(alignment: .leading, spacing: 6) { counts(subject) }
            }
            .font(.subheadline)
            .monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.background, in: RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func counts(_ subject: SubjectStressSummary) -> some View {
        Label("^[\(subject.stressedStudentsCount) student](inflect: true)", systemImage: "person.2")
        Label("^[\(subject.stressMessagesCount) message](inflect: true)", systemImage: "bubble.left")
    }
}
