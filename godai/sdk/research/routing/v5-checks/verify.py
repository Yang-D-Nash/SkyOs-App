"""Frozen V4/V5 comparison with the existing holdout drivers. Run in the local test workspace."""
import hashlib, json, math, os, re, subprocess, sys
from pathlib import Path
from collections import Counter

root=Path(__file__).resolve().parent
routing=root.parent
prior=json.loads((routing/'holdout-results.json').read_text())
profiles=prior['profiles']
labels=list(profiles)
assert len(labels)==32
for line in (root/'model.sha256').read_text().splitlines():
    digest,name=line.split()
    assert hashlib.sha256((routing/name).read_bytes()).hexdigest()==digest
raw=(root/'questions.txt').read_bytes()
sha=hashlib.sha256(raw).hexdigest()
assert sha=='2d51cb9b99de00209e2221002723983e047eef2896ceed367f14e742ab106de3'
def norm(s):
    return ' '.join(re.findall(r'\w+',s.casefold()))
known={norm(q['text']) for q in prior['questions']}
known.update(norm(x) for line in (routing/'embedding-checks/corpus.txt').read_text().splitlines()
             for x in line.split('|')[1:])
known.update(norm(row['input'].split('|')[-1]) for row in json.loads(
    (routing/'embedding-results.json').read_text())['checks'])
previous=json.loads((routing/'generalization-v3.json').read_text())
known.update(norm(q['text']) for q in previous['questions'])
known.update(norm(phrase) for line in (routing/'indirect-checks/contexts.txt').read_text().splitlines() for phrase in line.split('|'))
previous=json.loads((routing/'indirect-v4.json').read_text())
known.update(norm(q['text']) for q in previous['questions'])
known.update(norm(phrase) for line in (root/'paraphrases.txt').read_text().splitlines() for phrase in line.split('|'))
fresh=[]
for i,line in enumerate(raw.decode().splitlines()):
    label,*texts=line.split('|')
    assert len(texts)==4 and label==(labels[i] if i<32 else 'outside' if i<36 else 'mixed')
    for j,text in enumerate(texts):
        assert norm(text) not in known, text
        known.add(norm(text))
        fresh.append(dict(text=text,language='de' if j<2 else 'en',expected=label,
                          style=('direct' if j%2==0 else 'indirect') if i<32 else label))
assert len(fresh)==160
def evaluate(questions,version):
    actions=['encode|'+x for x in profiles.values()]+['encode|'+q['text'] for q in questions]
    offset=len(actions)
    results=[dict((k,q[k]) for k in ('text','expected','style','language')) for q in questions]
    for q in results[:128]:
        i=labels.index(q['expected'])
        group=list(range(i//4*4,i//4*4+4))
        if group[-1]==i: group.reverse()
        actions.append('clear')
        actions.extend(f'add|T{j}|'+profiles[labels[j]] for j in group)
        actions.append('ask|'+q['language']+'|'+q['text'])
        q['start']=labels[group[-1]]
    base='holdoutV4' if version=='v4' else 'holdoutV5'
    cp=base+'.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar')
    def run(cmd):
        rows=subprocess.run(cmd,input='\n'.join(actions)+'\n',text=True,check=True,stdout=subprocess.PIPE).stdout.splitlines()
        assert len(rows)==len(actions)
        return rows
    swift=run(['./'+base+'Run'])
    kotlin=run([os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp',cp,'ExecKt'])
    assert swift[offset:]==kotlin[offset:]
    vectors=[]
    for a,b in zip(swift[:offset],kotlin[:offset]):
        if '-' in (a,b):
            assert a==b
            vectors.append(None)
        else:
            x,y=([float(v) for v in z.split(',')] for z in (a,b))
            assert len(x)==len(y)==24 and abs(math.hypot(*x)-1)<1e-12
            assert max(abs(u-v) for u,v in zip(x,y))<1e-12
            vectors.append(x)
    assert all(vectors[:32])
    for n,q in enumerate(results):
        v=vectors[32+n]
        pred=None
        if v:
            scores=sorted([(sum(x*y for x,y in zip(v,w)),name)
                           for name,w in zip(labels,vectors[:32])],reverse=True)
            best,second=scores[:2]
            if best[0]>=.8 and best[0]-second[0]>=.10: pred=best[1]
        q['prediction']=pred
        q['model']='abstain' if pred is None else 'correct' if pred==q['expected'] else 'wrong'
        if n<128:
            p=offset+n*6
            assert swift[p:p+5]==['ok']*5
            name=swift[p+5]
            end=None if name=='-' else labels[int(name[1:])]
            q['end']=end
            q['router']='abstain' if end in (None,q['start']) else 'correct' if end==q['expected'] else 'wrong'
    summary={}
    for group in ('all','direct','indirect','de','en','mixed','outside'):
        rows=results[:128] if group=='all' else [q for q in results if group==q['style'] or
                (group==q['language'] and q['expected'] in labels)]
        summary[group]={k:dict(Counter(q[k] for q in rows)) for k in ('model','router') if k in rows[0]}
    print(version,summary)
    return dict(model_version=version,questions=results,summary=summary)
def save(name,report):
    Path(name+'.json').write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n')
if '--baseline' in sys.argv:
    baseline=evaluate(previous['questions'],'v4')
    assert all(a['prediction']==b['prediction'] and a.get('end')==b.get('end')
               for a,b in zip(baseline['questions'],previous['questions']))
    save('v5-baseline',dict(sha256=sha,**evaluate(fresh,'v4')))
save('v5-results',dict(sha256=sha,**evaluate(fresh,'v5')))
