"""Generate standalone V12 sources using the verified V11 implementation."""
from pathlib import Path
import json
root=Path(__file__).resolve().parent
routing=root.parent
profiles=json.loads((routing/'holdout-results.json').read_text())['profiles']
pairs=[row.split('|') for row in (root/'cues.txt').read_text().splitlines()]
assert [name for name,_ in pairs]==list(profiles)
hints='\n'.join(words for _,words in pairs)
fill=' '.join((root/'fillers.txt').read_text().split())
for ext in ('swift','kt'):
    s=(routing/f'GodaiEmbeddingV11.{ext}').read_text().replace('V11','V12')
    body=(root/f'context.{ext}.txt').read_text()
    def sub(a,b):
        global s
        assert s.count(a)==1,(a,s.count(a))
        s=s.replace(a,b)
    if ext=='swift':
        sub('    public func begin(',body+'    public func begin(')
        sub('        public let depth: Int','        public let resolvedByContext: Bool\n        public let depth: Int')
        sub('_ depth: Int) {','_ depth: Int, _ contextual: Bool) {\n            self.resolvedByContext = contextual')
        sub('        if case .specific = link {','''        let contextual = canResolve(text, confidence, link)
        recentKey = nil
        if contextual {
            step = topics.begin(text, language: language)
            if case .dialogue(.ready(let work)) = step, case .standard = work.turn.decision,
               before == topics.current {
                return wrap(step, .specific, contextual: true)
            }
        } else if case .specific = link {''')
        sub('_ link: Link) -> Result {','_ link: Link, contextual: Bool = false) -> Result {')
        sub('Request(work, topic, ref, vector, depth)','Request(work, topic, ref, vector, depth, contextual)')
        sub('            frames[item.topic.lowercased()] =','            recentKey = item.topic.lowercased()\n            frames[item.topic.lowercased()] =')
        sub('        return wrap(topics.reply','        recentKey = nil\n        return wrap(topics.reply')
        sub('private func reset() { pending','private func reset() { recentKey = nil; pending')
        sub('        profiles[key] = vector','        recentKey = nil\n        profiles[key] = vector')
        sub('        profiles[key] = nil','        recentKey = nil\n        profiles[key] = nil')
    else:
        sub('    companion object {',body+'''    companion object {
        private val hints = """
@HINTS@
""".trim().lines().map { it.split(' ').toSet() }
        private val fillers = "@FILL@".split(' ').toSet()''')
        sub('val depth: Int) {','val depth: Int, val resolvedByContext: Boolean) {')
        sub('        val step = if (link(text) is Link.Specific) {','''        val relation = link(text)
        val contextual = canResolve(text, confidence, relation)
        recentKey = null
        val step = if (contextual) {
            val result = topics.begin(text,language)
            val work = ((result as? Step.Dialogue)?.step as? Dialogue.Ready)?.work
            if (work?.turn?.decision is GodaiRouter.Decision.Standard && before == topics.current)
                return wrap(result,Link.Specific,true)
            result
        } else if (relation is Link.Specific) {''')
        sub('before == topics.current) link(text)', 'before == topics.current) relation')
        sub('private fun wrap(step: Step, link: Link)', 'private fun wrap(step: Step, link: Link, contextual: Boolean = false)')
        sub('Request(work, topic, ref, vector, depth)','Request(work, topic, ref, vector, depth, contextual)')
        sub('            frames[item.topic.lowercase()] =','            recentKey = item.topic.lowercase()\n            frames[item.topic.lowercase()] =')
        sub('answer: String): Result =\n        wrap(topics.reply(prompt, answer), Link.None)','''answer: String): Result {
        recentKey = null
        return wrap(topics.reply(prompt, answer), Link.None)
    }''')
        sub('private fun reset() { pending','private fun reset() { recentKey = null; pending')
        sub('        profiles[key] = vector','        recentKey = null\n        profiles[key] = vector')
        sub('        profiles.remove(key)','        recentKey = null\n        profiles.remove(key)')
    (routing/f'GodaiEmbeddingV12.{ext}').write_text(s.replace('@HINTS@',hints).replace('@FILL@',fill))
