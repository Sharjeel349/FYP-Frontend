import SwiftUI

struct AdvisoryNoteSheet: View {
    let studentId: String
    let onSaved: () -> Void
    @StateObject private var viewModel: StudentDossierViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showError = false

    init(studentId: String, viewModel: StudentDossierViewModel? = nil, onSaved: @escaping () -> Void) {
        self.studentId = studentId
        self.onSaved = onSaved
        // The dossier keeps its timeline. A question starts with a fresh student-specific draft.
        _viewModel = StateObject(wrappedValue: viewModel ?? StudentDossierViewModel())
    }

    var body: some View {
        NavigationStack {
            Form {
                LabeledContent("Student ID", value: studentId)
                Section("Counseling Note Details") {
                    TextEditor(text: $viewModel.newNoteText)
                        .frame(minHeight: 100)
                }
                Section {
                    TextField("e.g. Retake OOP in summer", text: $viewModel.newActionPlan)
                } header: {
                    Text("Action Plan & Follow-up")
                } footer: {
                    Text("Saving records this note and sends the student a notification with a preview and your action plan.")
                }
            }
            .navigationTitle("Log Advisory Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .disabled(viewModel.isSavingNote)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            if await viewModel.saveNote(studentId: studentId) {
                                dismiss()
                                onSaved()
                            } else {
                                showError = true
                            }
                        }
                    }
                    .disabled(!viewModel.canSaveNote)
                }
            }
            .interactiveDismissDisabled(viewModel.isSavingNote)
            .alert("Could not save note", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.saveErrorMessage ?? "")
            }
        }
    }
}
