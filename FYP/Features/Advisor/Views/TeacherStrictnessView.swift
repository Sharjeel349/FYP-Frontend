import SwiftUI

struct TeacherStrictnessView: View {
    @StateObject private var viewModel = TeacherStrictnessViewModel()
    @FocusState private var isSearching: Bool
    private let navy = Color(red: 0.14, green: 0.36, blue: 0.58)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let course = viewModel.selectedCourse {
                selectedSubject(course)
            } else {
                searchField
            }

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    if viewModel.isLoading {
                        ProgressView(viewModel.selectedCourse == nil ? "Loading subjects…" : "Loading teachers…")
                            .frame(maxWidth: .infinity)
                            .padding(.top, 40)
                    } else if let error = viewModel.errorMessage {
                        ContentUnavailableView {
                            Label("Couldn’t load data", systemImage: "wifi.exclamationmark")
                        } description: {
                            Text(error)
                        } actions: {
                            Button("Try again") { Task { await viewModel.load() } }
                        }
                    } else if viewModel.selectedCourse == nil {
                        subjectList
                    } else {
                        teacherList
                    }
                }
                .padding(.bottom)
            }
            .id(viewModel.selectedCourse?.id ?? viewModel.searchText)
            .scrollDismissesKeyboard(.interactively)
        }
        .padding(.horizontal)
        .padding(.top, 12)
        .background(Color.main.ignoresSafeArea())
        .navigationTitle("Teacher Strictness")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: viewModel.selectedCourse?.id) {
            await viewModel.load()
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(navy)
            TextField("Subject, OOP or CSC-102", text: $viewModel.searchText)
                .focused($isSearching)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
                .onSubmit { isSearching = false }
            if !viewModel.searchText.isEmpty {
                Button {
                    viewModel.searchText = ""
                    isSearching = true
                } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding()
        .background(.white, in: RoundedRectangle(cornerRadius: 14))
    }

    @ViewBuilder
    private var subjectList: some View {
        let matches = viewModel.matches
        if viewModel.courses.isEmpty {
            ContentUnavailableView("No subjects available", systemImage: "books.vertical")
        } else if matches.isEmpty {
            ContentUnavailableView.search(text: viewModel.searchText)
        } else {
            Text("Select a subject")
                .font(.headline)
                .padding(.top, 4)
            ForEach(matches) { course in
                Button {
                    isSearching = false
                    viewModel.select(course)
                } label: {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(course.title.capitalized)
                                .font(.subheadline.bold())
                            HStack(spacing: 8) {
                                Text(course.courseId)
                                if !course.abbreviation.isEmpty {
                                    Text(course.abbreviation).bold().foregroundStyle(navy)
                                }
                            }
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            if !course.isActive {
                                Text("Not currently offered").font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                        Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(.white, in: RoundedRectangle(cornerRadius: 12))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func selectedSubject(_ course: CourseOption) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text(course.courseId).font(.caption.bold())
                Text(course.title.capitalized).font(.headline)
            }
            Spacer()
            Button("Change") {
                viewModel.select(nil)
                isSearching = true
            }
            .font(.subheadline.bold())
            .buttonStyle(.bordered)
            .accessibilityLabel("Change subject")
        }
        .foregroundStyle(.white)
        .padding()
        .background(navy.gradient, in: RoundedRectangle(cornerRadius: 14))
    }

    @ViewBuilder
    private var teacherList: some View {
        if viewModel.teachers.isEmpty {
            ContentUnavailableView("No active teachers", systemImage: "person.2",
                description: Text("No teachers are currently assigned to this subject."))
        } else {
            Text("Current teachers").font(.headline)
            Text("Strictness compares past D and F grades for this subject among students with similar earlier GPAs.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            ForEach(viewModel.teachers) { teacher in
                teacherCard(teacher)
            }
        }
    }

    private func teacherCard(_ teacher: TeacherStrictness) -> some View {
        let color = levelColor(teacher.strictnessLevel)
        return VStack(alignment: .leading, spacing: 10) {
            Text(teacher.teacherName).font(.headline)
            if !teacher.sections.isEmpty {
                Text("Sections \(teacher.sections.joined(separator: ", "))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if let actual = teacher.observedDfRate, let expected = teacher.expectedDfRate {
                Text(teacher.strictnessLevel)
                    .font(.subheadline.bold())
                    .foregroundStyle(color)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(color.opacity(0.1), in: Capsule())
                LabeledContent("Matched D/F rate", value: percent(actual))
                LabeledContent("Expected D/F rate", value: percent(expected))
                Text("Based on \(teacher.comparableGrades) comparable grades.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Divider()
            if teacher.totalGraded == 0 {
                Text("No completed grades yet.")
                    .foregroundStyle(.secondary)
            } else {
                if let rate = teacher.dfRate {
                    LabeledContent("Overall D/F rate", value: percent(rate))
                        .font(.subheadline.bold())
                        .foregroundStyle(navy)
                }
                Text(teacher.totalGraded == 1 ? "1 completed grade" : "\(teacher.totalGraded) completed grades")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                HStack(spacing: 4) {
                    gradeCell("A", teacher.aRate)
                    gradeCell("B", teacher.bRate)
                    gradeCell("C", teacher.cRate)
                    gradeCell("D", teacher.dRate)
                    gradeCell("F", teacher.fRate)
                }
            }
        }
        .font(.subheadline)
        .padding()
        .background(.white, in: RoundedRectangle(cornerRadius: 14))
    }

    private func percent(_ rate: Double) -> String {
        rate.formatted(.number.precision(.fractionLength(0...1))) + "%"
    }

    private func gradeCell(_ grade: String, _ rate: Double?) -> some View {
        VStack(spacing: 4) {
            Text(grade)
                .font(.caption.bold())
                .foregroundStyle(navy)
            Text(rate.map(percent) ?? "—")
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(navy.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .combine)
    }

    private func levelColor(_ level: String) -> Color {
        switch level {
        case "Higher": return Color(red: 0.68, green: 0.29, blue: 0.04)
        case "Lower": return Color(red: 0.04, green: 0.44, blue: 0.33)
        case "Typical": return navy
        default: return .secondary
        }
    }
}
