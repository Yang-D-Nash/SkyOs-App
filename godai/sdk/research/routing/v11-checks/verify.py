"""Local comparison with the frozen V6 protocol. Run only in a scratch directory."""
import os, json, math, subprocess, re, sys, hashlib
from pathlib import Path
from collections import Counter

root = Path(__file__).resolve().parent
os.chdir(root.parent)
for manifest in ['quality-v6/sources.sha256','v7-checks/frozen.sha256','v7-checks/inputs.sha256','v8-checks/frozen.sha256','v8-checks/inputs.sha256','v9-checks/frozen.sha256','v9-checks/inputs.sha256','v10-checks/frozen.sha256','v10-checks/inputs.sha256','v11-checks/frozen.sha256','v11-checks/inputs.sha256']:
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
state=list(run('v11State',[x[0] for x in cases]))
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

blind=lines(root.parent/'v8-checks/blind.txt')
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
    for result in run('v11Quality',actions):
        for i in range(0,len(actions),6):
            assert result[i:i+6]==['ok']*3+['T31|standard|-|0','T31|clarify','T31|clarify'],result[i:i+6]
    return len(actions)

dialogs=lines(root.parent/'v9-checks/dialogues.txt')
controls=lines(root.parent/'v9-checks/controls.txt')
novel=[norm(q) for _,*qs in dialogs+controls for q in qs]
known.update(norm(q) for _,_,q in blind)
assert len(set(novel))==80
assert not set(novel)&known, set(novel)&known

def reasons():
    actions=[]
    expected=[]
    messages={key:(de,en) for key,de,en in lines(root.parent/'v9-checks/prompts.txt')}
    messages['uncertain']=('Kannst du das Thema mit einem Beispiel präzisieren?', 'Could you clarify the topic with an example?')
    def add(action,want):
        actions.append('0|'+action)
        expected.append(want)
    for i,lang in enumerate(['de','en']):
        specific=['Wie könnte ich das selbst testen?','How can I check it myself?'][i]
        def ask(text,depth,ref):
            add('ask|x|'+text+'|'+lang,f'A|ready|{depth}|{ref}|{text}')
            add('finish|x|ok','A|true')
        def check(text,kind):
            add('reason|x|'+text+'|'+lang,'A|'+kind+'|'+messages[kind][i])
        add('clear','-|ok')
        add('ask|x|New topic: A|'+lang,'A|switch')
        add('profile|A|Teig kneten','A|true')
        check(specific,'missing')
        ask('Teig kneten',0,'-')
        check(['Was bedeuten die Symbole auf dem Wäscheetikett?', 'Why does a metal spoon feel colder than plastic?'][i],'uncertain')
        check(specific,'missing')
        ask('Teig kneten',0,'-')
        check(['Und der Zug?','And the platform?'][i],'mismatch')
        check(specific,'missing')
        ask('Teig kneten',0,'-')
        check(['Wie verbinde ich Klavier und Schach?','Can I combine piano and chess?'][i],'ambiguous')
        check(specific,'missing')
        ask('Teig kneten',0,'-')
        for depth in range(1,5): ask(specific,depth,'ok')
        check(specific,'limit')
        check(specific,'missing')
        ask('Teig kneten',0,'-')
        add('ask|x|'+specific+'|'+lang,'A|ready|1|ok|'+specific)
        add('cancel|x','A|true')
        check(specific,'missing')
        ask('Teig kneten',0,'-')
        add('ask|x|New topic: B|'+lang,'B|switch')
        add('reason|x|'+specific+'|'+lang,'B|missing|'+messages['missing'][i])
        add('ask|x|Back to A|'+lang,'A|switch')
        ask(specific,1,'ok')
        add('forget|A','-|true')
        add('clear','-|ok')
        add('ask|x|New topic: A|'+lang,'A|switch')
        ask('Teig kneten',0,'-')
        for depth in (1,2): ask(specific,depth,'ok')
        check(specific,'limit')
        add('profile|A|Teig kneten','A|true')
        ask('Teig kneten',0,'-')
        for depth in (1,2): ask(specific,depth,'ok')
        check(['Warum?','Why?'][i],'limit')
        check(specific,'missing')
    for platform in run('v11State',actions):
        for action,want,actual in zip(actions,expected,platform):
            if '|ready|' in actual: actual=actual.rsplit('|',1)[0]
            assert actual==want,(action,want,actual)
    print('reasons',len(actions))
    return len(actions)

def long_runs(driver):
    actions=[]
    tests=[]
    for i,(lang,*questions) in enumerate(dialogs):
        for j in [i,i+16]:
            desc=profiles[labels[j]]
            actions.extend(['clear|de|-',f'add|{lang}|T{j}|{desc}',f'v6|{lang}|{desc}|start'])
            tests.append((j,len(actions),questions))
            actions.extend(f'v6|{lang}|{q}|answer{k}' for k,q in enumerate(questions,1))
    start=len(actions)
    for lang,q in controls:
        actions.extend(['clear|de|-','add|de|A|Teig kneten','v6|de|Teig kneten|private',f'v6|{lang}|{q}|x'])
    swift,kotlin=run(driver,actions)
    assert swift==kotlin
    report=[]
    for j,pos,questions in tests:
        assert swift[pos-3:pos]==['ok','ok',f'T{j}|standard|-|0']
        rows=swift[pos:pos+4]
        score=0
        for depth,row in enumerate(rows,1):
            ref='start' if depth==1 else f'answer{depth-1}'
            parts=row.split('|')
            assert len(parts)<3 or parts[2] in ('-',ref)
            if score==depth-1 and row==f'T{j}|standard|{ref}|{depth}': score+=1
        report.append(dict(topic=labels[j],questions=questions,rows=rows,consecutive=score))
    for pos in range(start,len(actions),4):
        assert swift[pos:pos+3]==['ok','ok','A|standard|-|0']
        assert 'private' not in swift[pos+3]
    counts=[sum(r['consecutive']>=i for r in report) for i in range(1,5)]
    print(driver,'long',counts)
    return dict(counts=counts,controls=swift[start+3::4],dialogs=report)
import generate, train
novel=[(label,lang,text) for label,de,en in lines(root.parent/'v10-checks/novel.txt') for lang,text in [('de',de),('en',en)]]
assert [k for k,l,q in novel[::2]]==labels+['outside']*8+['mixed']*8
keys={train.normalize(q) for _,_,q in novel}
assert len(keys)==96 and not keys.intersection(train.train) and not keys.intersection(train.cal)
assert not {norm(q) for _,_,q in novel}.intersection(known)
def learning():
    tests=list(train.train)+list(train.cal)+[q for _,_,q in novel]
    expected=[]
    for q in tests:
        row=train.scores(train.normalize(q))
        p=train.decide(row,train.minimum,train.margin)
        expected.append(','.join(map(str,row))+'|'+str(-1 if p is None else p))
    for rows in run('v11Quality',['scores|de|'+q for q in tests]):
        for i,(ref,actual) in enumerate(zip(expected,rows)):
            assert ref==actual,(tests[i],ref,actual)
    pairs=[(train.scores(train.normalize(q)),labels.index(k) if k in labels else 32) for k,l,q in novel]
    report=dict(exactScores=len(tests),fit=train.stats,standaloneNovel=train.evaluate(pairs,train.minimum,train.margin))
    print(report)
    return report
holdback=[(k,l,q) for k,de,en in lines(root/'holdback.txt') for l,q in [('de',de),('en',en)]]
assert [k for k,l,q in holdback[::2]]==labels+['outside']*12+['mixed']*12
fresh_keys={train.normalize(q) for _,_,q in holdback}
assert len(fresh_keys)==112 and not fresh_keys.intersection(keys|set(train.train)|set(train.cal))
assert not {norm(q) for _,_,q in holdback}.intersection(known)
out=dict(learning=learning(),reasons=reasons(),state=len(cases),safeguards=safeguards(),parity=True,profiles=profiles)
import unicodedata
noisy=[(label,lang,'  '+unicodedata.normalize('NFD',q.upper().replace(' ','   '))+'?!  ') for label,lang,q in blind]
for v,driver in [('v10','v10Quality'),('v11','v11Quality')]:
    block=dict(development=measure(driver,old,lines('quality-v6/followups.txt')),
               pilot=measure(driver,fresh,newlinks),previous=measure(driver,final,final_links),
               blind=measure(driver,blind,final_links),noisy=measure(driver,noisy,final_links))
    block['changedPredictions']=sum(x['prediction']!=y['prediction'] for x,y in zip(block['blind']['records'],block['noisy']['records']))
    print(v,'changed',block['changedPredictions'])
    block["long"]=long_runs(driver)
    block['novel']=measure(driver,novel,final_links)
    block['holdback']=measure(driver,holdback,final_links)
    out[v]=block
def compare(block):
    before=out['v10'][block]['records']
    after=out['v11'][block]['records']
    a,b=run('v11Quality',['confidence|'+q['lang']+'|'+q['text'] for q in before])
    assert a==b
    stats=Counter()
    for x,y,level in zip(before,after,a):
        assert x['text']==y['text']
        p=x['prediction']
        y['confidence']=level
        if p:
            decision=generate.assess(generate.features(x['text'],p),generate.cfg)
            assert level==decision,(x['text'],p,level,decision)
            assert y['prediction']==(None if level in ('weak','ambiguous') else p)
            stats[level+('Correct' if p==x['expected'] else 'Wrong')]+=1
            if not y['prediction']:
                stats['lost' if p==x['expected'] else 'prevented']+=1
        else: assert y['prediction'] is None
    return dict(stats)
out['changes']={key:compare(key) for key in ('development','pilot','previous','blind','novel','holdback')}
print(out['changes'])
Path('v11-results.json').write_text(json.dumps(out,ensure_ascii=False,indent=2)+'\n')
