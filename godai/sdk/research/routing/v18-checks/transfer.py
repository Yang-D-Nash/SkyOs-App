"""Additional probes with natural starters and same-domain distractors."""
import json,os,subprocess
from pathlib import Path
from collections import Counter
import re
profiles=json.loads(Path('holdout-results.json').read_text())['profiles']
labels=list(profiles)
starts={row[0]:row[1:] for row in (s.split('|') for s in Path('v11-checks/holdback.txt').read_text().splitlines())}

def compare(name,actions):
    cp=name+'.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar')
    def execute(cmd):
        rows=subprocess.run(cmd,input='\n'.join(actions)+'\n',text=True,stdout=subprocess.PIPE,check=True).stdout.splitlines()
        assert len(rows)==len(actions)
        return rows
    swift=execute(['./'+name+'Run'])
    kotlin=execute([os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp',cp,'ExecKt'])
    assert swift==kotlin
    return swift

dialogs=[(k,l,q,r) for line in Path('v16-checks/dialogs.txt').read_text().splitlines()
         for k,a,b,c,d in [line.split('|')] for l,q,r in [('de',a,b),('en',c,d)]]
def evaluate(name):
    actions=[]
    records=[]
    for label,lang,first,second in dialogs:
        i=labels.index(label)
        group=list(range(i//4*4,i//4*4+4))
        if i==group[-1]:group.reverse()
        opener=starts[label][int(lang=='en')]
        actions.append('clear|de|-')
        actions.extend(f'add|{lang}|T{j}|'+profiles[labels[j]] for j in group)
        actions.extend([f'v6|{lang}|{opener}|seed',f'v6|{lang}|{first}|first',f'v6|{lang}|{second}|end'])
        records.append(dict(topic=label,lang=lang,opener=opener,first=first,second=second))
    probes=[]
    for label,lang,anchor,valid,wrong in [
        ('garden','en','And with the young seedlings too?','What if they wilt again?','What if it dries again?'),
        ('garden','de','Und mit der neuen Blumenerde?','Und wenn sie austrocknet?','Und wenn sie faulen?'),
        ('script','en','And for my other character?','What if he disappears?','Can I shorten it?'),
        ('script','de','Und bei meiner zweiten Szene?','Kann ich sie kürzen?','Und wenn sie stirbt?')]:
        for q in [valid,wrong]:
            actions.extend(['clear|de|-',f'add|{lang}|A|{profiles[label]}',f'v6|{lang}|{profiles[label]}|seed',f'v6|{lang}|{anchor}|first',f'v6|{lang}|{q}|end'])
            probes.append(dict(anchor=anchor,q=q,expected=q==valid,end=len(actions)))
    rows=compare(name,actions)
    stats=Counter()
    for n,r in enumerate(records):
        trace=rows[8*n:8*n+8]
        assert trace[:5]==['ok']*5
        r['trace']=trace[5:]
        topic='T'+str(labels.index(r['topic']))
        for idx,(key,expected) in enumerate(zip(['opened','first','complete'],['-|0','seed|1','first|2'])):
            if trace[5+idx]!=topic+'|standard|'+expected:break
            stats[key]+=1
    for p in probes:
        end=p.pop('end')
        p['trace']=rows[end-2:end]
        if p['trace'][0]=='A|standard|seed|1':
            stats['anchored']+=1
            if p['trace'][1]=='A|standard|first|2':stats['validLinked' if p['expected'] else 'invalidLinked']+=1
    print(name,stats)
    return dict(stats=stats,dialogs=records,probes=probes)

def controls(name):
    actions=[]
    records=[]
    for line in Path('v18-checks/novel.txt').read_text().splitlines():
        label,lang,anchor,pattern,_=line.split('|')
        q=re.sub(r'\[(\w+)/\w+\]',r'\1',pattern)
        other=labels[(labels.index(label)+1)%32]
        for mode in ('empty','switch','noAspect','clear'):
            actions.extend(['clear|de|-',f'add|{lang}|A|{profiles[label]}'])
            if mode!='empty': actions.append(f'v6|{lang}|{profiles[label]}|seed')
            if mode in ('switch','clear'): actions.append(f'v6|{lang}|{anchor}|first')
            if mode=='switch':actions.extend([f'add|{lang}|B|{profiles[other]}',f'v6|{lang}|{profiles[other]}|other'])
            if mode=='clear':actions.extend(['clear|de|-',f'add|{lang}|A|{profiles[label]}'])
            actions.append(f'v6|{lang}|{q}|answer')
            records.append(dict(mode=mode,topic=label,probe=q,end=len(actions)))
    rows=compare(name,actions)
    stats=Counter()
    start=0
    for r in records:
        end=r.pop('end')
        trace=rows[start:end]
        start=end
        assert trace[:2]==['ok','ok']
        if r['mode']=='switch': assert trace[-3:-1]==['ok','B|standard|-|0']
        r['trace']=trace
        stats[r['mode']+'Linked']+=trace[-1].split('|')[2:3] not in ([],['-'])
    print(name,stats)
    return dict(records=records,stats=stats)

report={}
for v in ('v17','v18'):
    name=v+'Quality'
    report[v]=dict(prior=evaluate(name),controls=controls(name))
    old=dialogs
    dialogs=[(label,lang,anchor,re.sub(r'\[(\w+)/\w+\]',r'\1',pattern)) for line in Path('v18-checks/novel.txt').read_text().splitlines() for label,lang,anchor,pattern,_ in [line.split('|')]]
    report[v]['novel']=evaluate(name)
    dialogs=old
Path('v18-checks/transfer.json').write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n')
