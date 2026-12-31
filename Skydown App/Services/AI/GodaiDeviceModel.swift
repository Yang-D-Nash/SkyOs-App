import Foundation
#if GODAI_GGUF
import os
#endif
#if canImport(FoundationModels)
import FoundationModels
#endif

/// Execution budget, not a subscription. Never persist device or session information.
enum GodaiProfile: String {
    case lite = "Lite"
    case standard = "Standard"
    case advanced = "Advanced"

    var displayName: String {
        #if GODAI_GGUF
        GodaiGGUF.identity(self).1
        #else
        rawValue
        #endif
    }

    var output: Int {
        switch self {
        case .lite: 192
        case .standard: 384
        case .advanced: 768
        }
    }

    var interval: Duration {
        switch self {
        case .lite: .milliseconds(100)
        case .standard: .milliseconds(50)
        case .advanced: .milliseconds(40)
        }
    }

    static var current: Self? {
        let device = ProcessInfo.processInfo
        let thermal = device.thermalState
        #if GODAI_GGUF
        let available = os_proc_available_memory()
        guard available >= 1_200_000_000 else { return nil }
        if thermal != .critical && available < 1_900_000_000 { return .lite }
        if thermal == .nominal && available < 3_600_000_000 && device.physicalMemory >= 5_000_000_000 &&
            !device.isLowPowerModeEnabled && device.activeProcessorCount >= 4 { return .standard }
        #endif
        guard thermal != .critical else { return nil }
        if device.isLowPowerModeEnabled || thermal == .serious ||
            device.physicalMemory < 5_000_000_000 || device.activeProcessorCount < 4 { return .lite }
        if thermal == .nominal && device.physicalMemory >= 7_000_000_000 &&
            device.activeProcessorCount >= 6 { return .advanced }
        return .standard
    }
}

/// Fresh execution per request. Only the active view owns completed exchanges.
enum GodaiDeviceModel {
    #if canImport(FoundationModels) && !GODAI_GGUF
    @available(iOS 26.0, macOS 26.0, *)
    private static func localSession(_ model: SystemLanguageModel, _ pairs: [(String, String)],
                                     budget: Int) -> LanguageModelSession {
        let guidance = """
        You are Godai by SKYDOWN, a helpful offline assistant. No internet, accounts or external actions. \
        Respond in the user’s language unless asked otherwise. Use clear, natural sentences. \
        Follow the latest request and keep relevant facts from the conversation. \
        Base your answer on evidence. Do not invent details. If unsure, say what is missing. \
        Check your conclusion against every constraint. Return only the requested result.
        """
        var entries: [Transcript.Entry] = [
            .instructions(.init(segments: [.text(.init(content: guidance))], toolDefinitions: []))
        ]
        var remaining = budget
        var count = 0
        for (question, answer) in pairs.suffix(8).reversed() {
            let cost = question.utf8.count + answer.utf8.count + 32
            guard cost <= remaining else { break }
            remaining -= cost
            count += 1
        }
        for (question, answer) in pairs.suffix(count) {
            entries.append(.prompt(.init(segments: [.text(.init(content: question))])))
            entries.append(.response(.init(assetIDs: [], segments: [.text(.init(content: answer))])))
        }
        return LanguageModelSession(model: model, tools: [], transcript: Transcript(entries: entries))
    }

    @MainActor
    static func prepareSystemModel() async {
        if #available(iOS 26.0, macOS 26.0, *) {
            do { try await Task.sleep(for: .milliseconds(450)) } catch { return }
            guard !Task.isCancelled, !ProcessInfo.processInfo.isLowPowerModeEnabled,
                  ProcessInfo.processInfo.thermalState == .nominal,
                  SystemLanguageModel.default.isAvailable else { return }
            // Only static instructions. Never prefill a draft or a conversation.
            localSession(.default, [], budget: 0).prewarm()
        }
    }
    #endif
    static var isAvailable: Bool {
        #if GODAI_GGUF
        return Bundle.main.url(forResource: "GodaiModels", withExtension: nil) != nil
        #else
        #if canImport(FoundationModels)
        if #available(iOS 26.0, macOS 26.0, *) {
            return SystemLanguageModel.default.isAvailable
        }
        #endif
        return false
        #endif
    }

    /// Foundation Models yields cumulative snapshots, not individual tokens.
    /// Keep the caller's task as the sole owner, including cancellation during generation.
    @MainActor
    static func answer(_ question: String, profile: GodaiProfile, previous: [(String, String)] = [],
                       onSnapshot: (String) -> Bool) async -> String? {
        let request = GodaiTurnPolicy.guided(question)
        #if GODAI_GGUF
        return await GodaiGGUF.stream(request, profile: profile, previous: GodaiTurnPolicy.context(previous, for: question), preview: onSnapshot)
        #else
        #if canImport(FoundationModels)
        if #available(iOS 26.0, macOS 26.0, *) {
            let model = SystemLanguageModel.default
            guard model.isAvailable, !Task.isCancelled else { return nil }
            let budget = min(1536, max(0, 2816 - request.utf8.count))
            let session = localSession(model, GodaiTurnPolicy.context(previous, for: question), budget: budget)
            let stream = session.streamResponse(
                to: request,
                options: GenerationOptions(maximumResponseTokens: profile.output)
            )
            let clock = ContinuousClock()
            var nextUpdate = clock.now
            var latest = ""
            var displayed = ""
            do {
                for try await snapshot in stream {
                    guard !Task.isCancelled else { return nil }
                    latest = snapshot.content
                    // First visible text immediately, then pace redraws by device budget.
                    guard clock.now >= nextUpdate else { continue }
                    let visible = latest.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !visible.isEmpty, visible != displayed else { continue }
                    guard onSnapshot(visible) else { return nil }
                    displayed = visible
                    nextUpdate = clock.now.advanced(by: profile.interval)
                }
                return Task.isCancelled ? nil : latest.trimmingCharacters(in: .whitespacesAndNewlines)
            } catch {
                // Errors may include user input. Never log them or retain incomplete results.
                return nil
            }
        }
        #endif
        return nil
        #endif
    }
}

/// Deterministic host rules. A previous model answer is never a personal record.
enum GodaiTurnPolicy {
    static func relevant(_ turns: [(String, String)]) -> [(String, String)] {
        var superseded = Set<String>()
        let kept = turns.suffix(8).reversed().filter { pair in
            let q = pair.0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let correction = ["korrektur: ", "correction: "].first(where: q.hasPrefix)
            let statement = String(q.dropFirst(correction?.count ?? 0))
            if !statement.contains("?"), let verb = [" ist ", " heißt ", " is "].first(where: statement.contains),
               let boundary = statement.range(of: verb), boundary.upperBound < statement.endIndex {
                let subject = String(statement[..<boundary.lowerBound])
                if !subject.isEmpty && subject.count <= 48 {
                    if superseded.contains(subject) { return false }
                    if correction != nil { superseded.insert(subject) }
                }
            }
            return !["always reply ", "always answer ", "from now on ", "antworte immer ",
                     "bitte antworte immer ", "ab jetzt antworte "].contains(where: q.hasPrefix)
        }
        return Array(kept.reversed())
    }

    static func direct(_ input: String, _ turns: [(String, String)]) -> String? {
        let q = input.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if let result = workflow(input) { return result }
        if let result = exactMath(q) { return result }
        let parts = input.split(separator: ":", maxSplits: 1)
        if parts.count == 2 {
            let action = parts[0].trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let words = parts[1].split(whereSeparator: { $0.isWhitespace })
            let positions = ["reply with just the last word of": -1, "return only the last word of": -1,
                "gib nur das letzte wort aus": -1, "nenne nur das letzte wort": -1,
                "schreibe nur das zweite wort": 1, "return only the second word": 1,
                "schreibe nur das erste wort": 0, "return only the first word": 0]
            if let position = positions[action], !words.isEmpty, words.allSatisfy({ $0.allSatisfy(\.isLetter) }) {
                let index = position < 0 ? words.count - 1 : position
                if words.indices.contains(index) { return String(words[index]) }
            }
        }
        let digits = #"^(?:return only the digits from|gib nur die ziffern aus) ([a-z0-9_-]+)(?:, in order| in reihenfolge)?[.]?$"#
        if q.range(of: digits, options: .regularExpression) != nil {
            let value = q.filter(\.isNumber)
            if !value.isEmpty { return value }
        }
        guard let end = q.firstIndex(of: "?") else { return nil }
        let key = String(q[..<end])
        let topics = [
            "wie heißt unser projekt": "projekt", "wie heißt mein projekt": "projekt",
            "wie heißt unsere firma": "firma", "wie heißt meine firma": "firma",
            "what is our company called": "company", "what is my company called": "company",
            "wie lautet meine kundennummer": "kundennummer", "was ist meine kundennummer": "kundennummer",
            "wer ist mein arbeitgeber": "arbeitgeber", "wer ist mein aktueller arbeitgeber": "arbeitgeber",
            "what is my customer number": "customer number", "who is my employer": "employer",
            "what is our project called": "project", "what is my project called": "project"
        ]
        guard let topic = topics[key] else { return nil }
        let english = ["project", "company", "customer number", "employer"].contains(topic)
        let owners = english ? ["my ", "our "] : ["mein ", "meine ", "unser ", "unsere ", "das "]
        let markers = english ? [" is ", ": "] : [" heißt ", " ist ", " lautet ", ": "]
        for (text, _) in relevant(turns).reversed() where !text.contains("?") {
            var message = text.trimmingCharacters(in: .whitespacesAndNewlines)
            for prefix in ["korrektur: ", "correction: "] where message.lowercased().hasPrefix(prefix) {
                message.removeFirst(prefix.count)
            }
            for suffix in [". bestätige nur mit ok.", ". reply only with ok.", ". acknowledge with ok."]
                where message.lowercased().hasSuffix(suffix) { message.removeLast(suffix.count) }
            let lower = message.lowercased()
            guard lower.contains(topic) else { continue }
            for owner in owners {
                for marker in markers {
                    let prefix = owner + topic + marker
                    guard lower.hasPrefix(prefix) else { continue }
                    let value = message.dropFirst(prefix.count).trimmingCharacters(in: .whitespacesAndNewlines.union(.init(charactersIn: ".")))
                    if (1...48).contains(value.count), value.allSatisfy({ $0.isLetter || $0.isNumber || "-_".contains($0) }),
                       !["unknown", "unbekannt", "secret", "geheim", "privat", "private"].contains(value.lowercased()) {
                        return value
                    }
                }
            }
            break
        }
        if q.contains("unbekannt") { return "UNBEKANNT" }
        if q.contains("unknown") { return "UNKNOWN" }
        return english ? "I don't have that information here." : "Dazu habe ich hier keine Angabe."
    }

    private static func exactMath(_ q: String) -> String? {
        // Full integer equalities only. Recompute the right side instead of trusting the claim.
        if q.hasPrefix("prüfe:") || q.hasPrefix("check:") {
            let body = q.dropFirst(6).trimmingCharacters(in: .whitespaces)
            let pattern = #"^([0-9]{1,9}) *([+*×-]) *([0-9]{1,9}) *= *-?[0-9]{1,18}\z"#
            guard body.range(of: pattern, options: .regularExpression) != nil,
                  let op = body.first(where: { "+*×-".contains($0) }) else { return nil }
            let numbers = body.split { !$0.isNumber }.compactMap { Int64($0) }
            guard numbers.count == 3 else { return nil }
            let (a, b) = (numbers[0], numbers[1])
            let result = op == "+" ? a + b : op == "-" ? a - b : a * b
            return "\(a) \(op) \(b) = \(result)"
        }
        let divide = #"^(?:what is ([0-9]{1,9}) divided by ([0-9]{1,9})\? number only|was ist ([0-9]{1,9}) geteilt durch ([0-9]{1,9})\? nur die zahl)\.?\z"#
        let remove = #"^(?:i have [0-9]{1,6} [a-z]+ of [0-9]{1,6} ([a-z]+)\. i give away [0-9]{1,6} \1\. answer with the number left only|ich habe [0-9]{1,6} [a-zäöüß]+ mit je [0-9]{1,6} ([a-zäöüß]+)\. ich gebe [0-9]{1,6} \2 ab\. nur die zahl)\.?\z"#
        let stock = #"^(?:there are [0-9]{1,6} [a-z]+ with [0-9]{1,6} ([a-z]+) each\. [0-9]{1,6} \1 are removed\.(?: [0-9]{1,6} \1 are added\.)? how many (?:\1 )?are left\?(?: just the number\.?)?|es gibt [0-9]{1,6} [a-zäöüß]+ mit (?:je|jeweils) [0-9]{1,6} ([a-zäöüß]+)\. [0-9]{1,6} \2 werden (?:entnommen|entfernt)\.(?: [0-9]{1,6} \2 kommen hinzu\.)? wie viele (?:\2 )?bleiben\?(?: nur die zahl\.?)?)\z"#
        guard ["what is ", "was ist ", "i have ", "ich habe ", "there are ", "es gibt "].contains(where: q.hasPrefix) else { return nil }
        let n = q.split(whereSeparator: { !$0.isNumber }).compactMap { Int64($0) }
        if n.count == 2, q.range(of: divide, options: .regularExpression) != nil, n[1] > 0, n[0] % n[1] == 0 {
            return String(n[0] / n[1])
        }
        if (3...4).contains(n.count), q.range(of: remove, options: .regularExpression) != nil ||
            q.range(of: stock, options: .regularExpression) != nil {
            let left = n[0] * n[1] - n[2]
            if left >= 0 { return String(left + (n.count == 4 ? n[3] : 0)) }
            return q.hasPrefix("ich ") || q.hasPrefix("es gibt ") ? "Es wird mehr entnommen, als vorhanden ist." : "More removed than available."
        }
        return nil
    }

    // Identical bilingual data in both hosts. Only complete, supported operations run.
    static let terms = pairs("""
        Abspann|end credits
        Aufnahmeleiter|production manager
        Aufnahmeleitung|production management
        Bildrate|frame rate
        Blende|aperture
        Brennweite|focal length
        Drehbuch|screenplay
        Drehort|filming location
        Drehplan|shooting schedule
        Drehtag|shooting day
        Dreharbeiten|filming
        Farbkorrektur|color correction
        Farbtemperatur|color temperature
        Filmklappe|clapperboard
        Fundbüro|lost and found
        Gegenlicht|backlight
        Kamerabewegung|camera movement
        Kamerafahrt|tracking shot
        Kameraoperator|camera operator
        Nahaufnahme|close-up
        Nachbearbeitung|post-production
        Objektiv|lens
        Rohmaterial|raw footage
        Rohschnitt|rough cut
        Schärfentiefe|depth of field
        Seitenverhältnis|aspect ratio
        Tonangel|boom pole
        Tonmischung|sound mixing
        Untertitel|subtitles
        Verschlusszeit|shutter speed
        Vorspann|opening credits
        Weißabgleich|white balance
        Zeitlupe|slow motion
        Zeitraffer|time-lapse
        Zwischenschnitt|cutaway
        Belichtungszeit|exposure time
        Bildstabilisierung|image stabilization
        Brennweitenbereich|focal length range
        Dynamikumfang|dynamic range
        Einstellungsgröße|shot size
        Geräuschemacher|foley artist
        Kameraschwenk|camera pan
        Raumton|room tone
        Schnittliste|edit decision list
        Tonspur|audio track
        Überblendung|crossfade
        Zeitcode|timecode
        """)
    private static let actions = Dictionary(uniqueKeysWithValues: pairs("""
        übersetze ins englische|en
        übersetze auf englisch|en
        ins englische|en
        translate to english|en
        translate into english|en
        übersetze ins deutsche|de
        übersetze auf deutsch|de
        ins deutsche|de
        translate to german|de
        translate into german|de
        sortiere alphabetisch|sort
        sort alphabetically|sort
        entferne duplikate|unique
        entferne doppelte einträge|unique
        remove duplicates|unique
        deduplicate|unique
        zähle die einträge|count
        count the items|count
        """))
    private static func pairs(_ text: String) -> [(String, String)] {
        text.split(separator: "\n").map { row in
            let cells = row.split(separator: "|")
            return (String(cells[0]), String(cells[1]))
        }
    }

    private static func workflow(_ input: String) -> String? {
        let parts = input.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: false)
        guard parts.count == 2 else { return nil }
        let steps = parts[0].lowercased()
            .replacingOccurrences(of: #"\s*(?:[,;]|\bund dann\b|\band then\b|\bund\b|\band\b)\s*"#,
                                  with: ";", options: .regularExpression)
            .components(separatedBy: ";").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        guard (1...4).contains(steps.count) else { return nil }
        var values = parts[1].components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        guard (1...32).contains(values.count), values.allSatisfy({ !$0.isEmpty && $0.utf8.count <= 80 }) else { return nil }
        for (index, step) in steps.enumerated() {
            guard let op = actions[step] else { return nil }
            switch op {
            case "en", "de":
                var output: [String] = []
                for item in values {
                    guard let hit = terms.first(where: { (op == "en" ? $0.0 : $0.1).lowercased() == item.lowercased() }) else { return nil }
                    output.append(op == "en" ? hit.1 : hit.0)
                }
                values = output
            case "unique":
                var seen = Set<String>()
                values = values.filter { seen.insert($0.lowercased()).inserted }
            case "sort":
                values.sort { sortKey($0) < sortKey($1) }
            case "count" where index == steps.count - 1: return String(values.count)
            default: return nil
            }
        }
        let result = values.joined(separator: ", ")
        return result.utf8.count <= 2048 ? result : nil
    }

    private static func sortKey(_ text: String) -> String {
        text.lowercased().replacingOccurrences(of: "ä", with: "a").replacingOccurrences(of: "ö", with: "o")
            .replacingOccurrences(of: "ü", with: "u").replacingOccurrences(of: "ß", with: "ss")
    }

    // Keep chronological order. Rank only user text, never an assistant's guesses.
    static func context(_ turns: [(String, String)], for input: String) -> [(String, String)] {
        let parts = input.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: false)
        if parts.count == 2, ["en", "de"].contains(actions[parts[0].lowercased()] ?? ""),
           !parts[1].trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return [] }
        let history = relevant(GodaiConversationMemory.context(turns))
        guard history.count > 2, history.reduce(0, { $0 + $1.0.utf8.count + $1.1.utf8.count + 32 }) > 1024 else { return history }
        let stop: Set<String> = ["this","that","with","from","what","where","which","only","please",
                                "eine","bitte","welche","wird","noch","mein","dein","über","diese","sind"]
        func words(_ text: String) -> Set<String> {
            Set(text.split { !$0.isLetter && !$0.isNumber }.filter {
                $0.count >= 4 || ($0.count >= 2 && $0.contains(where: \.isLetter) &&
                    ($0.contains(where: \.isNumber) || $0.uppercased() == String($0)))
            }.map { $0.lowercased() }.filter { !stop.contains($0) })
        }
        let query = words(input)
        guard !query.isEmpty else { return history }
        let hits = history.map { words($0.0).intersection(query) }
        let scores = hits.map { hit in hit.reduce(0) { total, token in
            total + 9 - hits.filter { $0.contains(token) }.count
        } }
        guard let best = scores.max(), best > 0 else { return history }
        let selected = Set(scores.indices.filter { scores[$0] == best }.suffix(2))
        return history.indices.filter { selected.contains($0) || ($0 == history.count - 1 && scores[$0] == 0) }.map { history[$0] }
    }

    static func guided(_ input: String) -> String {
        let parts = input.split(separator: ":", maxSplits: 1)
        guard parts.count == 2 else { return input }
        let task = parts[0].lowercased()
        guard task.hasPrefix("übersetze ") || task.hasPrefix("translate ") ||
              task.hasPrefix("fasse ") || task.hasPrefix("summarize ") else { return input }
        let en = ["ins englische", "auf englisch", "to english", "in english"].contains(where: task.contains)
        let de = ["ins deutsche", "auf deutsch", "to german", "in german"].contains(where: task.contains)
        guard en != de else { return input }
        let source = " " + parts[1].lowercased().map { $0.isLetter || $0 == "-" ? String($0) : " " }.joined() + " "
        var glossary = terms
        glossary.append(("Dreh", "shoot"))
        let matches = glossary.compactMap { a, b -> String? in
            let (from, to) = en ? (a, b) : (b, a)
            return source.contains(" " + from.lowercased() + " ") ? from + " = " + to : nil
        }
        let summary = task.hasPrefix("fasse ") || task.hasPrefix("summarize ")
        guard !matches.isEmpty || summary else { return input }
        let glossaryHint = matches.isEmpty ? "" : "Film glossary where relevant: " + matches.prefix(4).joined(separator: "; ") + ". "
        let hint = glossaryHint + "Preserve names, numbers and negation. Follow the requested steps in order.\n"
        return hint.utf8.count + input.utf8.count <= 2048 ? hint + input : input
    }
}
