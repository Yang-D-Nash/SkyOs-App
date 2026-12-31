import sys, pathlib
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parents[1]/"intelligence-v18"))
from check import *
root=Path(__file__).resolve().parent/'replay'
from collections import Counter,defaultdict
import os,math,subprocess,hashlib,csv
os.chdir(routing)
for manifest in ['quality-v6/sources.sha256','v18-checks/frozen.sha256','v18-checks/inputs.sha256','intelligence-v18/frozen.sha256']:
    for line in Path(manifest).read_text().splitlines():
        digest,name=line.split()
        assert hashlib.sha256(Path(name).read_bytes()).hexdigest()==digest,name

categories=['direct','direct','indirect','indirect','follow1','follow2','mixed','outside']
records=[]
for target,lang,qs in rows:
    for cat,q in zip(categories,qs):
        records.append(dict(id=len(records)+1,lang=lang,kind=cat,expected=labels[target] if cat not in ['mixed','outside'] else None,text=q))
def noisy(q):
    return '  '+unicodedata.normalize('NFD',q.upper().replace(' ','   '))+'?!  '
actions=['encode|de|'+x for x in profiles.values()]
for r in records:
    actions.extend('encode|'+r['lang']+'|'+q for q in (r['text'],noisy(r['text'])))
offset=len(actions)
actions.extend('confidence|'+r['lang']+'|'+r['text'] for r in records)
runs=[]
def setup(group,lang):
    actions.append('clear|de|-')
    actions.extend(f'add|{lang}|T{i}|'+profiles[labels[i]] for i in group)
def ask(text,lang,key):
    actions.append(f'trace|{lang}|{text}|{key}')
for n,(i,l,qs) in enumerate(rows):
    group=list(range(i//4*4,i//4*4+4))
    if group[-1]==i: group.reverse()
    for j in range(4):
        setup(group,l)
        ask(profiles[labels[group[-1]]],l,f'P{n}')
        runs.append(('open',n,j,len(actions),group[-1]))
        ask(qs[j],l,f'A{n}')
        if j==0:
            ask(qs[4],l,f'B{n}')
            ask(qs[5],l,f'C{n}')
    for mode,start in [('seed',i),('other',group[-1]),('empty',i)]:
        setup([start],l)
        if mode!='empty':ask(profiles[labels[start]],l,f'A{n}')
        runs.append((mode,n,4,len(actions),start))
        ask(qs[4],l,f'B{n}')
        if mode=='seed':ask(qs[5],l,f'C{n}')
        # Test each follow-up independently too, including a clean session.
        setup([start],l)
        if mode!='empty':ask(profiles[labels[start]],l,f'B{n}')
        runs.append((mode,n,5,len(actions),start))
        ask(qs[5],l,f'C{n}')
    for j in (6,7):
        for base in range(0,32,4):
            g=list(range(base,base+4))
            shift=(n+j)%4
            g=g[shift:]+g[:shift]
            setup(g,l)
            ask(profiles[labels[g[-1]]],l,f'P{n}')
            runs.append(('control',n,j,len(actions),g[-1]))
            ask(qs[j],l,f'X{n}')

def run(cmd):
    got=subprocess.run(cmd,input='\n'.join(actions)+'\n',text=True,stdout=subprocess.PIPE,check=True).stdout.splitlines()
    assert len(got)==len(actions),(len(got),len(actions))
    print(cmd[0],len(got),flush=True)
    return got
cp='v19Quality.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar')
a=run(['./v19QualityRun'])
b=run([os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp',cp,'ExecKt'])
def predictions(data):
    vs=[None if row=='-' else list(map(float,row.split(','))) for row in data[:offset]]
    assert all(vs[:32])
    pred=[]
    for v in vs[32:]:
        best=None
        if v:
            assert len(v)==24 and abs(math.hypot(*v)-1)<1e-12
            top,runner=sorted([(sum(x*y for x,y in zip(v,w)),k) for w,k in zip(vs,labels)],reverse=True)[:2]
            if top[0]>=.8 and top[0]-runner[0]>=.1:best=top[1]
        pred.append(best)
    return vs,pred
va,pa=predictions(a)
vb,pb=predictions(b)
assert pa[::2]==pb[::2]
variantDiffs=[]
maxdiff=0
for index,(x,y) in enumerate(zip(va,vb)):
    if index>=32 and (index-32)%2:
        if x!=y:
            j=index-32
            variantDiffs.append(dict(id=j//2+1,text=actions[index],swift=pa[j],kotlin=pb[j]))
    elif x and y:maxdiff=max(maxdiff,max(abs(i-j) for i,j in zip(x,y)))
    else: assert x==y
assert maxdiff<1e-12
for i in range(offset,len(actions)):
    assert a[i]==b[i],(i,actions[i],a[i],b[i])
    if actions[i].startswith(('clear|','add|')): assert a[i]=='ok'
stats=defaultdict(Counter)
def tally(key,val,r):
    for suffix in ('','_'+r['lang']):stats[key+suffix][val]+=1
for i,r in enumerate(records):
    r['confidence']=a[offset+i]
    if r['kind'].startswith('follow'):continue
    pred,variant=pa[2*i:2*i+2]
    r.update(prediction=pred,variantSwift=variant,variantKotlin=pb[2*i+1])
    score='correct' if pred==r['expected'] else 'abstain' if pred is None else 'wrong'
    r['score']=score
    tally('model_'+r['kind'],score,r)
    tally('variantKotlin_'+r['kind'],'equal' if pred==pb[2*i+1] else 'changed',r)
    tally('variantSwift_'+r['kind'],'equal' if pred==variant else 'changed',r)
    if pred: tally('assigned_'+r['confidence'],score,r)

def ref(row):
    fields=row.split('|')
    return fields[2] if len(fields)>2 else '-'
def hit(row,i,marker,depth):
    return row.removesuffix('|context')==f'T{i}|standard|{marker}|{depth}'

for mode,n,j,pos,start in runs:
    r=records[8*n+j]
    i,l,_=rows[n]
    row=a[pos]
    if mode!='empty':
        assert hit(a[pos-1],start,'-',0),(actions[pos-1],a[pos-1])
    if mode=='open':
        ok=hit(row,i,'-',0)
        state='correct' if ok else 'stay' if row.split('|')[0]==f'T{start}' else 'other'
        tally('router_'+r['kind'],state,r)
        r.update(start=labels[start],route=row,router=state)
        if ref(row)!='-':tally('priorReference','open',r)
        if j==0:
            one,two=a[pos+1:pos+3]
            first=ok and hit(one,i,f'A{n}',1)
            both=first and hit(two,i,f'B{n}',2)
            tally('dialogue','complete' if both else 'secondMiss' if first else 'firstMiss' if ok else 'openerMiss',r)
            records[8*n+4]['live']=one
            records[8*n+5]['live']=two
            for turn,key in [(one,'A'),(two,'B')]:
                if ref(turn) not in ('-',key+str(n)):tally('unexpectedMarker','live',r)
    elif mode=='control':
        r.setdefault('controls',[]).append([labels[start],row])
        tally('control_'+r['kind'],'switch' if row.split('|')[0]!=f'T{start}' else 'clarify' if row.endswith('|clarify') else 'stay',r)
        if ref(row)!='-':tally('priorReference','control',r)
    elif mode=='seed':
        r['seed']=row
        key='A' if j==4 else 'B'
        ok=hit(row,i,key+str(n),1)
        tally('independent'+str(j-3),'correct' if ok else 'missing' if ref(row)=='-' else 'wrong',r)
        if j==4:
            second=a[pos+1]
            records[8*n+5]['chained']=second
            tally('seededDialogue','complete' if ok and hit(second,i,f'B{n}',2) else 'incomplete',r)
            if ref(second) not in ('-',f'B{n}'):tally('unexpectedMarker','seed',r)
    else:
        r[mode]=row
        tally('follow_'+mode,'noReference' if ref(row)=='-' else 'reference',r)
for k in ('priorReference','unexpectedMarker'):stats[k]
print(json.dumps({k:v for k,v in stats.items() if not k.endswith(('_de','_en'))},indent=2))
report=dict(unique=len(records),actionsPerRuntime=len(actions),originalParity=True,variantDifferences=variantDiffs,maxOriginalVectorDiff=maxdiff,
            profiles=profiles,summary=stats,questions=records)
(root/'results.json').write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n')
fields=['id','lang','kind','text','expected','prediction','score','confidence','variantSwift','variantKotlin','start','router','route','live','seed','chained','other','empty']
with (root/'questions.csv').open('w',encoding='utf-8-sig',newline='') as f:
    w=csv.DictWriter(f,fields,extrasaction='ignore',delimiter=';')
    w.writeheader()
    w.writerows(records)
