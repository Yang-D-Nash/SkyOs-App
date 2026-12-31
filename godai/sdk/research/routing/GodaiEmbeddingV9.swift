import Foundation

/// One private conversation. V9 uses the unchanged V5 vector space.
public final class GodaiEmbeddingV9: @unchecked Sendable {
    public final class Request: Sendable {
        public let work: GodaiDialogue.Work
        public let topic: String
        public let reference: GodaiContext.Reference?
        public let vector: [Double]?
        public let depth: Int
        fileprivate init(_ work: GodaiDialogue.Work, _ topic: String, _ reference: GodaiContext.Reference?,
                         _ vector: [Double]?, _ depth: Int) {
            self.work = work
            self.topic = topic
            self.reference = reference
            self.vector = vector
            self.depth = depth
        }
    }
    public enum Reason: String, Sendable {
        case missing, ambiguous, mismatch, limit
        public func prompt(_ language: GodaiClarifier.Language) -> String {
            switch self {
            case .missing: return language == .de ? "Worauf bezieht sich deine Frage?" : "What are you referring to?"
            case .ambiguous: return language == .de ? "Welches Thema möchtest du zuerst besprechen?" : "Which topic would you like to discuss first?"
            case .mismatch: return language == .de ? "Wie hängt das mit dem bisherigen Thema zusammen?" : "How does that relate to the current topic?"
            case .limit: return language == .de ? "Kannst du dein Anliegen noch einmal mit dem Thema formulieren?" : "Could you restate your question and include the topic?"
            }
        }
    }
    public enum Result: Sendable {
        case ready(Request), step(GodaiTopics.Step), needsContext(Reason)
    }
    private struct Frame {
        let reference: GodaiContext.Reference
        let vector: [Double]
        let depth: Int
    }
    private let lock = NSLock()
    private let topics = GodaiTopics()
    private var frames: [String: Frame] = [:]
    private var profiles: [String: [Double]] = [:]
    private var pending: Request?
    public init() {}

    public var current: String? { topics.current }
    public var names: [String] { topics.names }

    public func setEmbeddedProfile(_ name: String, description: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard name.utf8.count <= 48, let vector = GodaiLocalEmbedding.encode(description),
              topics.setProfile(name, space: GodaiLocalEmbedding.space, vector: vector) else { return false }
        let key = name.lowercased()
        profiles[key] = vector
        frames[key] = nil
        if let item = pending, item.topic.lowercased() == key {
            _ = topics.cancel(item.work)
            pending = nil
        }
        return true
    }


    private static let continuation = try! NSRegularExpression(pattern: "^(und |and |also |so |bitte |please )?((womit|wie|wo) (fange|beginne) ich (dabei|damit)( am besten)? an|(wie|wo) (soll|kann|könnte) ich (damit|dabei) (anfangen|beginnen|weitermachen)|was (käme|kommt|folgt|passiert) (im anschluss daran|danach|als nächstes)( damit)?|(wie|woran) (würde|könnte|kann) ich (das|es)( rechtzeitig| frühzeitig)? (erkennen|merken|vermeiden|prüfen)|was (kann|könnte|würde) (dabei|da|dann) (schiefgehen|passieren|helfen)|(kannst|könntest) du( mir)? (das|es)( bitte)?( an einem beispiel| genauer| nochmal| einfacher)? (zeigen|erklären|beschreiben)|(geht|ginge|klappt|funktioniert) das( auch)?( mit weniger aufwand| einfacher| schneller| anders| ohne hilfe)|(where|how) (would|should|could|can|do) i (begin|start|continue) with (that|it|this)|where (do|should|can|would) i go from (there|here)|(what|which step) (might|could|can|would) (go wrong|happen|come next) with (it|that|this)|how (would|could|can|do|should) i (spot|recognize|check|avoid|prevent|fix|change) (that|it|this)( in time| early| sooner)?|(could|can|would) you (walk me through|explain|show me|clarify) (that|it|this)( part| again| in detail| more simply)?|(could|can|would|should) i do (it|that|this)( with less effort| faster| differently| another way)( too)?)( genau| ungefähr| eigentlich| please| exactly| roughly)?$")
    private static let excluded = Set("refund return receipt umtausch reklamieren zurückgeben versand exchange donate tauschen umtauschen reklamation spenden lost verlorenen lostproperty oder or versus erfunden invented".split(separator: " ").map(String.init))
    private static func groups(_ raw: String) -> [Set<String>] {
        raw.split(separator: ",").map { Set($0.split(separator: " ").map(String.init)) }
    }
    private static let otherSenses = groups("train puppy,train dog,train parrot,train model,train neural,zug luft,zug luftzug,zug zigarette,zug wind,zug gesicht,zug kamin,zug schornstein,zug luftstrom,casting metal,casting fishing,casting spell,casting spells,casting aluminum,casting bronze,casting iron,casting resin,chess metaphor,bread money,light traffic,wort bedeutet,word mean,wort bedeutung")
    private struct Domain {
        let vector: [Double]
        let strong, weak: Set<String>
        let pairs: [Set<String>]
    }
    private static let domains: [Domain] = """
Garten Pflanzen|compost gardening garten gießwasser gärtnern pflanzen pflanzenerde repotting seedlings stauden sämlinge umtopfen|blätter erde feucht frost pot roots schattig shade shallow soil topf watering wilted wurzeln|
Zug Bahnhof|bahnfahrkarte bahnhof bahnsteig bahnsteige commuter fahrkarte gleiswechsel hauptbahnhof intercity nachtzug railcard railway regionalbahn zugfahrt|cancelled carriage departure einstieg gleis replacement reservation seat service sitzplatz station steige ticket train umsteigen verspätung zug|night train,train aboard,train bike,train board,train carriage,train delay,train departure,train platform,train ride,train station,train ticket,zug abfahrt,zug abfährt,zug ankunft,zug bahnhof,zug bahnsteig,zug einsteigen,zug fährt,zug gleis,zug hält,zug reservierung,zug ticket,zug umsteigen,zug verspätung
Studium Prüfung|coursework exams klausur klausuren lectures lernstoff prüfung prüfungen prüfungsvorbereitung semester studiengang studying vorlesung|blackout exam grades lecture lernen notes practice professor recall review stoff|blackout professor,lecture notes
Klavier Musik|akkorde arpeggio arpeggios chords fingersatz klavier klaviertasten metronome music musik notenlesen oktaven piano tonleiter trill|finger handgelenk keys melody pedal play scales spielen tasten tempo wrist|play chords,practice scales
Figuren Dialoge|dialoge dialogue drehbuch drehbuchautor drehbücher screenplay scriptwriting subtext|angst antagonist character handlung hauptfigur motive plot protagonist reveal satz scene villain|protagonist act,protagonist plot
Objektiv Blende|aperture brennweite camera exposures kamera kameras lens objektiv objektive schärfentiefe shutter|blende distortion edge faces focus frame hintergrund schärfe stretched unscharf zoom|camera focus,lens focus
Film schneiden|bildschnitt cutaway filmschnitt schnittprogramm schnittsoftware timeline videoschnitt videospuren überblendung|clips cut editing film footage pacing reaction schneide schnitte shot transition trim|audio timeline,audio trimming,clip sync,clips sync,schneide film,tonspur zeitleiste
Teig kneten|backen bread brot dough hefeteig proofing teig yeast|aufgehen backofen bake cracking crust flour fällt hefe kruste oven rise|
Teleskop Planeten|astronomy jupiter mond mondfinsternis planeten saturn sternbilder sternwarte telescope teleskop|flackert horizon kreist moon orbit planet punkt red rings stars sterne|moons binoculars,planet orbit
Fahrrad Kette|bicycle bike cycling derailleur fahrrad fahrradkette fahrradreifen pedale ritzel schaltung|berg brakes chain gang kette pedal rear saddle springt treten uphill wheel|chain cog,chain gears,chain shifting
Wellen Gezeiten|ebbe flut gezeiten küstenlinie meer ocean sandbank sandstreifen seashore strandlinie tides|beach currents pier shore strand tide underwater verschwindet vollmond waves wellen|beach tide,pier underwater
Keramik Vase|ceramic clay glasiere glasieren keramik kiln pottery töpfern töpferscheibe|bowl firing glaze potter rand reißt rim ton trocknen vase wheel wobbling|
Mikrofon Aufnahme|brummen kopfhörer microphone mikrofon mikrofone nachhall sprachaufnahme tonspur|audio hear hiss höre leisen noise passagen pop recording sound störgeräusche voice whispers|audio hiss,voice noise
Scheinwerfer Lampe|ausleuchtung backlight lichtsetzung lighting schattenwurf scheinwerfer softbox|cheek darker diffuse gesicht hart licht light nase schatten set shadow|schatten nase,shadow chin
Regen Wetter|forecast gewitter luftdruck niederschlag regen thunderstorm unwetter weather wetter wetterbericht|clouds frost nass overnight rain storm sturm wind wolken|rain clouds,storm rain
Stoff Nadel|jeansstoff nadel nähen nähmaschine saum sew sewing stitches|fabric faden hem naht needle stich stitch stoff thread underneath|
Regie Inszenierung|darsteller directing director inszenieren regie rehearsal|actors bewegen natürlicher performance quieter scene schauspieler stage szene take|
Rolle besetzen|audition auditions besetze callback casting nebenrolle vorsprechen|actor auswahl cast einladen lead role rolle runde tape twins|
Drehort Motivsuche|drehgenehmigung drehkulisse drehort drehorte locations motivsuche scouting|aufnahmen building crew erlaubt factory filming genehmigung inside owner schwimmbad scout verlassenen|rent shoot,shoot courtyard
Drehplan Drehtag|callsheet disposition drehplan drehtag scheduling|day einstellungen mittagspause schaffen schedule shooting szenen take tonight wrap|
Kostüm Garderobe|costume costumes garderobe kostüm kostüme wardrobe|continuity hauptfigur hero jacket kleidung mantel outfit schmutzig spare szene|
Animation Bewegung|animate animation animieren animiert animierte inbetweens keyframe keyframes|ball bewegung bouncing cycle frames hüpfende jump landen steif walk|character frames,figur bewegung,figur blinzeln
Effekte Simulation|chromakey composited compositing effekte greenscreen trackingpunkte vfx|debris effects erase grüne haaren leuchten post rauch simulate simulation simuliere wires|green fringe,simulation funken
Verleih Kino|cinemas distributors filmverleih kinostart programmkinos theatrical verleih|book bringen distribution feature film kino premiere release streifen theaters|
Quellcode Programmierung|coding compiler debug debugger ide programmers programmieren programmierung programming quellcode quelltext|argument code crash funktion leeren liste loop program schleife stürzt|fehler schleife,program running,running code
Schrift Farbpalette|farbpalette fonts layout schrift schriftart schriftarten typografie typography whitespace überschrift|brand design farbe font lesbar logo plakat poster spacing|font spacing
Kochen Zutaten|cook cooking kochen kochtopf kürbissuppe lentils onions soße zutaten|ingredients pan pfanne retten sauce servieren soup sticking suppe versalzene|binde suppe,würze suppe
Laufen Kondition|jogging kondition laufschuhe lauftraining läufer marathon runners strides|faster finish kilometer langsamer laufen letzten pace race run running|running pace,running shoes,running track
Wandern Berge|gipfelkreuz hiking summit trails wanderung wanderwege|aufstieg berge boots climb gipfel hütte ridge rocky trail|
Sprache Grammatik|grammar grammatik konjugieren nebensatz spanish tenses verben vokabeln|conversation language past perfect perfekt satz sprache tense verb|verb tense
Holz Werkbank|hobel holzbrett lumber sawdust sperrholz tischlerei werkbank woodworking|boards brett gesägten grain holz oak plane sand splitter staining sägen|holz sägen
Schach Schachbrett|checkmate chess knight rochieren rooks schach schachbrett schachfigur schachgebot schachspiel schachzug schachzüge schachzügen|board brett figuren fork king könig pawn queen springer|zug bauern,zug dame,zug könig,zug matt,zug schach,zug schachbrett,zug springer
""".split(separator: "\n").map { line in
        let f = line.components(separatedBy: "|")
        return Domain(vector: GodaiLocalEmbedding.encode(f[0])!,
                      strong: Set(f[1].components(separatedBy: " ")),
                      weak: Set(f[2].components(separatedBy: " ")), pairs: groups(f[3]))
    }

    private struct Evidence {
        let vector: [Double]?
        let conflict: Bool
        init(_ value: [Double]? = nil, conflict: Bool = false) {
            vector = value
            self.conflict = conflict
        }
    }

    public static func encode(_ text: String) -> [Double]? { resolve(text).vector }

    private static func resolve(_ text: String) -> Evidence {
        guard text.utf8.count <= 384, !text.utf8.contains(0) else { return Evidence() }
        switch link(text) {
        case .none: break
        default: return Evidence()
        }
        var line = text.lowercased().precomposedStringWithCanonicalMapping
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !line.contains(where: { "#„“\"".contains($0) }) else { return Evidence() }
        let question = line.contains("?")
        while let last = line.last, "!?.".contains(last) { line.removeLast() }
        if line.contains("?") { return Evidence(conflict: true) }
        let words = Set(line.split { !$0.isLetter }.map(String.init))
        if otherSenses.contains(where: { $0.isSubset(of: words) }) { return Evidence(conflict: true) }
        let joined = domains.contains { !words.isDisjoint(with: $0.strong) } && !words.isDisjoint(with: ["und","and","or","oder","versus","between","zwischen"])
        var best = 0, second = 0
        var winner: [Double]?
        for domain in domains {
            let pair = domain.pairs.contains { $0.isSubset(of: words) }
            let strong = words.intersection(domain.strong).count
            let weak = words.intersection(domain.weak)
            let competing = joined && !weak.isDisjoint(with: ["train","zug","running","audio"])
            let score = max(pair || competing ? 3 : 0, 3 * strong + weak.count)
            if score > best {
                second = best
                best = score
                winner = domain.vector
            } else { second = max(second, score) }
        }
        if second >= 3 || (best >= 3 && second >= best - 1) { return Evidence(conflict: true) }
        if !words.isDisjoint(with: excluded) { return Evidence() }
        if best < 3 && words.contains("zug") { return Evidence(conflict: true) }
        if question && words.count >= 3 && best >= 3 { return Evidence(winner) }
        return Evidence(GodaiLocalEmbedding.encode(question ? line + "?" : text))
    }

    // Only the candidate selection sees a normalized suffix. Never rewrite a turn.
    private func selectForRepeatedEnding(_ text: String, _ vector: [Double],
                                         _ language: GodaiClarifier.Language) {
        var line = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let suffix = line.reversed().prefix { "!?.".contains($0) }
        guard suffix.count > 1, suffix.contains("?"), let active = topics.current,
              case .standard = GodaiRouter.route(text) else { return }
        line.removeLast(suffix.count)
        line += "?"
        let probe = GodaiTopics()
        defer { probe.close() }
        for name in topics.names.reversed() {
            guard case .switched = probe.begin("New topic: " + name, language: language) else { return }
            if let profile = profiles[name.lowercased()] {
                guard probe.setProfile(name, space: GodaiLocalEmbedding.space, vector: profile) else { return }
            }
        }
        let step = probe.beginSemantic(line, language: language, space: GodaiLocalEmbedding.space, vector: vector)
        guard case .dialogue(.ready(let work)) = step, case .standard = work.turn.decision,
              let name = probe.current, name != active else { return }
        _ = topics.begin("Back to " + name, language: language)
    }
    private static let followUps: Set<String> = [
        "wie lange dauert das", "wie lange dauert es", "wie lange noch", "wie oft",
        "und dann", "und danach", "wie geht es weiter", "warum", "wieso", "weshalb",
        "wie mache ich das", "wie funktioniert das", "wie verhindere ich das",
        "was brauche ich dafür", "was passiert dann", "geht das auch anders",
        "und wenn das nicht klappt", "kannst du das genauer erklären", "was meinst du damit",
        "how long does that take", "how long does it take", "how often", "and then", "what next",
        "what happens next", "why", "how do i do that", "how does that work", "how can i prevent that",
        "what do i need for that", "is there another way", "what if that fails", "what do you mean",
        "wie lange dauert so etwas", "wie viel zeit braucht das", "wie viel zeit muss ich dafür einplanen",
        "was mache ich danach", "was ist der nächste schritt", "was kommt danach", "woran liegt das",
        "wie kann ich das ändern", "wie kann ich das vermeiden", "was könnte ich stattdessen tun",
        "was bedeutet das", "gibt es dafür eine alternative", "geht das auch schneller",
        "how long will it take", "how long should that take", "how much time do i need for that",
        "what should i do next", "what comes after that", "what is the next step", "why is that",
        "how can i fix that", "how can i avoid that", "what does that mean", "can i do that faster",
        "is there an alternative", "what else can i try"
    ]
    private static let specific = try! NSRegularExpression(pattern: "^(und |and |also |so |bitte |please )?((kannst|könntest|würdest) du (mir )?(das|es)( mir)?( bitte)?( noch einmal| nochmal| genauer| einfacher| anders| kurz| schritt für schritt| anhand eines beispiels| an einem beispiel)? (erklären|zeigen|vormachen|beschreiben|zusammenfassen|verdeutlichen)|(kannst|könntest|würdest) du mir (dafür|dazu) (ein|noch ein|ein konkretes|ein anderes) beispiel (geben|zeigen|nennen)|(hast du|gibt es) (dazu|dafür) (noch )?(einen tipp|einen trick|eine alternative|ein beispiel|eine einfachere möglichkeit)|wie (kann|könnte|soll) ich (das|es)( selbst| am besten| einfach| schnell)? (testen|prüfen|überprüfen|vereinfachen|wiederholen|verbessern|vermeiden|erkennen|umsetzen)|wie lässt sich (das|es)( am besten| einfach)? (testen|prüfen|überprüfen|verbessern|vereinfachen|vermeiden)|(was|worauf) (muss|müsste|soll|sollte|kann) ich (dabei|dazu)( noch| besonders)? (beachten|achten|wissen)|wie oft (soll|sollte|kann|muss) ich (das|es) (machen|wiederholen|üben|prüfen)|was (wäre|ist) (dabei|daran) (besonders |am meisten )?(wichtig|schwierig|problematisch)|wie viel (zeit|aufwand|arbeit) (steckt dahinter|brauche ich dafür|kostet das)|(würde|könnte) das( auch)? (alleine|schneller|einfacher|anders|ohne hilfe) (gehen|klappen|funktionieren)|(can|could|would) you (please )?(explain|show|summarize|simplify|clarify|repeat|demonstrate) (that|this|it)( to me)?( again| more simply| in detail| step by step| with an example| in simpler terms| another way)?|(can|could|would) you (give|show) me (an|another|a simple|a concrete|a practical) example (of|for) (that|this|it)|(can|could|would) you break (that|this|it) down( for me| into steps)?|how (can|could|should|do|would) i (check|verify|test|improve|simplify|avoid|repeat|fix|prevent|change|shorten) (this|that|it)( myself| safely| a little| quickly| on my own)?|how (often|long) (would|does|should|will) (it|this|that)( normally| usually| roughly)? (take|last|need repeating)|(is there|do you have) (a trick|an alternative|a shortcut|a simpler way|an example|another option) (to|for|of) (that|this|it)|what (makes|would make) (this|that|it)( so| more)? (hard|difficult|easier|better|different)|(is|would) (this|that|it) (worth the effort|hard to do on my own|possible without help|easy to repeat)|(can|could|should) i (do|try|repeat|test) (that|it|this) (another way|on my own|again|differently|myself)|what (if|happens if) i (leave|left|skip|skipped) (that|it|this)( out)?)( bitte| genau| please)?$")
    private enum Link { case none, previous, specific, cue(String) }
    private static func link(_ text: String) -> Link {
        guard text.utf8.count <= 112 else { return .none }
        var q = text.lowercased().precomposedStringWithCanonicalMapping
            .split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        while let last = q.last, ".!?".contains(last) { q.removeLast() }
        if specific.firstMatch(in: q, range: NSRange(q.startIndex..., in: q)) != nil { return .specific }
        for prefix in ["und ", "and ", "also ", "so ", "bitte ", "please "] where q.hasPrefix(prefix) {
            let tail = String(q.dropFirst(prefix.count))
            if followUps.contains(tail) { return .previous }
        }
        for suffix in [" ungefähr", " genau", " eigentlich", " normalerweise", " in etwa", " roughly", " exactly", " usually", " please"] where q.hasSuffix(suffix) {
            if followUps.contains(String(q.dropLast(suffix.count))) { return .previous }
        }
        if continuation.firstMatch(in: q, range: NSRange(q.startIndex..., in: q)) != nil || followUps.contains(q) { return .previous }
        for prefix in ["und die ", "und der ", "und das ", "und ", "was ist mit ", "and the ", "and ", "what about the ", "what about "] where q.hasPrefix(prefix) {
            let word = String(q.dropFirst(prefix.count))
            if word.count >= 3 && word.allSatisfy({ $0.isLetter }) { return .cue(word) }
        }
        return .none
    }

    // A single word is only evidence inside an established dialogue.
    private static let words: [String: Substring] = Dictionary(uniqueKeysWithValues:
        GodaiEmbeddingWeights.data.split(separator: "\n").map { line in
            let pair = line.split(separator: " ", maxSplits: 1)
            return (String(pair[0]), pair[1])
        })
    private static func contextWord(_ word: String) -> [Double]? {
        guard let row = words[word] else { return nil }
        let v = row.split(separator: " ").compactMap { Double($0) }
        let norm = similarity(v, v).squareRoot()
        guard v.count == GodaiLocalEmbedding.dimensions, norm > 0 else { return nil }
        return v.map { $0 / norm }
    }

    private static func similarity(_ a: [Double], _ b: [Double]) -> Double {
        zip(a,b).reduce(0.0) { $0 + $1.0 * $1.1 }
    }

    public func begin(_ text: String, language: GodaiClarifier.Language) -> Result {
        lock.lock(); defer { lock.unlock() }
        pending = nil
        let link = Self.link(text)
        let before = topics.current
        let step: GodaiTopics.Step
        let evidence = Self.resolve(text)
        if case .specific = link {
            step = topics.begin(text, language: language)
        } else if evidence.conflict {
            step = topics.begin(text, language: language)
            if case .dialogue(.ready(let work)) = step, case .standard = work.turn.decision {
                if let topic = topics.current { frames[topic.lowercased()] = nil }
                _ = topics.cancel(work)
                return .needsContext(.ambiguous)
            }
        } else if let vector = evidence.vector {
            selectForRepeatedEnding(text, vector, language)
            step = topics.beginSemantic(text, language: language, space: GodaiLocalEmbedding.space, vector: vector)
        } else {
            step = topics.beginSemantic(text, language: language)
        }
        return wrap(step, before == topics.current ? link : .none)
    }

    public func reply(_ prompt: GodaiClarifier.Prompt, answer: String) -> Result {
        lock.lock(); defer { lock.unlock() }
        return wrap(topics.reply(prompt, answer: answer), .none)
    }

    private func wrap(_ step: GodaiTopics.Step, _ link: Link) -> Result {
        guard case .dialogue(.ready(let work)) = step, let topic = topics.current else {
            switch step {
            case .dialogue(.terminal), .dialogue(.ask), .reference:
                if let name = topics.current { frames[name.lowercased()] = nil }
            default: break
            }
            return .step(step)
        }
        let key = topic.lowercased()
        let previous = frames.removeValue(forKey: key)
        var ref = work.turn.reference
        var vector: [Double]?
        var depth = 0
        if case .standard(let original) = work.turn.decision {
            vector = Self.encode(original)
            if let v = vector, let profile = profiles[key], Self.similarity(v,profile) < 0.80 {
                vector = nil
            }
            func missing(_ reason: Reason) -> Result {
                _ = topics.cancel(work)
                return .needsContext(reason)
            }
            switch link {
            case .none: break
            default:
                guard let previous else { return missing(.missing) }
                if previous.depth >= 4 { return missing(.limit) }
                if previous.depth >= 2 {
                    guard let profile = profiles[key], Self.similarity(previous.vector,profile) >= 0.80
                        else { return missing(.limit) }
                    if case .previous = link { return missing(.limit) }
                }
                vector = previous.vector
                if case .cue(let word) = link {
                    guard let cue = Self.contextWord(word),
                          Self.similarity(cue, previous.vector) >= 0.80 else { return missing(.mismatch) }
                    let mixed = zip(previous.vector, cue).map { $0 * 3 + $1 }
                    let norm = Self.similarity(mixed, mixed).squareRoot()
                    let candidate = mixed.map { $0 / norm }
                    if let profile = profiles[key], Self.similarity(candidate,profile) < 0.80 {
                        return missing(.mismatch)
                    }
                    vector = candidate
                }
                ref = previous.reference
                depth = previous.depth + 1
            }
        }
        let item = Request(work, topic, ref, vector, depth)
        pending = item
        return .ready(item)
    }

    public func finish(_ item: Request, answer: String? = nil) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard pending === item else { return false }
        pending = nil
        guard topics.finish(item.work, answer: answer) else { return false }
        if let answer, let vector = item.vector {
            let ref = GodaiContext.Reference(text: answer, source: "", revision: "")
            frames[item.topic.lowercased()] = Frame(reference: ref, vector: vector, depth: item.depth)
        }
        return true
    }
    public func cancel(_ item: Request) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard pending === item else { return false }
        pending = nil
        return topics.cancel(item.work)
    }
    public func forget(_ name: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard topics.forget(name) else { return false }
        let key = name.lowercased()
        frames[key] = nil
        profiles[key] = nil
        if pending?.topic.lowercased() == key { pending = nil }
        return true
    }
    private func reset() { pending = nil; frames.removeAll(); profiles.removeAll() }
    public func clear() { lock.lock(); defer { lock.unlock() }; reset(); topics.clear() }
    public func close() { lock.lock(); defer { lock.unlock() }; reset(); topics.close() }
}
