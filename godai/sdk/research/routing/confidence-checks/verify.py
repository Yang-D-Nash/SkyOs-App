from dataset import dataset
import json,os,subprocess,collections,statistics
tests=[]
def check(q,r):tests.append((q,r))
for text,basis in [
 ('#rule Explain this','command'),('Hauptstadt von Frankreich?','glossary'),
 ('Welche Stadt ist die Hauptstadt von Ravenvale?','missing'),('Was ist 6 mal 7?','calculation'),
 ('A > B, B > C. A > C?','deduction'),('A > B. A > C?','missing'),
 ('A > B, B > A. A > B?','conflict'),('Daten: a=b','blocked'),
 ('','invalid'),('x'*2049,'invalid'),('What happens next?','unverified'),
 ('Translate this story.','unverified'),('Warum ist der Himmel blau?','unverified')]:
 check('route|'+text,basis)
for cmd,result in [
 ('context|Wie heißt unser Film?', 'missing'),('set|Nordlicht','true'),
 ('context|Wie heißt unser Film?', 'user'),('memory|Answer','true'),('context|Explain that','history'),
 ('graph|Who owns Lens?','missing'),('add|Mia owns Lens','true'),('graph|Who owns Lens?','user'),
 ('add|Tom owns Lens','true'),('graph|Who owns Lens?','ambiguous'),('graph|Hauptstadt von Italien?','glossary'),
 ('add|Event: A','true'),('add|Event: B','true'),('link|1','true'),('eval|1|1|-','missing'),
 ('date|A|2028-01-01','true'),('date|B|2028-01-04','true'),('delay','conditional'),
 ('eval|1|1|-','conditional'),('eval|2|1|-','tradeoff'),('eval|0|0|-','tie'),
 ('eval|2|1|2028-01-03','infeasible'),('eval|-2|1|-','invalid'),
 ('remove|B','true'),('date|B|2028-01-01','true'),('eval|2|1|-','conflict'),('add|Event: C','true'),('date|C|2028-01-05','true'),('close','ok'),('eval|1|1|-','closed'),
 ('graph|Who owns Lens?','closed')]:check(cmd,result)
for c,n in [(0,0),(1,9),(10,9),(-1,15),(12,11),(0,-5),(0,10),(10,10),(21,25)]:
 check(f'custom|Explain the sun.|{c}|{n}','explanation|unverified|'+(f'{c},{n},{(c+1)/(n+2)}' if n>=10 and 0<=c<=n else '-'))
for x,y in [('Hello','unknown|unverified'),('Was ist 6 mal 7?','calculation|calculation'),
 ('What is the capital of France?','fact|glossary'),('Hauptstadt von Atlantis?','fact|missing'),('#fact Mars','command|command'),
 ('Write a joke and translate it.','creative|unverified')]:check('custom|'+x+'|10|10',y+'|-')
train,test=dataset(False),dataset(True)
rows=train+test
commands=[x for x,_ in tests]+['lab|'+x for x,_ in rows]
outputs=[]
for cmd in [['./confidenceRun'],[os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp','confidence.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar'),'ExecKt']]:
 results=subprocess.run(cmd,input=''.join(x+'\n' for x in commands),text=True,capture_output=True,check=True).stdout.splitlines()
 assert len(results)==len(commands)
 errors=[(x[:40],expected,r) for (x,expected),r in zip(tests,results) if expected!=r]
 print(cmd[-1],len(tests),errors)
 assert not errors
 outputs.append(results)
assert outputs[0]==outputs[1]
counts=json.load(open('fit.json'))
data=[]
for i,((x,y),r) in enumerate(zip(rows,outputs[0][len(tests):])):
 pred,basis,score=r.split('|')
 p=None
 if score!='-':
  c,n,prob=score.split(',')
  assert [int(c),int(n)]==counts[pred] and basis=='unverified'
  p=float(prob)
  assert abs(p-(int(c)+1)/(int(n)+2))<1e-12
 else:assert pred not in counts or y=='multiple'
 data.append(dict(input=x,gold=y,predicted=pred,basis=basis,estimate=p,split='fit' if i<len(train) else 'test'))
for label,count in counts.items():
 sample=[row for row in data[:len(train)] if row['predicted']==label]
 assert [sum(row['gold']==label for row in sample),len(sample)]==count
held=[r for r in data[len(train):] if r['estimate']!=None]
p0=sum(v[0] for v in counts.values())/sum(v[1] for v in counts.values())
def metrics(pairs):
 groups=collections.defaultdict(list)
 for p,y in pairs:groups[p].append(y)
 return dict(brier=statistics.mean((p-y)**2 for p,y in pairs),ece=sum(abs(p*len(ys)-sum(ys)) for p,ys in groups.items())/len(pairs))
pairs=[(r['estimate'],r['predicted']==r['gold']) for r in held]
report=dict(checked=len(tests),fit=len(train),test=len(test),scored=len(held),correct=sum(y for p,y in pairs),
 calibrated=metrics(pairs),constant=p0,baseline=metrics([(p0,y) for p,y in pairs]))
print(report)
print([(r['input'],r['predicted']) for r in held if r['predicted']!=r['gold']])
with open('confidence-results.json','w') as f:json.dump(dict(summary=report,counts=counts,checks=tests,samples=data),f,ensure_ascii=False,indent=2)
