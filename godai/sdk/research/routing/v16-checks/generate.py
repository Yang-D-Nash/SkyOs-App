"""Compile reusable actions into the frozen V15 relation format."""
from pathlib import Path
import json
root=Path('v16-checks')
labels=list(json.loads(Path('holdout-results.json').read_text())['profiles'])
def lines(path):
    return [s.split('|') for s in path.read_text().splitlines()]
concepts={k:set(v.split()) for k,v in lines(root/'concepts.txt')}
roles=lines(root/'roles.txt')
assert {k for k,_,_ in roles}==set(labels)
assert set(concepts)=={c for _,_,keys in roles for c in keys.split()}
data=[]
for k,nouns,keys in roles:
    predicates=set().union(*(concepts[c] for c in keys.split()))
    data.append(str(labels.index(k))+'|'+' '.join(sorted(set(nouns.split())))+'|'+' '.join(sorted(predicates)))
extra=' '.join(sorted(set((root/'extra.txt').read_text().split())))
for ext in ('swift','kt'):
    src=Path('GodaiEmbeddingV15.'+ext).read_text().replace('V15','V16')
    def replace(old,new):
        global src
        assert src.count(old)==1,old
        src=src.replace(old,new)
    code=(root/f'model.{ext}.txt').read_text().replace('@ROWS@','\n'.join(data)).replace('@EXTRA@',extra)
    if ext=='swift':
        marker='    private static let relations:'
        replace('        let aspect: Int?','        let aspect: Int?\n        let role: Int?')
        replace('aspect: Self.aspect(item))','aspect: Self.aspect(item), role: Self.role(item, vector))')
        replace('if Self.relates(tokens, i, frame.aspect)', 'if Self.transfer(tokens, i, frame.role) || Self.relates(tokens, i, frame.aspect)')
    else:
        marker='        private val relations ='
        replace('val aspect: Int?)','val aspect: Int?, val role: Int?)')
        replace('item.depth, aspect(item))','item.depth, aspect(item), role(item, item.vector))')
        replace('if (relates(tokens, i, frame.aspect)', 'if (transfer(tokens, i, frame.role) || relates(tokens, i, frame.aspect)')
    replace(marker,code+marker)
    Path('GodaiEmbeddingV16.'+ext).write_text(src)
