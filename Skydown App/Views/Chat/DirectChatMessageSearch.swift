import SwiftUI

/// Searches the loaded window only; never starts an additional history/network read.
struct DirectChatMessageSearch: ViewModifier {
    let messages: [DirectChatMessage]
    let enabled: Bool
    let scroll: ScrollViewProxy
    @Binding var selectedID: String?
    @State private var visible = false
    @State private var query = ""
    @FocusState private var focused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var matches: [DirectChatMessage] {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else { return [] }
        return messages.reversed().filter { $0.text.range(of: term, options: .caseInsensitive) != nil }
    }
    private var selectedIndex: Int? { matches.firstIndex { $0.id == selectedID } }
    private var index: Int { selectedIndex ?? 0 }
    private func jump(_ offset: Int) {
        guard !matches.isEmpty else { return }
        let target = min(max(selectedIndex == nil ? 0 : index + offset, 0), matches.count - 1)
        selectedID = matches[target].id
        focused = false
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) {
            scroll.scrollTo(matches[target].id, anchor: .center)
        }
    }
    func body(content: Content) -> some View {
        content
            .toolbar {
                if enabled {
                    ToolbarItem(placement: .primaryAction) {
                        Button("Nachrichten durchsuchen", systemImage: "magnifyingglass") {
                            visible.toggle(); focused = visible
                            if !visible { query = ""; selectedID = nil }
                        }
                    }
                }
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                if enabled && visible {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            TextField("Nachrichten durchsuchen", text: $query)
                                .textFieldStyle(.roundedBorder).focused($focused)
                                .submitLabel(.search).onSubmit { jump(0) }
                            Button("Suche schließen", systemImage: "xmark") {
                                visible = false; query = ""; selectedID = nil; focused = false
                            }.labelStyle(.iconOnly).frame(minWidth: 44, minHeight: 44)
                        }
                        VStack(alignment: .leading, spacing: 0) {
                            Text(query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Nur geladene Nachrichten" :
                                matches.isEmpty ? "Kein Treffer in geladenen Nachrichten" : selectedIndex == nil ? "\(matches.count) Treffer · geladen" : "\(index + 1) von \(matches.count) · geladen")
                                .font(.caption).foregroundStyle(.secondary)
                            HStack {
                            Spacer(minLength: 0)
                            Button("Neuerer Treffer", systemImage: "chevron.up") { jump(-1) }
                                .disabled(matches.isEmpty || index == 0)
                                .frame(minWidth: 44, minHeight: 44)
                            Button("Älterer Treffer", systemImage: "chevron.down") { jump(1) }
                                .disabled(matches.isEmpty || index >= matches.count - 1)
                                .frame(minWidth: 44, minHeight: 44)
                            if !matches.isEmpty && selectedIndex == nil {
                                Button("Zeigen") { jump(0) }.labelStyle(.titleOnly).frame(minHeight: 44)
                            }
                            }
                        }.labelStyle(.iconOnly).buttonStyle(.borderless)
                            .controlSize(.large)
                    }.padding(.horizontal, 16).padding(.bottom, 8).background(.regularMaterial)
                }
            }
            .onChange(of: query) { _, _ in selectedID = nil }
            .onChange(of: matches.map(\.id)) { _, ids in
                if let selectedID, !ids.contains(selectedID) { self.selectedID = nil }
            }
            .onChange(of: enabled) { _, active in
                if !active { visible = false; query = ""; selectedID = nil; focused = false }
            }
    }
}
