import Foundation

/// Bounded joins over user assertions. No assistant content, inference or persistent state.
enum GodaiProof {
    typealias Fact = GodaiEvidence.Fact
    private static let rows = [
        "de|wo wohnt #|wo arbeitet #| wohnt in | arbeitet in |Wo wohnt #?|Wo arbeitet #?|Die Angaben widersprechen sich. |korrektur: |Dazu fehlt mir eine Angabe. ",
        "en|where does # live|where does # work| lives in | works in |Where does # live?|Where does # work?|The information conflicts. |correction: |I’m missing a detail. ",
        "fr|où habite #|où travaille #| habite à | travaille à |Où habite # ?|Où travaille # ?|Les informations se contredisent. |correction : |Il me manque une précision. ",
        "es|dónde vive #|dónde trabaja #| vive en | trabaja en |¿Dónde vive #?|¿Dónde trabaja #?|Los datos se contradicen. |corrección: |Me falta un dato. ",
        "it|dove vive #|dove lavora #| vive a | lavora a |Dove vive #?|Dove lavora #?|Le informazioni sono in conflitto. |correzione: |Mi manca un dato. ",
        "pt|onde mora #|onde trabalha #| mora em | trabalha em |Onde mora #?|Onde trabalha #?|As informações são contraditórias. |correção: |Falta uma informação. ",
        "nl|waar woont #|waar werkt #| woont in | werkt in |Waar woont #?|Waar werkt #?|De gegevens spreken elkaar tegen. |correctie: |Ik mis een gegeven. ",
        "pl|gdzie mieszka #|gdzie pracuje #| mieszka w | pracuje w |Gdzie mieszka #?|Gdzie pracuje #?|Dane są sprzeczne. |korekta: |Brakuje mi informacji. ",
        "tr|# nerede yaşıyor|# nerede çalışıyor| yaşıyor| çalışıyor|# nerede yaşıyor?|# nerede çalışıyor?|Bilgiler çelişiyor. |düzeltme: |Bir bilgi eksik. ",
        "ja|#はどこに住んでいますか|#はどこで働いていますか|に住んでいます|で働いています|#はどこに住んでいますか？|#はどこで働いていますか？|情報が矛盾しています。|訂正：|情報が不足しています。",
    ].map { $0.components(separatedBy: "|") }
    private static let keys = ["wohnort", "arbeitsort"]

    // Restrict additional natural-language assertions to named entities, not prose.
    private static func named(_ s: String) -> Bool {
        guard (1...48).contains(s.utf8.count) else { return false }
        let words = s.components(separatedBy: " ")
        return words.count <= 3 && words.allSatisfy { word in
            guard let first = word.first, first.isUppercase || (first.isLetter && first.lowercased() == first.uppercased()) else { return false }
            return word.allSatisfy { $0.isLetter || $0 == "-" }
        }
    }

    static func normalize(_ original: String) -> String {
        let raw = original.hasSuffix("。") ? String(original.dropLast()) : original
        let prefix = rows.map { $0[8] }.first { raw.lowercased().hasPrefix($0) }
        let text = String(raw.dropFirst(prefix?.count ?? 0))
        let correction = prefix == nil ? "" : "Korrektur: "
        for row in rows.dropFirst(2) {
            for i in 0...1 {
                let marker = row[3+i]
                let parts: [String]
                if row[0] == "tr" || row[0] == "ja" {
                    guard text.hasSuffix(marker) else { continue }
                    var base = String(text.dropLast(marker.count))
                    if row[0] == "tr" {
                        base = base.replacingOccurrences(of: #"['’](da|de|ta|te)$"#, with: "", options: .regularExpression)
                        guard base.count + 3 == text.count - marker.count else { continue }
                    }
                    parts = base.components(separatedBy: row[0] == "tr" ? " " : "は")
                } else {
                    parts = text.components(separatedBy: marker)
                }
                guard parts.count == 2, parts.allSatisfy(named) else { continue }
                return correction + keys[i] + " von " + parts[0] + " ist " + parts[1]
            }
        }
        return original
    }

    private struct Request {
        let row: [String], index: Int, name: String
    }

    private static func request(_ text: String) -> Request? {
        var q = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard q.utf8.count <= 192, q.hasSuffix("?") || q.hasSuffix("？") else { return nil }
        q.removeLast()
        if q.hasPrefix("¿") { q.removeFirst() }
        q = q.trimmingCharacters(in: .whitespaces)
        for row in rows {
            for i in 0...1 {
                let sides = row[1+i].components(separatedBy: "#")
                guard q.lowercased().hasPrefix(sides[0]), q.lowercased().hasSuffix(sides[1]) else { continue }
                let name = String(q.dropFirst(sides[0].count).dropLast(sides[1].count))
                if !name.isEmpty { return Request(row: row, index: i, name: name) }
            }
        }
        return nil
    }

    static func answer(_ text: String, _ last: String?, _ facts: [Fact]) -> String? {
        let q = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let follow = ["und wo arbeitet sie?", "und wo arbeitet er?", "and where does she work?", "and where does he work?",
                      "und wo wohnt sie?", "und wo wohnt er?", "and where does she live?", "and where does he live?"]
        let req: Request
        if let n = follow.firstIndex(of: q), let last, let prior = request(last),
           facts.contains(where: { $0.subject == prior.name.lowercased() }) {
            req = Request(row: rows[n % 4 < 2 ? 0 : 1], index: n < 4 ? 1 : 0, name: prior.name)
        } else if let parsed = request(text) { req = parsed }
        else { return nil }
        let lang = req.row[0]
        let de = lang == "de", en = lang == "en"
        let path = req.name.lowercased().components(separatedBy: en ? " of " : " von ")
        guard let root = path.last, facts.contains(where: { $0.subject == root }),
              path.count <= 3, de || en || path.count == 1 else { return nil }
        // Keep existing localized single-field responses and withdrawn-value handling.
        if (de || en) && path.count == 1 && !follow.contains(q) { return nil }
        var owner = String(req.name.suffix(root.count))
        var seen = Set([root])
        for step in path.dropLast().reversed() {
            let key = GodaiEvidence.canonical(step.replacingOccurrences(of: #"^(die|der|das|the) "#, with: "", options: .regularExpression))
            guard key.range(of: #"^\p{L}[\p{L}-]{0,40}$"#, options: .regularExpression) != nil else { return nil }
            guard let link = facts.first(where: { $0.subject == owner.lowercased() && $0.key == key }),
                  !link.conflict, !link.value.isEmpty, seen.insert(link.value.lowercased()).inserted else {
                return en ? "Can you clarify the \(key) of \(owner)?" : "Kannst du „\(key)“ bei \(owner) klären?"
            }
            owner = link.value
        }
        let fact = facts.first { $0.subject == owner.lowercased() && $0.key == keys[req.index] }
        if let fact, !fact.conflict, !fact.value.isEmpty { return fact.value }
        return (fact?.conflict == true ? req.row[7] : req.row[9]) + req.row[5+req.index].replacingOccurrences(of: "#", with: owner)
    }
}

/// Two isolated readings by the same model, not an external fact check.
struct GodaiReflection {
    let question: String
    let english: Bool
    init?(_ text: String) {
        let q = text.lowercased()
        english = q.hasPrefix("cross-check:")
        guard english || q.hasPrefix("gegencheck:") else { return nil }
        question = String(text.drop(while: { $0 != ":" }).dropFirst()).trimmingCharacters(in: .whitespacesAndNewlines)
    }
    var valid: Bool { question.utf8.count <= 1200 && question.count > 1 && question.hasSuffix("?") }
    var hint: String {
        english ? "Include all facts and one yes/no question (up to 1200 UTF-8 bytes)." :
            "Nenne alle Angaben und eine Ja/Nein-Frage (max. 1200 UTF-8-Bytes)."
    }
    var first: String { question + (english ? " Answer only Yes or No." : " Antworte nur mit Ja oder Nein.") }
    var second: String {
        question + (english ? " Which answer follows logically from the given facts? Yes or No?" :
            " Welche Antwort folgt logisch aus den Angaben? Ja oder Nein?")
    }
    var unresolved: String {
        english ? "No clear agreement. Which premise can you verify separately?" :
            "Kein eindeutiges Ergebnis. Welche Voraussetzung kannst du separat bestätigen?"
    }
    func verdict(_ raw: String) -> String? {
        let clean = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let word = clean.hasSuffix(".") ? String(clean.dropLast()) : clean
        return (english ? ["Yes", "No"] : ["Ja", "Nein"]).first { $0.lowercased() == word }
    }
    func resolve(_ a: String, _ b: String) -> String? {
        guard let value = verdict(a), verdict(b) == value else { return nil }
        return value + (english ? ". Two readings by the same model agree. This is not proof." :
            ". Zwei Durchläufe desselben Modells stimmen überein. Das ist kein Beweis.")
    }
}

/// A bounded proof over explicit premises, not a claim about real-world causation.
enum GodaiArgument {
    private struct Option {
        let name: String
        let cost: Int
        let days: Int
    }

    static func check(_ input: String, previous: String?) -> String? {
        let q = input.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard q.utf8.count <= 1600, q.hasSuffix("?") else { return nil }
        if q.hasPrefix("budget: ") { return decide(input.trimmingCharacters(in: .whitespacesAndNewlines)) }
        if let choice = prose(q) { return choice }
        let parts = q.components(separatedBy: ". ")
        guard let question = parts.last else { return nil }
        let context = parts.count > 1 ? parts.dropLast().joined(separator: ". ") : previous?.lowercased() ?? ""
        guard !context.isEmpty, context.utf8.count <= 1600 else { return nil }
        let deCause = ["ist das die ursache?", "beweist das einen zusammenhang?", "war das der grund?", "liegt das daran?", "liegt das wirklich daran?"]
        let enCause = ["does that prove causation?", "was that the cause?", "is that why?", "did that cause it?"]
        let deLink = ["ist damit sicher,", "hat das dazu geführt", "ist das ein beweis", "kann ich daraus schließen,"].contains(where: question.hasPrefix)
        let enLink = ["does this mean that ", "did this cause ", "does that prove ", "can we conclude that "].contains(where: question.hasPrefix)
        if (deLink || enLink || deCause.contains(question) || enCause.contains(question)),
           !context.contains("?"), ["danach ", "seitdem ", "nachdem ", "then ", "after ", "afterwards ", " später ", " later ", "subsequently "].contains(where: context.contains) {
            return enLink || enCause.contains(question)
                ? "Timing alone does not establish cause. What else changed, and what happened without that change?"
                : "Die Reihenfolge allein belegt keine Ursache. Was hat sich noch verändert, und was geschah ohne diese Änderung?"
        }
        let deProof = question.hasPrefix("beweist das ") && context.hasPrefix("wenn ")
        let enProof = question.hasPrefix("does that prove ") && context.hasPrefix("if ")
        if (deProof || enProof), context.contains(","), !context.contains("?") {
            return enProof
                ? "Check the direction: if A implies B, observing B alone does not prove A. Which part was independently observed?"
                : "Prüfe die Richtung: Wenn aus A die Folge B entsteht, beweist B allein nicht A. Welche Voraussetzung wurde unabhängig beobachtet?"
        }
        let en = question.hasPrefix("does it follow that ")
        let intro = en ? "does it follow that " : "folgt daraus, dass "
        guard question.hasPrefix(intro) else { return nil }
        let target = String(question.dropFirst(intro.count).dropLast())
        let prefix = en ? "if " : "wenn "
        let join = en ? ", then " : ", dann "
        let rows = String(context.hasSuffix(".") ? context.dropLast() : context[...]).components(separatedBy: ". ")
        guard rows.count <= 14, valid(target) else { return nil }
        var known = Set<String>()
        var rules = [([String], String)]()
        for row in rows {
            if !row.hasPrefix(prefix) {
                guard valid(row) else { return nil }
                known.insert(row)
                continue
            }
            let pair = String(row.dropFirst(prefix.count)).components(separatedBy: join)
            guard pair.count == 2, valid(pair[1]) else { return nil }
            let terms = pair[0].components(separatedBy: en ? " and " : " und ")
            guard terms.count <= 4, terms.allSatisfy(valid) else { return nil }
            rules.append((terms, pair[1]))
        }
        guard !rules.isEmpty else { return nil }
        var reasons = [String:String]()
        for _ in rules {
            let count = known.count
            for (terms, result) in rules where terms.allSatisfy(known.contains) && !known.contains(result) {
                known.insert(result)
                reasons[result] = terms.joined(separator: " + ")
            }
            if known.count == count { break }
        }
        if known.contains(target) {
            let basis = reasons[target].map { $0 + " → " + target } ?? target
            return (en ? "Yes, given your premises: " : "Ja, unter deinen Annahmen: ") + basis + "."
        }
        return en ? "Unproven: \(target). Which premise establishes it? The converse is not automatic."
            : "Nicht belegt: \(target). Welche Annahme stützt das? Der Umkehrschluss gilt nicht automatisch."
    }

    private static func valid(_ atom: String) -> Bool {
        let words = atom.components(separatedBy: " ")
        let blocked = Set("wenn if nur only nicht kein keine never no not außer unless and und oder or vielleicht maybe".components(separatedBy: " "))
        return atom.count <= 64 && words.allSatisfy { !blocked.contains($0) && !$0.isEmpty && $0.allSatisfy { $0.isLetter || $0.isNumber } }
    }

    private static func prose(_ text: String) -> String? {
        let sentences = text.components(separatedBy: ". ")
        guard (4...10).contains(sentences.count), let last = sentences.last else { return nil }
        let en = ["which option fits?", "which fits?", "which option works?"].contains(last)
        guard en || ["was passt?", "welche option passt?", "was passt ins budget?"].contains(last) else { return nil }
        let header = en ? #"^(?:i have|i can spend|my budget is) ([0-9]+) euros? and (?:have )?([\p{L}0-9]+) days?$"#
            : #"^(?:für [\p{L} ]+ habe ich|ich habe|mein budget beträgt) ([0-9]+) euro und ([\p{L}0-9]+) tage?$"#
        let option = en ? #"^(\p{L}+) costs ([0-9]+) euros? and takes ([\p{L}0-9]+) days?$"#
            : #"^(\p{L}+) kostet ([0-9]+) euro und dauert ([\p{L}0-9]+) tage?$"#
        let words = en ? ["one","two","three","four","five","six","seven"]
            : ["einen","zwei","drei","vier","fünf","sechs","sieben"]
        var result = [String]()
        for (i, line) in sentences.dropLast().enumerated() {
            guard let regex = try? NSRegularExpression(pattern: i == 0 ? header : option),
                  let match = regex.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)) else { return nil }
            let values = (1..<match.numberOfRanges).compactMap { j in Range(match.range(at: j), in: line).map { String(line[$0]) } }
            guard values.count == match.numberOfRanges - 1, let raw = values.last else { return nil }
            let days = words.firstIndex(of: raw).map { String($0 + 1) } ?? raw
            let name = i == 0 ? "Budget" : values[0].capitalized
            result.append(name + ": " + values[values.count - 2] + " €, " + (i == 0 ? "max. " : "") + days + (en ? " days" : " Tage"))
        }
        return decide(result.joined(separator: "; ") + (en ? "; Which option?" : "; Welche Option?"))
    }

    private static func decide(_ text: String) -> String? {
        let rows = text.components(separatedBy: "; ")
        let en = rows.last == "Which option?"
        guard (4...10).contains(rows.count), en || rows.last == "Welche Option?" else { return nil }
        let unit = en ? " days" : " Tage"
        var options = [Option]()
        for (i, row) in rows.dropLast().enumerated() {
            let p = row.components(separatedBy: ": ")
            guard p.count == 2, p[1].hasSuffix(unit), i == 0 ? p[0] == "Budget" : valid(p[0].lowercased()) else { return nil }
            let nums = String(p[1].dropLast(unit.count)).components(separatedBy: i == 0 ? " €, max. " : " €, ")
            guard nums.count == 2, nums.allSatisfy({ !$0.isEmpty && $0.count <= 8 && $0.allSatisfy(\.isNumber) }),
                  let cost = Int(nums[0]), let days = Int(nums[1]), !options.contains(where: { $0.name.lowercased() == p[0].lowercased() }) else { return nil }
            options.append(Option(name: p[0], cost: cost, days: days))
        }
        let limit = options[0]
        let feasible = options.dropFirst().filter { $0.cost <= limit.cost && $0.days <= limit.days }
        if feasible.isEmpty { return en ? "None meet both limits." : "Keine Option erfüllt beide Grenzen." }
        let best = feasible.filter { a in feasible.allSatisfy { b in a.cost <= b.cost && a.days <= b.days } }
        if best.count == 1, let winner = best.first {
            let label = winner.days == 1 ? (en ? " day" : " Tag") : unit
            return "\(winner.name): \(winner.cost) €, \(winner.days)\(label)."
        }
        return en ? "Priority: cost, time or another criterion?" : "Priorität: Preis, Zeit oder ein anderes Kriterium?"
    }
}
