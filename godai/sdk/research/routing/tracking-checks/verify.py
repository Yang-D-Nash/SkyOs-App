import json, os, subprocess
cases = []
def check(action, topic, result, session=0):
    cases.append((f'{session}|{action}', f'{topic}|{result}'))

def ask(text, topic, result, key='w', session=0):
    check(f'begin|de|{text}|{key}', topic, result, session)

def switch(text, topic, session=0):
    ask(text, topic, 'switch|' + topic, session=session)

def save(topic, value, session=0):
    ask('Write a poem.', topic, 'creative|Write a poem.', session=session)
    check('finish|w|' + value, topic, 'true', session)

def remember(topic, statement):
    check('suggest|x|' + statement, topic, 'true')
    check('confirm|x', topic, 'true')

a,b='Drehbuch','Musik'
follow='Erkläre das.'
person='Wo arbeitet sie?'
path='|session/user/employer'
ask(follow,'-','select')
ask('#fact Back to Film','-','command')
ask('#rule New topic: Musik','-','command')
ask('Hauptstadt von Ravenvale?','-','abstain')
switch('Neues Thema: Drehbuch.',a)
ask('Zurück zu?','-','invalid')
switch('Back to Drehbuch!',a)
ask('Switch to','-','invalid')
switch('Zurück zu Drehbuch.',a)
save(a,'Szene')
remember(a,'Mia arbeitet bei Nova')
switch('New topic: Musik',b)
ask(follow,b,'abstain')
ask(person,b,'missing')
save(b,'Takt')
remember(b,'Mia arbeitet bei Nord')
for text,topic,employer,value in [
        ('Zurück zu drehbuch',a,'Nova','Szene'),
        ('Previous topic.',b,'Nord','Takt'),
        ('  WECHSLE   ZU  Drehbuch ',a,'Nova','Szene'),
        ('Switch to MUSIK',b,'Nord','Takt')]:
    switch(text,topic)
    ask(person,topic,employer+path)
    ask(follow,topic,'ref|'+value+'|')
    check('finish|w|'+value,topic,'true')
    ask('Wo arbeitet Mia?',topic,employer+path)

check('list',b,'Musik,Drehbuch')
ask('Edit this text.',b,'ask','p')
switch('Vorheriges Thema',a)
check('reply|p|1|q',a,'stale')
switch('Back to Musik',b)
check('reply|p|1|q',b,'stale')
ask('Edit this text.',b,'ask','p')
check('reply|p|?|q',b,'retry')
check('reply|q|1|x',b,'summary|Edit this text.')
switch('Back to Drehbuch',a)
check('finish|x|wrong',a,'false')
switch('Back to Musik',b)
check('finish|x|late',b,'false')
check('cancel|x',b,'false')
ask('Was ist 6 mal 7?',b,'rule|42')
check('finish|w',b,'true')
switch('Back to Drehbuch',a)
ask('Hauptstadt von Frankreich?',a,'fact|Paris')
check('finish|w',a,'true')
switch('Previous topic',b)
ask('Explain that.',b,'ref|42|sdk/arithmetic')
check('finish|w|ok',b,'true')
switch('Previous topic',a)
ask('Und von Italien?',a,'fact|Rom')
check('finish|w',a,'true')
for text,result in [('#fact New topic: Test','command'),('#rule Back to Musik','command'),
                    ('Hauptstadt von Ravenvale?','abstain'),('x'*2049,'abstain'),
                    ('Write a poem about Musik.','creative|Write a poem about Musik.')]:
    ask(text,a,result)
check('cancel|w',a,'true')
check('suggest|y|Person: Tom',a,'true')
switch('Previous topic',b)
check('confirm|y',b,'false')
switch('Previous topic',a)
check('confirm|y',a,'false')
remember(a,'Tom works at Sky')
check('select|Mia,Tom',a,'true')
ask(person,a,'Mia,Tom','c')
switch('Previous topic',b)
check('choose|c|Mia',b,'stale')
switch('Previous topic',a)
check('choose|c|Mia',a,'stale')
check('select|Mia,Tom',a,'true')
ask(person,a,'Mia,Tom','d')
check('choose|d|Tom',a,'Sky'+path)
for text,result in [('Back to Dreh','unknown'),('New topic: musik','duplicate'),
                    ('New topic:','invalid'),('Neues Thema: A/B','invalid'),
                    ('New topic: '+'ü'*25,'invalid')]:
    ask(text,'-',result)
    ask(follow,'-','select')
    check('list','-','Drehbuch,Musik')
    switch('Previous topic',a)
switch('New topic:   Bühne   2','Bühne 2')
switch('New topic: '+'x'*48,'x'*48)
ask('New topic: Extra','-','full')
check('list','-', 'x'*48+',Bühne 2,Drehbuch,Musik')
switch('Back to Musik',b)
ask('Wo arbeitet Mia?',b,'Nord'+path)
check('forget|Bühne 2',b,'true')
check('forget|Bühne 2',b,'false')
ask('Write a poem.',b,'creative|Write a poem.','old')
check('forget|musik','-','true')
switch('New topic: Musik',b)
check('finish|old|Late',b,'false')
ask(follow,b,'abstain')
ask(person,b,'missing')
ask('Wo arbeitet Mia?',b,'missing')
switch('New topic: Musik',b,1)
save(b,'Private',1)
ask('Write a poem.',b,'creative|Write a poem.','outside')
check('finish|outside|Foreign',b,'false',1)
check('race|outside',b,'1')
ask(follow,b,'ref|once|')
ask(follow,b,'ref|Private|',session=1)
check('clear','-','ok')
check('list','-','')
ask('Previous topic','-','unknown')
switch('New topic: Musik',b)
ask(follow,b,'abstain')
ask('Edit this text.',b,'ask','p')
check('close','-','ok')
check('reply|p|1|z','-','closed')
check('clear','-','ok')
ask('New topic: Film','-','closed')
check('suggest|x|Person: Mia','-','false')
check('finish|w|Still here',b,'true',1)
out=[]
for cmd in [['./trackingRun'],[os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp','tracking.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar'),'ExecKt']]:
 results=subprocess.run(cmd,input=''.join(x+'\n' for x,_ in cases),text=True,capture_output=True,check=True).stdout.splitlines()
 assert len(results)==len(cases)
 out.append(results)
 errors=[(x[:100],y,r) for (x,y),r in zip(cases,results) if y!=r]
 print(cmd[-1],len(cases)-len(errors),len(cases),errors[:8])
assert out[0]==out[1] and not errors
with open('tracking-results.json','w') as f:json.dump([dict(input=x,expected=y,swift=a,kotlin=b) for (x,y),a,b in zip(cases,*out)],f,ensure_ascii=False,indent=2)
