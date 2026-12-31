package de.skydown.godai.sdk.routing

import de.skydown.godai.sdk.routing.GodaiDialogue.Step as Dialogue
import de.skydown.godai.sdk.routing.GodaiTopics.Step

/** One private conversation. V7 uses the unchanged V5 vector space. */
class GodaiEmbeddingV7 {
    class Request internal constructor(val work: GodaiDialogue.Work, val topic: String,
                                       val reference: GodaiContext.Reference?, values: List<Double>?,
                                       val depth: Int) {
        val vector: List<Double>? = values?.let { java.util.Collections.unmodifiableList(it.toList()) }
    }
    sealed class Result {
        class Ready(val item: Request) : Result()
        class Routed(val step: Step) : Result()
        object NeedsContext : Result()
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
        class Cue(val word: String) : Link()
    }
    companion object {
        private val continuation = Regex("^(und |and |also |so |bitte |please )?((womit|wie|wo) (fange|beginne) ich (dabei|damit)( am besten)? an|(wie|wo) (soll|kann|könnte) ich (damit|dabei) (anfangen|beginnen|weitermachen)|was (käme|kommt|folgt|passiert) (im anschluss daran|danach|als nächstes)( damit)?|(wie|woran) (würde|könnte|kann) ich (das|es)( rechtzeitig| frühzeitig)? (erkennen|merken|vermeiden|prüfen)|was (kann|könnte|würde) (dabei|da|dann) (schiefgehen|passieren|helfen)|(kannst|könntest) du( mir)? (das|es)( bitte)?( an einem beispiel| genauer| nochmal| einfacher)? (zeigen|erklären|beschreiben)|(geht|ginge|klappt|funktioniert) das( auch)?( mit weniger aufwand| einfacher| schneller| anders| ohne hilfe)|(where|how) (would|should|could|can|do) i (begin|start|continue) with (that|it|this)|where (do|should|can|would) i go from (there|here)|(what|which step) (might|could|can|would) (go wrong|happen|come next) with (it|that|this)|how (would|could|can|do|should) i (spot|recognize|check|avoid|prevent|fix|change) (that|it|this)( in time| early| sooner)?|(could|can|would) you (walk me through|explain|show me|clarify) (that|it|this)( part| again| in detail| more simply)?|(could|can|would|should) i do (it|that|this)( with less effort| faster| differently| another way)( too)?)( genau| ungefähr| eigentlich| please| exactly| roughly)?$")
        private val excluded = "refund return receipt umtausch reklamieren zurückgeben versand exchange donate tauschen umtauschen reklamation spenden lost verlorenen lostproperty oder or versus erfunden invented".split(' ').toSet()
        private class Domain(val vector: List<Double>, val strong: Set<String>, val weak: Set<String>)
        private val domains by lazy {
            """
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
""".trim().lines().map { line ->
                val fields = line.split('|')
                Domain(checkNotNull(GodaiLocalEmbedding.encode(fields[0])),
                    fields[1].split(' ').toSet(), fields[2].split(' ').toSet())
            }
        }

        /** Keep the V5 space. Only complete single questions receive additional evidence. */
        fun encode(text: String): List<Double>? {
            if (text.length > 384 || text.encodeToByteArray().size > 384 || '\u0000' in text) return null
            val line = java.text.Normalizer.normalize(text.lowercase(), java.text.Normalizer.Form.NFC).trim()
            if (!line.endsWith('?') || line.dropLast(1).contains('?') || line.any { it in "#„“\"" })
                return GodaiLocalEmbedding.encode(text)
            val words = line.split(Regex("[^\\p{L}]+")).filter { it.isNotEmpty() }.toSet()
            if (words.any { it in excluded }) return null
            if (words.size < 4) return GodaiLocalEmbedding.encode(text)
            var best = 0
            var second = 0
            var winner: List<Double>? = null
            for (domain in domains) {
                val score = 3 * words.intersect(domain.strong).size + words.intersect(domain.weak).size
                if (score > best) {
                    second = best
                    best = score
                    winner = domain.vector
                } else second = maxOf(second, score)
            }
            if (second >= 3) return null
            if (best >= 3 && best - second >= 2) return winner?.toList()
            return GodaiLocalEmbedding.encode(text)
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
        private val prefixes = listOf("und die ", "und der ", "und das ", "und ", "was ist mit ", "and the ", "and ", "what about the ", "what about ")
        private fun link(text: String): Link {
            if (text.length > 112 || text.encodeToByteArray().size > 112) return Link.None
            var q = java.text.Normalizer.normalize(text.lowercase(), java.text.Normalizer.Form.NFC)
                .replace(Regex("""[\s\p{Z}\u0085]+"""), " ").trim()
            if (q.isNotEmpty() && q.last() in ".!?") q = q.dropLast(1)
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

    @Synchronized fun begin(text: String, language: GodaiClarifier.Language): Result {
        pending = null
        val before = topics.current
        val step = encode(text)?.let {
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
            fun missing(): Result {
                topics.cancel(work)
                return Result.NeedsContext
            }
            if (link !is Link.None) {
                if (previous == null || previous.depth >= 2) return missing()
                vector = previous.vector
                if (link is Link.Cue) {
                    val cue = contextWord(link.word) ?: return missing()
                    if (similarity(cue, previous.vector) < .80) return missing()
                    val mixed = previous.vector.zip(cue) { a,b -> a * 3 + b }
                    val norm = kotlin.math.sqrt(similarity(mixed,mixed))
                    vector = mixed.map { it / norm }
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
