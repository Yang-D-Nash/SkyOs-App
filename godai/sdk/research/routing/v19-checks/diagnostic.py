import sys, pathlib
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parents[1]/"intelligence-v18"))
from check import *
root=Path(__file__).resolve().parent/'replay'
import os,subprocess,itertools
os.chdir(routing)
cases=[]
for i in [35,363]:
    _,lang,qs=rows[i//8]
    for upper,nfd,spaces,edges,punctuation in itertools.product([0,1],repeat=5):
        q=qs[i%8]
        if upper:q=q.upper()
        if nfd:q=unicodedata.normalize('NFD',q)
        if spaces:q=q.replace(' ','   ')
        if punctuation:q+='?!'
        if edges:q='  '+q+'  '
        cases.append(dict(id=i+1,text=q,lang=lang,flags=[upper,nfd,spaces,edges,punctuation]))
actions=['encode|'+c['lang']+'|'+c['text'] for c in cases]
cp='v19Quality.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar')
def run(cmd):
    data=subprocess.run(cmd,input='\n'.join(actions)+'\n',text=True,stdout=subprocess.PIPE,check=True).stdout.splitlines()
    assert len(data)==len(cases)
    return data
for key,cmd in [('swift',['./v19QualityRun']),('kotlin',[os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp',cp,'ExecKt'])]:
    for c,v in zip(cases,run(cmd)):c[key]=v!='-'
for c in cases:
    if c['swift']!=c['kotlin']: print(c['id'],c['flags'],c['swift'],c['kotlin'])
(root/'diagnostic.json').write_text(json.dumps(cases,ensure_ascii=False,indent=2)+'\n')
