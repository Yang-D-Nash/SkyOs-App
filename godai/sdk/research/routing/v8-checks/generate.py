"""Generate V8 from the frozen V7 lifecycle and a common bilingual evidence table."""
from pathlib import Path
import json
root = Path(__file__).resolve().parent
routing = root.parent
profiles = json.loads((routing/'holdout-results.json').read_text())['profiles']
items = {}
for row in (routing/'v7-checks/domains.txt').read_text().splitlines():
    name,strong,weak = row.split('|')
    items[name] = (set(strong.split()),set(weak.split()),[])
for row in (root/'evidence.txt').read_text().splitlines():
    name,extra,pairs = row.split('|')
    strong,weak,groups = items[name]
    strong.update(extra.split())
    groups.extend(pairs.split(','))
items['rail'][0].remove('zug')
items['rail'][1].add('zug')
items['rail'][2].extend('zug '+w for w in 'fährt abfahrt verspätung bahnhof hält gleis ticket abfahrt abfährt umsteigen ankunft einsteigen reservierung bahnsteig'.split())
items['sound'][0].remove('audio')
items['sound'][1].add('audio')
data=[]
for name,(strong,weak,groups) in items.items():
    data.append('|'.join([profiles[name],' '.join(sorted(strong)),' '.join(sorted(weak-strong)),','.join(sorted(set(groups)))]))
reject=','.join(x for x in (root/'ambiguity.txt').read_text().splitlines() if x and not x.startswith('#'))
for ext in ('swift','kt'):
    src=(routing/f'GodaiEmbeddingV7.{ext}').read_text().replace('V7','V8')
    start=src.index('    private struct Domain' if ext=='swift' else '        private class Domain')
    end=src.index('    private static let followUps' if ext=='swift' else '        private val followUps',start)
    template=(root/('encoder.'+ext+'.txt')).read_text()
    src=src[:start]+template.replace('@DATA@','\n'.join(data)).replace('@REJECT@',reject)+src[end:]
    if ext=='swift':
        src=src.replace('if let vector = Self.encode(text) {','''let evidence = Self.resolve(text)
        if evidence.conflict {
            step = topics.begin(text, language: language)
            if case .dialogue(.ready(let work)) = step, case .standard = work.turn.decision {
                if let topic = topics.current { frames[topic.lowercased()] = nil }
                _ = topics.cancel(work)
                return .needsContext
            }
        } else if let vector = evidence.vector {
            selectForRepeatedEnding(text, vector, language)''')
        src=src.replace('if let last = q.last, ".!?".contains(last) { q.removeLast() }',
                        'while let last = q.last, ".!?".contains(last) { q.removeLast() }')
    else:
        marker='    @Synchronized fun begin('
        src=src.replace(marker,(root/'select.kt.txt').read_text()+marker)
        src=src.replace('val step = encode(text)?.let {','''val evidence = resolve(text)
        val step = if (evidence.conflict) {
            val result = topics.begin(text, language)
            val work = ((result as? Step.Dialogue)?.step as? Dialogue.Ready)?.work
            if (work != null && work.turn.decision is GodaiRouter.Decision.Standard) {
                topics.current?.let { frames.remove(it.lowercase()) }
                topics.cancel(work)
                return Result.NeedsContext
            }
            result
        } else evidence.vector?.let {
            selectForRepeatedEnding(text, it, language)''')
        src=src.replace('if (q.isNotEmpty() && q.last() in ".!?")','while (q.isNotEmpty() && q.last() in ".!?")')
    (routing/f'GodaiEmbeddingV8.{ext}').write_text(src)
