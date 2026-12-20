import SwiftUI

struct PolicyListView: View {
    @StateObject private var viewModel = PolicyViewModel()
    @State private var editing: UniversityPolicy?

    var body: some View {
        List {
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
