import SwiftUI

private struct EmotionCount: Decodable {
    let studentId: String
    let emotion: String
    let messageCount: Int
}

private struct EmotionMessage: Decodable, Identifiable {
    let messageId: Int
    let sessionId: Int
    let sender: String
    let messageText: String
    let emotion: String?
    let timestamp: String?
    var id: Int { messageId }
}

struct StudentEmotionCard: View {
    let students: [AdviseeStudent]

    var body: some View {
        NavigationLink {
            StudentEmotionReport(students: students)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "person.2.wave.2.fill")
                    .font(.title2)
                    .foregroundStyle(Color(red: 0.14, green: 0.36, blue: 0.58))
                Text("Student by Emotion").font(.subheadline.bold()).foregroundStyle(.black)
                Spacer()
                Image(systemName: "chevron.right").font(.caption).foregroundStyle(.gray)
            }
            .padding(14)
            .background(.white, in: RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.04), radius: 4, y: 2)
        }
    }
}

private struct StudentEmotionReport: View {
    let students: [AdviseeStudent]
    @State private var counts: [EmotionCount]?
    @State private var error: String?
    @State private var selected = "All"
    private let labels = ["All", "Neutral", "Calm", "Focused", "Stressed", "Mild Stress", "Moderate Stress", "Severe Stress"]

    var body: some View {
        Group {
            if let counts {
                report(counts)
            } else if let error {
                VStack {
                    Text(error)
                    Button("Retry") { Task { await load() } }
                }
            } else {
                ProgressView("Loading emotions…")
            }
        }
        .navigationTitle("Student by Emotion")
        .navigationBarTitleDisplayMode(.inline)
        .task { if counts == nil { await load() } }
    }

    private func report(_ counts: [EmotionCount]) -> some View {
        let ids = Set(students.map(\.studentId))
        let eligible = counts.filter { ids.contains($0.studentId) }
        let totals = Dictionary(grouping: eligible, by: \.emotion)
        let allCount = Set(eligible.map(\.studentId)).count
        let matches = eligible.filter { selected == "All" || $0.emotion == selected }
        let grouped = Dictionary(grouping: matches, by: \.studentId)
        return List {
            Section {
                Picker("Emotion", selection: $selected) {
                    ForEach(labels, id: \.self) { label in
                        let count = label == "All" ? allCount : (totals[label]?.count ?? 0)
                        Text("\(label) (\(count))").tag(label)
                    }
                }
                .pickerStyle(.menu)
                .tint(.indigo)
            } footer: {
                Text("Each emotion requires 5 or more student messages. Stressed means no severity was specified.")
            }
            if grouped.isEmpty {
                Text("No students meet the five-message threshold for this selection.")
                    .foregroundStyle(.secondary)
            }
            ForEach(students.filter { grouped[$0.studentId] != nil }) { student in
                Section {
                    ForEach(grouped[student.studentId] ?? [], id: \.emotion) { match in
                        NavigationLink {
                            EmotionConversation(student: student, match: match)
                        } label: {
                            HStack {
                                Text(match.emotion)
                                Spacer()
                                Text("\(match.messageCount) messages").font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                } header: {
                    Text("\(student.name) · \(student.studentId)").textCase(nil)
                }
            }
        }
        .refreshable { await load() }
    }

    private func load() async {
        error = nil
        do { counts = try await TeacherService.shared.emotionReport() }
        catch { counts = nil; self.error = error.localizedDescription }
    }
}

private struct EmotionConversation: View {
    let student: AdviseeStudent
    let match: EmotionCount
    @State private var messages: [EmotionMessage] = []
    @State private var showMeeting = false
    @State private var graph = false
    @State private var loading = true
    @State private var failure: String?
    @StateObject private var eeg = PsychiatristStudentDetailViewModel()

    var body: some View {
        VStack(spacing: 12) {
            Text("\(match.emotion) · \(match.messageCount) matching messages").font(.subheadline)
            Button { showMeeting = true } label: {
                Label("Call to Office", systemImage: "calendar.badge.plus")
            }.buttonStyle(.borderedProminent)
            Picker("View", selection: $graph) {
                Text("Chat & Replies").tag(false)
                Text("EEG Graph").tag(true)
            }.pickerStyle(.segmented)
            if loading {
                ProgressView()
            } else if let failure {
                Text(failure)
                Button("Retry") { Task { await load(graph) } }
            } else if graph {
                ScrollView { StudentEEGGraphs(viewModel: eeg) }
            } else if messages.isEmpty {
                Text("No matching conversations available.")
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(messages.indices, id: \.self) { i in
                            let message = messages[i]
                            if i == 0 || messages[i-1].sessionId != message.sessionId {
                                Text("Chat #\(message.sessionId)").font(.caption.bold())
                            }
                            bubble(message)
                        }
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal)
        .navigationTitle(student.name)
        .sheet(isPresented: $showMeeting) {
            SendMeetingSheet(studentId: student.studentId, studentName: student.name)
        }
        .task(id: graph) { await load(graph) }
    }

    private func bubble(_ message: EmotionMessage) -> some View {
        let user = message.sender == "User"
        return VStack(alignment: .leading, spacing: 5) {
            Text(user ? "Student" : "AI Advisor").font(.caption.bold())
            if let emotion = message.emotion {
                Text(emotion).font(.caption).foregroundStyle(.indigo)
            }
            Text(message.messageText)
            if let time = message.timestamp {
                Text(time.prefix(16).replacingOccurrences(of: "T", with: " "))
                    .font(.caption2).foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .background(message.emotion == match.emotion ? Color.indigo.opacity(0.15) : Color.gray.opacity(0.09),
                    in: RoundedRectangle(cornerRadius: 12))
        .frame(maxWidth: .infinity, alignment: user ? .leading : .trailing)
    }

    private func load(_ showGraph: Bool) async {
        loading = true
        failure = nil
        defer { if !Task.isCancelled { loading = false } }
        do {
            let id = student.studentId
            if showGraph {
                eeg.eegSessions = try await TeacherService.shared.advisorEEG(studentId: id)
            } else {
                let label = match.emotion.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                messages = try await TeacherService.shared.emotionReport("/\(id)/chat?emotion=\(label)")
            }
        } catch {
            if !Task.isCancelled { failure = error.localizedDescription }
        }
    }
}
