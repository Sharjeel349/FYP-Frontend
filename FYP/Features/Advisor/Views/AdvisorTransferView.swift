import SwiftUI

struct AdvisorTransferOptions: Decodable {
    struct ClassSection: Decodable, Identifiable {
        let id: Int
        let discipline, semester, code: String
        var label: String { "\(discipline) · Semester \(semester) · \(code)" }
    }

    struct Teacher: Decodable, Identifiable {
        let id: Int
        let name: String
        let department: String?
        var label: String { "\(name) · #\(id)" }
    }

    let sections: [ClassSection]
    let teachers: [Teacher]
}

struct AdvisorTransferView: View {
    let completed: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var options: AdvisorTransferOptions?
    @State private var sectionId: Int?
    @State private var teacherId: Int?
    @State private var search = ""
    @State private var failure: String?
    @State private var confirming = false
    @State private var saving = false

    var body: some View {
        NavigationStack {
            Group {
                if let options {
                    if options.sections.isEmpty {
                        Text("You have no classes to reassign.")
                    } else if options.teachers.isEmpty {
                        Text("No other teachers are available.")
                    } else {
                        form(options)
                    }
                } else if let failure {
                    VStack {
                        Text(failure)
                        Button("Retry") { Task { await load() } }
                    }
                    .padding()
                } else {
                    ProgressView("Loading classes and teachers…")
                }
            }
            .navigationTitle("Reassign Advisor")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.disabled(saving)
                }
            }
        }
        .interactiveDismissDisabled(saving)
        .task { await load() }
    }

    private func form(_ options: AdvisorTransferOptions) -> some View {
        let selected = options.sections.first { $0.id == sectionId }
        let recipient = options.teachers.first { $0.id == teacherId }
        let matches = options.teachers.filter {
            search.isEmpty || $0.label.localizedCaseInsensitiveContains(search)
                || ($0.department ?? "").localizedCaseInsensitiveContains(search)
        }
        return Form {
            Section("Your class") {
                Picker("Class", selection: $sectionId) {
                    Text("Select a class").tag(nil as Int?)
                    ForEach(options.sections) { item in
                        Text(item.label).tag(Optional(item.id))
                    }
                }
                .pickerStyle(.menu)
            }
            Section("New advisor") {
                TextField("Search name, ID or department", text: $search)
                    .autocorrectionDisabled()
                if matches.isEmpty { Text("No matching teachers.") }
                ForEach(matches) { teacher in
                    Button {
                        teacherId = teacher.id
                    } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(teacher.label).foregroundStyle(.primary)
                                if let department = teacher.department {
                                    Text(department).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            if teacher.id == teacherId {
                                Image(systemName: "checkmark.circle.fill").foregroundStyle(.blue)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            VStack {
                if let failure {
                    Text(failure).font(.footnote).foregroundStyle(.red)
                    Button("Reload") { Task { await load() } }
                }
                if let recipient { Text(recipient.label).font(.subheadline.bold()) }
                Button(saving ? "Reassigning…" : "Review transfer") { confirming = true }
                    .buttonStyle(.borderedProminent)
                    .disabled(selected == nil || recipient == nil || failure != nil)
            }
            .padding().frame(maxWidth: .infinity).background(.regularMaterial)
        }
        .disabled(saving)
        .alert("Transfer this class?", isPresented: $confirming) {
            Button("Cancel", role: .cancel) {}
            Button("Reassign", role: .destructive) {
                if let selected, let recipient {
                    Task { await transfer(selected, to: recipient) }
                }
            }
        } message: {
            Text("\(selected?.label ?? "") will move to \(recipient?.label ?? ""). You will lose advisor access to this class. Their other classes will stay assigned.")
        }
    }

    private func load() async {
        options = nil
        failure = nil
        teacherId = nil
        search = ""
        do {
            let result = try await TeacherService.shared.transferOptions()
            sectionId = result.sections.count == 1 ? result.sections.first?.id : nil
            options = result
        } catch {
            failure = error.localizedDescription
        }
    }

    private func transfer(_ item: AdvisorTransferOptions.ClassSection,
                          to teacher: AdvisorTransferOptions.Teacher) async {
        guard !saving else { return }
        saving = true
        defer { saving = false }
        do {
            try await TeacherService.shared.transferAdvisor(sectionId: item.id, newTeacherId: teacher.id)
            completed("\(item.label) is now assigned to \(teacher.label).")
            dismiss()
        } catch {
            failure = error.localizedDescription
        }
    }
}
