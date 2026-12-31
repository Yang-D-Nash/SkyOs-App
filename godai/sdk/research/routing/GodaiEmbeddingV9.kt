package de.skydown.godai.sdk.routing

import de.skydown.godai.sdk.routing.GodaiDialogue.Step as Dialogue
import de.skydown.godai.sdk.routing.GodaiTopics.Step

/** One private conversation. V9 uses the unchanged V5 vector space. */
class GodaiEmbeddingV9 {
    class Request internal constructor(val work: GodaiDialogue.Work, val topic: String,
                                       val reference: GodaiContext.Reference?, values: List<Double>?,
                                       val depth: Int) {
        val vector: List<Double>? = values?.let { java.util.Collections.unmodifiableList(it.toList()) }
    }
    enum class Reason(private val de: String, private val en: String) {
        MISSING("Worauf bezieht sich deine Frage?", "What are you referring to?"),
        AMBIGUOUS("Welches Thema möchtest du zuerst besprechen?", "Which topic would you like to discuss first?"),
        MISMATCH("Wie hängt das mit dem bisherigen Thema zusammen?", "How does that relate to the current topic?"),
        LIMIT("Kannst du dein Anliegen noch einmal mit dem Thema formulieren?", "Could you restate your question and include the topic?");
        fun prompt(language: GodaiClarifier.Language) = if (language == GodaiClarifier.Language.DE) de else en
    }
    sealed class Result {
        class Ready(val item: Request) : Result()
        class Routed(val step: Step) : Result()
        class NeedsContext(val reason: Reason) : Result()
    }
    private class Frame(val reference: GodaiContext.Reference, val vector: List<Double>, val depth: Int)
    private val topics = GodaiTopics()
    private val frames = mutableMapOf<String,Frame>()
    private val profiles = mutableMapOf<String,List<Double>>()
    private var pending: Request? = null
    val current get() = topics.current
    val names get() = topics.names

    @Synchronized fun setEmbeddedProfile(name: String, description: String): Boolean {
        val vector = GodaiLocalEmbedding.encode(description) ?: return false
        if (!topics.setProfile(name, space = GodaiLocalEmbedding.space, vector = vector)) return false
        val key = name.lowercase()
        profiles[key] = vector
        frames.remove(key)
        pending?.takeIf { it.topic.lowercase() == key }?.let {
            topics.cancel(it.work)
            pending = null
        }
        return true
    }

    private sealed class Link {
        object None : Link()
        object Previous : Link()
        object Specific : Link()
        class Cue(val word: String) : Link()
    }
    companion object {
        private val continuation = Regex("^(und |and |also |so |bitte |please )?((womit|wie|wo) (fange|beginne) ich (dabei|damit)( am besten)? an|(wie|wo) (soll|kann|könnte) ich (damit|dabei) (anfangen|beginnen|weitermachen)|was (käme|kommt|folgt|passiert) (im anschluss daran|danach|als nächstes)( damit)?|(wie|woran) (würde|könnte|kann) ich (das|es)( rechtzeitig| frühzeitig)? (erkennen|merken|vermeiden|prüfen)|was (kann|könnte|würde) (dabei|da|dann) (schiefgehen|passieren|helfen)|(kannst|könntest) du( mir)? (das|es)( bitte)?( an einem beispiel| genauer| nochmal| einfacher)? (zeigen|erklären|beschreiben)|(geht|ginge|klappt|funktioniert) das( auch)?( mit weniger aufwand| einfacher| schneller| anders| ohne hilfe)|(where|how) (would|should|could|can|do) i (begin|start|continue) with (that|it|this)|where (do|should|can|would) i go from (there|here)|(what|which step) (might|could|can|would) (go wrong|happen|come next) with (it|that|this)|how (would|could|can|do|should) i (spot|recognize|check|avoid|prevent|fix|change) (that|it|this)( in time| early| sooner)?|(could|can|would) you (walk me through|explain|show me|clarify) (that|it|this)( part| again| in detail| more simply)?|(could|can|would|should) i do (it|that|this)( with less effort| faster| differently| another way)( too)?)( genau| ungefähr| eigentlich| please| exactly| roughly)?$")
        private val excluded = "refund return receipt umtausch reklamieren zurückgeben versand exchange donate tauschen umtauschen reklamation spenden lost verlorenen lostproperty oder or versus erfunden invented".split(' ').toSet()
        private fun groups(raw: String) = raw.split(',').filter { it.isNotEmpty() }.map { it.split(' ').toSet() }
        private val otherSenses = groups("train puppy,train dog,train parrot,train model,train neural,zug luft,zug luftzug,zug zigarette,zug wind,zug gesicht,zug kamin,zug schornstein,zug luftstrom,casting metal,casting fishing,casting spell,casting spells,casting aluminum,casting bronze,casting iron,casting resin,chess metaphor,bread money,light traffic,wort bedeutet,word mean,wort bedeutung")
        private class Domain(val vector: List<Double>, val strong: Set<String>, val weak: Set<String>,
                             val pairs: List<Set<String>>)
        private val domains by lazy {
            """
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
""".trim().lines().map { line ->
                val f = line.split('|')
                Domain(checkNotNull(GodaiLocalEmbedding.encode(f[0])), f[1].split(' ').toSet(),
                    f[2].split(' ').toSet(), groups(f[3]))
            }
        }
        private class Evidence(val vector: List<Double>? = null, val conflict: Boolean = false)
        fun encode(text: String): List<Double>? = resolve(text).vector?.toList()

        private fun resolve(text: String): Evidence {
            if (text.length > 384 || text.encodeToByteArray().size > 384 || '\u0000' in text) return Evidence()
            if (link(text) !is Link.None) return Evidence()
            var line = java.text.Normalizer.normalize(text.lowercase(), java.text.Normalizer.Form.NFC).trim()
            if (line.any { it in "#„“\"" }) return Evidence()
            val question = '?' in line
            line = line.trimEnd('!', '?', '.')
            if ('?' in line) return Evidence(conflict = true)
            val words = line.split(Regex("[^\\p{L}]+")).filter { it.isNotEmpty() }.toSet()
            if (otherSenses.any { words.containsAll(it) }) return Evidence(conflict = true)
            val joined = domains.any { domain -> words.any { it in domain.strong } } && words.any { it in setOf("und","and","or","oder","versus","between","zwischen") }
            var best = 0
            var second = 0
            var winner: List<Double>? = null
            for (domain in domains) {
                val pair = domain.pairs.any { words.containsAll(it) }
                val strong = words.intersect(domain.strong).size
                val weak = words.intersect(domain.weak)
                val competing = joined && weak.any { it in setOf("train","zug","running","audio") }
                val score = maxOf(if (pair || competing) 3 else 0, 3 * strong + weak.size)
                if (score > best) {
                    second = best
                    best = score
                    winner = domain.vector
                } else second = maxOf(second, score)
            }
            if (second >= 3 || (best >= 3 && second >= best - 1)) return Evidence(conflict = true)
            if (words.any { it in excluded }) return Evidence()
            if (best < 3 && "zug" in words) return Evidence(conflict = true)
            if (question && words.size >= 3 && best >= 3) return Evidence(winner)
            return Evidence(GodaiLocalEmbedding.encode(if (question) line + "?" else text))
        }
        private val followUps = setOf(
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
        )
        private val specific = Regex("^(und |and |also |so |bitte |please )?((kannst|könntest|würdest) du (mir )?(das|es)( mir)?( bitte)?( noch einmal| nochmal| genauer| einfacher| anders| kurz| schritt für schritt| anhand eines beispiels| an einem beispiel)? (erklären|zeigen|vormachen|beschreiben|zusammenfassen|verdeutlichen)|(kannst|könntest|würdest) du mir (dafür|dazu) (ein|noch ein|ein konkretes|ein anderes) beispiel (geben|zeigen|nennen)|(hast du|gibt es) (dazu|dafür) (noch )?(einen tipp|einen trick|eine alternative|ein beispiel|eine einfachere möglichkeit)|wie (kann|könnte|soll) ich (das|es)( selbst| am besten| einfach| schnell)? (testen|prüfen|überprüfen|vereinfachen|wiederholen|verbessern|vermeiden|erkennen|umsetzen)|wie lässt sich (das|es)( am besten| einfach)? (testen|prüfen|überprüfen|verbessern|vereinfachen|vermeiden)|(was|worauf) (muss|müsste|soll|sollte|kann) ich (dabei|dazu)( noch| besonders)? (beachten|achten|wissen)|wie oft (soll|sollte|kann|muss) ich (das|es) (machen|wiederholen|üben|prüfen)|was (wäre|ist) (dabei|daran) (besonders |am meisten )?(wichtig|schwierig|problematisch)|wie viel (zeit|aufwand|arbeit) (steckt dahinter|brauche ich dafür|kostet das)|(würde|könnte) das( auch)? (alleine|schneller|einfacher|anders|ohne hilfe) (gehen|klappen|funktionieren)|(can|could|would) you (please )?(explain|show|summarize|simplify|clarify|repeat|demonstrate) (that|this|it)( to me)?( again| more simply| in detail| step by step| with an example| in simpler terms| another way)?|(can|could|would) you (give|show) me (an|another|a simple|a concrete|a practical) example (of|for) (that|this|it)|(can|could|would) you break (that|this|it) down( for me| into steps)?|how (can|could|should|do|would) i (check|verify|test|improve|simplify|avoid|repeat|fix|prevent|change|shorten) (this|that|it)( myself| safely| a little| quickly| on my own)?|how (often|long) (would|does|should|will) (it|this|that)( normally| usually| roughly)? (take|last|need repeating)|(is there|do you have) (a trick|an alternative|a shortcut|a simpler way|an example|another option) (to|for|of) (that|this|it)|what (makes|would make) (this|that|it)( so| more)? (hard|difficult|easier|better|different)|(is|would) (this|that|it) (worth the effort|hard to do on my own|possible without help|easy to repeat)|(can|could|should) i (do|try|repeat|test) (that|it|this) (another way|on my own|again|differently|myself)|what (if|happens if) i (leave|left|skip|skipped) (that|it|this)( out)?)( bitte| genau| please)?$")
        private val prefixes = listOf("und die ", "und der ", "und das ", "und ", "was ist mit ", "and the ", "and ", "what about the ", "what about ")
        private fun link(text: String): Link {
            if (text.length > 112 || text.encodeToByteArray().size > 112) return Link.None
            var q = java.text.Normalizer.normalize(text.lowercase(), java.text.Normalizer.Form.NFC)
                .replace(Regex("""[\s\p{Z}\u0085]+"""), " ").trim()
            while (q.isNotEmpty() && q.last() in ".!?") q = q.dropLast(1)
            if (specific.matches(q)) return Link.Specific
            for (prefix in listOf("und ", "and ", "also ", "so ", "bitte ", "please ")) {
                if (q.startsWith(prefix) && q.removePrefix(prefix) in followUps) return Link.Previous
            }
            for (suffix in listOf(" ungefähr", " genau", " eigentlich", " normalerweise", " in etwa", " roughly", " exactly", " usually", " please")) {
                if (q.endsWith(suffix) && q.removeSuffix(suffix) in followUps) return Link.Previous
            }
            if (continuation.matches(q) || q in followUps) return Link.Previous
            for (prefix in prefixes) if (q.startsWith(prefix)) {
                val word = q.removePrefix(prefix)
                if (word.length >= 3 && word.all { it.isLetter() }) return Link.Cue(word)
            }
            return Link.None
        }

        // A single word is only evidence inside an established dialogue.
        private val words by lazy {
            GodaiEmbeddingWeights.data.lineSequence().filter { it.isNotEmpty() }
                .associate { it.substringBefore(' ') to it.substringAfter(' ') }
        }
        private fun contextWord(word: String): List<Double>? {
            val v = words[word]?.split(' ')?.map { it.toDouble() } ?: return null
            val norm = kotlin.math.sqrt(similarity(v,v))
            if (v.size != GodaiLocalEmbedding.dimensions || norm <= 0) return null
            return v.map { it / norm }
        }
        private fun similarity(a: List<Double>, b: List<Double>) = a.indices.sumOf { a[it] * b[it] }
    }

    // Only the candidate selection sees a normalized suffix. Never rewrite a turn.
    private fun selectForRepeatedEnding(text: String, vector: List<Double>, language: GodaiClarifier.Language) {
        val line = text.trim()
        val suffix = line.takeLastWhile { it in "!?." }
        if (suffix.length < 2 || '?' !in suffix) return
        val active = topics.current ?: return
        if (GodaiRouter.route(text) !is GodaiRouter.Decision.Standard) return
        val probe = GodaiTopics()
        try {
            for (name in topics.names.reversed()) {
                if (probe.begin("New topic: " + name,language) !is Step.Switched) return
                profiles[name.lowercase()]?.let {
                    if (!probe.setProfile(name, space = GodaiLocalEmbedding.space, vector = it)) return
                }
            }
            val step = probe.beginSemantic(line.dropLast(suffix.length) + "?", language, GodaiLocalEmbedding.space, vector)
            val work = ((step as? Step.Dialogue)?.step as? Dialogue.Ready)?.work ?: return
            val name = probe.current ?: return
            if (work.turn.decision is GodaiRouter.Decision.Standard && name != active)
                topics.begin("Back to " + name, language)
        } finally {
            probe.close()
        }
    }

    @Synchronized fun begin(text: String, language: GodaiClarifier.Language): Result {
        pending = null
        val before = topics.current
        val evidence = resolve(text)
        val step = if (link(text) is Link.Specific) {
            topics.begin(text, language)
        } else if (evidence.conflict) {
            val result = topics.begin(text, language)
            val work = ((result as? Step.Dialogue)?.step as? Dialogue.Ready)?.work
            if (work != null && work.turn.decision is GodaiRouter.Decision.Standard) {
                topics.current?.let { frames.remove(it.lowercase()) }
                topics.cancel(work)
                return Result.NeedsContext(Reason.AMBIGUOUS)
            }
            result
        } else evidence.vector?.let {
            selectForRepeatedEnding(text, it, language)
            topics.beginSemantic(text, language, GodaiLocalEmbedding.space, it)
        } ?: topics.beginSemantic(text, language)
        return wrap(step, if (before == topics.current) link(text) else Link.None)
    }

    @Synchronized fun reply(prompt: GodaiClarifier.Prompt, answer: String): Result =
        wrap(topics.reply(prompt, answer), Link.None)

    private fun wrap(step: Step, link: Link): Result {
        val topic = topics.current
        val dialog = (step as? Step.Dialogue)?.step
        if (dialog !is Dialogue.Ready || topic == null) {
            if (topic != null && (dialog is Dialogue.Terminal || dialog is Dialogue.Ask || step is Step.EntityResult))
                frames.remove(topic.lowercase())
            return Result.Routed(step)
        }
        val work = dialog.work
        val key = topic.lowercase()
        val previous = frames.remove(key)
        var ref = work.turn.reference
        var vector: List<Double>? = null
        var depth = 0
        val decision = work.turn.decision
        if (decision is GodaiRouter.Decision.Standard) {
            val profile = profiles[key]
            vector = encode(decision.original)?.takeIf {
                profile == null || similarity(it, profile) >= 0.80
            }
            fun missing(reason: Reason): Result {
                topics.cancel(work)
                return Result.NeedsContext(reason)
            }
            if (link !is Link.None) {
                if (previous == null) return missing(Reason.MISSING)
                if (previous.depth >= 4) return missing(Reason.LIMIT)
                if (previous.depth >= 2 && (profile == null || similarity(previous.vector,profile) < .80 ||
                    link is Link.Previous)) return missing(Reason.LIMIT)
                vector = previous.vector
                if (link is Link.Cue) {
                    val cue = contextWord(link.word) ?: return missing(Reason.MISMATCH)
                    if (similarity(cue, previous.vector) < .80) return missing(Reason.MISMATCH)
                    val mixed = previous.vector.zip(cue) { a,b -> a * 3 + b }
                    val norm = kotlin.math.sqrt(similarity(mixed,mixed))
                    val candidate = mixed.map { it / norm }
                    if (profile != null && similarity(candidate,profile) < .80) return missing(Reason.MISMATCH)
                    vector = candidate
                }
                ref = previous.reference
                depth = previous.depth + 1
            }
        }
        val item = Request(work, topic, ref, vector, depth)
        pending = item
        return Result.Ready(item)
    }

    @Synchronized fun finish(item: Request, answer: String? = null): Boolean {
        if (pending !== item) return false
        pending = null
        if (!topics.finish(item.work, answer)) return false
        if (answer != null && item.vector != null) {
            frames[item.topic.lowercase()] = Frame(GodaiContext.Reference(answer, "", ""), item.vector, item.depth)
        }
        return true
    }
    @Synchronized fun cancel(item: Request): Boolean {
        if (pending !== item) return false
        pending = null
        return topics.cancel(item.work)
    }
    @Synchronized fun forget(name: String): Boolean {
        if (!topics.forget(name)) return false
        val key = name.lowercase()
        frames.remove(key)
        profiles.remove(key)
        if (pending?.topic?.lowercase() == key) pending = null
        return true
    }
    private fun reset() { pending = null; frames.clear(); profiles.clear() }
    @Synchronized fun clear() { reset(); topics.clear() }
    @Synchronized fun close() { reset(); topics.close() }
}
