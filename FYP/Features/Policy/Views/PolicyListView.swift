import SwiftUI
import UniformTypeIdentifiers

struct PolicyListView: View {
    @StateObject private var viewModel = PolicyViewModel()
    @State private var editing: UniversityPolicy?

    @State private var pickingDocument = false
    @State private var indexing = false
    @State private var indexMessage: String?

    private func index(_ url: URL? = nil) async {
        guard !indexing else { return }
        indexing = true
        indexMessage = nil
        defer { indexing = false }
        do {
            let service = PolicyService()
            let ready: Bool
            if let url {
                ready = try await service.importDocument(url)
            } else {
                ready = try await service.rebuildIndex()
            }
            indexMessage = ready ? "Knowledge index is up to date." : "Documents are saved. Start the local embedding service and tap Rebuild index."
        } catch {
            indexMessage = error.localizedDescription
        }
    }

    var body: some View {
        List {
            Section("Knowledge documents") {
                Button("Upload document") { pickingDocument = true }
                Button("Rebuild index") { Task { await index() } }
                if indexing { ProgressView("Updating knowledge…") }
                if let indexMessage { Text(indexMessage) }
            }
            .disabled(indexing)

            if let error = viewModel.loadError {
                Section {
                    Text(error).foregroundStyle(.red)
                    Button("Try again") { Task { await viewModel.load() } }
                }
            }

            Section {
                if viewModel.isLoading && viewModel.policies.isEmpty {
                    ProgressView("Loading policies…")
                } else if viewModel.filteredPolicies.isEmpty && viewModel.loadError == nil {
                    ContentUnavailableView.search(text: viewModel.search)
                }
                ForEach(viewModel.filteredPolicies) { policy in
                    Button {
                        editing = policy
                    } label: {
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(policy.title).font(.headline)
                                Text(policy.content)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                                if policy.revision > 0 {
                                    Label("Published · Version \(policy.revision)", systemImage: "checkmark.circle")
                                        .font(.caption)
                                        .foregroundStyle(.green)
                                }
                            }
                            Spacer()
                            Image(systemName: "pencil").foregroundStyle(.secondary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(viewModel.isLoading)
                    .accessibilityHint("Edit policy")
                }
            } header: {
                Text("Chatbot knowledge")
            } footer: {
                Text("The chatbot uses published policies when answering student questions.")
            }
        }
        .fileImporter(isPresented: $pickingDocument, allowedContentTypes: [
            UTType(filenameExtension: "md") ?? .plainText, .plainText, .pdf
        ]) { result in
            switch result {
            case .success(let url): Task { await index(url) }
            case .failure(let error): indexMessage = error.localizedDescription
            }
        }
        .navigationTitle("University Policies")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $viewModel.search, prompt: "Search policies")
        .toolbar {
            Button("Add policy", systemImage: "plus") {
                editing = UniversityPolicy()
            }
            .disabled(viewModel.isLoading || viewModel.loadError != nil)
        }
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
        .sheet(item: $editing) { policy in
            PolicyEditorView(policy: policy, viewModel: viewModel)
        }
    }
}
