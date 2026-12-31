"""Fresh paired comparison with explicitly supplied expected labels."""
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
    if path.parent.name=='v19-checks': continue
    for row in rows(path):
        for part in row:
            seen.add(norm(part))
            m=re.fullmatch(r'([^\[]*)\[(\w+)/(\w+)\](.*)',part)
            if m:
                for word in [m[2],m[3]]:seen.add(norm(m[1]+word+m[4]))
tests=list(rows(root/'new.txt'))
assert [row[0] for row in tests]==labels
fresh={norm(q) for _,*qs in tests for q in qs}
assert len(fresh)==160 and not fresh&seen,fresh&seen

def evaluate(name):
    actions=['encode|de|'+x for x in profiles.values()]
    records=[]
    for i,(label,de,en,fd,fe,ctrl) in enumerate(tests):
        for kind,lang,q in [('indirect','de',de),('indirect','en',en),('mixed' if i%4 in (0,3) else 'outside','de' if i%2==0 else 'en',ctrl)]:
            records.append(dict(kind=kind,lang=lang,q=q,expected=label if kind=='indirect' else None))
            actions.append(f'encode|{lang}|{q}')
    offset=len(actions)
    probes=[]
    for i,(label,de,en,fd,fe,ctrl) in enumerate(tests):
        for lang,q in [('de',fd),('en',fe)]:
            for mode in ('match','empty','other'):
                active=labels[(i+7)%32] if mode=='other' else label
                actions.extend(['clear|de|-',f'add|{lang}|A|{profiles[active]}'])
                if mode!='empty':actions.append(f'v6|{lang}|{profiles[active]}|seed')
                probes.append(dict(label=label,active=active,mode=mode,lang=lang,q=q,pos=len(actions)))
                actions.append(f'v6|{lang}|{q}|answer')
    cp=name+'.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar')
    def execute(cmd):
        lines=subprocess.run(cmd,input='\n'.join(actions)+'\n',text=True,stdout=subprocess.PIPE,check=True).stdout.splitlines()
        assert len(lines)==len(actions)
        return lines
    a=execute(['./'+name+'Run'])
    b=execute([os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp',cp,'ExecKt'])
    assert a[offset:]==b[offset:]
    vectors=[]
    for x,y in zip(a[:offset],b[:offset]):
        if x=='-':
            assert x==y
            vectors.append(None)
        else:
            v,w=[list(map(float,t.split(','))) for t in (x,y)]
            assert len(v)==len(w)==24 and max(abs(j-k) for j,k in zip(v,w))<1e-12
            vectors.append(v)
    stats=Counter()
    for r,v in zip(records,vectors[32:]):
        p=None
        if v:
            first,second=sorted([(sum(x*y for x,y in zip(v,w)),k) for w,k in zip(vectors[:32],labels)],reverse=True)[:2]
            if first[0]>=.8 and first[0]-second[0]>=.1:p=first[1]
        r['prediction']=p
        r['status']='correct' if p==r['expected'] else 'abstain' if p is None else 'wrong'
        stats[r['kind']+'_'+r['status']]+=1
    for r in probes:
        pos=r.pop('pos')
        assert a[pos-1]==('ok' if r['mode']=='empty' else 'A|standard|-|0')
        r['result']=a[pos]
        stats[r['mode']+'Linked']+=a[pos].split('|')[2:3]==['seed']
    print(name,stats)
    return dict(stats=stats,records=records,probes=probes)
if __name__=='__main__':
    report={v:evaluate(v+'Quality') for v in ['v18','v19']}
    (root/'fresh.json').write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n')
