"""Frozen V2 evaluation. No training and no adaptation to the questions."""
import hashlib, json, math, os, re, subprocess
from collections import Counter
from pathlib import Path

root = Path(__file__).resolve().parent
routing = root.parent
# The original report is a frozen baseline and must never be relabelled as a V3 run.
if 'topic24-v2' not in (routing/'GodaiLocalEmbedding.swift').read_text():
    raise SystemExit('For V3 use generalization-checks/verify.py. This driver is reserved for V2.')
raw = (root/'questions.txt').read_bytes()
digest = hashlib.sha256(raw).hexdigest()
assert digest == 'ec004fafc1b9b41c3f300ffcd16a8bd90a02cdb02578c31d7b7cf7ab1c486226'
corpus = (routing/'embedding-checks/corpus.txt').read_text().splitlines()
labels = [row.split('|')[0] for row in corpus]
old = json.loads((routing/'embedding-results.json').read_text())['checks']
profiles = [old[5*i]['input'].split('|')[2] for i in range(32)]
assert len(labels)==len(set(profiles))==32
def normalize(text):
    return ' '.join(re.findall(r'\w+', text.casefold()))
known = {normalize(row['input'].split('|')[-1]) for row in old}
known.update(normalize(phrase) for line in corpus for phrase in line.split('|')[1:])
questions = []
for i,line in enumerate(raw.decode().splitlines()):
    label, *texts = line.split('|')
    assert len(texts)==4 and label==(labels[i] if i<32 else 'outside' if i<36 else 'mixed')
    for j,text in enumerate(texts):
        assert normalize(text) not in known, text
        known.add(normalize(text))
        questions.append(dict(text=text, language='de' if j<2 else 'en', expected=label,
                              style=('direct' if j%2==0 else 'indirect') if i<32 else label))
assert len(questions)==160
# Use neutral session names and the original batches of four. Target never starts active.
def slot(i):
    return 'T'+str(i)
actions=['encode|'+x for x in profiles]+['encode|'+row['text'] for row in questions]
for row in questions[:128]:
    i=labels.index(row['expected'])
    group=list(range(i//4*4,i//4*4+4))
    if group[-1]==i:
        group.reverse()
    actions.append('clear')
    actions.extend('add|'+slot(j)+'|'+profiles[j] for j in group)
    actions.append('ask|'+row['language']+'|'+row['text'])
    row['start']=labels[group[-1]]
commands = [['./holdoutRun'],[os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp',
    'holdout.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar'),'ExecKt']]
def run(cmd):
    lines=subprocess.run(cmd,input='\n'.join(actions)+'\n',text=True,check=True,stdout=subprocess.PIPE).stdout.splitlines()
    assert len(lines)==len(actions)
    return lines
swift,kotlin=map(run,commands)
vectors=[]
max_diff=0
for a,b in zip(swift[:192],kotlin[:192]):
    if a=='-' or b=='-':
        assert a==b
        vectors.append(None)
    else:
        x,y=([float(z) for z in line.split(',')] for line in (a,b))
        assert len(x)==len(y)==24 and abs(math.hypot(*x)-1)<1e-12
        diff=max(abs(u-v) for u,v in zip(x,y))
        assert diff<1e-12
        max_diff=max(max_diff,diff)
        vectors.append(x)
assert all(vectors[:32]) and swift[192:]==kotlin[192:]
def outcome(label,target):
    return 'correct' if label==target else 'abstain' if label is None else 'wrong'
for n,row in enumerate(questions):
    target=row['expected']
    vector=vectors[32+n]
    pred=None
    if vector:
        scores=sorted([(sum(x*y for x,y in zip(vector,w)),label)
                       for label,w in zip(labels,vectors[:32])],reverse=True)
        best,runner=scores[:2]
        row.update(cosine=best[0],margin=best[0]-runner[0])
        if best[0]>=.80 and best[0]-runner[0]>=.10:
            pred=best[1]
    row['prediction']=pred
    row['model']=outcome(pred,target)
    if n<128:
        block=swift[192+6*n:198+6*n]
        assert block[:5]==['ok']*5
        end=block[5]
        final=labels[int(end[1:])] if end!='-' else None
        row['end']=final
        row['router']=outcome(None if final==row['start'] else final,target)
def counts(rows,key):
    return dict(Counter(r[key] for r in rows))
summary={}
for group in ['all','direct','indirect','de','en','outside','mixed']:
    rows=questions[:128] if group=='all' else [q for q in questions if group in (q['style'],q['language']) and
                                               (group in ('outside','mixed') or q['expected'] in labels)]
    summary[group]={'n':len(rows),'model':counts(rows,'model')}
    if group not in ('outside','mixed'):
        summary[group]['router']=counts(rows,'router')
print(summary,'maxDiff',max_diff)
for q in questions:
    if 'wrong' in (q['model'],q.get('router')) or q.get('router',q['model'])!=q['model']:
        print(q['text'],q['expected'],q['prediction'],q.get('end'))
report=dict(questions_sha256=digest, model='godai-de-en-topic24-v2',profiles=dict(zip(labels,profiles)),
            max_coordinate_difference=max_diff,summary=summary,questions=questions)
Path('holdout-results.json').write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n')
