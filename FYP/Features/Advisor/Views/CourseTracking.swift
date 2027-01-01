import SwiftUI

private struct PlanCourse: Decodable, Identifiable {
    let courseId: String
    let title: String
    let reason: String?
    var id: String { courseId }
}

private struct CoursePlan: Decodable, Identifiable {
    let planId: Int
    let studentId, name, sectionCode, sectionSemester, semester, status, createdAt: String
    let question, reply: String
    let matched, missing, extra: [PlanCourse]
    let confirmed, reviewed, needsReview: Bool
    let studentReason: String?
    var id: Int { planId }
    var total: Int { matched.count + missing.count }
    var summary: String { "\(matched.count) of \(total) recommendations matched" }
    var color: Color {
        if reviewed { return .secondary }
        if needsReview { return .orange }
        return missing.isEmpty ? .green : .blue
    }
}

private enum PlanAPI {
    static func request(_ path: String, body: [String: Any]? = nil) async throws -> Data {
        guard let token = AuthService.shared.advisorToken else {
            throw NSError(domain: "Login", code: 401, userInfo: [NSLocalizedDescriptionKey: "Please sign in again."])
        }
        let data = try await NetworkManager().request(url: "/recommendations/\(path)",
            method: body == nil ? "GET" : "POST", body: body, bearerToken: token)
        guard token == AuthService.shared.advisorToken else { throw CancellationError() }
        return data
    }

    static func fetch<T: Decodable>(_ path: String) async throws -> T {
        let data = try await request(path)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(T.self, from: data)
    }
}

struct CourseTrackingCard: View {
    let section: String
    @State private var alerts: [String: Int] = [:]

    var body: some View {
        let count = section == "All" ? alerts.values.reduce(0, +) : (alerts[section] ?? 0)
        NavigationLink {
            CourseTrackingView(section: section)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "checklist").font(.title2).foregroundStyle(.blue)
                Text("Course Recommendation Tracking").font(.subheadline.bold())
                Spacer()
                if count > 0 {
                    Text("\(count) to review").font(.caption.bold()).foregroundStyle(.orange)
                }
                Image(systemName: "chevron.right").font(.caption).foregroundStyle(.gray)
            }
            .foregroundStyle(.primary)
            .padding(14)
            .background(.background, in: RoundedRectangle(cornerRadius: 12))
        }
        .task { alerts = (try? await PlanAPI.fetch("alerts")) ?? [:] }
    }
}

private func inSection(_ plan: CoursePlan, _ section: String) -> Bool {
    section == "All" || section == plan.sectionCode || section == "\(plan.sectionCode) (\(plan.sectionSemester))"
}

struct CourseTrackingView: View {
    var section = "All"
    var student = false
    @State private var plans: [CoursePlan] = []
    @State private var term = "All"
    @State private var status = "All"
    @State private var failure: String?
    @State private var loading = true
    private let options = ["All", "Needs Review", "Pending", "Fully Followed", "Partially Followed", "Not Followed", "Reviewed"]

    private var results: [CoursePlan] {
        plans.filter { plan in
            guard term == "All" || term == plan.semester else { return false }
            switch status {
            case "All": return true
            case "Needs Review": return plan.needsReview
            case "Reviewed": return plan.reviewed
            default: return plan.status == status
            }
        }
    }

    var body: some View {
        List {
            if let failure {
                Text(failure).foregroundStyle(.red)
                Button("Retry") { Task { await load() } }
            } else if loading {
                ProgressView("Loading plans…")
            } else if plans.isEmpty {
                ContentUnavailableView("No recommendations yet", systemImage: "checklist",
                    description: Text(student ? "Ask the chatbot “Which courses should I take next semester?” to create a plan." : "Plans appear when an advisee asks the chatbot for course recommendations."))
            } else {
                Section {
                    Picker("Semester", selection: $term) {
                        ForEach(["All"] + Set(plans.map(\.semester)).sorted(), id: \.self) { Text($0) }
                    }.pickerStyle(.menu)
                    Picker("Status", selection: $status) {
                        ForEach(options, id: \.self) { Text($0) }
                    }.pickerStyle(.menu)
                } footer: {
                    Text("Missing courses stay pending until the admin confirms registration records are complete.")
                }
                Section(results.count == 1 ? "1 plan" : "\(results.count) plans") {
                    if results.isEmpty { Text("No plans match your filters.") }
                    ForEach(results) { plan in
                        NavigationLink {
                            CoursePlanDetail(plan: plan, student: student)
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(student ? plan.semester : plan.name).font(.headline)
                                if !student { Text("\(plan.studentId) · \(plan.semester)").font(.caption) }
                                Text(plan.summary).font(.subheadline)
                                ProgressView(value: Double(plan.matched.count), total: Double(plan.total)).tint(plan.color)
                                Text(plan.status + (plan.reviewed ? " · Reviewed" : plan.needsReview ? " · Needs review" : ""))
                                    .font(.caption.bold()).foregroundStyle(plan.color)
                            }.padding(.vertical, 5)
                        }
                    }
                }
            }
        }
        .navigationTitle(student ? "My Course Plans" : "Course Recommendations")
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
        .refreshable { await load() }
    }

    private func load() async {
        defer { loading = false }
        do {
            let rows: [CoursePlan] = try await PlanAPI.fetch(student ? "student" : "advisor")
            plans = rows.filter { inSection($0, section) }
            failure = nil
        } catch { failure = error.localizedDescription }
    }
}

private struct CoursePlanDetail: View {
    let plan: CoursePlan
    let student: Bool
    @Environment(\.dismiss) private var dismiss
    @State private var reason = ""
    @State private var meeting = false
    @State private var note = false
    @State private var savedNote = false
    @State private var busy = false
    @State private var failure: String?

    var body: some View {
        List {
            Section {
                Text(plan.name).font(.headline)
                Text("\(plan.studentId) · \(plan.semester)").font(.subheadline)
                LabeledContent("Recommended on", value: String(plan.createdAt.prefix(10)))
                LabeledContent("Status", value: plan.status)
                ProgressView(value: Double(plan.matched.count), total: Double(plan.total)) {
                    Text(plan.summary)
                }.tint(plan.color)
            }
            courses("Recommended and enrolled", plan.matched, "checkmark.circle.fill", .green)
            courses("Recommended but missing", plan.missing, "minus.circle", .orange)
            courses("Other enrolled courses", plan.extra, "plus.circle", .blue)
            Section {
                DisclosureGroup("Chatbot conversation") {
                    Text(plan.question).font(.headline)
                    Text(plan.reply)
                }
            }
            if student {
                Section("Explain your course choices to your advisor") {
                    TextField("For example, a timetable clash", text: $reason, axis: .vertical)
                        .lineLimit(2...6)
                    Text("\(reason.count)/500").font(.caption).foregroundStyle(.secondary)
                    Button("Save explanation") { Task { await save() } }
                        .disabled(busy || reason.count > 500 || reason == (plan.studentReason ?? ""))
                }
            } else {
                Section("Student explanation") {
                    Text(plan.studentReason ?? "No explanation provided.")
                }
                Section("Follow-up") {
                    Button("Call to Office", systemImage: "calendar.badge.plus") { meeting = true }
                    Button("Add Advisory Note", systemImage: "square.and.pencil") { note = true }
                    if savedNote { Text("Note saved to the student record.").font(.caption) }
                    if plan.confirmed {
                        Button(plan.reviewed ? "Reopen Review" : "Mark as Reviewed") {
                            Task { await save() }
                        }.disabled(busy)
                    } else {
                        Text("Review becomes available after registration is confirmed.").font(.caption)
                    }
                }
            }
            if let failure { Text(failure).foregroundStyle(.red) }
        }
        .navigationTitle("Course Plan")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { reason = plan.studentReason ?? "" }
        .sheet(isPresented: $meeting) {
            SendMeetingSheet(studentId: plan.studentId, studentName: plan.name)
        }
        .sheet(isPresented: $note) {
            AdvisoryNoteSheet(studentId: plan.studentId) { savedNote = true }
        }
    }

    @ViewBuilder
    private func courses(_ title: String, _ list: [PlanCourse], _ icon: String, _ color: Color) -> some View {
        if !list.isEmpty {
            Section(title) {
                ForEach(list) { course in
                    HStack {
                        Image(systemName: icon).foregroundStyle(color)
                        VStack(alignment: .leading) {
                            Text(course.title)
                            Text(course.courseId).font(.caption.bold())
                            if let reason = course.reason {
                                Text(reason).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
    }

    private func save() async {
        busy = true
        defer { busy = false }
        do {
            if student {
                _ = try await PlanAPI.request("\(plan.id)/reason", body: ["reason": reason])
            } else {
                var payload: [String: Any] = ["reviewed": !plan.reviewed,
                    "enrolled": (plan.matched + plan.extra).map(\.courseId)]
                payload["reason"] = plan.studentReason
                _ = try await PlanAPI.request("\(plan.id)/review", body: payload)
            }
            dismiss()
        } catch { failure = error.localizedDescription }
    }
}

struct RegistrationConfirmation: View {
    private struct Period: Decodable, Identifiable {
        let sessionCode, semester: String
        let students: Int
        let confirmed: Bool
        var id: String { sessionCode }
    }
    @State private var periods: [Period] = []
    @State private var selected: Period?
    @State private var errorMessage: String?
    @State private var busy = false

    var body: some View {
        Section {
            if let errorMessage {
                Text(errorMessage).foregroundStyle(.red)
                Button("Retry") { Task { await update() } }
            } else if periods.isEmpty {
                Text("No course plans yet.").foregroundStyle(.secondary)
            }
            ForEach(periods) { period in
                VStack(alignment: .leading) {
                    Text("\(period.semester) · \(period.students) students")
                    Button(period.confirmed ? "Reopen registration" : "Confirm enrollment records") {
                        selected = period
                    }.disabled(busy)
                }
            }
        } header: {
            Text("Course recommendation tracking")
        } footer: {
            Text("Confirm only after all enrollment records have been imported. This enables advisor reviews.")
        }
        .alert(item: $selected) { period in
            Alert(title: Text(period.semester),
                  message: Text(period.confirmed ? "Reopen registration and clear reviews for this term?" :
                    "Are all enrollment records complete? Missing courses will be flagged for advisors."),
                  primaryButton: .default(Text("Confirm")) { Task { await update(period) } },
                  secondaryButton: .cancel())
        }
        .task { await update() }
    }

    private func update(_ period: Period? = nil) async {
        busy = true
        defer { busy = false }
        do {
            if let period {
                _ = try await PlanAPI.request("periods/\(period.id)", body: ["confirmed": !period.confirmed])
            }
            periods = try await PlanAPI.fetch("periods")
            errorMessage = nil
        } catch { errorMessage = error.localizedDescription }
    }
}
