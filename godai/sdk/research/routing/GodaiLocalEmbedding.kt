package de.skydown.godai.sdk.routing

/** Small supervised word encoder for private topic routing. No runtime model loading. */
object GodaiLocalEmbedding {
    const val space = "godai-de-en-topic24-v5"
    const val dimensions = 24
    private val table = GodaiEmbeddingWeights.data.lineSequence().filter { it.isNotEmpty() }.associate { row ->
        val fields = row.split(' ')
        val vector = fields.drop(1).map { it.toInt() }
        require(vector.size == dimensions)
        fields.first() to vector
    }
    private val separator = Regex("""[^\p{L}\p{N}]+""")

    // Each four-character subword indexes learned word embeddings.
    private fun grams(word: String) = ("^" + word + "$").windowed(4).toSet()
    private val index by lazy {
        val result = mutableMapOf<String, MutableList<String>>()
        for (word in table.keys) if (word.length >= 5)
            for (gram in grams(word)) result.getOrPut(gram) { mutableListOf() }.add(word)
        result
    }
    private val endings = listOf("innen","ern","est","ing","en","er","es","ed","em","e","s","n")
    private val ambiguous = setOf("find","catch","cut","background","verschieben","film","kamera","sky","shot","scene","figur","kleid","stoff","shoot","lead","check","bahn","vegetables","photography","shooting")
    private val unrelated = setOf("refund","return","receipt","umtausch","reklamieren","zurückgeben","versand")

    private fun feature(token: String): Pair<String, List<Int>>? {
        table[token]?.let { return token to it }
        if (token.length !in 5..40) return null
        for (suffix in endings) if (token.endsWith(suffix)) {
            val stem = token.removeSuffix(suffix)
            if (stem.length >= 4) table[stem]?.let { return stem to it }
        }
        val parts = grams(token)
        val overlap = mutableMapOf<String, Int>()
        for (gram in parts) for (word in index[gram].orEmpty()) overlap[word] = (overlap[word] ?: 0) + 1
        // Compose a subword vector from close lexical neighbours, weighted by shared grams.
        val sum = IntArray(dimensions)
        var total = 0
        var best = ""
        var highest = 0
        for ((word, count) in overlap) {
            if (count < 3 || 200 * count < 62 * (parts.size + grams(word).size)) continue
            val row = table.getValue(word)
            if (count > highest || (count == highest && word < best)) { highest = count; best = word }
            for (j in row.indices) sum[j] += count * row[j]
            total += count
        }
        if (total == 0) return null
        return best to sum.map { it / total }
    }

    private fun coherent(a: List<Int>, b: List<Int>) =
        2 * a.indices.sumOf { a[it] * b[it] } >= 127 * 127

    // Generated from indirect-checks/contexts.txt. Strong and supporting cues are separate.
    private class Context(val vector: List<Double>, val strong: Set<String>, val weak: Set<String>)
    private val outside = setOf("exchange","donate","refund","tauschen","umtauschen","reklamation","spenden","lost","verlorenen","lostproperty")
    private val contexts by lazy {
        """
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
""".lineSequence().filter { it.isNotEmpty() }.map { line ->
            val fields = line.split('|')
            val seeds = fields[1].split(' ').map { table.getValue(it) }
            val sum = seeds[0].zip(seeds[1]) { a,b -> (a+b).toDouble() }
            val norm = kotlin.math.sqrt(sum.sumOf { it * it })
            Context(sum.map { it / norm }, fields[2].split(' ').toSet(),
                (fields[3] + " " + fields[4]).split(' ').toSet())
        }.toList()
    }

    private fun infer(words: Set<String>, text: String): List<Double>? {
        if (words.count { it.isNotEmpty() } < 4 || !text.trimEnd().endsWith("?") ||
            words.any { it in setOf("oder","or","versus") }) return null
        var best = 0
        var second = 0
        var vector: List<Double>? = null
        for (context in contexts) {
            val strong = words.intersect(context.strong)
            val weak = words.intersect(context.weak) - strong
            val score = strong.size * 4 + weak.size * 2
            if (score > best) {
                second = best
                best = score
                vector = context.vector
            } else second = maxOf(second, score)
        }
        if (best < 6 || second >= 4 || best - second < 2) return null
        return vector
    }

    // Topic indices follow the fixed corpus order. Index 32 is the rejection class.
    private val contributions by lazy {
        GodaiQuestionWeights.data.lineSequence().filter { it.isNotEmpty() }.associate { line ->
            val fields = line.split(' ')
            fields.first() to fields.drop(1).map {
                val pair = it.split(':')
                pair[0].toInt() to pair[1].toInt()
            }
        }
    }

    private fun classify(text: String): List<Double>? {
        val line = java.text.Normalizer.normalize(text.trim().lowercase(), java.text.Normalizer.Form.NFC)
        if (!line.endsWith("?") || '?' in line.dropLast(1) || line.any { it in "#\u0000\"„“" }) return null
        val words = line.split(Regex("""[^\p{L}]+""")).filter { it.isNotEmpty() }.toSet()
        if (words.size < 4 || words.any { it in outside || it in unrelated || it in listOf("oder","or","versus") })
            return null
        val keys = words.toMutableSet()
        for (word in words) if (word.length >= 6) {
            for (part in word.windowed(5)) keys.add("~"+part)
        }
        val scores = IntArray(33)
        for (key in keys) {
            for ((topic, value) in contributions[key].orEmpty()) scores[topic] += value
        }
        val best = scores.indices.maxBy { scores[it] }
        val second = scores.indices.filter { it != best }.maxOf { scores[it] }
        if (best >= contexts.size || scores[best] < 125 || second >= 105 ||
            scores[best] - second < 85 || scores[32] >= 60) return null
        return contexts[best].vector
    }

    fun encode(text: String): List<Double>? {
        if (text.length > 384 || text.encodeToByteArray().size > 384 || '\u0000' in text) return null
        return baseVector(text) ?: classify(text)
    }

    private fun baseVector(text: String): List<Double>? {
        if (text.length > 384 || text.encodeToByteArray().size > 384 || '\u0000' in text) return null
        val normalized = java.text.Normalizer.normalize(text.lowercase(), java.text.Normalizer.Form.NFC)
        val words = normalized.split(separator).toSortedSet()
        if (words.any { it in unrelated || it in outside }) return null
        val features = mutableMapOf<String, List<Int>>()
        for (word in words) {
            val (key, row) = feature(word) ?: continue
            if (key !in features || key == word) features[key] = row
        }
        val rows = features.filter { (key,row) ->
            (key in words && key !in ambiguous) || features.any { it.key != key && coherent(row, it.value) }
        }.values.toList()
        if (rows.size < 2)
            return infer(words, text)
        val sum = DoubleArray(dimensions)
        for ((i, row) in rows.withIndex()) {
            for (k in 0..i) if (!coherent(row, rows[k])) return null
            for (j in row.indices) sum[j] += row[j].toDouble()
        }
        val norm = kotlin.math.sqrt(sum.sumOf { it * it })
        return sum.map { it / norm }
    }
}

fun GodaiTopics.setEmbeddedProfile(name: String, description: String, concepts: List<List<String>> = emptyList()): Boolean {
    val vector = GodaiLocalEmbedding.encode(description) ?: return false
    return setProfile(name, concepts, GodaiLocalEmbedding.space, vector)
}

fun GodaiTopics.beginEmbedded(text: String, language: GodaiClarifier.Language): GodaiTopics.Step {
    val vector = GodaiLocalEmbedding.encode(text) ?: return beginSemantic(text, language)
    return beginSemantic(text, language, GodaiLocalEmbedding.space, vector)
}
