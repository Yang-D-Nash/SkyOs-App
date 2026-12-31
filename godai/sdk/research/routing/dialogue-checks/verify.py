import os,json,subprocess
cases=[]
def check(action,result,s=0):
    cases.append((str(s)+'|'+action,result))
def begin(text,result,key='w',s=0,lang='de'):
    check(f'begin|{lang}|{text}|{key}',result,s)
def finish(answer=None,key='w',result='idle|true',s=0):
    check('finish|'+key+('' if answer is None else '|'+answer),result,s)
def ref(text,expected,s=0):
    begin(text,'awaiting|ref|'+expected,s=s)

missing='idle|abstain'
for lang,text,choice,task,follow in [
    ('de','Bearbeite diesen Text.','2','translation','Erkläre das.'),
    ('en','Translate or summarize this.','Summarize','summary','Explain that.')]:
    check('clear','idle|ok')
    begin(follow,missing)
    begin(text,'asking|ask','p',lang=lang)
    check('reply|p|?|q','asking|retry')
    check('reply|p|1|old','asking|stale')
    check('reply|q|'+choice+'|w','awaiting|'+task+'|'+text)
    check('reply|q|1|old','awaiting|stale')
    finish('Ergebnis 🌙')
    finish('late',result='idle|false')
    ref(follow,'Ergebnis 🌙|')
    finish('Details')
    ref('Explain the second last answer','Ergebnis 🌙|')
    finish('Other')
    begin(text,'asking|ask','p',lang=lang)
    check('reply|p|cancel|x','idle|cancelled')
    ref(follow,'Other|')
    check('cancel|w','idle|true')
    check('cancel|w','idle|false')
    begin(follow,missing)
    begin(text,'asking|ask','p',lang=lang)
    check('reply|p|?|q','asking|retry')
    check('reply|q|?|x','idle|cancelled')

begin('Hauptstadt von Frankreich?','awaiting|fact|Paris')
finish()
begin('Und von Italien?','awaiting|fact|Rom')
finish()
ref('Explain that.','Rom|native/reference.hpp')
finish('Italy')
begin('Was ist 6 mal 7?','awaiting|rule|42')
finish('fake',result='idle|false')
begin('Explain that.',missing)
begin('Was ist 6 mal 7?','awaiting|rule|42')
finish()
begin('Hauptstadt von Frankreich?','awaiting|fact|Paris')
finish('Fake',result='idle|false')
begin('Und von Italien?',missing)
begin('Hauptstadt von Ravenvale?',missing)
begin('',missing)
begin('x'*2049,missing)
for text,intents in [('Write a scene and translate it.','creative,translation'),
                     ('Schreibe eine Kurzfassung der Rede.','summary'),
                     ('  Hello!  ','unknown')]:
    begin(text,'awaiting|'+intents+'|'+text)
    finish('Reply')

ask='Edit this text.'
write='Write a poem.'
ready='awaiting|creative|'+write
begin(write,ready,'old')
begin(ask,'asking|ask','p')
finish('Late','old','asking|false')
begin(ask,'asking|ask','q',1)
check('reply|p|1|x','asking|stale',1)
check('reply|q|1|other','awaiting|summary|'+ask,1)
finish('Foreign','other','asking|false')
begin('#fact hello','idle|command')
check('reply|p|1|x','idle|stale')
finish('Private','other',s=1)
begin('Explain that.',missing)
ref('Explain that.','Private|',1)
check('clear','idle|ok',1)
finish('Late',result='idle|false',s=1)
begin('Explain that.',missing,s=1)
begin(ask,'asking|ask','p')
check('clear','idle|ok')
check('reply|p|1|x','idle|stale')
begin(write,ready,'a')
begin(write,ready,'b')
check('cancel|a','awaiting|false')
finish('Late','a','awaiting|false')
finish('Fresh','b')
ref('Explain that.','Fresh|')
finish('Next')
for invalid in [None,'','   ','ü'*193]:
    begin(write,ready)
    finish(invalid,result='idle|false')
    finish('again',result='idle|false')
    begin('Explain that.',missing)
check('clear','idle|ok')
begin(write,ready)
check('race|w','idle|1')
ref('Explain that.','once|')
finish('again')
begin('Explain the answer 3 turns ago',missing)
check('clear','idle|ok')
for i in range(10):
    begin(write,ready)
    finish(str(i))
ref('Explain the answer 8 turns ago','2|')
finish('more')
begin('Explain the answer 9 turns ago',missing)
begin(write,ready)
check('close','closed|ok')
finish('Late',result='closed|false')
check('cancel|w','closed|false')
check('clear','closed|ok')
begin(write,'closed|closed')
check('close','closed|ok')
begin(ask,'asking|ask','p',1)
check('close','closed|ok',1)
check('reply|p|1|x','closed|closed',1)
out=[]
for cmd in [['./dialogueRun'],[os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp','dialogue.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar'),'ExecKt']]:
 results=subprocess.run(cmd,input=''.join(x+'\n' for x,_ in cases),text=True,capture_output=True,check=True).stdout.splitlines()
 assert len(results)==len(cases)
 out.append(results)
 errors=[(x[:100],y,r) for (x,y),r in zip(cases,results) if y!=r]
 print(cmd[-1],len(cases)-len(errors),len(cases),errors[:8])
assert out[0]==out[1] and not errors
with open('dialogue-results.json','w') as f:json.dump([dict(input=x,expected=y,swift=a,kotlin=b) for (x,y),a,b in zip(cases,*out)],f,ensure_ascii=False,indent=2)
