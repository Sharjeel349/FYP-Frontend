import SwiftUI

struct StudentChatSearch: View {
    @Binding var query: String
    let close: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        HStack {
            TextField("Search this chat", text: $query)
                .textFieldStyle(.roundedBorder)
                .focused($focused)
            Button("Done", action: close)
        }
        .padding(.horizontal)
        .onAppear { focused = true }
    }
}
