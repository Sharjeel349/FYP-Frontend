import SwiftUI

struct PolicyEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: PolicyViewModel
    @State private var draft: UniversityPolicy
    @State private var confirmPublish = false
    @State private var saveError: String?

    private let original: UniversityPolicy

    init(policy: UniversityPolicy, viewModel: PolicyViewModel) {
        self.viewModel = viewModel
        original = policy
        _draft = State(initialValue: policy)
    }

    private var translationUnchanged: Bool {
        draft.content != original.content && !original.romanUrdu.isEmpty
            && draft.romanUrdu == original.romanUrdu
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("e.g. Library borrowing policy", text: $draft.title)
                } header: {
                    Text("Policy title")
                } footer: {
                    count(draft.title, limit: 120)
                }

                Section {
                    TextField("Enter the official policy", text: $draft.content, axis: .vertical)
                        .lineLimit(6...15)
                } header: {
                    Text("English")
                } footer: {
                    count(draft.content, limit: 1500)
                }

                Section {
                    TextField("Add a translation", text: $draft.romanUrdu, axis: .vertical)
                        .lineLimit(3...10)
                        .autocorrectionDisabled()
                } header: {
                    Text("Roman Urdu (optional)")
                } footer: {
                    VStack(alignment: .leading, spacing: 8) {
                        count(draft.romanUrdu, limit: 1500)
                        Text("If left blank, the chatbot can quote the English policy.")
                    }
                }
            }
            .disabled(viewModel.isSaving)
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(draft.isNew ? "New Policy" : "Edit Policy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.disabled(viewModel.isSaving)
                }
                ToolbarItem(placement: .confirmationAction) {
                    if viewModel.isSaving {
                        ProgressView()
                    } else {
                        Button("Publish") { confirmPublish = true }
                            .disabled(draft == original || !draft.isValid)
                    }
                }
            }
            .alert("Publish to the chatbot?", isPresented: $confirmPublish) {
                if translationUnchanged {
                    Button("Publish English only") { publish(englishOnly: true) }
                    Button("Publish both languages") { publish() }
                } else {
                    Button("Publish") { publish() }
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text(translationUnchanged
                     ? "The English text changed. Check that the Roman Urdu version is still accurate. Publishing English only removes the old translation."
                     : "Students can receive this policy in their next chatbot answer.")
            }
            .alert("Couldn’t publish", isPresented: Binding(
                get: { saveError != nil }, set: { if !$0 { saveError = nil } }
            )) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(saveError ?? "")
            }
        }
        .interactiveDismissDisabled(viewModel.isSaving || draft != original)
    }

    private func count(_ value: String, limit: Int) -> some View {
        let length = value.unicodeScalars.count
        return Text("\(length) / \(limit) characters")
            .foregroundStyle(length > limit ? Color.red : Color.secondary)
    }

    private func publish(englishOnly: Bool = false) {
        Task {
            var policy = draft
            if englishOnly { policy.romanUrdu = "" }
            do {
                try await viewModel.publish(policy)
                dismiss()
            } catch {
                saveError = error.localizedDescription
            }
        }
    }
}
