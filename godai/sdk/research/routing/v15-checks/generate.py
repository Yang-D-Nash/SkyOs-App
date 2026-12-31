"""Generate identical relation tables for the standalone V15 routers."""
from pathlib import Path
import json
root = Path('v15-checks')
labels = list(json.loads(Path('holdout-results.json').read_text())['profiles'])
rows = [line.split('|') for line in (root/'relations.txt').read_text().splitlines()]
assert list(dict.fromkeys(row[0] for row in rows)) == labels
data = '\n'.join(f'{labels.index(k)}|{a}|{b}' for k,a,b in rows)
modifiers = ' '.join(sorted(set((root/'modifiers.txt').read_text().split())))
for ext in ['kt','swift']:
    src = Path(f'GodaiEmbeddingV14.{ext}').read_text().replace('V14','V15')
    code = (root/f'model.{ext}.txt').read_text().replace('@ROWS@',data).replace('@MOD@',modifiers)
    def replace(old,new):
        global src
        assert src.count(old)==1,old
        src=src.replace(old,new)
    if ext=='kt':
        replace('val vector: List<Double>, val depth: Int)','val vector: List<Double>, val depth: Int, val aspect: Int?)')
        replace('item.vector, item.depth)','item.vector, item.depth, aspect(item))')
        replace('        private val stems =',code+'        private val stems =')
        replace('if (infer(tokens, i) == i)', 'if (relates(tokens, i, frame.aspect) || infer(tokens, i) == i)')
    else:
        replace('        let depth: Int\n    }','        let depth: Int\n        let aspect: Int?\n    }')
        replace('vector: vector, depth: item.depth)','vector: vector, depth: item.depth, aspect: Self.aspect(item))')
        replace('    private static let stems =',code+'    private static let stems =')
        replace('if Self.infer(tokens, active: i) == i', 'if Self.relates(tokens, i, frame.aspect) || Self.infer(tokens, active: i) == i')
    Path(f'GodaiEmbeddingV15.{ext}').write_text(src)
