"""Local comparison with the frozen V6 protocol. Run only in a scratch directory."""
import os, json, math, subprocess, re, sys, hashlib
from pathlib import Path
from collections import Counter

root = Path(__file__).resolve().parent
os.chdir(root.parent)
for manifest in ['quality-v6/sources.sha256','v7-checks/frozen.sha256','v7-checks/inputs.sha256','v8-checks/frozen.sha256','v8-checks/inputs.sha256']:
    for row in Path(manifest).read_text().splitlines():
        digest,name=row.split()
        assert hashlib.sha256(Path(name).read_bytes()).hexdigest()==digest,name

def run(name,actions):
    cp=name+'.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar')
    for cmd in [['./'+name+'Run'],[os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp',cp,'ExecKt']]:
        rows=subprocess.run(cmd,input='\n'.join(actions)+'\n',text=True,stdout=subprocess.PIPE,check=True).stdout.splitlines()
        assert len(rows)==len(actions)
        yield rows

sys.path.insert(0,str(root.parent/'v6-checks'))
from verify import cases
state=list(run('v8State',[x[0] for x in cases]))
for i,(action,expected,vec) in enumerate(cases):
    for platform in state:
        result=platform[i]
        if '|ready|' in result:
            result,data=result.rsplit('|',1)
            if vec is None:
                assert data=='-',action
            else:
                values=list(map(float,data.split(',')))
                assert len(values)==len(vec) and max(abs(x-y) for x,y in zip(values,vec))<1e-12
        assert result==expected,(action,result,expected)
print('state',len(cases))

def lines(path):
    return [s.split('|') for s in Path(path).read_text().splitlines()]

def norm(s):
    return ' '.join(re.findall(r'\w+',s.casefold()))

profiles=json.loads(Path('holdout-results.json').read_text())['profiles']
labels=list(profiles)
old=[(label,'de' if j<2 else 'en',q) for label,*row in lines('quality-v6/questions.txt') for j,q in enumerate(row)]
fresh=lines(root.parent/'v7-checks/new.txt')
newlinks=lines(root.parent/'v7-checks/new-links.txt')
known={norm(x) for path in [*Path('.').glob('*-checks/questions.txt'),'quality-v6/questions.txt',
       'quality-v6/followups.txt','v6-checks/followups.txt','embedding-checks/corpus.txt',
       'v5-checks/paraphrases.txt','indirect-checks/contexts.txt'] for row in lines(path) for x in row}
newtexts=[q for _,_,q in fresh]+[q for _,*pair in newlinks for q in pair]
final=lines(root.parent/'v7-checks/final.txt')
final_links=lines(root.parent/'v7-checks/final-links.txt')
assert [row[0] for row in final]==[row[0] for row in fresh]
newtexts += [q for _,_,q in final]+[q for _,*pair in final_links for q in pair]
assert len(set(map(norm,newtexts)))==160
assert not [q for q in newtexts if norm(q) in known], [q for q in newtexts if norm(q) in known]
assert [row[0] for row in fresh]==labels+['outside']*8+['mixed']*8

blind=lines(root/'blind.txt')
assert [row[0] for row in blind]==labels+['outside']*16+['mixed']*16
assert len(set(norm(q) for _,_,q in blind))==64
known.update(map(norm,newtexts))
assert not [q for _,_,q in blind if norm(q) in known]
def measure(driver,questions,links):
    actions=['encode|de|'+x for x in profiles.values()]+['encode|'+lang+'|'+q for _,lang,q in questions]
    offset=len(actions)
    records=[]
    indices=Counter()
    for n,(label,lang,q) in enumerate(questions):
        target=labels.index(label) if label in labels else None
        record=dict(text=q,expected=label,lang=lang)
        records.append(record)
        if target is not None:
            pair=[p for l,*p in links if l==lang][indices[lang]%8]
            indices[lang]+=1
            record['follow']=pair
        for base in ([target//4*4] if target is not None else range(0,32,4)):
            group=list(range(base,base+4))
            if group[-1]==target: group.reverse()
            for mode in (['live','seed'] if target is not None else ['control']):
                actions.append('clear|de|-')
                actions.extend(f'add|{lang}|T{i}|'+profiles[labels[i]] for i in group)
                turns=[profiles[labels[group[-1]]],q]
                if mode=='seed': turns=[profiles[label]]
                if target is not None: turns+=pair
                record.setdefault(mode,[]).append((group[-1],len(actions),len(turns)))
                # v6 is the unchanged driver opcode for the version being evaluated.
                actions.extend(f'v6|{lang}|{t}|{k}{n}' for t,k in zip(turns,'ABC' if mode=='seed' else 'PABC'))
    a,b=run(driver,actions)
    for i in range(offset,len(a)):
        assert a[i]==b[i],(actions[i],a[i],b[i])
        if actions[i].startswith(('add|','clear|')): assert a[i]=='ok'
    def predictions(rows):
        vs=[None if x=='-' else list(map(float,x.split(','))) for x in rows[:offset]]
        assert all(vs[:32])
        for v in vs:
            if v: assert len(v)==24 and abs(math.hypot(*v)-1)<1e-12
        pred=[]
        for v in vs[32:]:
            label=None
            if v:
                first,second=sorted([(sum(x*y for x,y in zip(v,w)),k) for k,w in zip(labels,vs)],reverse=True)[:2]
                if first[0]>=.8 and first[0]-second[0]>=.1: label=first[1]
            pred.append(label)
        return vs,pred
    va,pa=predictions(a)
    vb,pb=predictions(b)
    assert pa==pb
    for v,w in zip(va,vb):
        if v and w: assert max(abs(x-y) for x,y in zip(v,w))<1e-12
        else: assert v==w
    totals=Counter()
    for n,(record,pred) in enumerate(zip(records,pa)):
        label=record['expected']
        record['prediction']=pred
        if label in labels:
            totals['correct' if pred==label else 'wrong' if pred else 'abstain']+=1
        else:
            totals[label+('Assigned' if pred else 'Abstain')]+=1
        for mode in ('live','seed','control'):
            if mode not in record: continue
            trace=[]
            for start,pos,size in record[mode]:
                raw=a[pos:pos+size]
                trace.append(raw)
                turns=[x.split('|') for x in raw]
                if mode!='seed':
                    assert turns.pop(0)==['T'+str(start),'standard','-','0']
                    assert len(turns[0])<3 or turns[0][2]=='-',raw
                if mode=='control':
                    if turns[0][1]=='clarify': totals['controlClarify']+=1
                    totals['controlSwitch' if turns[0][0]!='T'+str(start) else 'controlStay']+=1
                    continue
                topic='T'+str(labels.index(label))
                ok=turns[0][:2]==[topic,'standard']
                totals[mode+('OK' if ok else 'Stay' if turns[0][0]=='T'+str(start) else 'Wrong')]+=1
                for j,key in enumerate('AB',1):
                    t=turns[j]
                    assert len(t)<3 or t[2] in ['-',key+str(n)],raw
                    ok=ok and t==[topic,'standard',key+str(n),str(j)]
                    if ok: totals[mode+key]+=1
            record[mode]=trace
    print(driver,len(questions),totals)
    return dict(actions=len(actions),totals=totals,records=records)

def safeguards():
    actions=[]
    for q in ['Welchen Zug meinst du?', 'Does casting a spell cost energy?',
              'Kann ich Schach und Klavier kombinieren?', 'How is the weather? Can I go cycling?']:
        actions.extend(['clear|de|-','add|de|T1|Zug Bahnhof','add|de|T31|Schach Schachbrett',
                        'v6|de|Schach Schachbrett|private','v6|de|'+q+'|wrong','v6|de|Warum?|bad'])
    for result in run('v8Quality',actions):
        for i in range(0,len(actions),6):
            assert result[i:i+6]==['ok']*3+['T31|standard|-|0','T31|clarify','T31|clarify'],result[i:i+6]
    return len(actions)

out=dict(state=len(cases),safeguards=safeguards(),parity=True,profiles=profiles)
import unicodedata
noisy=[(label,lang,'  '+unicodedata.normalize('NFD',q.upper().replace(' ','   '))+'?!  ') for label,lang,q in blind]
for v,driver in [('v7','v7Quality'),('v8','v8Quality')]:
    block=dict(development=measure(driver,old,lines('quality-v6/followups.txt')),
               pilot=measure(driver,fresh,newlinks),previous=measure(driver,final,final_links),
               blind=measure(driver,blind,final_links),noisy=measure(driver,noisy,final_links))
    block['changedPredictions']=sum(x['prediction']!=y['prediction'] for x,y in zip(block['blind']['records'],block['noisy']['records']))
    print(v,'changed',block['changedPredictions'])
    out[v]=block
Path('v8-results.json').write_text(json.dumps(out,ensure_ascii=False,indent=2)+'\n')
