"""Fit topic-specific stems and dialogue openings from synthetic examples only."""
from pathlib import Path
from collections import defaultdict, Counter
import sys
sys.path.insert(0,'v10-checks')
import train
root=Path('v14-checks')
owners=defaultdict(set)
starts=defaultdict(Counter)
frequency=Counter()
def observe(label,q,follow=False):
    tokens=train.normalize(q).split()
    if not tokens: return
    for n in (1,2):
        starts[' '.join(tokens[:n])][follow]+=1
    for w in set(tokens):
        if len(w)>=4:
            frequency[w]+=1
            owners[w].add(label)
            if len(w)>=6:
                owners[w[:5]+'*'].add(label)
                frequency[w[:5]+'*']+=1
def rows(name):
    for line in Path(name+'.txt').read_text().splitlines():
        yield line.split('|')
for q,i in train.train.items(): observe(i,q)
for k,*qs in rows('intelligence-v13/questions'):
    assert len(qs)==8
    for j,q in enumerate(qs): observe(train.labels.index(k) if j<6 else 32,q,j in (4,5))
for k,lang,*qs in rows('v12-checks/context'):
    for q in qs: observe(train.labels.index(k),q,True)
for k,*qs in rows('v13-checks/fresh'):
    for q in qs: observe(train.labels.index(k),q,True)
for name in ['grammar-words','actions','qualifiers','generic']:
    observe(32,Path('v13-checks/'+name+'.txt').read_text())
for k,s in rows('v13-checks/lexicon'):
    observe(train.labels.index(k),s)
openings=sorted(k for k,c in starts.items() if c[True]>=3 and c[True]>=2*c[False])
bags=[' '.join(sorted(w for w,s in owners.items() if s=={i} and frequency[w]>=2)) for i in range(32)]
print(openings,sum(len(s.split()) for s in bags))
for ext in ('swift','kt'):
    src=Path('GodaiEmbeddingV13.'+ext).read_text().replace('V13','V14')
    body=(root/('model.'+ext+'.txt')).read_text().replace('@BAGS@','\n'.join(bags)).replace('@START@','|'.join(openings))
    def inject(marker,new):
        global src
        assert src.count(marker)==1,marker
        src=src.replace(marker,new+marker)
    if ext=='swift':
        inject('    private static func candidate(',body)
        inject('        if !explicit && (confidence', '''        if Self.infer(tokens, active: i) == i { return true }
''')
        src=src.replace('let index = learnedClass(line) else','let index = learnedClass(line) ?? infer(line.split(separator: " ").map(String.init), active: nil) else')
    else:
        inject('        private fun candidate(',body)
        inject('        if (!explicit && (confidence','''        if (infer(tokens, i) == i) return true
''')
        src=src.replace('val index = learnedClass(line) ?: return Evidence()',"""val index = learnedClass(line) ?: infer(line.split(' '), null) ?: return Evidence()""")
    Path('GodaiEmbeddingV14.'+ext).write_text(src)
