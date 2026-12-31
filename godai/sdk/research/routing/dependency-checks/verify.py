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
def deps(q,r,path='',s=0):check('query|'+q,r+('|session/user/dependency/'+path if path else ''),s)
def delay(a,n,result,s=0):check(f'delay|{a}|{n}',result,s)
def plan(rows):return '~'.join(sorted(rows))+'|session/user/dependency/scenario'
for name,d in [('Dreh','2028-02-28'),('Schnitt','2028-03-02'),('Premiere','2028-03-05')]:
 event(name);assign(name,d)
deps('Was hängt von Dreh ab?','missing')
delay('Dreh',2,plan(['2028-02-28 -> 2028-03-01 Dreh']))
link('Dreh','Dreh',0,False)
link('Dreh','Nichts',1,False)
link('Dreh','Schnitt',-1,False)
link('Dreh','Schnitt',36501,False)
link('Dreh','Schnitt',2)
link('DREH','schnitt',2)
link('Dreh','Schnitt',3,False)
link('Schnitt','Premiere',2)
link('Premiere','Dreh',0,False)
link('Schnitt','Dreh',0,False)
chain='Dreh -> Schnitt (+2d)~Schnitt -> Premiere (+2d)'
for q in ['Was hängt von Dreh ab?', 'What depends on Dreh?']: deps(q,chain,'downstream')
for q in ['Wovon hängt Premiere ab?', 'What does Premiere depend on?']: deps(q,chain,'upstream')
deps('What depends on Premiere?', 'missing')
deps('What depends on Dreh?', 'missing',s=1)
ask('What depends on Dreh?', 'standard')
for q,r in [('#rule What depends on Dreh?','command'),('Hauptstadt von Frankreich?','Paris'),('Was ist 6 mal 7?', '42'),('Data: FPS=30','abstain'),('  What if it rains?  ','standard'),('What if Dreh is delayed by -1 days?', 'missing')]:deps(q,r)
buffer=plan(['2028-02-28 -> 2028-02-29 Dreh','2028-03-02 -> 2028-03-02 Schnitt','2028-03-05 -> 2028-03-05 Premiere'])
shifted=plan(['2028-02-28 -> 2028-03-02 Dreh','2028-03-02 -> 2028-03-04 Schnitt','2028-03-05 -> 2028-03-06 Premiere'])
for q in ['Was passiert, wenn sich Dreh um 1 Tag verzögert?','What if Dreh is delayed by 1 day?']:deps(q,buffer)
for q in ['Was passiert, wenn sich Dreh um 3 Tage verzögert?','What if Dreh is delayed by 3 days?']:deps(q,shifted)
delay('Dreh',3,shifted)
query('Wann findet Premiere statt?','2028-03-05','date')
query('When is Dreh?','2028-02-28','date')
for n in [0,-1,36501,2147483647]:delay('Dreh',n,'missing')
event('Extra')
delay('Dreh',3,shifted)
link('Extra','Premiere',1)
delay('Dreh',3,'missing')
assign('Extra','2028-03-05')
delay('Dreh',3,'ambiguous')
check('remove|Extra','true')
assign('Extra','2028-03-04')
delay('Dreh',3,shifted)
check('drop|Extra|Premiere','true')
check('drop|Extra|Premiere','false')
save('Person: Mia','person|Mia|-|-|-')
link('Mia','Dreh',0,False)
link('Dreh','Mia',0,False)
check('forget|Schnitt','true')
event('Schnitt')
deps('Was hängt von Dreh ab?','missing')
delay('Dreh',3,plan(['2028-02-28 -> 2028-03-02 Dreh']))
check('clear','ok')
event('Dreh');assign('Dreh','9999-12-30')
event('Ende');assign('Ende','9999-12-31')
link('Dreh','Ende',1)
delay('Dreh',1,'missing')
delay('Ende',1,'missing')
check('clear','ok')
for i in range(9):event('E'+str(i))
edges=[(i,j) for i in range(9) for j in range(i+1,9)]
for i,j in edges[:24]:link('E'+str(i),'E'+str(j),0)
link('E7','E8',1,False)
save('Mia attends E7','person|Mia|attends|event|E7','false')
check('drop|E0|E1','true')
save('Mia attends E7','person|Mia|attends|event|E7')
link('E7','E8',1,False)
# Independent expected values using forward relaxation over numbered acyclic fixtures.
for case in range(12):
 check('clear','ok')
 names=['E'+str(i) for i in range(6)]
 dates=[date(2027,12,24)+timedelta(days=3*i) for i in range(6)]
 for name,d in zip(names,dates):event(name);assign(name,str(d))
 links={(0,1):1,(0,2):6,(1,3):6,(2,3):3,(3,4):0}
 for i in range(5):
  for j in range(i+1,6):
   if rng.random()<0.4:links[i,j]=rng.randint(0,3*(j-i))
 order=list(links);rng.shuffle(order)
 for i,j in order:link(names[i],names[j],links[i,j])
 for root,n in [(0,1),(0,7),(1,3),(2,20),(5,30)]:
  impacted={root}
  proposal=dates.copy()
  proposal[root]+=timedelta(days=n)
  for i in range(6):
   if i in impacted:
    for (a,b),lag in links.items():
     if a==i:
      impacted.add(b)
      proposal[b]=max(proposal[b],proposal[a]+timedelta(days=lag))
  delay(names[root],n,plan([f'{dates[i]} -> {proposal[i]} {names[i]}' for i in impacted]))
 query('When is E4?',str(dates[4]),'date')
check('close','ok')
delay('E0',2,'closed')
deps('What depends on E0?', 'closed')
link('E0','E1',1,False)
check('drop|E0|E1','false')
out=[]
for cmd in [['./dateRun'],[os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp','date.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar'),'ExecKt']]:
 results=subprocess.run(cmd,input=''.join(x+'\n' for x,_ in cases),text=True,capture_output=True,check=True).stdout.splitlines()
 assert len(results)==len(cases)
 out.append(results)
 errors=[(x[:100],y,r) for (x,y),r in zip(cases,results) if y!=r]
 print(cmd[-1],len(cases)-len(errors),len(cases),errors)
assert out[0]==out[1] and not errors
with open('dependency-results.json','w') as f:json.dump([dict(input=x,expected=y,swift=a,kotlin=b) for (x,y),a,b in zip(cases,*out)],f,ensure_ascii=False,indent=2)
