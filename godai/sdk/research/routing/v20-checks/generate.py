"""Offline supervised distributional embeddings. No runtime learning."""
from pathlib import Path
from collections import Counter,defaultdict
import sys,json,math,hashlib
sys.path.insert(0,'v10-checks')
import train
root=Path('v20-checks')
docs=dict(train.train)
def add(q,k):
    key=train.normalize(q)
    if key in docs and docs[key]!=k:docs[key]=32
    else:docs[key]=k
for f in ['intelligence-v13/questions.txt','intelligence-v18/questions.txt']:
    for row in Path(f).read_text().splitlines():
        label,*qs=row.split('|')
        for q in qs[:4]:add(q,train.labels.index(label))
        add(qs[-1],32)
scenes=(root/'scenes.txt').read_text().splitlines()
for k,line in enumerate(scenes):
    label,*groups=line.split('|')
    assert train.labels[k]==label and len(groups)==4
    for q in groups:add(q,k)
assert len(scenes)==32
stop=set((root/'stop.txt').read_text().split())
def terms(q):
    return sorted({w for w in q.split() if len(w)>=3 and w not in stop})
def keys(w):
    yield w
    if len(w)>=6:yield w[:5]+'*'
counts=defaultdict(Counter)
context=defaultdict(Counter)
for q,y in sorted(docs.items()):
    words=terms(q)
    for w in words:
        for t in keys(w):
            counts[t][y]+=1
            if len(words)>1:
                for v in words:
                    if v!=w:context[t][v]+=1/(len(words)-1)
# First project term observations onto topic probabilities with a shrinkage prior.
base={t:{i:c/(sum(row.values())+0.6) for i,c in row.items()} for t,row in counts.items()}
# Pool neighbouring words once. Downweight shared and ambiguous tokens.
rows=[]
for t,vec in sorted(base.items()):
    if len(vec)>6:continue
    pooled=Counter()
    for v,n in sorted(context[t].items()):
        for i,x in base[v].items():pooled[i]+=n*x
    den=sum(context[t].values()) or 1
    weights={i:round(100*(.72*vec.get(i,0)+.28*pooled[i]/den)) for i in range(33)}
    fields=[f'{i}:{x}' for i,x in weights.items() if x>=18]
    if fields:rows.append(t+' '+' '.join(fields))
chunks=[]
for row in rows:
    if not chunks or len(chunks[-1].encode())+len(row.encode())>24000:chunks.append('')
    chunks[-1]+=row+'\n'
print(len(docs),len(rows),len(chunks))
for ext in ('swift','kt'):
    src=Path(f'GodaiEmbeddingV19.{ext}').read_text().replace('V19','V20')
    code=(root/f'model.{ext}.txt').read_text().replace('@DATA@',',\n'.join('"""\n'+c+'"""' for c in chunks))
    marker='    private static func candidate(' if ext=='swift' else '        private fun candidate('
    assert src.count(marker)==1
    src=src.replace(marker,code+marker)
    if ext=='swift':
        src=src.replace('let anchor = covered(words)', 'let anchor = semantic(words) == index || covered(words)')
        src=src.replace('infer(line.split(separator: " ").map(String.init), active: nil) else','infer(line.split(separator: " ").map(String.init), active: nil) ?? semantic(words) else')
    else:
        src=src.replace('val anchor = covered(words)', 'val anchor = semantic(words) == index || covered(words)')
        src=src.replace("infer(line.split(' ').filter { it.isNotEmpty() }, null) ?: return Evidence()", "infer(line.split(' ').filter { it.isNotEmpty() }, null) ?: semantic(words) ?: return Evidence()")
    assert src.count('semantic(words)')==2
    Path(f'GodaiEmbeddingV20.{ext}').write_text(src)
paths=train.trainpaths+['v10-checks/train.py','intelligence-v13/questions.txt','intelligence-v18/questions.txt','holdout-results.json']
(root/'training.sha256').write_text(''.join(f'{hashlib.sha256(Path(p).read_bytes()).hexdigest()}  {p}\n' for p in paths))
