package godai.local

import kotlin.math.sqrt

/** Local word–context embeddings. No private training data or approximate subject matching. */
internal object GodaiRelationEmbedding {
    private val corpus = listOf(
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
    )
    private val stop = "wo was wer wie welcher welche welches welchen welchem in von ist der die das hat sich zu an am denn nochmal noch mal eigentlich bitte mir sag macht verrate sein seinen ihren ihrem seinem ihr ihre seiner ihrer quelle quel où qui est la le les de du a qué quién dónde en el dove di che è chi woraus verwendet kannst sagen nennen lautet für auf aus als wird wurde seine den dem es sie er man where does is the what of who which do can you tell me again his her at".split(" ").toSet()
    private val vectors = buildMap<String, DoubleArray> {
        corpus.forEachIndexed { i, row ->
            for (word in row.split(' ')) getOrPut(word) { DoubleArray(corpus.size) }[i] += 1.0
        }
    }.mapValues { unit(it.value) }.let { raw ->
        // One diffusion step across shared words connects related contexts.
        val neighbors = corpus.map { row ->
            val sum = DoubleArray(corpus.size)
            for (term in row.split(' ')) {
                val vector = raw.getValue(term)
                for (i in vector.indices) sum[i] += vector[i]
            }
            unit(sum)
        }
        raw.mapValues { (_, vector) ->
            val sum = DoubleArray(corpus.size)
            for (i in vector.indices) if (vector[i] > 0) {
                for (j in sum.indices) sum[j] += vector[i] * neighbors[i][j]
            }
            unit(sum)
        }
    }

    private fun unit(v: DoubleArray): DoubleArray {
        val norm = sqrt(v.sumOf { it * it })
        return if (norm > 0) DoubleArray(v.size) { v[it] / norm } else v
    }

    private fun encode(phrase: String): DoubleArray? {
        val tokens = phrase.split(' ').filter { it.isNotEmpty() && it !in stop }
        val terms = if (tokens.takeLast(3) == listOf("kam", "zur", "welt")) tokens.dropLast(3) + "geboren" else tokens
        if (terms.isEmpty()) return null
        val sum = DoubleArray(corpus.size)
        // Generic location nouns should not override the relation (birth, work, home).
        val keys = terms.filterNot { it in setOf("ort", "stadt", "city", "town", "ville", "ciudad", "città") }
        if (keys.isEmpty()) return null
        if (keys.size < terms.size && keys.none { key ->
            val vector = vectors[key] ?: return@none false
            listOf("wohnort", "geburtsort", "arbeitsort").any { location ->
                val anchor = vectors.getValue(location)
                vector.indices.any { vector[it] > 0 && anchor[it] > 0 }
            }
        }) return null
        for (word in keys) {
            val v = vectors[word] ?: return null
            if (sum.any { it > 0 } && v.indices.none { sum[it] > 0 && v[it] > 0 }) return null
            for (i in v.indices) sum[i] += v[i]
        }
        return unit(sum)
    }

    fun select(question: String, candidates: List<Pair<String, String>>): Pair<String, String>? {
        if (!question.endsWith('?') || question.toByteArray().size > 192) return null
        val body = question.removePrefix("¿").dropLast(1)
        if (!body.all { it.isLetterOrDigit() || it in " -," }) return null
        val text = " " + body.replace(',', ' ') + " "
        val subject = candidates.map { it.first }.distinct().filter { " " + it + " " in text }.singleOrNull() ?: return null
        val split = text.split(" " + subject + " ")
        if (split.size != 2) return null
        val query = encode(split.joinToString(" ")) ?: return null
        var best = 0.0
        var second = 0.0
        var choice: Pair<String, String>? = null
        for (candidate in candidates) {
            if (candidate.first != subject) continue
            val v = encode(candidate.second) ?: continue
            val score = query.indices.sumOf { query[it] * v[it] }
            if (score > best) {
                second = best
                best = score
                choice = candidate
            } else second = maxOf(second, score)
        }
        return choice.takeIf { best >= 0.70 && best - second >= 0.12 }
    }
}

/** Assistant text may be revised, but it never supplies evidence. */
internal object GodaiEvidence {
    data class Fact(val subject: String, val key: String, val value: String, val conflict: Boolean)

    fun canonical(key: String) = when (key) {
        "residence" -> "wohnort"
        "birthplace" -> "geburtsort"
        "workplace" -> "arbeitsort"
        "color", "colour" -> "farbe"
        "author" -> "autor"
        "publisher" -> "verlag"
        "language" -> "sprache"
        else -> key
    }

    private val labels = mapOf(
        "wohnort" to ("Wohnort" to "residence"), "geburtsort" to ("Geburtsort" to "birthplace"),
        "arbeitsort" to ("Arbeitsort" to "workplace"), "farbe" to ("Farbe" to "color"),
        "material" to ("Material" to "material"), "autor" to ("Autor" to "author"),
        "verlag" to ("Verlag" to "publisher"), "sprache" to ("Sprache" to "language")
    )
    private val recheck = setOf("stimmt das?", "bist du sicher?", "prüfe das nochmal.",
        "are you sure?", "is that correct?", "tu es sûr ?", "tu es sûre ?", "¿estás seguro?", "¿estás segura?",
        "sei sicuro?", "sei sicura?", "tem certeza?", "weet je het zeker?", "na pewno?", "emin misin?", "本当ですか？")
    private val sentence = Regex("(?:(?:formuliere|schreib|schreibe) daraus einen (?:kurzen )?satz über (?:ihren|seinen) wohnort|make that a sentence about their residence)[.!]?")
    private val time = setOf("currently", "derzeit", "momentan", "aktuell", "jetzt", "now")
    private val end = Regex(" (momentan|derzeit|aktuell|jetzt|now|currently)\\?$")

    fun check(input: String, lastQuestion: String?, facts: List<Fact>): String? {
        GodaiArgument.check(input, lastQuestion)?.let { return it }
        if (facts.isEmpty() || input.toByteArray().size > 192) return null
        val current = input.trim().lowercase()
        val restate = sentence.matches(current)
        val retry = current in recheck || restate
        val original = (if (retry) lastQuestion ?: return null else input).trim()
        if (!restate) GodaiProof.answer(original, if (retry) null else lastQuestion, facts)?.let { return it }
        if (original.toByteArray().size > 192 || !original.endsWith("?")) return null
        val q = original.lowercase()
        val en = listOf("where ", "what ", "which ", "who ", "in which ").any(q::startsWith)
        if (!en && listOf("wo ", "wer ", "was ", "wie ", "in welcher ", "welche ", "welches ").none(q::startsWith)) return null
        val words = " " + q.dropLast(1) + " "
        val subject = facts.map { it.subject }.distinct().singleOrNull { " $it " in words } ?: return null
        val padded = " " + original.dropLast(1) + " "
        val start = padded.indexOf(" $subject ", ignoreCase = true)
        if (start < 0) return null
        val name = padded.substring(start + 1, start + 1 + subject.length)
        val shape = words.replace(" $subject ", " @ ").trim() + "?"
        val keys = when (shape) {
            "where does @ live?", "where does @ currently live?", "where does @ live now?" -> listOf("wohnort")
            "where does @ work?", "where does @ currently work?", "where does @ work now?" -> listOf("arbeitsort")
            "where was @ born and where does she live now?", "where was @ born and where does he live now?",
            "wo wurde @ geboren und wo lebt sie jetzt?", "wo wurde @ geboren und wo lebt er jetzt?" ->
                listOf("geburtsort", "wohnort")
            else -> {
                val normalized = q.split(' ').filterNot { it in time }.joinToString(" ").replace(end, "?")
                val options = labels.keys.sorted().map { subject to it }
                listOf(GodaiRelationEmbedding.select(normalized, options)?.second ?: return null)
            }
        }
        if (restate && keys != listOf("wohnort")) return null
        val result = mutableListOf<String>()
        for (key in keys) {
            val pair = labels.getValue(key)
            val label = if (en) pair.second else pair.first
            val fact = facts.firstOrNull { it.subject == subject && it.key == key }
            val value = fact?.value.orEmpty()
            val conflict = fact?.conflict == true
            if (value.isEmpty() || conflict) {
                val prefix = if (!conflict) "" else if (en) "Correction: " else "Korrektur: "
                if (en) {
                    val reason = if (conflict) "I have conflicting information" else "I have no reliable information"
                    return "$reason about $name’s $label. Can you clarify? “${prefix}The $label of $name is …”"
                }
                val reason = if (conflict) "Ich habe widersprüchliche Angaben" else "Mir fehlt die Angabe"
                return "$reason zu „$label“ bei $name. Was stimmt? „$prefix$label von $name ist …“"
            }
            if (restate) return if (en) "$name lives in $value." else "$name wohnt in $value."
            result += if (keys.size == 1 && !retry) value else "$label: $value"
        }
        val answer = result.joinToString(" · ")
        return if (!retry) answer else (if (en) "Based on your information: " else "Nach deinen Angaben: ") + answer
    }
}
