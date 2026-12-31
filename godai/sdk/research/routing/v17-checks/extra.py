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

def compound(name):
    records=[]
    actions=[]
    for line in Path('v17-checks/compound.txt').read_text().splitlines():
        label,anchor,template=line.split('|')
        m=re.fullmatch(r'([^\[]*)\[(\w+)/(\w+)\](.*)',template)
        rec=dict(label=label,anchor=anchor)
        for key,i in [('valid',2),('invalid',3)]:
            q=m[1]+m[i]+m[4]
            rec[key]=q
            actions.extend(['clear|en|-',f'add|en|A|{profiles[label]}',f'v6|en|{profiles[label]}|seed',f'v6|en|{anchor}|first',f'v6|en|{q}|answer'])
        records.append(rec)
    rows=compare(name,actions)
    stats=Counter()
    for i,r in enumerate(records):
        x,y=rows[i*10:i*10+5],rows[i*10+5:i*10+10]
        assert x[:4]==y[:4] and x[:3]==['ok','ok','A|standard|-|0']
        r.update(start=x[3],validResult=x[4],invalidResult=y[4])
        stats['anchor']+=x[3]=='A|standard|seed|1'
        stats['valid']+=x[4]=='A|standard|first|2'
        stats['invalid']+=y[4].split('|')[2:3]==['first']
    print(name,stats)
    return dict(records=records,stats=stats)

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

report={v:dict(compound=compound(v+'Quality'),natural=evaluate(v+'Quality')) for v in ['v16','v17']}
Path('v17-checks/extra.json').write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n')
