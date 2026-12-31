import os, subprocess, json

cases = []
def check(action, topic, result, session=0):
    cases.append((f'{session}|{action}',f'{topic}|{result}'))

def ask(text, topic, result=None, key='w', session=0, mode='auto'):
    intent = 'explanation' if text.startswith(('How do ', 'How does ')) else 'unknown'
    expected = result if result is not None else intent + '|' + text
    check(f'{mode}|de|{text}|{key}', topic, expected, session)

def create(name, session=0):
    ask('Neues Thema: '+name,name,'switch|'+name,session=session)

def finish(topic, answer, key='w', expected='true', session=0):
    check('finish|'+key+'|'+answer,topic,expected,session)

music,script,camera,editing='Musik','Drehbuch','Kamera','Schnitt'
q='Wie passen Melodie und Rhythmus zusammen?'
ask(q,'-','select')
for topic in [music,script,camera,editing]:
    create(topic)
ask(q,editing,mode='begin')
ask('What about the camera?',editing,mode='begin')
for text,topic in [
    (q,music),
    ('How can we improve dialogue and plot?',script),
    ('Welche Blende passt zur Brennweite?',camera),
    ('Check the timeline and transitions.',editing),
    ('Wie läuft die Musik?',music),
    ('Wie steht es um unser Drehbuch?',script),
    ('What about the camera?',camera),
    ('Wie geht es weiter mit dem Schnitt?',editing),
    ('  Bitte   prüfe  die  MUSIK!  ',music),
    ('How about our screenplay?',script),
    ('Which lens and aperture should we use?',camera),
    ('Wie wirken die Übergänge in der Timeline?',editing),
    ('How do the chords fit the melody?',music),
    ('Wie wirken die Dialoge in der Szene?',script),
    ('Please check the camera.',camera),
    ('Was ist mit der Montage?',editing),
    ('Was gibt es Neues bei der Filmmusik?',music),
    ('What about the script?',script),
    ('Wie passen Belichtung und Verschlusszeit zusammen?',camera),
    ('Welche Schnitte braucht die Rohfassung?',editing)]:
    ask(text,topic)
    finish(topic,topic)
check('list',editing,'Schnitt,Kamera,Drehbuch,Musik')
for text in [
    'Wie passt die Melodie?', 'Wie klingt die Melodie Melodie?',
    'Wie passen Melodie und Rhythmus nicht zusammen?',
    'Wie passen Melodie oder Rhythmus zusammen?',
    'Wie passen „Melodie und Rhythmus“ zusammen?',
    'How do we mention melody and chords?',
    'How does the melody fit the rhythm of the scene?',
    'Wie passen Rhythmus und Melodie zum Schnitt?',
    'Wie passen Meldung und Akkordestapel zusammen?',
    'How about the camera bag?', 'How about camera equipment?',
    'Wie läuft die Musikschule?', 'Wie läuft der unbekannte Film?',
    'Wie läuft die Musik? Wie läuft das Drehbuch?',
    'Was ist mit der Musik und dem Drehbuch?',
    'Wie passen Melodie und Rhythmus '+('x'*360)+'?']:
    ask(text,editing)
ask('Write a poem about music.',editing,'creative|Write a poem about music.')
ask('Translate: How do melody and chords fit?',editing,'translation|Translate: How do melody and chords fit?')
ask('Edit this text.',editing,'ask','p')
ask(q,music,key='a')
check('reply|p|1|x',music,'stale')
ask('What about the script?',script,key='b')
finish(script,'late','a','false')
finish(script,'Szene','b')
ask(q,music)
finish(music,'Takt')
ask('Explain that.',music,'ref|Takt|')
finish(music,'Takt')
ask('Previous topic',script,'switch|Drehbuch')
ask('Erkläre das.',script,'ref|Szene|')
finish(script,'Mehr')
ask('Wie passen Dialog und Szene zu Melodie und Rhythmus?', '-', 'select')
ask('Erkläre das.', '-', 'select')
ask(q,music)
finish(music,'Neu')
for text,result in [('#fact Wie läuft das Drehbuch?','command'),('#rule What about the camera?','command'),
                    ('Hauptstadt von Ravenvale?','abstain'),('Was ist 6 mal 7?','rule|42'),
                    ('Hauptstadt von Frankreich?','fact|Paris')]:
    ask(text,music,result)
ask('New topic: Licht','-','full')
ask('Back to Kamera',camera,'switch|Kamera')
check('forget|Musik',camera,'true')
ask(q,camera)
check('list',camera,'Kamera,Drehbuch,Schnitt')
create('Bühne 2')
ask('How about editing?',editing)
ask('Wie läuft Bühne 2?', 'Bühne 2')
check('clear','-','ok')
create('Music')
create('Soundtrack')
ask(q,'-','select')
ask('Previous topic','Soundtrack','switch|Soundtrack')
check('forget|Music','Soundtrack','true')
create('Script')
ask(q,'Soundtrack')
create('Music',1)
create('Camera',1)
ask(q,'Music',session=1)
check('close','-','ok')
ask(q,'-','closed')
check('clear','-','ok')
ask('New topic: X','-','closed')
ask('What about the camera?','Camera',session=1)
out=[]
for cmd in [['./trackingRun'],[os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp','tracking.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar'),'ExecKt']]:
 results=subprocess.run(cmd,input=''.join(x+'\n' for x,_ in cases),text=True,capture_output=True,check=True).stdout.splitlines()
 assert len(results)==len(cases)
 out.append(results)
 errors=[(x[:100],y,r) for (x,y),r in zip(cases,results) if y!=r]
 print(cmd[-1],len(cases)-len(errors),len(cases),errors[:15])
assert out[0]==out[1] and not errors
with open('automatic-results.json','w') as f:json.dump([dict(input=x,expected=y,swift=a,kotlin=b) for (x,y),a,b in zip(cases,*out)],f,ensure_ascii=False,indent=2)
