"""State transitions, lexical compatibility and independent vector checks."""
import json, math, os, subprocess
from pathlib import Path
root = Path(__file__).resolve().parent.parent
profiles = json.loads((root/'holdout-results.json').read_text())['profiles']
data = (root/'GodaiEmbeddingWeights.swift').read_text().split(chr(34)*3)[1::2]
table = {w:list(map(int,v)) for chunk in data for line in chunk.splitlines()
         if line.strip() for w,*v in [line.split()]}
def unit(v):
    n=math.hypot(*v)
    return [x/n for x in v]
def vector(desc):
    return unit([sum(col) for col in zip(*(table[w] for w in desc.lower().split()))])
def mix(v,word):
    return unit([3*x+y for x,y in zip(v,unit(table[word]))])

cases=[]
def check(action,topic,expected,vec=None,s=0):
    cases.append((f'{s}|{action}',topic+'|'+expected,vec))
def ask(text,topic,expected,key='x',s=0,lang='de'):
    check(f'ask|{key}|{text}|{lang}',topic,expected,s=s)
def ready(text,topic,v,ref='-',depth=0,key='x',s=0,lang='de'):
    check(f'ask|{key}|{text}|{lang}',topic,f'ready|{depth}|{ref}|{text}',v,s)
def finish(topic,text,key='x',result='true',s=0):
    check('finish|'+key+('' if text is None else '|'+text),topic,result,s=s)
def new(name,desc,s=0):
    ask('New topic: '+name,name,'switch',s=s)
    check(f'profile|{name}|{desc}',name,'true',s=s)
def clear(): check('clear','-','ok')

# Each pair of identical questions should carry a different reference in every topic.
for i,(label,desc) in enumerate(profiles.items()):
    clear()
    new('A',desc)
    v=vector(desc)
    ready(desc,'A',v)
    finish('A',f'Answer {i}')
    ready('Wie lange dauert das?','A',v,f'Answer {i}',1)
    finish('A',f'Next {i}')
    ready('And then?','A',v,f'Next {i}',2,lang='en')
    finish('A','last')
    ask('Warum?','A','clarify')
    first=desc.split()[0].lower()
    ready(desc,'A',v)
    finish('A',label)
    ready('And the '+first+'?', 'A',mix(v,first),label,1,lang='en')
    finish('A','continued')
    other=list(profiles.values())[(i+1)%32].split()[0]
    ask('Und '+other+'?', 'A','clarify')

# Fresh tasks and unrelated cues must never carry an earlier answer.
clear()
new("A","Teig kneten")
for query in ["Write a poem.", "Who is there?", "Wie lange dauert der Film?",
              "What is my order number?", "Wie oft fährt der Bus?", "Hello!", "Why is the sky blue?"]:
    ready("Teig kneten","A",vector("Teig kneten"))
    finish("A","secret")
    ready(query,"A",None)
for query in ["Und der Zug?", "And the aperture?", "What about the planet?", "Und der Regen?"]:
    ready("Teig kneten","A",vector("Teig kneten"))
    finish("A","secret")
    ask(query,"A","clarify")
ready("Teig kneten","A",vector("Teig kneten"))
finish("A","secret")
ask("Edit this text.","A","ask","p")
check("reply|p|cancel","A","cancelled")
ask("What next?","A","clarify")
clear()
a,b='Teig kneten','Zug Bahnhof'
va,vb=vector(a),vector(b)
new('A',a)
ask('Warum?','A','clarify')
ready(a,'A',va)
finish('A','Brot')
new('B',b)
ask('Wie lange dauert das?','B','clarify')
ready(b,'B',vb)
finish('B','Reise')
ask('Back to A','A','switch')
ready('Und die Hefe?', 'A',mix(va,'hefe'),'Brot',1)
finish('A','warm')
ask('Previous topic','B','switch')
ready('And the platform?', 'B',mix(vb,'platform'),'Reise',1,lang='en')
finish('B','Drei')
ready(a,'A',va,key='old')
ready(b,'B',vb,key='new')
finish('B','late','old','false')
finish('B','aktuell','new')
finish('B','late','new','false')
ready('Why?', 'B',vb,'aktuell',1,lang='en')
check('cancel|x','B','true')
ask('Why?', 'B','clarify')
for text in ['','x'*385]:
    ready(b,'B',vb)
    finish('B',text,result='false')
    ask('Und danach?','B','clarify')
for text,result in [('#fact Paris','command'),('Hauptstadt von Ravenvale?','abstain')]:
    ready(b,'B',vb)
    finish('B','alt')
    ask(text,'B',result)
    ask('Warum?','B','clarify')
for text,result in [('Hauptstadt von Frankreich?','Paris'),('Was ist 6 mal 7?','42')]:
    ask(text,'B',result)
    finish('B',None)
    ask('Warum?','B','clarify')
ready(b,'B',vb)
finish('B','neu')
ask('Und die Hefe?', 'B','clarify')
ready(b,'B',vb)
finish('B','neu')
ask('What about xyzzy?', 'B','clarify')
ready(b,'B',vb)
finish('B','neu')
ready('Hello!', 'B',None)
finish('B','unrelated')
ask('Why?', 'B','clarify')
ready(b,'B',vb,key='before')
check('profile|B|Zug Bahnhof','B','true')
finish('B','stale','before','false')
ask('Why?', 'B','clarify')
ask('Edit this text.','B','ask','p')
check('reply|p|cancel','B','cancelled')
ready(b,'B',vb,key='same')
new('B',b,1)
finish('B','foreign','same','false',1)
finish('B','private','same')
ask('Why?','B','clarify',s=1)
ready('Why?','B',vb,'private',1,key='forgotten')
check('forget|B','-','true')
finish('-','late','forgotten','false')
new('B',b)
ask('Why?','B','clarify')
ready(b,'B',vb)
finish('B','private')
clear()
new('B',b)
ask('Why?','B','clarify')
ready(b,'B',vb)
check('close','-','ok')
finish('-','late',result='false')
clear()
ask('New topic: C','-','closed')

def runs(actions):
    cp='v6.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar')
    for cmd in [['./v6Run'],[os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp',cp,'ExecKt']]:
        rows=subprocess.run(cmd,input='\n'.join(actions)+'\n',text=True,stdout=subprocess.PIPE,check=True).stdout.splitlines()
        assert len(rows)==len(actions)
        yield rows

if __name__=='__main__':
    report=[]
    for (action,expected,vec),a,b in zip(cases,*runs([c[0] for c in cases])):
        def valid(result):
            if '|ready|' not in result: return expected==result and vec is None
            value,data=result.rsplit('|',1)
            if value!=expected: return False
            if data=='-' or vec is None: return data=='-' and vec is None
            numbers=list(map(float,data.split(',')))
            return len(numbers)==24 and all(abs(x-y)<1e-12 for x,y in zip(numbers,vec))
        report.append(dict(action=action,expected=expected,swift=valid(a),kotlin=valid(b)))
        if not valid(a) or not valid(b): print(action[:65],expected[:60],a[:65],b[:65])
    failures=sum(not (r['swift'] and r['kotlin']) for r in report)
    print(len(report),failures)
    assert not failures
    Path('v6-results.json').write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n')
