import Foundation

/// Private focus over a session-owned graph. Only confirmed entities enter focus.
public final class GodaiCoreference: @unchecked Sendable {
    public typealias Graph = GodaiEntityGraph
    public final class Choice: Sendable {
        public let names: [String]
        public let question: String
        fileprivate let form: Form
        fileprivate init(_ form: Form, _ names: [String]) {
            self.form = form
            self.names = names
            question = form.de ? "Wen oder was meinst du?" : "Who or what do you mean?"
        }
    }
    public enum Result: Sendable {
        case graph(Graph.Result), ask(Choice), stale
    }
    fileprivate struct Form: Sendable {
        let kind: Graph.Kind
        let prefix, suffix: String
        let aliases: [String]
        let de: Bool
        func query(_ name: String) -> String { prefix + name + suffix }
    }
    private static let forms: [Form] = [
        Form(kind: .person, prefix: "wo arbeitet ", suffix: "", aliases: ["sie", "er", "diese person"], de: true),
        Form(kind: .person, prefix: "where does ", suffix: " work", aliases: ["she", "he", "this person"], de: false),
        Form(kind: .person, prefix: "was besitzt ", suffix: "", aliases: ["sie", "er", "diese person"], de: true),
        Form(kind: .person, prefix: "what does ", suffix: " own", aliases: ["she", "he", "this person"], de: false),
        Form(kind: .person, prefix: "welches ereignis besucht ", suffix: "", aliases: ["sie", "er", "diese person"], de: true),
        Form(kind: .person, prefix: "which event does ", suffix: " attend", aliases: ["she", "he", "this person"], de: false),
        Form(kind: .organization, prefix: "wo hat ", suffix: " ihren sitz", aliases: ["sie", "diese firma", "diese organisation"], de: true),
        Form(kind: .organization, prefix: "where is ", suffix: " based", aliases: ["it", "this company", "this organization"], de: false),
        Form(kind: .organization, prefix: "wer arbeitet bei ", suffix: "", aliases: ["ihr", "dieser firma", "dieser organisation"], de: true),
        Form(kind: .organization, prefix: "who works at ", suffix: "", aliases: ["it", "this company", "this organization"], de: false),
        Form(kind: .event, prefix: "wo findet ", suffix: " statt", aliases: ["es", "dieses ereignis"], de: true),
        Form(kind: .event, prefix: "where does ", suffix: " take place", aliases: ["it", "this event"], de: false),
        Form(kind: .event, prefix: "wer besucht ", suffix: "", aliases: ["es", "dieses ereignis"], de: true),
        Form(kind: .event, prefix: "who attends ", suffix: "", aliases: ["it", "this event"], de: false),
        Form(kind: .object, prefix: "wem gehört ", suffix: "", aliases: ["es", "dieser gegenstand"], de: true),
        Form(kind: .object, prefix: "who owns ", suffix: "", aliases: ["it", "this object"], de: false)
    ]
    private let graph = Graph()
    private let lock = NSLock()
    private var focus: [Graph.Entity] = []
    private var known: [String: Graph.Entity] = [:]
    private var pending: Choice?
    private var candidate: Graph.Proposal?
    private var closed = false
    public init() {}

    private func resetFocus() { pending = nil; candidate = nil; focus.removeAll() }

    public func suggest(_ statement: String) -> Graph.Proposal? {
        lock.lock(); defer { lock.unlock() }
        resetFocus()
        candidate = graph.suggest(statement)
        return candidate
    }

    public func confirm(_ proposal: Graph.Proposal) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard candidate === proposal, graph.confirm(proposal) else { return false }
        resetFocus()
        for item in [proposal.subject, proposal.target].compactMap({ $0 }) {
            known[item.name.lowercased()] = item
        }
        focus = [proposal.subject] + (proposal.target.map { [$0] } ?? [])
        return true
    }

    /// Explicit topic selection, for example two confirmed people in the same scene.
    public func select(_ names: [String]) -> Bool {
        lock.lock(); defer { lock.unlock() }
        resetFocus()
        guard !closed, (1...16).contains(names.count), names.allSatisfy({ $0.utf8.count <= 64 }) else { return false }
        let keys = names.map { $0.lowercased() }
        let items = keys.compactMap { known[$0] }
        guard items.count == keys.count, Set(keys).count == keys.count else { return false }
        focus = items
        return true
    }

    public func route(_ text: String) -> Result {
        lock.lock(); defer { lock.unlock() }
        if closed { return .graph(.closed) }
        pending = nil
        candidate = nil
        let decision = GodaiRouter.route(text)
        guard case .standard = decision else {
            resetFocus()
            return .graph(.routed(decision))
        }
        let key = text.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
            .lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ".?!"))
        for form in Self.forms {
            if form.aliases.contains(where: { form.query($0) == key }) {
                let names = focus.filter { $0.kind == form.kind }.map { $0.name }
                guard let name = names.first else { resetFocus(); return .graph(.missing) }
                if names.count == 1 { return resolve(form, name) }
                let choice = Choice(form, names)
                pending = choice
                return .ask(choice)
            }
        }
        resetFocus()
        let result = graph.route(text)
        if case .answer(let value, _) = result {
            for form in Self.forms {
                if let subject = known.values.first(where: {
                    $0.kind == form.kind && form.query($0.name.lowercased()) == key
                }) { focus = [subject]; break }
            }
            include(value)
        }
        return .graph(result)
    }

    public func choose(_ choice: Choice, name: String) -> Result {
        lock.lock(); defer { lock.unlock() }
        guard !closed else { return .graph(.closed) }
        guard choice === pending else { return .stale }
        pending = nil
        candidate = nil
        guard name.utf8.count <= 64, let match = choice.names.first(where: {
            $0.lowercased() == name.lowercased()
        }) else { resetFocus(); return .graph(.missing) }
        return resolve(choice.form, match)
    }

    private func resolve(_ form: Form, _ name: String) -> Result {
        let result = graph.route(form.query(name) + "?")
        resetFocus()
        if case .answer(let value, _) = result { include(name); include(value) }
        return .graph(result)
    }

    private func include(_ name: String) {
        if let entity = known[name.lowercased()] { focus.append(entity) }
    }

    public func forget(_ name: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        resetFocus()
        guard graph.forget(name) else { return false }
        known.removeValue(forKey: name.lowercased())
        return true
    }
    public func clear() {
        lock.lock(); defer { lock.unlock() }
        resetFocus(); known.removeAll(); graph.clear()
    }
    public func close() {
        lock.lock(); defer { lock.unlock() }
        closed = true
        resetFocus(); known.removeAll(); graph.close()
    }
}
