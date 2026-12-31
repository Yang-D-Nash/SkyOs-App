package de.skydown.godai.sdk.routing

import de.skydown.godai.sdk.routing.GodaiDialogue.Step as Dialogue
import de.skydown.godai.sdk.routing.GodaiTopics.Step

/** One private conversation. V6 uses the unchanged V5 vector space. */
class GodaiEmbeddingV6 {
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
    private companion object {
        val followUps = setOf(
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
        val prefixes = listOf("und die ", "und der ", "und das ", "und ", "was ist mit ", "and the ", "and ", "what about the ", "what about ")
        fun link(text: String): Link {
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
            if (q in followUps) return Link.Previous
            for (prefix in prefixes) if (q.startsWith(prefix)) {
                val word = q.removePrefix(prefix)
                if (word.length >= 3 && word.all { it.isLetter() }) return Link.Cue(word)
            }
            return Link.None
        }

        // A single word is only evidence inside an established dialogue.
        val words by lazy {
            GodaiEmbeddingWeights.data.lineSequence().filter { it.isNotEmpty() }
                .associate { it.substringBefore(' ') to it.substringAfter(' ') }
        }
        fun contextWord(word: String): List<Double>? {
            val v = words[word]?.split(' ')?.map { it.toDouble() } ?: return null
            val norm = kotlin.math.sqrt(similarity(v,v))
            if (v.size != GodaiLocalEmbedding.dimensions || norm <= 0) return null
            return v.map { it / norm }
        }
        fun similarity(a: List<Double>, b: List<Double>) = a.indices.sumOf { a[it] * b[it] }
    }

    @Synchronized fun begin(text: String, language: GodaiClarifier.Language): Result {
        pending = null
        val before = topics.current
        val step = topics.beginEmbedded(text, language)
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
            vector = GodaiLocalEmbedding.encode(decision.original)?.takeIf {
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
