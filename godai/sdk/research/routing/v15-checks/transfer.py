"""Additional probes with natural starters and same-domain distractors."""
import json,os,subprocess
from pathlib import Path
from collections import Counter
from check_inputs import dialogs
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

report={version:evaluate(version+'Quality') for version in ('v14','v15')}
Path('v15-checks/transfer.json').write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n')
