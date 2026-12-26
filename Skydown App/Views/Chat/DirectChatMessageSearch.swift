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
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var matches: [DirectChatMessage] {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else { return [] }
        return messages.reversed().filter { $0.text.range(of: term, options: .caseInsensitive) != nil }
    }
    private var selectedIndex: Int? { matches.firstIndex { $0.id == selectedID } }
    private var index: Int { selectedIndex ?? 0 }
    private func searchStatus(matches: Int, selectedIndex: Int?) -> String {
        if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return AppLocalized.text("chat.search.a11y.loaded", fallback: "Loaded messages only")
        }
        if matches == 0 { return AppLocalized.text("chat.search.a11y.no_results", fallback: "No match in loaded messages") }
        if let selectedIndex {
            return String(format: AppLocalized.text("chat.search.a11y.position", fallback: "%1$d of %2$d · loaded messages"),
                selectedIndex + 1, matches)
        }
        return String(format: AppLocalized.text("chat.search.a11y.count", fallback: "Matches: %1$d · loaded messages"), matches)
    }
    private func jump(_ offset: Int) {
        guard !matches.isEmpty else { return }
        let target = min(max(selectedIndex == nil ? 0 : index + offset, 0), matches.count - 1)
        selectedID = matches[target].id
        focused = false
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) {
            scroll.scrollTo(matches[target].id, anchor: .center)
        }
    }
    private func searchAction(_ title: String, symbol: String, enabled: Bool = true,
                              action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol).labelStyle(.iconOnly)
                .frame(width: 48, height: 48).contentShape(Rectangle())
        }.disabled(!enabled)
    }
    func body(content: Content) -> some View {
        content
            .toolbar {
                if enabled {
                    ToolbarItem(placement: .primaryAction) {
                        Button(AppLocalized.text("chat.direct_chat_message_search.search_messages", fallback: "Nachrichten durchsuchen"), systemImage: "magnifyingglass") {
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
                            HStack(spacing: 0) {
                                TextField(AppLocalized.text("chat.direct_chat_message_search.search_messages", fallback: "Nachrichten durchsuchen"), text: $query)
                                    .accessibilityLabel(AppLocalized.text("chat.direct_chat_message_search.search_messages", fallback: "Nachrichten durchsuchen"))
                                    .textFieldStyle(.plain).focused($focused)
                                    .textInputAutocapitalization(.never).autocorrectionDisabled()
                                    .submitLabel(.search).onSubmit { jump(0) }
                                Group {
                                    if !query.isEmpty {
                                        searchAction(AppLocalized.text("common.clear_search", fallback: "Clear search"), symbol: "xmark.circle.fill") {
                                            query = ""; selectedID = nil; focused = true
                                        }
                                    } else { Color.clear }
                                }.frame(width: 48, height: 48).transition(.identity)
                            }.modifier(SkydownFieldSurface(colorScheme: scheme, isFocused: focused,
                                horizontalPadding: 12, verticalPadding: 5))
                            searchAction(AppLocalized.text("chat.search.a11y.close", fallback: "Close search"), symbol: "xmark") {
                                visible = false; query = ""; selectedID = nil; focused = false
                            }
                        }
                        VStack(alignment: .leading, spacing: 0) {
                            Text(searchStatus(matches: matches.count, selectedIndex: selectedIndex))
                                .font(.caption).foregroundStyle(matches.isEmpty ? AppColors.secondaryText(for: scheme) : AppColors.accent(for: scheme))
                                .contentTransition(.opacity)
                                .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: selectedID)
                                .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: matches.count)
                            HStack {
                            Spacer(minLength: 0)
                            searchAction(AppLocalized.text("chat.search.a11y.newer", fallback: "Newer match"),
                                symbol: "chevron.up", enabled: !matches.isEmpty && index > 0) { jump(-1) }
                            searchAction(AppLocalized.text("chat.search.a11y.older", fallback: "Older match"),
                                symbol: "chevron.down", enabled: !matches.isEmpty && index < matches.count - 1) { jump(1) }
                            if !matches.isEmpty && selectedIndex == nil {
                                Button { jump(0) } label: {
                                    Text(AppLocalized.text("chat.direct_chat_message_search.show", fallback: "Zeigen")).frame(minWidth: 48, minHeight: 48).contentShape(Rectangle())
                                }
                            }
                            }
                        }.labelStyle(.iconOnly)
                            .controlSize(.large)
                    }.padding(12)
                        .buttonStyle(SkydownTactileButtonStyle())
                        .skydownPanelSurface(colorScheme: scheme, cornerRadius: SkydownLayout.cardCornerRadius, appearance: .quiet)
                        .padding(.horizontal, 16).padding(.vertical, 8)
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
