"""Fit sparse positive log-lift weights, then select a conservative operating point."""
from collections import Counter, defaultdict
from pathlib import Path
import json, math, re, unicodedata, hashlib
root=Path(__file__).resolve().parent
routing=root.parent
profiles=json.loads((routing/'holdout-results.json').read_text())['profiles']
labels=list(profiles)
assert len(labels)==32
def normalize(text):
    return ' '.join(re.findall('[a-zäöüß]+',unicodedata.normalize('NFC',text.lower())))
def read(path):
    for line in (routing/path).read_text().splitlines():
        label,*qs=line.split('|')
        if path.startswith(('v7-','v8-')): qs=qs[1:]
        assert label in labels+['mixed','outside']
        for q in qs:
            yield normalize(q),labels.index(label) if label in labels else 32
trainpaths=['embedding-checks/corpus.txt','v5-checks/paraphrases.txt',
            'holdout-checks/questions.txt','generalization-checks/questions.txt',
            'indirect-checks/questions.txt','v7-checks/new.txt','v7-checks/final.txt','v8-checks/blind.txt']
calpaths=['v5-checks/questions.txt','quality-v6/questions.txt']
def unique(paths):
    rows={}
    for path in paths:
        for q,label in read(path):
            if q in rows: assert rows[q]==label,q
            rows[q]=label
    return rows
train=unique(trainpaths)
cal={q:y for q,y in unique(calpaths).items() if q not in train}
def features(word):
    if len(word)<3: return set()
    return {word}|{'~'+word[i:i+4] for i in range(len(word)-3) if len(word)>4}
counts=defaultdict(Counter)
sizes=Counter(train.values())
assert len(sizes)==33
for q,y in train.items():
    for key in set().union(*(features(w) for w in q.split())): counts[key][y]+=1
weights={}
for key,freq in sorted(counts.items()):
    # Discard ubiquitous features. Shrink rare observations and quantize for both runtimes.
    if len(freq)>8: continue
    total=sum(freq.values())
    row={}
    for y,n in sorted(freq.items()):
        lift=(n+1)/(total+33)*((len(train)+33)/(sizes[y]+1))
        value=round(100*math.log(lift)*n/(n+1))
        if value>0: row[y]=value
    if row: weights[key]=row

def scores(q):
    result=[0]*33
    for word in set(q.split()):
        part=Counter()
        for key in features(word):
            for y,value in weights.get(key,{}).items():
                if key.startswith('~'): part[y]+=value
                else: result[y]+=2*value
        for y,value in part.items(): result[y]+=min(170,value//2)
    return result

def decide(row,minimum,margin):
    best=max(range(33),key=row.__getitem__)
    second=max(x for i,x in enumerate(row) if i!=best)
    if best==32 or row[best]<minimum or row[best]-second<margin or second>=minimum: return None
    return best

def evaluate(pairs,minimum,margin):
    c=Counter()
    for row,y in pairs:
        p=decide(row,minimum,margin)
        c['abstain' if p is None else 'correct' if y==p else 'wrong']+=1
    return dict(c)
pairs=[(scores(q),y) for q,y in cal.items()]
def grid():
    for minimum in range(90,401,20):
        for margin in range(50,minimum+1,20):
            c=evaluate(pairs,minimum,margin)
            yield (c.get('correct',0)-5*c.get('wrong',0),-c.get('wrong',0),minimum,margin)
_,_,minimum,margin=max(grid())
stats=dict(training=len(train),sizes=dict(sorted(sizes.items())),calibration=len(cal),features=len(weights),
           minimum=minimum,margin=margin,standalone=evaluate(pairs,minimum,margin))
if __name__=='__main__':
    print(stats)
    (root/'fit.json').write_text(json.dumps(stats,indent=2)+'\n')
    rows=[key+' '+' '.join(f'{i}:{n}' for i,n in row.items()) for key,row in weights.items()]
    chunks=['\n'.join(rows[i:i+600]) for i in range(0,len(rows),600)]
    assert max(len(c.encode()) for c in chunks)<60000
    for ext in ['kt','swift']:
        src=(routing/f'GodaiEmbeddingV9.{ext}').read_text().replace('V9','V10')
        body=(root/f'model.{ext}.txt').read_text().replace('@MIN@',str(minimum)).replace('@GAP@',str(margin))
        body=body.replace('@DATA@','""",\n"""'.join('\n'+c+'\n' for c in chunks))
        if ext=='swift':
            marker='    public static func encode('
            old='return Evidence(GodaiLocalEmbedding.encode(question ? line + "?" : text))'
            new='''if let base = GodaiLocalEmbedding.encode(question ? line + "?" : text) {
            return Evidence(base)
        }
        guard question, words.count >= 4, words.isDisjoint(with: ["and","und","between","zwischen"]),
              let index = learnedClass(line) else { return Evidence() }
        return Evidence(domains[index].vector)'''
        else:
            marker='        fun encode('
            old='return Evidence(GodaiLocalEmbedding.encode(if (question) line + "?" else text))'
            new='''GodaiLocalEmbedding.encode(if (question) line + "?" else text)?.let { return Evidence(it) }
            if (!question || words.size < 4 || words.any { it in setOf("and","und","between","zwischen") })
                return Evidence()
            val index = learnedClass(line) ?: return Evidence()
            return Evidence(domains[index].vector)'''
        assert src.count(marker)==src.count(old)==1
        assert [x.split('|')[0] for x in src.splitlines() if x.count('|')==3 and x.split('|')[0] in profiles.values()]==list(profiles.values())
        (routing/f'GodaiEmbeddingV10.{ext}').write_text(src.replace(marker,body+marker).replace(old,new))
