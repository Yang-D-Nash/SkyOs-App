"""Generate standalone V7 sources from the frozen V6 state machine and shared rules."""
from pathlib import Path
import json
root = Path(__file__).resolve().parent
routing = root.parent
profiles = json.loads((routing/'holdout-results.json').read_text())['profiles']
rows = [line.split('|') for line in (root/'domains.txt').read_text().splitlines()]
assert [r[0] for r in rows] == list(profiles)
data = '\n'.join('|'.join([profiles[name],strong,weak]) for name,strong,weak in rows)
pattern = '^(und |and |also |so |bitte |please )?(' + '|'.join((root/'links.txt').read_text().splitlines()) + ')( genau| ungefähr| eigentlich| please| exactly| roughly)?$'
reject = 'refund return receipt umtausch reklamieren zurückgeben versand exchange donate tauschen umtauschen reklamation spenden lost verlorenen lostproperty oder or versus erfunden invented'
swift = '''
    private static let continuation = try! NSRegularExpression(pattern: "@PATTERN@")
    private static let excluded = Set("@REJECT@".split(separator: " ").map(String.init))
    private struct Domain {
        let vector: [Double]
        let strong, weak: Set<String>
    }
    private static let domains: [Domain] = """
@DATA@
""".split(separator: "\\n").map { line in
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
              !line.contains(where: { "#„“\\"".contains($0) }) else {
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
'''
kt = '''
        private val continuation = Regex("@PATTERN@")
        private val excluded = "@REJECT@".split(' ').toSet()
        private class Domain(val vector: List<Double>, val strong: Set<String>, val weak: Set<String>)
        private val domains by lazy {
            """
@DATA@
""".trim().lines().map { line ->
                val fields = line.split('|')
                Domain(checkNotNull(GodaiLocalEmbedding.encode(fields[0])),
                    fields[1].split(' ').toSet(), fields[2].split(' ').toSet())
            }
        }

        /** Keep the V5 space. Only complete single questions receive additional evidence. */
        fun encode(text: String): List<Double>? {
            if (text.length > 384 || text.encodeToByteArray().size > 384 || '\\u0000' in text) return null
            val line = java.text.Normalizer.normalize(text.lowercase(), java.text.Normalizer.Form.NFC).trim()
            if (!line.endsWith('?') || line.dropLast(1).contains('?') || line.any { it in "#„“\\"" })
                return GodaiLocalEmbedding.encode(text)
            val words = line.split(Regex("[^\\\\p{L}]+")).filter { it.isNotEmpty() }.toSet()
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
'''
for ext,body in [('swift',swift),('kt',kt)]:
    src = (routing/f'GodaiEmbeddingV6.{ext}').read_text().replace('V6','V7')
    body = body.replace('@PATTERN@',pattern).replace('@DATA@',data).replace('@REJECT@',reject)
    if ext=='swift':
        src = src.replace('    private static let followUps',body+'    private static let followUps')
        src = src.replace('if followUps.contains(q)', 'if continuation.firstMatch(in: q, range: NSRange(q.startIndex..., in: q)) != nil || followUps.contains(q)')
        src = src.replace('let step = topics.beginEmbedded(text, language: language)', '''let step: GodaiTopics.Step
        if let vector = Self.encode(text) {
            step = topics.beginSemantic(text, language: language, space: GodaiLocalEmbedding.space, vector: vector)
        } else {
            step = topics.beginSemantic(text, language: language)
        }''').replace('GodaiLocalEmbedding.encode(original)','Self.encode(original)')
    else:
        src = src.replace('private companion object {','companion object {'+body)
        for decl in ['val followUps', 'val prefixes', 'fun link(', 'val words by lazy', 'fun contextWord(', 'fun similarity(']:
            src = src.replace('        '+decl,'        private '+decl)
        src = src.replace('if (q in followUps)', 'if (continuation.matches(q) || q in followUps)')
        src = src.replace('val step = topics.beginEmbedded(text, language)', '''val step = encode(text)?.let {
            topics.beginSemantic(text, language, GodaiLocalEmbedding.space, it)
        } ?: topics.beginSemantic(text, language)''').replace('GodaiLocalEmbedding.encode(decision.original)','encode(decision.original)')
    (routing/f'GodaiEmbeddingV7.{ext}').write_text(src)
