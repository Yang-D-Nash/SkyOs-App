import Foundation

/// Small supervised word encoder for private topic routing. No runtime model loading.
public enum GodaiLocalEmbedding {
    public static let space = "godai-de-en-topic24-v5"
    public static let dimensions = 24
    private static let table: [String: [Int]] = {
        var result: [String: [Int]] = [:]
        for row in GodaiEmbeddingWeights.data.split(separator: "\n") {
            let fields = row.split(separator: " ")
            let vector = fields.dropFirst().compactMap { Int($0) }
            precondition(vector.count == dimensions)
            result[String(fields[0])] = vector
        }
        return result
    }()

    // Each four-character subword indexes learned word embeddings.
    private static func grams(_ word: String) -> Set<String> {
        let letters = Array("^" + word + "$")
        guard letters.count >= 4 else { return [] }
        return Set((0...(letters.count - 4)).map { String(letters[$0...($0+3)]) })
    }

    private static let index: [String: [String]] = {
        var index: [String: [String]] = [:]
        for word in table.keys where word.count >= 5 {
            for gram in grams(word) { index[gram, default: []].append(word) }
        }
        return index
    }()

    private static let endings = ["innen","ern","est","ing","en","er","es","ed","em","e","s","n"]
    private static let ambiguous: Set<String> = ["find","catch","cut","background","verschieben","film","kamera","sky","shot","scene","figur","kleid","stoff","shoot","lead","check","bahn","vegetables","photography","shooting"]
    private static let unrelated: Set<String> = ["refund","return","receipt","umtausch","reklamieren","zurückgeben","versand"]

    private static func feature(_ token: String) -> (String, [Int])? {
        if let row = table[token] { return (token, row) }
        guard (5...40).contains(token.count) else { return nil }
        for suffix in endings where token.hasSuffix(suffix) {
            let stem = String(token.dropLast(suffix.count))
            if stem.count >= 4, let row = table[stem] { return (stem, row) }
        }
        let parts = grams(token)
        var overlap: [String: Int] = [:]
        for gram in parts {
            for word in index[gram] ?? [] { overlap[word, default: 0] += 1 }
        }
        // Compose a subword vector from close lexical neighbours, weighted by shared grams.
        var sum = Array(repeating: 0, count: dimensions)
        var total = 0
        var best = ""
        var highest = 0
        for (word, count) in overlap where count >= 3 && 200 * count >= 62 * (parts.count + grams(word).count) {
            guard let row = table[word] else { continue }
            if count > highest || (count == highest && word < best) { highest = count; best = word }
            for j in row.indices { sum[j] += count * row[j] }
            total += count
        }
        guard total > 0 else { return nil }
        return (best, sum.map { $0 / total })
    }

    private static func coherent(_ a: [Int], _ b: [Int]) -> Bool {
        2 * zip(a,b).reduce(0) { $0 + $1.0 * $1.1 } >= 127 * 127
    }

    // Generated from indirect-checks/contexts.txt. Strong and supporting cues are separate.
    private struct Context {
        let vector: [Double]
        let strong, weak: Set<String>
    }
    private static let outside: Set<String> = ["exchange","donate","refund","tauschen","umtauschen","reklamation","spenden","lost","verlorenen","lostproperty"]
    private static let contexts: [Context] = """
garden|garten blumen|zimmerpflanze blumentopf blumenerde orchidee kakteen balkonkasten düngen umtopfen keimlinge pflanzkübel wurzelfäule houseplant seedlings orchid compost fertilizer repot gardening|wachsen welken gelb braun schlaff trocken nass wurzeln boden blatt löcher pflege ableger topf triebe samen schädlinge blüht|grow wilt yellow brown droop dry wet spots root pot leaf bugs pests leaves sprout drainage bloom bigger
rail|bahn bahnhof|zugticket bahnsteig schaffner schienenersatzverkehr gleiswechsel zugbindung zugfahrt umsteigezeit fahrkarte bahncard ruheabteil railway intercity railcard locomotive carriage platform|verpassen verspätet verpasse einsteigen aussteigen reserviert sitzplatz wagen erster letzter abfahren abteil ausfall ersatz verpasse schalter|miss boarding board catch reserved delayed cancelled passenger seat last departure arrive next waiting conductor luggage
study|lernen studium|lernkarten prüfungsangst prüfungsstoff klausur schularbeit auswendig lernen gedächtnis lernpause lernstoff flashcards revision finals homework midterms memorise cramming|behalten merken einprägen vergessen behalten pauken konzentration konzentrieren konzentriert kopf hängen wissen blackout abfragen lernen|retain forget recall memory remember revising prepare blank focus notes material concentrate distracted test memorize
music|melodie klavier|ohrwurm tonfolge gesang refrain liedtext notenblatt komponieren lied akkordfolge strophe song chorus tune melody lyrics chords humming|ohr mitsingen harmonisch falsch töne moll dur traurig eingängig klang stimmen rhythmisch begleiten singen hört|hum stuck catchy sing tune sad upbeat sound pitch notes key ear upbeat remember catchy
script|drehbuch handlung|antagonist protagonist schurke hauptfigur spannungsbogen rückblende handlungsstrang drehbuchautor villain backstory protagonist storyline plot storytelling narrator|ende überraschung wendung helden held ziel konflikt spannend glaubhaft glaubwürdig verrat rivalen geschichte aufbauen enthüllen erzähle charaktere zuschauer spannung|villain rival hero motivation believe believable twist reveal discovery ending tension surprise audience characters protagonist motive conflict
camera|kamera objektiv|objektiv nachtfoto bildrauschen unscharf verwackelt verschwommen fokussieren scharfstellen spiegelreflex schnappschuss überbelichtet autofocus blurry grainy lens aperture shutter underexposed photos|bild bilder motiv verwischt bewegung bewegt schnell dunkel scharf körnig hintergrund hell fotografieren schärfe nacht rauscht foto|photo picture dark blur sharp motion moving subject distant background fuzzy grain noisy night bright focus
edit|schnitt timeline|schnittprogramm schnittkante überblendung zeitleiste zusammenschneiden zusammenfügen trimmen herausschneiden videoschnitt splice jumpcut timeline cutaway roughcut transitions|pause lücke sprunghaft übergang kleben sekunden kürzer kürzen länger anfang ende material ruckelt nahtlos entfernen ausschnitt|gap seconds beginning shorten jump smooth seamless trim remove clip join cut clips between opening visible footage
baking|brot mehl|sauerteig brotkruste hefeteig kuchen teig backpulver backofen brot backen gebäck brötchen dough bread loaf yeast crust cake cookies oven pastry sourdough|innen mitte zusammen fällt hart klebrig kruste weich feucht aufgeht aufgehen luftig trocken fluffig flach aufgehen locker|rise rising dense hard sticky center inside middle crusty fluffy flat soft soggy burnt collapse raw moisture
space|sterne planeten|sternbild sternschnuppe himmelskörper nachthimmel planet teleskop sternwarte milchstraße gravitation mondfinsternis asteroid galaxy orbit planets stargazing moon telescope gravitational|himmel leuchten nachts funkeln ferne weltall streifen sehen hell himmel sterne kreisen anziehungskraft planeten erde|shine glow night sky light distant bright streaks shooting stars body pull escape earth gravity sun rocky
cycling|fahrrad sattel|hinterrad vorderrad fahrradreifen radfahren fahrradlenker gangschaltung reifenpanne sattel pedal ritzel fahrrad bike bicycle saddle derailleur pedals handlebars puncture cycling|treten klappert knackt locker springen springt kette reifen rad bremsen quietscht luft pumpe gang platt|riding ride wheel chain gears slips brakes tire flat pedal wobble noisy pressure squeeze squeak uphill
ocean|meer gezeiten|ebbe sandbank meerwasser küstenlinie meeresspiegel watt brandung flut tides tidal seawater coastline seashore shoreline ocean|strand zweimal steigt zieht zurück verschwindet salzig wasser abläuft trocken tag muscheln küste unterschied tief|beach disappear salty shore tide rises retreats recedes low high day water wet sand salty waves
ceramics|keramik glasur|töpferscheibe töpfern töpferei keramik brennofen porzellan glasur tonerde töpfer clay kiln glaze pottery potter ceramic porcelain|tasse schale risse reißt henkel trocknen brennen gerissen rand drehscheibe klebt form wand dünn|mug bowl handle cracks crack drying clay wheel sides glaze collapse spinning shape thin rim fired firing
sound|mikrofon rauschen|brummen hall nachhall mikrofon tonspur blechern rauschen mikro kopfhörer störgeräusche knistern headphones hiss reverb microphone crackle muffled distortion buzzing|stimme ton klingt höre leise knackt rauscht laut aufnahme hintergrund worte sprechen echo aufnehmen hören pfeifen|hear sound faint spoken lines noise volume loud voice quiet speech recording background echo sounds clipping
light|licht lampe|schattenwurf ausleuchten beleuchtung diffusor reflektor scheinwerfer gegenlicht lichtquelle lichtsetzung softbox glare reflector illumination backlight brightness lighting shadows|gesicht dunkel schatten glanz stirn seite spiegelung heller hälfte licht weicher hart schatten hell reflexionen|face dark half side shadows bright reflection shine soft harsh highlights evenly skin shiny shadow soften
weather|regen wetter|regenschirm regnen regenjacke schirm wetterbericht wetter gewitter niederschlag schneefall hitzewelle umbrella forecast drizzle rainfall thunderstorm sunshine raincoat waterproof snow|morgen mitnehmen abend nass kalt sonnig wochenende draußen trocken regnet warm wolken scheinen|bring coat tomorrow clear sunny cold rain wet dry weekend outside tonight cloudy warm skies
sewing|stoff nadel|naht nähmaschine reißverschluss saum garn einnähen nähen nähte ausfransen nadel faden stitching seam threads fray zipper hem needle sewing fabric|nähen reißt hose waschen wellt löst auftrennen loch flicken fest rand elastisch knopf stoff|loose ends edge coming torn thread stop out sew tear stitch repair hole stitches
directing|regie probe|darsteller schauspielführung improvisieren regieanweisung inszenierung regisseur probe proben actorly rehearsal rehearsed director staging directing acting|gefühl glaubhaft natürlicher echt wirken spielen geste emotionen ausdruck ausdrucksstark überzeugend mimik spiel|feel delivery convincing emotion performance natural genuine stiff believable less react awkward gesture
casting|casting vorsprechen|casting bewerbung vorsprechen bewerber hauptrolle komparsen besetzung demoband besetzen headshot casting audition shortlist applicants auditions extras showreel|leute rolle engere auswahl einladen kinder geeignet schauspieler finden suchen talent bewerben kandidaten|find someone play role people apply invite part suitable looking child audition actor actors choose candidates
locations|drehort location|drehort drehgenehmigung drehplatz drehkulisse motivsuche außendreh drehorte besichtigung scouting warehouse filming location premises landlord|drehen dürfen innen privaten gebäude hof fabrik mieten platz erlaubnis zugang leer genehmigung wen|permission shoot building empty inside access available film property abandoned owner owns rent public
schedule|drehplan drehtag|drehtag drehplan drehbeginn drehschluss disposition tagesplan terminplanung zeitfenster callsheet scheduling deadlines calltime reschedule|früh set team erscheinen uhr dreh tage montag verschieben brauchen zeit treffen plan fertig|crew extra time arrive early afternoon days late plan start long hours production team shooting morning
costume|kostüm garderobe|garderobe anprobe kostüm kostüme perücke kostümbild outfit verkleiden costume wardrobe outfits clothing garments fitting|anziehen zieht tragen trägt figur wirkt älter schuhe akt kleid jacke fest passen|wear older worn coat dress actor clothes outfits villain appearance style match scene
animation|animation bewegung|animieren animation zeichentrick gezeichnete zeichentrickfigur einzelbilder bilderfolge schlüsselbilder animiert cartoon animate keyframes animated animator bouncing|bewegung schritt figur hüpfen weich federnden steif bewegt laufen natürlicher sprung glaubhaft gewicht|movement move ball bounce heavy slow fast down weight jump motion smooth walk cycle loop drawn top
vfx|effekte greenscreen|greenscreen retuschieren spezialeffekte bildmontage sicherheitsseil stuntman computergrafik rotoskopie compositing cgi greenscreen keying rotoscoping|kabel verschwinden entfernen himmel hintergrund bild effekt ersetzen künstlich realistisch fliegen trick|wire remove erase object replace swap digital sunset skyline sky fake believable post realistic effects
distribution|verleih kino|kino leinwand filmstart kinostart vertrieb filmvertrieb verleih filmpremiere festival streaming screenings distributor theatrical premiere licensing|internationales publikum bringen zeigen streifen film fertigen ausland veröffentlichen zuschauer verkaufen|movie shown sell release overseas abroad audience rights cinemas theaters finished screen buyers festivals
software|software code|programmierfehler compiler programm absturz app abstürzen quellcode anwendung bug programmieren code debugging crash startup software runtime compile programmer|start öffne öffnen fehler speichern hängt reagiert stürzt fenster aktualisierung schließt|click save freeze error crashes opening running launch program fails fails stuck loading memory
design|layout design|startseite benutzeroberfläche benutzerfreundlich schaltfläche menü navigation schriftgröße lesbar bedienung homepage website webpage usability interface responsive typography|übersichtlich leichter erkennen finden lesen klein bildschirm handy knopf seite besucher links sehen|visitors spot action glance mobile button find page easier navigate screen readable small click layout
cooking|kochen rezept|suppe eintopf nudeln zwiebeln zutaten abendessen kochen versalzen pfanne rezept sauce soup dinner lunch pasta leftovers cooking recipe ingredients|salz salzig zuviel retten würzen lecker reste schmeckt mild scharf geschmack essen zubereiten ausgleichen|salt taste salty too fix leftover meal make quick eat spicy reduce vegetables seasoning
running|laufen marathon|laufen joggen puste laufschuhe ausdauer marathon jogger lauftraining läufer jogging running stamina jog runner marathon sneakers|anfangen metern atem kilometer außer pause training wieder durchhalten kondition schnell länger anfänger|run break back start return distance miles endurance train pace breath tired longer race beginner
hiking|berge wandern|wandern wanderung rucksack bergtour gipfel alpen wanderweg höhenmeter hütte wanderschuhe backpack hiking summit trail trek mountains trekking|berg schlafen übernachten steil weg bergen tal oben anstieg tour aussicht aufstieg|steep boots overnight climb hill stay valley top climb mountain trail reach path route
languages|sprache grammatik|wortstellung aussprache mehrzahl satzende grammatik übersetzen konjugieren akzent fremdsprache plural pronunciation grammar vocabulary translation tense conjugate|wort klingt anders verb satz sprache bedeutung falsch endet unterschied verben einzahl|word mean difference past present singular ending change use verb phrase language say correct
woodwork|holz möbel|tischplatte holz sägen schleifpapier bohrer schrauben holzbrett schreinern werkbank wood woodworking timber saw drill wooden sandpaper carpenter|kratzer oberfläche tisch glatt stuhl wackelt abschleifen säge loch befestigen brett leim|chair legs rocking table smooth scratches glue fix repair planks stain holes board wobble
chess|schach könig|schach matt rochade schachmatt schachbrett springer bauern schachzug schachspiel chess rook pawn checkmate knight queen bishop castling|ziehen schlagen gewinnen gegnerischen gegner figur figuren könig bedroht zug feld springen|king legal jump pieces move opponent square win capture allowed own turn piece
""".split(separator: "\n").map { line in
        let fields = line.components(separatedBy: "|")
        let seeds = fields[1].components(separatedBy: " ").map { table[$0]! }
        let sum = zip(seeds[0], seeds[1]).map { Double($0 + $1) }
        let norm = sum.reduce(0.0) { $0 + $1 * $1 }.squareRoot()
        return Context(vector: sum.map { $0 / norm },
                       strong: Set(fields[2].components(separatedBy: " ")),
                       weak: Set((fields[3] + " " + fields[4]).components(separatedBy: " ")))
    }

    private static func infer(_ words: Set<String>, _ text: String) -> [Double]? {
        guard words.count >= 4, text.trimmingCharacters(in: .whitespacesAndNewlines).last == "?",
              words.isDisjoint(with: ["oder","or","versus"]) else { return nil }
        var best = 0, second = 0
        var vector: [Double]?
        for context in contexts {
            let strong = words.intersection(context.strong)
            let weak = words.intersection(context.weak).subtracting(strong)
            let score = strong.count * 4 + weak.count * 2
            if score > best {
                second = best
                best = score
                vector = context.vector
            } else { second = max(second, score) }
        }
        guard best >= 6, second < 4, best - second >= 2 else { return nil }
        return vector
    }

    // Topic indices follow the fixed corpus order. Index 32 is the rejection class.
    private static let contributions: [String: [(Int, Int)]] = {
        var result: [String: [(Int, Int)]] = [:]
        for line in GodaiQuestionWeights.data.split(separator: "\n") {
            let fields = line.split(separator: " ")
            result[String(fields[0])] = fields.dropFirst().map {
                let pair = $0.split(separator: ":")
                return (Int(pair[0])!, Int(pair[1])!)
            }
        }
        return result
    }()

    private static func classify(_ text: String) -> [Double]? {
        let line = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            .precomposedStringWithCanonicalMapping
        guard line.last == "?", !line.dropLast().contains("?"),
              line.range(of: #"[#\x00\"„“]"#, options: .regularExpression) == nil else { return nil }
        let words = Set(line.split { !$0.isLetter }.map(String.init))
        guard words.count >= 4, words.isDisjoint(with: outside),
              words.isDisjoint(with: unrelated), words.isDisjoint(with: ["oder","or","versus"]) else { return nil }
        var keys = words
        for word in words where word.count >= 6 {
            let letters = Array(word)
            for i in 0...(letters.count - 5) { keys.insert("~" + String(letters[i..<(i+5)])) }
        }
        var scores = Array(repeating: 0, count: 33)
        for key in keys {
            for (topic, value) in contributions[key] ?? [] { scores[topic] += value }
        }
        let best = scores.indices.max { scores[$0] < scores[$1] }!
        let second = scores.indices.filter { $0 != best }.map { scores[$0] }.max()!
        guard best < contexts.count, scores[best] >= 125, second < 105,
              scores[best] - second >= 85, scores[32] < 60 else { return nil }
        return contexts[best].vector
    }

    public static func encode(_ text: String) -> [Double]? {
        guard text.utf8.count <= 384, !text.utf8.contains(0) else { return nil }
        return baseVector(text) ?? classify(text)
    }

    private static func baseVector(_ text: String) -> [Double]? {
        guard text.utf8.count <= 384, !text.utf8.contains(0) else { return nil }
        let tokens = text.lowercased().precomposedStringWithCanonicalMapping.split { !$0.isLetter && !$0.isNumber }
        let words = Set(tokens.map(String.init))
        guard words.isDisjoint(with: unrelated.union(outside)) else { return nil }
        var features: [String: [Int]] = [:]
        for word in words.sorted() {
            if let (key, row) = feature(word), features[key] == nil || key == word { features[key] = row }
        }
        let rows = features.compactMap { key, row -> [Int]? in
            if words.contains(key) && !ambiguous.contains(key) { return row }
            return features.contains { $0.key != key && coherent(row, $0.value) } ? row : nil
        }
        if rows.count < 2 {
            return infer(words, text)
        }
        var sum = Array(repeating: 0.0, count: dimensions)
        for (i, row) in rows.enumerated() {
            guard coherent(row, row), rows.prefix(i).allSatisfy({ coherent(row, $0) }) else { return nil }
            for j in row.indices { sum[j] += Double(row[j]) }
        }
        let norm = sum.reduce(0.0) { $0 + $1 * $1 }.squareRoot()
        return sum.map { $0 / norm }
    }
}

public extension GodaiTopics {
    func setEmbeddedProfile(_ name: String, description: String, concepts: [[String]] = []) -> Bool {
        guard let vector = GodaiLocalEmbedding.encode(description) else { return false }
        return setProfile(name, concepts: concepts, space: GodaiLocalEmbedding.space, vector: vector)
    }

    func beginEmbedded(_ text: String, language: GodaiClarifier.Language) -> Step {
        guard let vector = GodaiLocalEmbedding.encode(text) else {
            return beginSemantic(text, language: language)
        }
        return beginSemantic(text, language: language, space: GodaiLocalEmbedding.space, vector: vector)
    }
}
