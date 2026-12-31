"""Generate V19 without changing V18 or the 24-dimensional space."""
from pathlib import Path
import json
root=Path('v19-checks')
labels=list(json.loads(Path('holdout-results.json').read_text())['profiles'])
rows=[line.split('|') for line in (root/'coverage.txt').read_text().splitlines()]
assert [r[0] for r in rows]==labels
data=[]
for k,terms,pairs in rows:
    assert all(len(set(p.split()))==2 for p in pairs.split(','))
    data.append(' '.join(sorted(set(terms.split())))+'|'+pairs)
details=' '.join(sorted(set((root/'details.txt').read_text().split())))
for ext in ('swift','kt'):
    src=Path(f'GodaiEmbeddingV18.{ext}').read_text().replace('V18','V19')
    def replace(old,new):
        global src
        assert src.count(old)==1,old
        src=src.replace(old,new)
    code=(root/f'model.{ext}.txt').read_text().replace('@DATA@','\n'.join(data)).replace('@DETAIL@',details)
    if ext=='swift':
        marker='    private static func candidate('
        replace('if Self.implied(tokens, i, frame)', 'if Self.continuation19(tokens, i) || Self.implied(tokens, i, frame)')
        replace('let anchor = hits >= 3','let anchor = covered(words) == index || hits >= 3')
        before='        if let base = GodaiLocalEmbedding.encode(question'
        replace(before,'''        if question, let index = covered(words) { return Evidence(domains[index].vector) }
'''+before)
    else:
        marker='        private fun candidate('
        replace('if (implied(tokens, i, frame)', 'if (continuation19(tokens, i) || implied(tokens, i, frame)')
        replace('val anchor = hits >= 3','val anchor = covered(words) == index || hits >= 3')
        before='            GodaiLocalEmbedding.encode(if (question)'
        replace(before,'''            if (question) covered(words)?.let { return Evidence(domains[it].vector) }
'''+before)
        replace("infer(line.split(' '), null)","infer(line.split(' ').filter { it.isNotEmpty() }, null)")
    replace(marker,code+marker)
    Path(f'GodaiEmbeddingV19.{ext}').write_text(src)
