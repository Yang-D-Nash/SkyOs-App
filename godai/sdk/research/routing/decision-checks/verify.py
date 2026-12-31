import os,json,subprocess
cases=[]
def check(action,result,s=0):cases.append((str(s)+'|'+action,result))
def ask(q,r,s=0):check('route|'+q,r,s)
def suggest(q,r='-',t='a',s=0):check('suggest|'+t+'|'+q,r,s)
def confirm(r='true',t='a',s=0):check('confirm|'+t,r,s)
def save(q,r,accepted='true',s=0):
 suggest(q,r,s=s)
 confirm(accepted,s=s)
from datetime import date,timedelta
base='2028-02-28'
def assign(event,value,expected='true',day=base,s=0):check('date|'+event+'|'+value+'|'+day,expected,s)
def query(q,r,path='',day=base,s=0):ask(q+'|'+day,r+('|session/user/event/'+path if path else ''),s)
def event(name,s=0):save('Event: '+name,'event|'+name+'|-|-|-',s=s)
import random
rng=random.Random(30122026)
def link(a,b,n,ok=True,s=0):check(f'depends|{a}|{b}|{n}',str(ok).lower(),s)
def compare(goal,opts,keys,expected,ordered=False,limit='-',s=0):
 args=['compare',goal,','.join(keys),str(int(ordered)),limit]+[f'{name}:{n}' for name,n in opts]
 check('|'.join(args),expected,s)
def reject(outcome,opts=None,keys=None,limit='-',goal='Premiere',s=0):
 compare(goal,opts if opts!=None else [('Dreh',2),('Premiere',1)],keys if keys!=None else ['target'],outcome+'||-1',limit=limit,s=s)
opts=[('Dreh',2),('Premiere',1)]
keys=['target','affected']
reject('missing')
for name,d in [('Dreh','2028-02-28'),('Schnitt','2028-03-02'),('Premiere','2028-03-05'),('Other','2028-03-08')]:
 event(name);assign(name,d)
link('Dreh','Schnitt',2)
link('Schnitt','Premiere',2)
scores='|2028-03-05,1,0,2,3,2|2028-03-06,1,1,1,1,1'
compare('Premiere',opts,keys,'tradeoff|0,1|-1'+scores)
compare('Premiere',opts,keys,'recommended|0|0'+scores,True)
compare('Premiere',opts,keys[::-1],'recommended|1|1'+scores,True)
compare('Premiere',opts,keys[::-1],'tradeoff|0,1|-1'+scores)
compare('Premiere',opts,['total','peak'],'recommended|1|1'+scores)
compare('Premiere',opts,keys,'recommended|0|0'+scores.replace('06,1','06,0'),False,'2028-03-05')
compare('Premiere',opts,keys,'infeasible||-1'+scores.replace('05,1','05,0').replace('06,1','06,0'),True,'2028-03-04')
compare('Premiere',[('Dreh',0),('Dreh',1)],['target'],'tie|0,1|-1|2028-03-05,1,0,0,0,0|2028-03-05,1,0,1,1,1')
compare('Premiere',[opts[0],opts[0]],keys,'tie|0,1|-1'+('|'+scores.split('|')[1])*2,True)
query('Wann findet Premiere statt?','2028-03-05','date')
reject('missing',s=1)
reject('invalid',[])
reject('invalid',opts[:1])
reject('invalid',[opts[0]]*9)
reject('invalid',keys=[])
reject('invalid',keys=['peak','peak'])
reject('invalid',limit='2027-02-29')
reject('invalid',opts=[('Other',1),opts[1]])
reject('invalid',opts=[('Dreh',-1),opts[1]])
reject('invalid',opts=[('Dreh',36501),opts[1]])
reject('missing',opts=[opts[1],('Ghost',1)])
reject('missing',goal='Ghost')
check('remove|Schnitt','true')
reject('missing')
assign('Schnitt','2028-02-29')
reject('inconsistent')
check('clear','ok')
event('Premiere')
assign('Premiere','9999-12-31')
reject('missing',[('Premiere',0),('Premiere',1)])
# Independent calculation: forward relaxation in node order, then vector minima.
labels=['target','affected','total','peak']
for iteration in range(10):
 check('clear','ok')
 dates=[date(2028,2,24)+timedelta(days=i*2) for i in range(7)]
 for i,d in enumerate(dates):event('E'+str(i));assign('E'+str(i),str(d))
 edges={(0,1):1,(0,2):3,(1,3):3,(2,3):2,(3,4):1,(4,5):1,(0,6):12}
 for i in range(5):
  for j in range(i+1,6):
   if rng.random()<0.45:edges[i,j]=rng.randrange(2*(j-i)+1)
 for (i,j),lag in edges.items():link('E'+str(i),'E'+str(j),lag)
 for trial in range(18):
  ordered=trial%2
  criteria=rng.sample(labels,rng.randint(1,4))
  limit=rng.choice(['-','2028-03-05','2028-03-08','2028-03-14'])
  options=[];details=[];vectors={}
  for k in range(rng.randint(2,8)):
   root=rng.randrange(6); n=rng.randrange(14)
   options.append(('E'+str(root),n))
   times=dates.copy()
   times[root]+=timedelta(days=n)
   for (i,j),lag in sorted(edges.items()):
    times[j]=max(times[j],times[i]+timedelta(days=lag))
   diff=[(new-old).days for new,old in zip(times,dates)]
   nums=[diff[5],sum(x>0 for x in diff),sum(diff),max(diff)]
   ok=limit=='-' or times[5]<=date.fromisoformat(limit)
   details.append(','.join(map(str,[times[5],int(ok)]+nums)))
   if ok:vectors[k]=tuple(nums[labels.index(c)] for c in criteria)
  if ordered:
   best=[k for k,v in vectors.items() if v==min(vectors.values())]
  else:
   best=[k for k,v in vectors.items() if not any(w!=v and all(a<=b for a,b in zip(w,v)) for w in vectors.values())]
  outcome='infeasible' if not best else 'recommended' if len(best)==1 else 'tie' if len({vectors[k] for k in best})==1 else 'tradeoff'
  compare('E5',options,criteria,'|'.join([outcome,','.join(map(str,best)),str(best[0] if len(best)==1 else -1)]+details),ordered,limit)
 query('When is E5?',str(dates[5]),'date')
check('close','ok')
reject('closed')
out=[]
for cmd in [['./decisionRun'],[os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp','decision.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar'),'ExecKt']]:
 results=subprocess.run(cmd,input=''.join(x+'\n' for x,_ in cases),text=True,capture_output=True,check=True).stdout.splitlines()
 assert len(results)==len(cases)
 out.append(results)
 errors=[(x[:100],y,r) for (x,y),r in zip(cases,results) if y!=r]
 print(cmd[-1],len(cases)-len(errors),len(cases),errors[:2])
assert out[0]==out[1] and not errors
with open('decision-results.json','w') as f:json.dump([dict(input=x,expected=y,swift=a,kotlin=b) for (x,y),a,b in zip(cases,*out)],f,ensure_ascii=False,indent=2)
