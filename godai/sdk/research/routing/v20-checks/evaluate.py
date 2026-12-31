"""Paired encoder evaluation across original mobile-language implementations."""
from pathlib import Path
import json,re,os,subprocess,math,unicodedata
from collections import Counter
root=Path(__file__).resolve().parent
os.chdir(root.parent)
profiles=json.loads(Path('holdout-results.json').read_text())['profiles']
labels=list(profiles)
def norm(s):return ' '.join(re.findall(r'\w+',unicodedata.normalize('NFC',s.casefold())))
def rows(f):
    for line in Path(f).read_text().splitlines():yield line.split('|')
seen=set()
for path in [*Path('.').glob('*-checks/*.txt'),Path('quality-v6/questions.txt'),Path('quality-v6/followups.txt'),Path('intelligence-v13/questions.txt'),Path('intelligence-v18/questions.txt')]:
    if path.name=='new.txt' and path.parent.name=='v20-checks':continue
    for row in rows(path):
        for part in row:
            seen.add(norm(part))
            m=re.fullmatch(r'([^\[]*)\[(\w+)/(\w+)\](.*)',part)
            if m:
                for word in [m[2],m[3]]:seen.add(norm(m[1]+word+m[4]))
cases=[]
for i,(k,*qs) in enumerate(rows(root/'new.txt')):
    assert labels[i]==k and len(qs)==4
    for n,q in enumerate(qs):cases.append(('fresh',k if n<2 else None,['de','en'][n%2],q+'?'))
fresh={norm(q) for _,_,_,q in cases}
assert len(fresh)==128 and not fresh&seen,fresh&seen
for name in ('challenge','final'):
    for k,l,q,other in rows('v19-checks/'+name+'.txt'):
        cases.extend([(name,k,l,q+'?'),(name,None,l,other+'?')])
for k,de,en,_,_,ctrl in rows('v19-checks/new.txt'):
    cases.extend([('targeted',k,'de',de),('targeted',k,'en',en),('targeted',None,'de' if labels.index(k)%2==0 else 'en',ctrl)])
actions=['encode|de|'+x for x in profiles.values()]+['encode|'+l+'|'+q for _,_,l,q in cases]
def evaluate(version):
    name=version+'Quality'
    cp=name+'.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar')
    def execute(cmd):
        lines=subprocess.run(cmd,input='\n'.join(actions)+'\n',text=True,stdout=subprocess.PIPE,check=True).stdout.splitlines()
        assert len(lines)==len(actions)
        return lines
    a=execute(['./'+name+'Run'])
    b=execute([os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp',cp,'ExecKt'])
    vectors=[]
    for x,y in zip(a,b):
        if x=='-':
            assert x==y
            vectors.append(None)
        else:
            v,w=[list(map(float,t.split(','))) for t in (x,y)]
            assert len(v)==len(w)==24 and max(abs(j-k) for j,k in zip(v,w))<1e-12
            vectors.append(v)
    stats=Counter()
    records=[]
    for (group,k,lang,q),v in zip(cases,vectors[32:]):
        p=None
        if v:
            first,second=sorted([(sum(x*y for x,y in zip(v,w)),key) for w,key in zip(vectors[:32],labels)],reverse=True)[:2]
            if first[0]>=.8 and first[0]-second[0]>=.1:p=first[1]
        status='correct' if p==k else 'abstain' if p is None else 'wrong'
        stats[group+('_control_' if k is None else '_topic_')+status]+=1
        records.append(dict(group=group,expected=k,predicted=p,status=status,text=q,lang=lang))
    print(version,stats)
    return dict(records=records,stats=stats)
report={v:evaluate(v) for v in ['v19','v20']}
(root/'evaluation.json').write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n')
