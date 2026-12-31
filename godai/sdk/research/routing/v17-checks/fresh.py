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

def expand(path):
    for line in Path(path).read_text().splitlines():
        parts=line.split('|')
        m=re.fullmatch(r'([^\[]*)\[(\w+)/(\w+)\](.*)',parts[-1])
        assert m
        yield parts[:-1]+[m[1]+m[i]+m[4] for i in [2,3]]

pairs=list(expand('v17-checks/fresh.txt'))
def norm(q):
    return ' '.join(re.findall(r'\w+',q.casefold()))
known={norm(q) for path in ['v17-checks/pairs.txt','v17-checks/compound.txt'] for row in expand(path) for q in row[-2:]}
new=[norm(q) for row in pairs for q in row[-2:]]
assert len(set(new))==48 and not known.intersection(new),known.intersection(new)
def probe(name):
    actions=[]
    records=[]
    for label,lang,kind,anchor,valid,invalid in pairs:
        for q in [valid,invalid]:
            actions.extend(['clear|de|-',f'add|{lang}|A|{profiles[label]}',f'v6|{lang}|{profiles[label]}|seed',f'v6|{lang}|{anchor}|first',f'v6|{lang}|{q}|answer'])
        records.append(dict(topic=label,lang=lang,kind=kind,anchor=anchor,valid=valid,invalid=invalid))
    rows=compare(name,actions)
    stats=Counter()
    for i,r in enumerate(records):
        x,y=rows[10*i:10*i+5],rows[10*i+5:10*i+10]
        assert x[:4]==y[:4] and x[:3]==['ok','ok','A|standard|-|0']
        r.update(start=x[3],validResult=x[-1],invalidResult=y[-1])
        stats['anchor']+=x[3]=='A|standard|seed|1'
        stats['valid']+=x[4]=='A|standard|first|2'
        stats['invalid']+=y[4].split('|')[2:3]==['first']
    print(name,stats)
    return dict(records=records,stats=stats)

if __name__=='__main__':
    result={v:probe(v+'Quality') for v in ['v16','v17']}
    Path('v17-checks/fresh.json').write_text(json.dumps(result,indent=2,ensure_ascii=False)+'\n')
