// Actual local session-window policy only: no account SDK, session IO or native rendering.
@main struct AIConversationSessionWindowChecks {
    typealias Window = AIConversationSessionWindow
    typealias State = AIConversationSessionWindowState

    static func items(_ count: Int) -> [Window.Item] {
        (0..<count).map { Window.Item(id: "id-\($0 + 1)", title: "Session \($0 + 1)") }
    }

    static func main() {
        loadedWindowBoundariesUseEightRowsWithoutReordering()
        removedLastPageAndEmptyFilterClampSafely()
        editingQueryResetsPageAndPreservesIdentity()
        foldedSearchIgnoresCaseWhitespaceAndLatinDiacritics()
        contextEpochChangesResetLocalPresentationState()
        print("AI session window: five local boundary/filter/context groups passed. No native UI or network acceptance.")
    }

    static func loadedWindowBoundariesUseEightRowsWithoutReordering() {
        for (count, pages) in [(0, 0), (8, 1), (9, 2), (17, 3)] {
            let loaded = items(count)
            let first = Window(items: loaded, requestedPage: -10)
            precondition(first.pageCount == pages && first.resultCount == count && first.currentPage == 0)
            precondition(first.visibleIDs == loaded.prefix(8).map(\.id))
            let last = Window(items: loaded, requestedPage: .max)
            precondition(last.currentPage == max(0, pages - 1))
            precondition(last.visibleIDs == loaded.dropFirst(last.currentPage * 8).map(\.id))
        }
    }

    static func removedLastPageAndEmptyFilterClampSafely() {
        let state = State(contextKey: "A:1").moving(to: 2)
        precondition(Window(items: items(17), requestedPage: state.page).visibleIDs == ["id-17"])
        let removed = Window(items: items(16), requestedPage: state.page)
        precondition(removed.currentPage == 1 && removed.visibleIDs == (9...16).map { "id-\($0)" })
        precondition(state.clamped(to: removed).page == 1)
        let none = Window(items: items(17), query: "absent", requestedPage: state.page)
        precondition(none.currentPage == 0 && none.pageCount == 0 && none.resultCount == 0 && none.visibleIDs.isEmpty)
        precondition(state.clamped(to: none).page == 0)
    }

    static func editingQueryResetsPageAndPreservesIdentity() {
        let state = State(contextKey: "A:1").moving(to: 2).searching("same")
        let loaded = [Window.Item(id: "first", title: "Same"), Window.Item(id: "second", title: "Same")]
        precondition(state.page == 0 && state.query == "same")
        precondition(Window(items: loaded, query: state.query, requestedPage: state.page).visibleIDs == ["first", "second"])
        precondition(state.moving(to: -4).page == 0)
    }

    static func foldedSearchIgnoresCaseWhitespaceAndLatinDiacritics() {
        let loaded = [Window.Item(id: "cafe", title: "Café"), Window.Item(id: "street", title: "Straße"),
            Window.Item(id: "resume", title: "Re\u{0301}sume\u{0301}"), Window.Item(id: "unit", title: "ÅNGSTRÖM")]
        for (query, id) in [(" \tCAFE\u{0301}\n", "cafe"), ("STRASSE", "street"), ("résumé", "resume"), ("angstrom", "unit")] {
            precondition(Window(items: loaded, query: query).visibleIDs == [id])
        }
        precondition(Window(items: loaded, query: " \n\t").resultCount == 4)
    }

    static func contextEpochChangesResetLocalPresentationState() {
        let a1 = State(contextKey: "A:1").searching("private").moving(to: 2)
        precondition(a1.scoped(to: "A:1") == a1)
        let b2 = a1.scoped(to: "B:2")
        precondition(b2 == State(contextKey: "B:2"))
        let a3 = b2.searching("other").moving(to: 1).scoped(to: "A:3")
        precondition(a3 == State(contextKey: "A:3"))
        precondition(a3.searching("again").moving(to: 2).scoped(to: "A:4") == State(contextKey: "A:4"))
    }
}
