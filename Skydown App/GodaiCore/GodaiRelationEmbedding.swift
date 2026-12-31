import Foundation

/// Local word–context embeddings. Axes are synthetic utterance contexts, not users.
/// Never approximate entity names or treat a similarity score as evidence.
enum GodaiRelationEmbedding {
    private static let corpus = [
        "wohnort wohnen lebt ansässig zuhause heimatstadt wohnstadt residence home resides domicile habite réside vive abita risiede reside",
        "wohnort wohnt wohnsitz lebensmittelpunkt wohnhaft lebt daheim zuhause wohnung leben residence living lives",
        "wohnort zuhause beheimatet wohnt niedergelassen zu hause home based residence resident hometown",
        "geburtsort geburtsort geburtsstadt geboren geburt gebürtig birthplace born nació naissance né née nato nata nacimiento",
        "arbeitsort arbeitsort arbeitsplatz arbeitet tätig beruflich workplace works work employed lavora trabaja travaille",
        "präferenz preference bevorzugt liebsten favorisiert favoriten favorit vorliebe mag prefers likes favourite favorite",
        "präferenz präferenz bevorzugt lieber bevorzugen vorlieben gerne gern mag bevorzugte wahl preference",
        "farbe farbe farbton farbgebung kolorierung eingefärbt color colour hue shade gefärbt couleur colore tonalité tint",
        "name name genannt heißt benennung namens nennt bezeichnung called named",
        "zugehörigkeit parent zugehörig gehört zugeordnet zuordnung bestandteil belongs under",
        "mentorin mentorin betreuerin beraterin wegbegleiterin coachin betreut",
        "mentor mentor betreuer berater wegbegleiter coach betreut",
        "beginn beginn start startzeit anfang startet beginnt losgeht anfangszeit starts beginning",
        "ende ende schluss endet abschluss endzeit end finish",
        "ziel ziel vorhaben absicht zweck erreichen goal purpose aim",
        "material material werkstoff materialien beschaffenheit gefertigt hergestellt made substance stoff besteht bestehen composed construit matériau materiale hecho",
        "dauer dauer länge zeitspanne dauert lang duration length",
        "sprache sprache gesprochen spricht sprachwahl language speaks langue idioma lingua",
        "motto motto leitspruch wahlspruch devise slogan",
        "preis preis kosten kostet betrag cost price",
        "titel titel überschrift buchtitel title heading",
        "autor autor verfasser geschrieben schriftsteller author writer wrote écrit auteur écrite escribió autor escritora autore scritto",
        "verlag verlag verlegt herausgeber publisher published",
        "form form gestalt geometrie umriss shape",
        "größe größe abmessung dimension ausmaß size",
        "reiseziel reiseziel urlaubsziel reiseland destination urlaub",
        "hobby hobby freizeitbeschäftigung zeitvertreib freizeit pastime",
    ]
    private static let stop = Set("wo was wer wie welcher welche welches welchen welchem in von ist der die das hat sich zu an am denn nochmal noch mal eigentlich bitte mir sag macht verrate sein seinen ihren ihrem seinem ihr ihre seiner ihrer quelle quel où qui est la le les de du a qué quién dónde en el dove di che è chi woraus verwendet kannst sagen nennen lautet für auf aus als wird wurde seine den dem es sie er man where does is the what of who which do can you tell me again his her at".components(separatedBy: " "))
    private static let vectors: [String: [Double]] = {
        var index = [String: [Double]]()
        for (i, row) in corpus.enumerated() {
            for word in row.components(separatedBy: " ") {
                index[word, default: Array(repeating: 0, count: corpus.count)][i] += 1
            }
        }
        // One diffusion step across shared words connects related contexts.
        let raw = index.mapValues(unit)
        let neighbors = corpus.map { row -> [Double] in
            var sum = Array(repeating: 0.0, count: corpus.count)
            for term in row.components(separatedBy: " ") {
                guard let vector = raw[term] else { continue }
                for i in vector.indices { sum[i] += vector[i] }
            }
            return unit(sum)
        }
        return raw.mapValues { vector in
            var sum = Array(repeating: 0.0, count: corpus.count)
            for i in vector.indices where vector[i] > 0 {
                for j in sum.indices { sum[j] += vector[i] * neighbors[i][j] }
            }
            return unit(sum)
        }
    }()

    private static func unit(_ v: [Double]) -> [Double] {
        let norm = v.reduce(0.0) { $0 + $1 * $1 }.squareRoot()
        return norm > 0 ? v.map { $0 / norm } : v
    }

    private static func encode(_ phrase: String) -> [Double]? {
        let tokens = phrase.components(separatedBy: " ").filter { !$0.isEmpty && !stop.contains($0) }
        let terms = tokens.count >= 3 && tokens.suffix(3) == ["kam", "zur", "welt"]
            ? Array(tokens.dropLast(3)) + ["geboren"] : tokens
        guard !terms.isEmpty else { return nil }
        // Generic location nouns should not override the relation (birth, work, home).
        let keys = terms.filter { !["ort", "stadt", "city", "town", "ville", "ciudad", "città"].contains($0) }
        guard !keys.isEmpty else { return nil }
        if keys.count < terms.count && !keys.contains(where: {
            guard let vector = vectors[$0] else { return false }
            return ["wohnort", "geburtsort", "arbeitsort"].contains { key in
                guard let anchor = vectors[key] else { return false }
                return vector.indices.contains { vector[$0] > 0 && anchor[$0] > 0 }
            }
        }) { return nil }
        var sum = Array(repeating: 0.0, count: corpus.count)
        for word in keys {
            guard let v = vectors[word] else { return nil }
            if sum.contains(where: { $0 > 0 }) && !v.indices.contains(where: { sum[$0] > 0 && v[$0] > 0 }) { return nil }
            for i in v.indices { sum[i] += v[i] }
        }
        return unit(sum)
    }

    static func select(_ question: String, candidates: [(String, String)]) -> (String, String)? {
        guard question.hasSuffix("?"), question.utf8.count <= 192 else { return nil }
        let body = String(question.dropFirst(question.hasPrefix("¿") ? 1 : 0).dropLast())
        guard body.allSatisfy({ $0.isLetter || $0.isNumber || " -,".contains($0) }) else { return nil }
        let text = " " + body.replacingOccurrences(of: ",", with: " ") + " "
        let subjects = Set(candidates.map { $0.0 }).filter { text.contains(" " + $0 + " ") }
        guard subjects.count == 1, let subject = subjects.first else { return nil }
        let split = text.components(separatedBy: " " + subject + " ")
        guard split.count == 2, let query = encode(split.joined(separator: " ")) else { return nil }
        var best = 0.0, second = 0.0
        var choice: (String, String)?
        for candidate in candidates where candidate.0 == subject {
            guard let value = encode(candidate.1) else { continue }
            let score = zip(query, value).reduce(0.0) { $0 + $1.0 * $1.1 }
            if score > best { second = best; best = score; choice = candidate }
            else { second = max(second, score) }
        }
        return best >= 0.70 && best - second >= 0.12 ? choice : nil
    }
}

// A previous completion can identify the question, never supply its answer.
enum GodaiEvidence {
    typealias Fact = (subject: String, key: String, value: String, conflict: Bool)
    static func canonical(_ key: String) -> String {
        switch key {
        case "residence": "wohnort"
        case "birthplace": "geburtsort"
        case "workplace": "arbeitsort"
        case "color", "colour": "farbe"
        case "author": "autor"
        case "publisher": "verlag"
        case "language": "sprache"
        default: key
        }
    }

    private static let labels = [
        "wohnort": ("Wohnort", "residence"), "geburtsort": ("Geburtsort", "birthplace"),
        "arbeitsort": ("Arbeitsort", "workplace"), "farbe": ("Farbe", "color"),
        "material": ("Material", "material"), "autor": ("Autor", "author"),
        "verlag": ("Verlag", "publisher"), "sprache": ("Sprache", "language")
    ]

    private static let recheck = ["stimmt das?", "bist du sicher?", "prüfe das nochmal.",
        "are you sure?", "is that correct?", "tu es sûr ?", "tu es sûre ?", "¿estás seguro?", "¿estás segura?",
        "sei sicuro?", "sei sicura?", "tem certeza?", "weet je het zeker?", "na pewno?", "emin misin?", "本当ですか？"]
    private static func restate(_ q: String) -> Bool {
        q.range(of: #"^(?:(?:formuliere|schreib|schreibe) daraus einen (?:kurzen )?satz über (?:ihren|seinen) wohnort|make that a sentence about their residence)[.!]?$"#, options: .regularExpression) != nil
    }

    static func check(_ input: String, _ lastQuestion: String?, _ facts: [Fact]) -> String? {
        if let result = GodaiArgument.check(input, previous: lastQuestion) { return result }
        guard !facts.isEmpty, input.utf8.count <= 192 else { return nil }
        let current = input.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let retry = recheck.contains(current) || restate(current)
        let original = (retry ? lastQuestion ?? "" : input).trimmingCharacters(in: .whitespacesAndNewlines)
        if !restate(current), let result = GodaiProof.answer(original, retry ? nil : lastQuestion, facts) { return result }
        guard original.utf8.count <= 192, original.hasSuffix("?") else { return nil }
        let q = original.lowercased()
        let en = ["where ", "what ", "which ", "who ", "in which "].contains(where: q.hasPrefix)
        guard en || ["wo ", "wer ", "was ", "wie ", "in welcher ", "welche ", "welches "].contains(where: q.hasPrefix) else { return nil }
        let words = " " + String(q.dropLast()) + " "
        let subjects = Set(facts.map(\.subject)).filter { words.contains(" " + $0 + " ") }
        let padded = " " + String(original.dropLast()) + " "
        guard subjects.count == 1, let subject = subjects.first,
              let range = padded.range(of: " " + subject + " ", options: .caseInsensitive) else { return nil }
        let name = String(padded[range].dropFirst().dropLast())
        let shape = words.replacingOccurrences(of: " " + subject + " ", with: " @ ").trimmingCharacters(in: .whitespaces) + "?"
        var keys: [String]
        switch shape {
        case "where does @ live?", "where does @ currently live?", "where does @ live now?": keys = ["wohnort"]
        case "where does @ work?", "where does @ currently work?", "where does @ work now?": keys = ["arbeitsort"]
        case "where was @ born and where does she live now?", "where was @ born and where does he live now?",
             "wo wurde @ geboren und wo lebt sie jetzt?", "wo wurde @ geboren und wo lebt er jetzt?":
            keys = ["geburtsort", "wohnort"]
        default:
            let clean = q.split(separator: " ").filter { !["currently","derzeit","momentan","aktuell","jetzt","now"].contains(String($0)) }
            let normalized = clean.joined(separator: " ").replacingOccurrences(of: #" (momentan|derzeit|aktuell|jetzt|now|currently)\?$"#, with: "?", options: .regularExpression)
            let options = labels.keys.sorted().map { (subject, $0) }
            guard let hit = GodaiRelationEmbedding.select(normalized, candidates: options) else { return nil }
            keys = [hit.1]
        }
        if restate(current) && keys != ["wohnort"] { return nil }
        var result = [String]()
        for key in keys {
            guard let pair = labels[key] else { return nil }
            let label = en ? pair.1 : pair.0
            let fact = facts.first { $0.subject == subject && $0.key == key }
            guard let value = fact?.value, !value.isEmpty, fact?.conflict != true else {
                let conflict = fact?.conflict == true
                let prefix = conflict ? (en ? "Correction: " : "Korrektur: ") : ""
                if en {
                    let reason = conflict ? "I have conflicting information" : "I have no reliable information"
                    return "\(reason) about \(name)’s \(label). Can you clarify? “\(prefix)The \(label) of \(name) is …”"
                }
                let reason = conflict ? "Ich habe widersprüchliche Angaben" : "Mir fehlt die Angabe"
                return "\(reason) zu „\(label)“ bei \(name). Was stimmt? „\(prefix)\(label) von \(name) ist …“"
            }
            if restate(current) { return en ? "\(name) lives in \(value)." : "\(name) wohnt in \(value)." }
            result.append(keys.count == 1 && !retry ? value : label + ": " + value)
        }
        let answer = result.joined(separator: " · ")
        return retry ? (en ? "Based on your information: " : "Nach deinen Angaben: ") + answer : answer
    }
}
