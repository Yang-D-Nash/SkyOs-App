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
    for x,y in zip(swift,kotlin):
        if x!=y:assert x!='-' and y!='-' and max(abs(float(j)-float(k)) for j,k in zip(x.split(','),y.split(',')))<1e-12
    return swift
root=Path(__file__).parent
rows=[line.split('|') for line in (root/'distant.txt').read_text().splitlines()]
assert [r[0] for r in rows]==labels
questions=[(k,l,q+'?') for k,de,en in rows for l,q in [('de',de),('en',en)]]
actions=['encode|de|'+x for x in profiles.values()]+['encode|'+l+'|'+q for k,l,q in questions]
def measure(name):
    vectors=[None if x=='-' else list(map(float,x.split(','))) for x in compare(name,actions)]
    records=[]
    stats=Counter()
    for (k,l,q),v in zip(questions,vectors[32:]):
        p=None
        if v:
            a,b=sorted([(sum(x*y for x,y in zip(v,w)),key) for w,key in zip(vectors[:32],labels)],reverse=True)[:2]
            if a[0]>=.8 and a[0]-b[0]>=.1:p=a[1]
        stats['correct' if p==k else 'abstain' if p is None else 'wrong']+=1
        records.append(dict(text=q,lang=l,expected=k,predicted=p))
    print(name,stats)
    return dict(records=records,stats=stats)
result={v:measure(v+'Quality') for v in ['v19','v20']}
(root/'distant.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
