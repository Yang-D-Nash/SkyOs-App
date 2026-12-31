package godai.local

/** Same bounded, user-only relation traversal as the Swift client. */
internal object GodaiProof {
    private val rows = listOf(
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
    ).map { it.split('|') }
    private val keys = listOf("wohnort", "arbeitsort")
    private val suffix = Regex("['’](da|de|ta|te)$")
    private val article = Regex("^(die|der|das|the) ")
    private val attribute = Regex("\\p{L}[\\p{L}-]{0,40}")

    private fun named(s: String): Boolean {
        val words = s.split(' ')
        return s.toByteArray().size in 1..48 && words.size <= 3 && words.all { word ->
            val first = word.firstOrNull() ?: return@all false
            (first.isUpperCase() || first.isLetter() && first.lowercase() == first.uppercase()) &&
                word.all { it.isLetter() || it == '-' }
        }
    }

    fun normalize(original: String): String {
        val raw = original.removeSuffix("。")
        val prefix = rows.firstOrNull { raw.startsWith(it[8], true) }?.get(8)
        val text = raw.drop(prefix?.length ?: 0)
        val correction = if (prefix == null) "" else "Korrektur: "
        for (row in rows.drop(2)) {
            for (i in 0..1) {
                val marker = row[3+i]
                val parts = if (row[0] == "tr" || row[0] == "ja") {
                    if (!text.endsWith(marker)) continue
                    var base = text.dropLast(marker.length)
                    if (row[0] == "tr") {
                        if (!suffix.containsMatchIn(base)) continue
                        base = base.replace(suffix, "")
                    }
                    base.split(if (row[0] == "tr") " " else "は")
                } else text.split(marker)
                if (parts.size != 2 || !parts.all(::named)) continue
                return correction + keys[i] + " von " + parts[0] + " ist " + parts[1]
            }
        }
        return original
    }

    private data class Request(val row: List<String>, val index: Int, val name: String)
    private fun request(text: String): Request? {
        val raw = text.trim()
        if (raw.toByteArray().size > 192 || raw.lastOrNull() !in listOf('?', '？')) return null
        val q = raw.dropLast(1).removePrefix("¿").trim()
        for (row in rows) {
            for (i in 0..1) {
                val sides = row[1+i].split('#')
                if (!q.lowercase().startsWith(sides[0]) || !q.lowercase().endsWith(sides[1])) continue
                val name = q.drop(sides[0].length).dropLast(sides[1].length)
                if (name.isNotEmpty()) return Request(row, i, name)
            }
        }
        return null
    }

    private val follow = listOf("und wo arbeitet sie?", "und wo arbeitet er?", "and where does she work?", "and where does he work?",
        "und wo wohnt sie?", "und wo wohnt er?", "and where does she live?", "and where does he live?")

    fun answer(text: String, last: String?, facts: List<GodaiEvidence.Fact>): String? {
        val q = text.trim().lowercase()
        val n = follow.indexOf(q)
        val prior = if (n >= 0 && last != null) request(last) else null
        val req = if (prior != null && facts.any { it.subject == prior.name.lowercase() }) {
            Request(rows[if (n % 4 < 2) 0 else 1], if (n < 4) 1 else 0, prior.name)
        } else request(text) ?: return null
        val en = req.row[0] == "en"
        val de = req.row[0] == "de"
        val path = req.name.lowercase().split(if (en) " of " else " von ")
        val root = path.last()
        if (facts.none { it.subject == root } || path.size > 3 || (!de && !en && path.size != 1)) return null
        if ((de || en) && path.size == 1 && n < 0) return null
        var owner = req.name.takeLast(root.length)
        val seen = mutableSetOf(root)
        for (step in path.dropLast(1).asReversed()) {
            val key = GodaiEvidence.canonical(step.replace(article, ""))
            if (!attribute.matches(key)) return null
            val link = facts.firstOrNull { it.subject == owner.lowercase() && it.key == key }
            if (link == null || link.conflict || link.value.isEmpty() || !seen.add(link.value.lowercase())) {
                return if (en) "Can you clarify the $key of $owner?" else "Kannst du „$key“ bei $owner klären?"
            }
            owner = link.value
        }
        val fact = facts.firstOrNull { it.subject == owner.lowercase() && it.key == keys[req.index] }
        if (fact != null && !fact.conflict && fact.value.isNotEmpty()) return fact.value
        return (if (fact?.conflict == true) req.row[7] else req.row[9]) + req.row[5+req.index].replace("#", owner)
    }
}

/** Two context-free readings. Do not feed the first answer to the second pass. */
internal class GodaiReflection private constructor(val question: String, val english: Boolean) {
    companion object {
        fun parse(text: String): GodaiReflection? {
            val en = text.lowercase().startsWith("cross-check:")
            if (!en && !text.lowercase().startsWith("gegencheck:")) return null
            return GodaiReflection(text.substringAfter(':').trim(), en)
        }
    }
    val valid get() = question.toByteArray().size <= 1200 && question.length > 1 && question.endsWith("?")
    val hint get() = if (english) "Include all facts and one yes/no question (up to 1200 UTF-8 bytes)."
        else "Nenne alle Angaben und eine Ja/Nein-Frage (max. 1200 UTF-8-Bytes)."
    val first get() = question + if (english) " Answer only Yes or No." else " Antworte nur mit Ja oder Nein."
    val second get() = question + if (english) " Which answer follows logically from the given facts? Yes or No?"
        else " Welche Antwort folgt logisch aus den Angaben? Ja oder Nein?"
    val unresolved get() = if (english) "No clear agreement. Which premise can you verify separately?"
        else "Kein eindeutiges Ergebnis. Welche Voraussetzung kannst du separat bestätigen?"
    fun verdict(raw: String): String? {
        val word = raw.trim().lowercase().removeSuffix(".")
        return (if (english) listOf("Yes", "No") else listOf("Ja", "Nein")).firstOrNull { it.lowercase() == word }
    }
    fun resolve(a: String, b: String): String? {
        val value = verdict(a) ?: return null
        if (value != verdict(b)) return null
        return value + if (english) ". Two readings by the same model agree. This is not proof."
            else ". Zwei Durchläufe desselben Modells stimmen überein. Das ist kein Beweis."
    }
}

/** Bounded positive inference over the user's premises, no external evidence. */
internal object GodaiArgument {
    private data class Option(val name: String, val cost: Int, val days: Int)
    private val blocked = "wenn if nur only nicht kein keine never no not außer unless and und oder or vielleicht maybe".split(" ").toSet()
    private fun valid(atom: String) = atom.length <= 64 && atom.split(" ").all {
        it !in blocked && it.isNotEmpty() && it.all(Char::isLetterOrDigit)
    }

    fun check(input: String, previous: String?): String? {
        val q = input.trim().lowercase()
        if (q.toByteArray().size > 1600 || !q.endsWith("?")) return null
        if (q.startsWith("budget: ")) return decide(input.trim())
        prose(q)?.let { return it }
        val parts = q.split(". ")
        val question = parts.last()
        val context = if (parts.size > 1) parts.dropLast(1).joinToString(". ") else previous?.lowercase() ?: return null
        if (context.isEmpty() || context.toByteArray().size > 1600) return null
        val deCause = listOf("ist das die ursache?", "beweist das einen zusammenhang?", "war das der grund?", "liegt das daran?", "liegt das wirklich daran?")
        val enCause = listOf("does that prove causation?", "was that the cause?", "is that why?", "did that cause it?")
        val deLink = listOf("ist damit sicher,", "hat das dazu geführt", "ist das ein beweis", "kann ich daraus schließen,").any(question::startsWith)
        val enLink = listOf("does this mean that ", "did this cause ", "does that prove ", "can we conclude that ").any(question::startsWith)
        if ((deLink || enLink || question in deCause || question in enCause) && '?' !in context &&
            listOf("danach ", "seitdem ", "nachdem ", "then ", "after ", "afterwards ", " später ", " later ", "subsequently ").any(context::contains)) {
            return if (enLink || question in enCause)
                "Timing alone does not establish cause. What else changed, and what happened without that change?"
            else "Die Reihenfolge allein belegt keine Ursache. Was hat sich noch verändert, und was geschah ohne diese Änderung?"
        }
        val deProof = question.startsWith("beweist das ") && context.startsWith("wenn ")
        val enProof = question.startsWith("does that prove ") && context.startsWith("if ")
        if ((deProof || enProof) && ',' in context && '?' !in context) {
            return if (enProof)
                "Check the direction: if A implies B, observing B alone does not prove A. Which part was independently observed?"
            else "Prüfe die Richtung: Wenn aus A die Folge B entsteht, beweist B allein nicht A. Welche Voraussetzung wurde unabhängig beobachtet?"
        }
        val en = question.startsWith("does it follow that ")
        val intro = if (en) "does it follow that " else "folgt daraus, dass "
        if (!question.startsWith(intro)) return null
        val target = question.removePrefix(intro).dropLast(1)
        val prefix = if (en) "if " else "wenn "
        val join = if (en) ", then " else ", dann "
        val rows = context.removeSuffix(".").split(". ")
        if (rows.size > 14 || !valid(target)) return null
        val known = mutableSetOf<String>()
        val rules = mutableListOf<Pair<List<String>, String>>()
        for (row in rows) {
            if (!row.startsWith(prefix)) {
                if (!valid(row)) return null
                known.add(row)
                continue
            }
            val pair = row.removePrefix(prefix).split(join)
            if (pair.size != 2 || !valid(pair[1])) return null
            val terms = pair[0].split(if (en) " and " else " und ")
            if (terms.size > 4 || !terms.all(::valid)) return null
            rules.add(terms to pair[1])
        }
        if (rules.isEmpty()) return null
        val reasons = mutableMapOf<String,String>()
        for (pass in rules.indices) {
            val count = known.size
            for ((terms, result) in rules) {
                if (known.containsAll(terms) && known.add(result)) reasons[result] = terms.joinToString(" + ")
            }
            if (known.size == count) break
        }
        if (target in known) {
            val basis = reasons[target]?.let { "$it → $target" } ?: target
            return (if (en) "Yes, given your premises: " else "Ja, unter deinen Annahmen: ") + basis + "."
        }
        return if (en) "Unproven: $target. Which premise establishes it? The converse is not automatic."
        else "Nicht belegt: $target. Welche Annahme stützt das? Der Umkehrschluss gilt nicht automatisch."
    }

    private fun prose(text: String): String? {
        val sentences = text.split(". ")
        if (sentences.size !in 4..10) return null
        val last = sentences.last()
        val en = last in listOf("which option fits?", "which fits?", "which option works?")
        if (!en && last !in listOf("was passt?", "welche option passt?", "was passt ins budget?")) return null
        val header = if (en) Regex("""(?:i have|i can spend|my budget is) ([0-9]+) euros? and (?:have )?([\p{L}0-9]+) days?""")
            else Regex("""(?:für [\p{L} ]+ habe ich|ich habe|mein budget beträgt) ([0-9]+) euro und ([\p{L}0-9]+) tage?""")
        val option = if (en) Regex("""(\p{L}+) costs ([0-9]+) euros? and takes ([\p{L}0-9]+) days?""")
            else Regex("""(\p{L}+) kostet ([0-9]+) euro und dauert ([\p{L}0-9]+) tage?""")
        val words = if (en) listOf("one","two","three","four","five","six","seven")
            else listOf("einen","zwei","drei","vier","fünf","sechs","sieben")
        val result = mutableListOf<String>()
        for ((i, line) in sentences.dropLast(1).withIndex()) {
            val values = (if (i == 0) header else option).matchEntire(line)?.groupValues ?: return null
            val raw = values.last()
            val days = words.indexOf(raw).takeIf { it >= 0 }?.let { (it + 1).toString() } ?: raw
            val name = if (i == 0) "Budget" else values[1].replaceFirstChar { it.titlecase() }
            result.add(name + ": " + values[values.size - 2] + " €, " + (if (i == 0) "max. " else "") + days + (if (en) " days" else " Tage"))
        }
        return decide(result.joinToString("; ") + (if (en) "; Which option?" else "; Welche Option?"))
    }

    private fun decide(text: String): String? {
        val rows = text.split("; ")
        val en = rows.last() == "Which option?"
        if (rows.size !in 4..10 || !en && rows.last() != "Welche Option?") return null
        val unit = if (en) " days" else " Tage"
        val options = mutableListOf<Option>()
        for ((i, row) in rows.dropLast(1).withIndex()) {
            val p = row.split(": ")
            if (p.size != 2 || !p[1].endsWith(unit)) return null
            if (if (i == 0) p[0] != "Budget" else !valid(p[0].lowercase())) return null
            val nums = p[1].removeSuffix(unit).split(if (i == 0) " €, max. " else " €, ")
            if (nums.size != 2 || nums.any { it.length !in 1..8 || !it.all(Char::isDigit) }) return null
            if (options.any { it.name.lowercase() == p[0].lowercase() }) return null
            options.add(Option(p[0], nums[0].toIntOrNull() ?: return null, nums[1].toIntOrNull() ?: return null))
        }
        val limit = options.first()
        val feasible = options.drop(1).filter { it.cost <= limit.cost && it.days <= limit.days }
        if (feasible.isEmpty()) return if (en) "None meet both limits." else "Keine Option erfüllt beide Grenzen."
        val winner = feasible.singleOrNull { a -> feasible.all { b -> a.cost <= b.cost && a.days <= b.days } }
        if (winner != null) {
            val label = if (winner.days != 1) unit else if (en) " day" else " Tag"
            return "${winner.name}: ${winner.cost} €, ${winner.days}$label."
        }
        return if (en) "Priority: cost, time or another criterion?" else "Priorität: Preis, Zeit oder ein anderes Kriterium?"
    }
}
