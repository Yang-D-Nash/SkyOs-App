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

root=Path(__file__).resolve().parent
os.chdir(root.parent)
data=[r.split('|') for r in (root/'challenge.txt').read_text().splitlines()]
assert [r[0] for r in data]==labels
def evaluate(name):
    records=[dict(lang=l,text=q+'?',expected=k if j==0 else None) for k,l,*qs in data for j,q in enumerate(qs)]
    assert len({r['text'] for r in records})==64
    rows=compare(name,['encode|de|'+q for q in profiles.values()]+['encode|'+r['lang']+'|'+r['text'] for r in records])
    vectors=[None if x=='-' else list(map(float,x.split(','))) for x in rows]
    stats=Counter()
    for r,v in zip(records,vectors[32:]):
        p=None
        if v:
            a,b=sorted([(sum(x*y for x,y in zip(v,w)),k) for w,k in zip(vectors[:32],labels)],reverse=True)[:2]
            if a[0]>=.8 and a[0]-b[0]>=.1:p=a[1]
        r['prediction']=p
        stats[('ambiguous' if r['expected'] is None else 'open')+('Correct' if p==r['expected'] else 'Wrong' if p else 'Abstain')]+=1
    print(name,stats)
    return dict(records=records,stats=stats)
result={v:evaluate(v+'Quality') for v in ['v18','v19']}
(root/'challenge.json').write_text(json.dumps(result,indent=2,ensure_ascii=False)+'\n')
