"""Separate positive controls, excluded from the new-question counts."""
from check import *
import os,subprocess
os.chdir(routing)
actions=[]
cases=[]
for i,line in enumerate((routing/'v13-checks/fresh.txt').read_text().splitlines()):
    k,de,en=line.split('|')
    assert labels[i]==k
    for lang,q,why,then in [('de',de,'Wie lange dauert das?','Und dann?'),('en',en,'How long does it take?','And then?')]:
        for tag,first in [('legacy',q),('simple',why)]:
            actions.extend([f'clear|{lang}|-',f'add|{lang}|T{i}|{profiles[k]}',f'trace|{lang}|{profiles[k]}|start',
                            f'trace|{lang}|{first}|next',f'trace|{lang}|{then}|end'])
            cases.append((i,tag))
cp='intelligence13.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar')
def run(cmd):
    return subprocess.run(cmd,input='\n'.join(actions)+'\n',text=True,check=True,stdout=subprocess.PIPE).stdout.splitlines()
a=run(['./intelligence13Run'])
b=run([os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp',cp,'ExecKt'])
assert a==b and len(a)==len(actions)
for tag in ['legacy','simple']:
    first=both=0
    for n,(i,t) in enumerate(cases):
        if t!=tag: continue
        x,y=a[5*n+3:5*n+5]
        ok=x.removesuffix('|context')==f'T{i}|standard|start|1'
        first+=ok
        both+=ok and y.removesuffix('|context')==f'T{i}|standard|next|2'
    print(tag,first,both)
    if tag=='legacy': assert first==55
    else: assert both==64
(root/'controls.json').write_text(json.dumps(list(zip(actions,a)),ensure_ascii=False,indent=2)+'\n')
