import os,subprocess,json,collections
from pathlib import Path
src=Path('confidence-results.json')
if not src.exists():src=Path(__file__).resolve().parents[1]/'confidence-results.json'
rows=[r for r in json.loads(src.read_text())['samples'] if r['split']=='test']
payload=''.join('0|begin|a|en|'+r['input']+'\n' for r in rows)
out=[]
for cmd in [['./clarifierRun'],[os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp','clarifier.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar'),'ExecKt']]:
 res=subprocess.run(cmd,input=payload,text=True,capture_output=True,check=True).stdout.splitlines()
 assert len(res)==len(rows)
 out.append(res)
assert out[0]==out[1]
table=[]
for row,response in zip(rows,out[0]):
 kind,value,*rest=response.split('|')+['']
 if kind=='selected':
  assert value==row['gold']
 elif kind=='mention':
  assert row['gold']=='unknown'
 else:
  assert kind in ('standard','command','fact','abstain')
  if kind=='standard':assert value==row['predicted']
 table.append(dict(input=row['input'],previous=row['predicted'],gold=row['gold'],result=response))
print(collections.Counter(x['result'].split('|')[0] for x in table))
Path('clarification-replay.json').write_text(json.dumps(table,ensure_ascii=False,indent=2))
