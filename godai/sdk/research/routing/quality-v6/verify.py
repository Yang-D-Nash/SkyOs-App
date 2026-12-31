"""Run in the isolated routing test directory with the two compiled drivers."""
import hashlib, json, math, os, re, subprocess
from collections import Counter
from pathlib import Path
here = Path(__file__).resolve().parent
os.chdir(here.parent)
for digest, name in (line.split() for line in (here/'sources.sha256').read_text().splitlines()):
    assert hashlib.sha256(Path(name).read_bytes()).hexdigest() == digest, name

def norm(text):
    return ' '.join(re.findall(r'\w+', text.casefold()))

def lines(path):
    return [line.split('|') for line in Path(path).read_text().splitlines()]

known = {norm(x['input'].split('|')[-1]) for x in json.loads(Path('embedding-results.json').read_text())['checks']}
for path in [*Path('.').glob('*-checks/questions.txt'), 'embedding-checks/corpus.txt',
             'v5-checks/paraphrases.txt', 'indirect-checks/contexts.txt', 'v6-checks/followups.txt']:
    known.update(norm(s) for row in lines(path) for s in row)
profiles = json.loads(Path('holdout-results.json').read_text())['profiles']
labels = list(profiles)
questions = []
pairs = {'de': [], 'en': []}
for lang, a, b in lines(here/'followups.txt'):
    pairs[lang].append((a,b))
for i, (label, *row) in enumerate(lines(here/'questions.txt')):
    assert len(row)==4 and label==(labels + ['outside']*4 + ['mixed']*4)[i]
    for j, text in enumerate(row):
        lang = 'de' if j<2 else 'en'
        questions.append(dict(text=text, label=label, lang=lang,
                              style=('direct','indirect')[j%2] if i<32 else label))
assert len(questions)==160 and all(len(p)==8 for p in pairs.values())
fresh = [q['text'] for q in questions] + [s for rows in pairs.values() for pair in rows for s in pair]
assert len(set(map(norm, fresh)))==192
assert not [s for s in fresh if norm(s) in known], [s for s in fresh if norm(s) in known]

actions = ['encode|de|'+x for x in profiles.values()] + ['encode|'+q['lang']+'|'+q['text'] for q in questions]
offset = len(actions)
runs = []
for n,q in enumerate(questions):
    target = n//4 if n<128 else None
    base = (n//16 if n<128 else n%8)*4
    group = list(range(base,base+4))
    if group[-1]==target:
        group.reverse()
    lang = q['lang']
    follow = pairs[lang][(n//4*2+n%2)%8]
    q['start'] = labels[group[-1]]
    if target is not None:
        q['follow'] = follow
    for mode in (['live','seed'] if target is not None else ['control']):
        actions.append('clear|de|-')
        for i in group:
            actions.append(f'add|{lang}|T{i}|'+profiles[labels[i]])
        for version in ('v5','v6'):
            turns = [profiles[q['start']],q['text']]
            if mode=='seed':
                turns = [profiles[q['label']]]
            if target is not None:
                turns.extend(follow)
            runs.append((n,mode,version,len(actions),len(turns)))
            for text,key in zip(turns,'ABC' if mode=='seed' else 'PABC'):
                actions.append(f'{version}|{lang}|{text}|{key}{n}')

# Exploratory after first run. Rotate the controls across all eight profile groups.
probes = []
for n in range(128,160):
    q = questions[n]
    lang = q['lang']
    for base in range(0,32,4):
        actions.append('clear|de|-')
        for i in range(base,base+4):
            actions.append(f'add|{lang}|T{i}|'+profiles[labels[i]])
        probes.append((n,base,len(actions)))
        actions.extend([f"v6|{lang}|{profiles[labels[base+3]]}|P{n}",f"v6|{lang}|{q['text']}|A{n}"])

def run(cmd):
    rows = subprocess.run(cmd,input='\n'.join(actions)+'\n',text=True,check=True,
                          stdout=subprocess.PIPE).stdout.splitlines()
    assert len(rows)==len(actions)
    return rows

cp = 'quality.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar')
swift = run(['./qualityRun'])
kotlin = run([os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp',cp,'ExecKt'])
for i in range(offset,len(actions)):
    assert swift[i]==kotlin[i], (i,actions[i],swift[i],kotlin[i])
    if actions[i].startswith(('add|','clear|')):
        assert swift[i]=='ok'

def classify(rows):
    vectors = [None if s=='-' else list(map(float,s.split(','))) for s in rows[:offset]]
    assert all(vectors[:32])
    predictions = []
    for v in vectors[32:]:
        pred = None
        if v:
            best,second = sorted([(sum(x*y for x,y in zip(v,w)),name)
                                  for name,w in zip(labels,vectors)],reverse=True)[:2]
            if best[0]>=.8 and best[0]-second[0]>=.1:
                pred = best[1]
        predictions.append(pred)
    return vectors,predictions

sv,preds = classify(swift)
kv,kpreds = classify(kotlin)
assert preds==kpreds
for a,b in zip(sv,kv):
    if not a or not b:
        assert a==b
    else:
        assert len(a)==len(b)==24 and max(abs(x-y) for x,y in zip(a,b))<1e-12
        assert all(abs(math.hypot(*v)-1)<1e-12 for v in (a,b))

counts = {}
def count(group,key):
    counts.setdefault(group,Counter())[key]+=1

for q,p in zip(questions,preds):
    q['prediction']=p
    status='abstain' if not p else 'correct' if p==q['label'] else 'wrong'
    for tag in (q['style'],q['style']+'-'+q['lang']):
        count('model-'+tag,status)

def ref(row):
    return row[2] if len(row)>2 else '-'

for n,mode,version,pos,size in runs:
    q = questions[n]
    raw = swift[pos:pos+size]
    q[version+'-'+mode] = raw
    rows = [s.split('|') for s in raw]
    group = version+'-'+mode
    count(group,'total')
    if mode!='seed':
        prior = rows.pop(0)
        assert prior[:2]==['T'+str(labels.index(q['start'])),'standard'] and ref(prior)=='-', (n,raw)
        if ref(rows[0])!='-':
            count(group,'priorReference')
    if mode=='control':
        count(group,q['style']+('-stay' if rows[0][0]==prior[0] else '-switch'))
        continue
    topic = 'T'+str(n//4)
    opened = rows[0][:2]==[topic,'standard']
    result = 'correct' if opened else 'stay' if rows[0][0]=='T'+str(labels.index(q['start'])) else 'other'
    first = opened and rows[1][0]==topic and ref(rows[1])==f'A{n}'
    both = first and rows[2][0]==topic and ref(rows[2])==f'B{n}'
    if not opened and ref(rows[1])==f'A{n}':
        count(group,'firstAfterMiss')
    for tag in (group,group+'-'+q['lang'],group+'-'+q['style']):
        count(tag,result)
        count(tag,'firstOK' if first else 'firstMiss')
        count(tag,'bothOK' if both else 'incomplete')
        if any(ref(row) not in ('-',f'{key}{n}') for key,row in zip('AB',rows[1:])):
            count(tag,'unexpectedMarker')
for n,base,pos in probes:
    q = questions[n]
    prior,answer = swift[pos:pos+2]
    assert prior==f'T{base+3}|standard|-|0'
    q.setdefault('rotation',[]).append(answer)
    count('rotation',q['style']+('-stay' if answer.split('|')[0]==prior.split('|')[0] else '-switch'))
    if ref(answer.split('|'))!='-':
        count('rotation','priorReference')
print(json.dumps(counts,indent=2))
Path('quality-v6-results.json').write_text(json.dumps(dict(actions=len(actions),parity=True,
    profiles=profiles,summary=counts,questions=questions),ensure_ascii=False,indent=2)+'\n')
