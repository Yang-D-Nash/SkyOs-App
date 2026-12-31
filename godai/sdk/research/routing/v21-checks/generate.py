"""Generate both V21 implementations from frozen V20. No training or I/O outside routing."""
from pathlib import Path
import re
def edit(old,new):
    global s
    assert s.count(old)==1,old
    s=s.replace(old,new)
# Extend only the relevant noun classes, never the global action vocabulary.
actions={'wurzeln':'einkürzen beschneiden prune transplant umpflanzen','lernstoff':'sortieren ordnen sort organize organise','melody':'transpose transponieren','mond':'revolve revolves','pedal':'repair reparieren','markers':'lock sperren unlock entsperren'}
extras='täglich zwischendurch regelmäßig radikal downwards upwards backwards rückwärts selbst myself mehrfach routinely daily periodically'
for ext in ['swift','kt']:
    s=Path(f'GodaiEmbeddingV20.{ext}').read_text().replace('V20','V21')
    # Extract the shared relation table only, excluding unrelated vocabulary blocks.
    table, = re.findall(r'private (?:static let roles: \[Relation\]|val roles) = """(.*?)"""', s, re.S)
    for key,verbs in actions.items():
        row, = [line for line in table.splitlines() if line and key in line.split('|')[1].split()]
        edit(row,row+' '+verbs)
    if ext=='swift':
        edit('public let depth: Int','public let depth: Int\n        fileprivate let carried: (Int,Int)?')
        edit('_ contextual: Bool) {','_ contextual: Bool, _ carried: (Int,Int)?) {\n            self.carried = carried')
        edit('frame.depth < 2, let profile','frame.depth < 4, let profile')
        edit('if Self.continuation19','if frame.depth >= 2 { return Self.implied(tokens, i, frame) }\n        if Self.continuation19')
        edit('guard frame.depth == 1, frame.agreement','guard (1...3).contains(frame.depth), frame.agreement')
        edit('let w = tokens.filter { !incidental.contains($0) }\n        guard w.count == 4','''var w = tokens.filter { !incidental.contains($0) && !adjuncts.contains($0) }
        if w.count == 5 && ["and","und"].contains(w[0]) && (enModal.contains(w[1]) || deModal.contains(w[1])) { w.removeFirst() }
        if w.count == 6 && w.suffix(2) == ["every","morning"] { w.removeLast(2) }
        guard w.count == 4''')
        edit('    private static func implied(',f'''    private static let adjuncts = Set("{extras}".components(separatedBy: " "))
    private static func implied(''')
        edit('let item = Request(work, topic, ref, vector, depth, contextual)','''// Only a validated predicate may carry the grammatical focus into the next reply.
        var carried: (Int,Int)?
        if contextual, let previous, let id = previous.role, case .standard(let original) = work.turn.decision,
           Self.implied(Self.tokens17(original), Self.roles[id].domain, previous) {
            carried = (id,previous.agreement)
        }
        let item = Request(work, topic, ref, vector, depth, contextual, carried)''')
        edit('role: Self.role(item, vector), agreement: Self.agreement(item)','role: item.carried?.0 ?? Self.role(item, vector), agreement: item.carried?.1 ?? Self.agreement(item)')
    else:
        edit('val resolvedByContext: Boolean) {','val resolvedByContext: Boolean, internal val carried: Pair<Int,Int>?) {')
        edit('frame.depth >= 2) return false','frame.depth >= 4) return false')
        edit('if (continuation19','if (frame.depth >= 2) return implied(tokens, i, frame)\n        if (continuation19')
        edit('frame.depth != 1 || frame.agreement','frame.depth !in 1..3 || frame.agreement')
        edit('val w = tokens.filterNot { it in incidental }\n            if (w.size != 4','''var w = tokens.filterNot { it in incidental || it in adjuncts }
            if (w.size == 5 && w[0] in listOf("and","und") && (w[1] in enModal || w[1] in deModal)) w = w.drop(1)
            if (w.size == 6 && w.takeLast(2) == listOf("every","morning")) w = w.dropLast(2)
            if (w.size != 4''')
        edit('        private fun implied(',f'''        private val adjuncts = "{extras}".split(" ").toSet()
        private fun implied(''')
        edit('val item = Request(work, topic, ref, vector, depth, contextual)','''// Only a validated predicate may carry the grammatical focus into the next reply.
        val carried = if (contextual && previous?.role != null && decision is GodaiRouter.Decision.Standard &&
            implied(tokens17(decision.original), roles[previous.role].domain, previous)) previous.role to previous.agreement else null
        val item = Request(work, topic, ref, vector, depth, contextual, carried)''')
        edit('role(item, item.vector), agreement(item)','item.carried?.first ?: role(item, item.vector), item.carried?.second ?: agreement(item)')
    Path(f'GodaiEmbeddingV21.{ext}').write_text(s)
