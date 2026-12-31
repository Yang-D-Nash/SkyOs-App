import os, subprocess, json

cases = []
def check(action, topic, result, session=0):
    cases.append((f'{session}|{action}',f'{topic}|{result}'))

def ask(text, topic, result=None, vector='', space='lab', session=0):
    check(f'semantic|{space if vector else ""}|{text}|w|{vector}', topic,
          result if result is not None else 'unknown|' + text, session)

def profile(topic, name, groups='', vector='', expected='true', space='lab',session=0):
    check(f'profile|{name}|{groups}|{space if vector else ""}|{vector}',topic,expected,session)

def create(name,session=0):
    ask('New topic: '+name,name,'switch|'+name,session=session)

def back(name):
    ask('Zurück zu '+name,name,'switch|'+name)

a,b,c='Nordlicht','Projekt 27','Lernplan'
garden='rosen,blumen,flowers,roses;wasser,gießen,bewässern,water,watering;erde,soil'
rail='bahn,zug,train,rail;fahrkarte,ticket,tickets;bahnhof,station,gleis,platform'
q='Brauchen die Blumen Wasser?'
t='Where can I buy train tickets?'
v='Wann fährt die nächste Verbindung?'
profile('-',a,garden,expected='false')
create(a)
create(b)
create(c)
profile(c,a,garden,'1,0,0')
profile(c,b,rail,'0,1,0')
for text,topic in [(q,a),(t,b),('Soll ich die Rosen gießen?',a),
                   ('Wo ist das Gleis für die Bahn?',b),('Do flowers need watering?',a),
                   ('Wo kaufe ich die Fahrkarte für den Zug?',b),('ROSEN, ERDE und Sonne!',a),
                   ('Which platform is my train on?',b)]:
    ask(text,topic)
    check('finish|w|'+topic,topic,'true')
for text in ['Rosen und Blumen?', 'Rosen Rosen?', 'Brauchen die Blumen kein Wasser?',
             'Wann blühen Wasserrosen?', '„Blumen und Wasser“', 'Blumen oder Wasser?',
             'Blumen und Wasser '+('a'*380)+'?']:
    ask(text,b)
check('begin|de|'+q+'|w',b,'unknown|'+q)
check('auto|de|'+q+'|w',b,'unknown|'+q)
ask('Blumen und Wasser im Zug mit Ticket?', '-', 'select')
back(c)
ask(q,a)
check('finish|w|Garten',a,'true')
ask('Erkläre das.',a,'ref|Garten|','0,1,0')
check('finish|w|Mehr',a,'true')
for follow in ['Erklär das!', 'Erkläre  das genauer.', 'Fasse das zusammen.', 'Explain that.', 'Explain it.']:
    ask(follow,a,'ref|Mehr|','0,1,0')
    check('finish|w|Mehr',a,'true')
ask('Wo arbeitet sie?',a,'missing','0,1,0')
ask('Wo findet es statt?',a,'missing','0,1,0')
ask('Wem gehört es?',a,'missing','0,1,0')
ask('Wie viel Flüssigkeit brauchen die Pflanzen?',a,vector='8,1,0')
ask(v,b,vector='0,9,1')
ask(v,b,vector='0,0,2')
ask(v,b,vector='-3,0,0')
ask(v,b,vector='1,0,0',space='different')
ask(v,b,vector='1,0')
ask(v,b,vector='NaN,0,1')
ask(v,b,vector='0,0,0')
ask(v,b,vector='0.79,0,0.613')
ask(v,a,vector='4,0,3')
ask(v,b,vector='1,7,0')
ask(q,'-','select','0,1,0')
back(c)
profile(c,c,'','1,0,0.1')
ask(v,'-','select','1,0,0')
back(c)
profile(c,c,'lesen,reading;buch,book')
ask(v,a,vector='1,0,0')
ask('Welches Buch soll ich lesen?',c)
for group in ['','rosen','rosen;ROSEN','rose;','rose;two words','rose;#rule','rose;'+'x'*49,
              ';'.join('term'+str(i) for i in range(13)),
              'rose;'+','.join('alias'+str(i) for i in range(9))]:
    profile(c,a,group,expected='false')
for vector in ['1','1,NaN','0,0','Infinity,1','1e300,1','1e-50,0',','.join(['1']*4097)]:
    profile(c,a,vector=vector,expected='false')
for space in ['','two words','x'*65]:
    profile(c,a,vector='1,0',space=space,expected='false')
ask(q,a)
back(c)
ask('Wie gedeihen die Kräuter?',a,vector='1,0,0')
back(c)
profile(c,a,garden,'1,1e-50,0')
ask(q,a)
for text,result in [('#fact Blumen Wasser','command'),('#rule Bahn Ticket','command'),
                    ('Hauptstadt von Frankreich?','fact|Paris'),('Was ist 6 mal 7?','rule|42'),
                    ('Hauptstadt von Ravenvale?','abstain')]:
    ask(text,a,result,'0,1,0')
create('Musik')
ask('Wie passen Melodie und Rhythmus zusammen?', '-', 'select','0,1,0')
back('Musik')
ask('Wie passen Melodie und Rhythmus zusammen?', 'Musik')
check('forget|Nordlicht','Musik','true')
create(a)
back(b)
ask(q,b,vector='1,0,0')
create(b,1)
create(a,1)
ask(t,a,vector='0,1,0',session=1)
check('clear','-','ok')
create(b)
create(c)
ask(t,c,vector='0,1,0')
profile(c,b,vector='1,0,0')
ask('Wann beginnt die Reise?',b,vector='1,0,0')
back(c)
ask('Wann beginnt die Reise?',c)
ask('Wann beginnt die Reise?',c,vector='1,0,0',space='wrong')
ask('Wann beginnt die Reise?',b,vector='2,0,0')
check('close','-','ok')
profile('-',c,rail,expected='false')
ask(t,'-','closed')
out=[]
for cmd in [['./trackingRun'],[os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp','tracking.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar'),'ExecKt']]:
 results=subprocess.run(cmd,input=''.join(x+'\n' for x,_ in cases),text=True,capture_output=True,check=True).stdout.splitlines()
 assert len(results)==len(cases)
 out.append(results)
 errors=[(x[:100],y,r) for (x,y),r in zip(cases,results) if y!=r]
 print(cmd[-1],len(cases)-len(errors),len(cases),errors[:15])
assert out[0]==out[1] and not errors
with open('meaning-results.json','w') as f:json.dump([dict(input=x,expected=y,swift=a,kotlin=b) for (x,y),a,b in zip(cases,*out)],f,ensure_ascii=False,indent=2)
