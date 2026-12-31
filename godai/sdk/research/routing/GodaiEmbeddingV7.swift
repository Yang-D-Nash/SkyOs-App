import Foundation

/// One private conversation. V7 uses the unchanged V5 vector space.
public final class GodaiEmbeddingV7: @unchecked Sendable {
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
    public enum Result: Sendable {
        case ready(Request), step(GodaiTopics.Step), needsContext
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
    private struct Domain {
        let vector: [Double]
        let strong, weak: Set<String>
    }
    private static let domains: [Domain] = """
Garten Pflanzen|compost gardening garten gießwasser gärtnern pflanzen pflanzenerde repotting seedlings stauden sämlinge umtopfen|blätter erde feucht frost pot roots schattig shade shallow soil topf watering wilted wurzeln
Zug Bahnhof|bahnhof bahnsteig gleiswechsel hauptbahnhof railcard railway regionalbahn zug zugfahrt|cancelled carriage departure einstieg gleis replacement reservation seat service sitzplatz station steige ticket train umsteigen verspätung
Studium Prüfung|coursework exams klausur lectures lernstoff prüfung prüfungen semester studying vorlesung|blackout exam grades lecture lernen notes practice professor recall review stoff
Klavier Musik|akkorde chords klavier metronome music musik oktaven piano tonleiter trill|finger handgelenk keys melody pedal play scales spielen tasten tempo wrist
Figuren Dialoge|dialoge dialogue drehbuch drehbuchautor screenplay scriptwriting subtext|angst antagonist character handlung hauptfigur motive plot protagonist reveal satz scene villain
Objektiv Blende|aperture brennweite camera exposures kamera lens objektiv schärfentiefe|blende distortion edge faces focus frame hintergrund schärfe stretched unscharf zoom
Film schneiden|cutaway filmschnitt schnittprogramm timeline videospuren überblendung|clips cut editing film footage pacing reaction schneide schnitte shot transition trim
Teig kneten|backen bread brot dough hefeteig proofing teig yeast|aufgehen backofen bake cracking crust flour fällt hefe kruste oven rise
Teleskop Planeten|astronomy mond planeten saturn sternbilder telescope teleskop|flackert horizon kreist moon orbit planet punkt red rings stars sterne
Fahrrad Kette|bicycle bike cycling derailleur fahrrad fahrradkette ritzel schaltung|berg brakes chain gang kette pedal rear saddle springt treten uphill wheel
Wellen Gezeiten|ebbe flut gezeiten meer ocean sandbank sandstreifen seashore tides|beach currents pier shore strand tide underwater verschwindet vollmond waves wellen
Keramik Vase|ceramic clay glasiere glasieren keramik kiln pottery töpfern töpferscheibe|bowl firing glaze potter rand reißt rim ton trocknen vase wheel wobbling
Mikrofon Aufnahme|audio brummen microphone mikrofon nachhall sprachaufnahme tonspur|hear hiss höre leisen noise passagen pop recording sound störgeräusche voice whispers
Scheinwerfer Lampe|ausleuchtung backlight lighting scheinwerfer softbox|cheek darker diffuse gesicht hart licht light nase schatten set shadow
Regen Wetter|forecast gewitter luftdruck regen thunderstorm weather wetter wetterbericht|clouds frost nass overnight rain storm sturm wind wolken
Stoff Nadel|jeansstoff nadel nähen nähmaschine saum sew sewing stitches|fabric faden hem naht needle stich stitch stoff thread underneath
Regie Inszenierung|darsteller directing director inszenieren regie rehearsal|actors bewegen natürlicher performance quieter scene schauspieler stage szene take
Rolle besetzen|audition auditions besetze callback casting nebenrolle vorsprechen|actor auswahl cast einladen lead role rolle runde tape twins
Drehort Motivsuche|drehgenehmigung drehort drehorte locations motivsuche scouting|aufnahmen building crew erlaubt factory filming genehmigung inside owner schwimmbad scout verlassenen
Drehplan Drehtag|callsheet disposition drehplan drehtag scheduling|day einstellungen mittagspause schaffen schedule shooting szenen take tonight wrap
Kostüm Garderobe|costume costumes garderobe kostüm kostüme wardrobe|continuity hauptfigur hero jacket kleidung mantel outfit schmutzig spare szene
Animation Bewegung|animate animation animieren inbetweens keyframe keyframes|ball bewegung bouncing cycle frames hüpfende jump landen steif walk
Effekte Simulation|compositing effekte greenscreen trackingpunkte vfx|debris effects erase grüne haaren leuchten post rauch simulate simulation simuliere wires
Verleih Kino|cinemas distributors filmverleih kinostart programmkinos theatrical verleih|book bringen distribution feature film kino premiere release streifen theaters
Quellcode Programmierung|coding compiler debug debugger ide programmierung quellcode|argument code crash funktion leeren liste loop program schleife stürzt
Schrift Farbpalette|farbpalette fonts layout schrift typografie typography whitespace überschrift|brand design farbe font lesbar logo plakat poster spacing
Kochen Zutaten|cook cooking kochen kürbissuppe lentils onions soße zutaten|ingredients pan pfanne retten sauce servieren soup sticking suppe versalzene
Laufen Kondition|kondition lauftraining marathon runners strides|faster finish kilometer langsamer laufen letzten pace race run running
Wandern Berge|gipfelkreuz hiking summit trails wanderung wanderwege|aufstieg berge boots climb gipfel hütte ridge rocky trail
Sprache Grammatik|grammar grammatik nebensatz spanish tenses vokabeln|conversation language past perfect perfekt satz sprache tense verb
Holz Werkbank|holzbrett lumber sawdust sperrholz werkbank woodworking|boards brett gesägten grain holz oak plane sand splitter staining sägen
Schach Schachbrett|checkmate chess knight rochieren rooks schach schachgebot schachzüge schachzügen|board brett figuren fork king könig pawn queen springer
""".split(separator: "\n").map { line in
        let fields = line.components(separatedBy: "|")
        return Domain(vector: GodaiLocalEmbedding.encode(fields[0])!,
                      strong: Set(fields[1].components(separatedBy: " ")),
                      weak: Set(fields[2].components(separatedBy: " ")))
    }

    /// Keep the V5 space. Only complete single questions receive additional evidence.
    public static func encode(_ text: String) -> [Double]? {
        guard text.utf8.count <= 384, !text.utf8.contains(0) else { return nil }
        let line = text.lowercased().precomposedStringWithCanonicalMapping
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard line.last == "?", !line.dropLast().contains("?"),
              !line.contains(where: { "#„“\"".contains($0) }) else {
            return GodaiLocalEmbedding.encode(text)
        }
        let words = Set(line.split { !$0.isLetter }.map(String.init))
        guard words.isDisjoint(with: excluded) else { return nil }
        guard words.count >= 4 else { return GodaiLocalEmbedding.encode(text) }
        var best = 0, second = 0
        var winner: [Double]?
        for domain in domains {
            let score = 3 * words.intersection(domain.strong).count + words.intersection(domain.weak).count
            if score > best {
                second = best
                best = score
                winner = domain.vector
            } else { second = max(second, score) }
        }
        if second >= 3 { return nil }
        if best >= 3 && best - second >= 2 { return winner }
        return GodaiLocalEmbedding.encode(text)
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
    private enum Link { case none, previous, cue(String) }
    private static func link(_ text: String) -> Link {
        guard text.utf8.count <= 112 else { return .none }
        var q = text.lowercased().precomposedStringWithCanonicalMapping
            .split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        if let last = q.last, ".!?".contains(last) { q.removeLast() }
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
        if let vector = Self.encode(text) {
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
            func missing() -> Result {
                _ = topics.cancel(work)
                return .needsContext
            }
            switch link {
            case .none: break
            default:
                guard let previous, previous.depth < 2 else { return missing() }
                vector = previous.vector
                if case .cue(let word) = link {
                    guard let cue = Self.contextWord(word),
                          Self.similarity(cue, previous.vector) >= 0.80 else { return missing() }
                    let mixed = zip(previous.vector, cue).map { $0 * 3 + $1 }
                    let norm = Self.similarity(mixed, mixed).squareRoot()
                    vector = mixed.map { $0 / norm }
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
