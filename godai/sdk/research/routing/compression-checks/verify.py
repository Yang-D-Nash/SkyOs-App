import os,random,json,subprocess,string
from pathlib import Path
rng=random.Random(30122026)
def noise(n):return ''.join(rng.choices(string.ascii_letters+string.digits,k=n))
sets={
'film':[f'Szene {i}: Die Kamera folgt Mia durch den Wald. Am Ende des Weges wartet das Filmteam.' for i in range(1,9)],
'mixed':['Paris','Madrid','Rom','42','Kamera','Licht','Ton','Schnitt'],
'max':['🚀'*96]*8,
'eviction':[f'Nummer {i} '+('abc'*63) for i in range(14)],
'noise':[noise(100) for _ in range(8)],
'decomposed': ['Café','Cafe\u0301','Straße','STRASSE','地火空','👩🏽‍🚀','ßßßßß','  spaces  '],
'distance': [noise(290),'x'*80],
'boundary':['Ä'*192, 'a', 'Z'*383],
}
sets['distance'].append(sets['distance'][0])
for i in range(25):
 corpus=[]
 for j in range(10):
  x=rng.choice(['ab'*55,'ß'*75,'🎥A'*45,noise(rng.randint(1,345)),noise(9)*30])
  corpus.append(str(j)+x)
 sets['random'+str(i)]=corpus
commands=[]
def op(x,w,s=0):commands.append((str(s)+'|'+x,w))
def load(rows,s):
 op('clear','0',s)
 for x in rows:
  op('begin|a|Hallo','free',s);op('finish|a|'+x,'true',s)
def run():
 outs=[]
 for cmd in [['./compareRun'],[os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp','compare.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar'),'ExecKt']]:
  p=subprocess.run(cmd,input=''.join(x+'\n' for x,_ in commands),text=True,capture_output=True,check=True)
  results=p.stdout.splitlines()
  assert len(results)==len(commands)
  for (x,w),r in zip(commands,results):
   assert w==None or w.encode()==r.encode(),(x,w,r)
  outs.append(results)
 assert outs[0]==outs[1]
 return outs[0]
for rows in sets.values():
 for s in [0,1]:
  load(rows,s);op('stats',None,s)
stats=iter([list(map(int,r.split(','))) for (x,w),r in zip(commands,run()) if w==None])
commands.clear()
report={}
for key,rows in sets.items():
 compact=next(stats);plain=next(stats)
 assert compact[0]>=plain[0]
 for n,raw,stored in [compact,plain]:
  assert 1<=n<=8 and 0<stored<=min(384,raw) and raw==sum(len(v.encode()) for v in rows[-n:])
 assert plain[1]==plain[2]
 if key=='max':assert compact[0]==8 and compact[1]==3072
 if key=='eviction':assert compact[0]==8
 if key=='film':assert compact[0]>plain[0]
 if key=='noise':assert compact==plain
 report[key]=dict(compressed=compact,plain=plain)
 for index in range(1,min(8,compact[0]+1)+1):
  load(rows,0)
  op('begin|a|Explain the answer '+str(index)+' turns ago','ref '+rows[-index]+'||' if index<=compact[0] else 'stop nomatch insufficient')
load(sets['max'],0)
op('begin|a|'+' '*373+'Explain that','stop inputlimit none')
op('clear','0');op('stats','0,0,0')
op('begin|a|Hauptstadt von Frankreich?','fact Paris native/reference.hpp 2026-12-30.1')
op('finish|a','true')
op('begin|a|Test','free')
op('finish|a|Paris','true')
op('begin|a|Erkläre die vorletzte Antwort','ref Paris|native/reference.hpp|2026-12-30.1')
op('finish|a|Paris','true')
op('begin|a|Explain that','ref Paris||')
op('clear','0');op('finish|a|stale','false')
op('begin|a|Hello','free');op('finish|a|'+'x'*385,'false')
op('stats','0,0,0')
op('race','1');op('begin|a|Explain that','ref ok||');op('finish|a|ok','true')
op('begin|a|Other','free',1);op('finish|a|separate','true',1)
op('begin|a|Explain that','ref ok||')
op('close','0');op('stats','0,0,0');op('begin|a|Hello','stop closed none')
op('begin|a|Explain that','ref separate||',1)
run()
print(len(report),sum(v['compressed'][0] for v in report.values()),len(commands))
print(list(report.items())[:8])
Path('compression-results.json').write_text(json.dumps(report,indent=2)+'\n')
