import os,json,subprocess
cases=[]
def check(action,result,s=0):cases.append((str(s)+'|'+action,result))
def ask(q,r,s=0):check('route|'+q,r,s)
def suggest(q,r='-',t='a',s=0):check('suggest|'+t+'|'+q,r,s)
def confirm(r='true',t='a',s=0):check('confirm|'+t,r,s)
def save(q,r,accepted='true',s=0):
 suggest(q,r,s=s)
 confirm(accepted,s=s)
def see(q,r,path):ask(q,r+'|session/user/'+path)
def select(names,expected='true',s=0):check('select|'+names,expected,s)
def query(q,r,k='a',s=0):ask(q+'|'+k,r,s)
def choose(name,r,k='a',s=0):check('choose|'+name+'|'+k,r,s)
job='Mia arbeitet bei Nova Studio.'
em='person|Mia|employer|organization|Nova Studio'
who='Wo arbeitet sie?'
nova='Nova Studio|session/user/employer'
de='Wen oder was meinst du?|Mia,Tom'
en='Who or what do you mean?|Mia,Tom'
ask(who,'missing')
suggest(job,em)
ask(who,'missing')
confirm('false')
save(job,em)
ask(who,nova)
ask(who,'missing',1)
save('Nova Studio hat seinen Sitz in Köln.', 'organization|Nova Studio|base|place|Köln')
save('Tom works at North','person|Tom|employer|organization|North')
save('Mia owns Lens','person|Mia|owns|object|Lens')
save('Mia attends Premiere','person|Mia|attends|event|Premiere')
save('Premiere takes place in Paris','event|Premiere|venue|place|Paris')
for name,value,path,questions in [
 ('Mia','Nova Studio','employer',[who,'WHERE DOES SHE WORK?','Wo arbeitet diese Person?','Where does this person work?']),
 ('Tom','North','employer',['Wo arbeitet er?','Where does he work?']),
 ('Mia','Lens','owns',['Was besitzt sie?','What does she own?']),
 ('Mia','Premiere','attends',['Welches Ereignis besucht sie?','Which event does she attend?']),
 ('Nova Studio','Köln','base',['Wo hat sie ihren Sitz?','Where is it based?','Where is this company based?','Wo hat diese Organisation ihren Sitz?']),
 ('Nova Studio','Mia','employee',['Wer arbeitet bei dieser Firma?', 'Wer arbeitet bei dieser Organisation?', 'Wer arbeitet bei ihr?','Who works at it?']),
 ('Lens','Mia','owner',['Wem gehört es?','Who owns it?']),
 ('Premiere','Paris','venue',['Wo findet es statt?','Where does it take place?']),
 ('Premiere','Mia','participant',['Wer besucht dieses Ereignis?','Who attends it?'])]:
    for q in questions:
        select(name)
        see(q,value,path)
ask('Where does Mia work?',nova)
see('  Where  is it based?','Köln','base')
ask(who,'missing')
see('Who owns Lens?','Mia','owner')
see('Which event does she attend?','Premiere','attends')
see('Wo findet es statt?','Paris','venue')
select('Mia,Tom,Nova Studio')
query(who,de)
choose('Mia','stale',s=1)
choose('mia',nova)
choose('Tom','stale')
ask(who,nova)
select('Mia,Tom')
query('Where does he work?',en)
query('What does she own?',en,'b')
choose('Mia','stale')
choose('Tom','missing','b')
ask(who,'missing')
for bad in ['Nobody','Nova Studio','x'*65,'#fact Mia']:
    select('Mia,Tom')
    query(who,de)
    choose(bad,'missing')
    ask(who,'missing')
for bad in ['mia,Mia','Mia,Unknown','','x'*65,','.join(['Mia']*17)]:
    select('Mia')
    select(bad,'false')
    ask(who,'missing')
for text,result in [('#rule Wo arbeitet sie?','command'),('Hauptstadt von Frankreich?','Paris'),
                    ('Was ist 6 mal 7?','42'),('Hauptstadt von Ravenvale?','abstain'),
                    ('  Write a story.  ','standard'),('x'*2049,'abstain')]:
    select('Mia,Tom')
    query(who,de)
    ask(text,result)
    choose('Mia','stale')
    ask(who,'missing')
select('Lens')
ask(who,'missing')
save('Mia works at South','person|Mia|employer|organization|South')
ask(who,'ambiguous')
ask(who,'missing')
select('Mia,Tom')
query(who,de)
check('forget|Mia','true')
choose('Tom','stale')
select('Mia','false')
ask('Wo arbeitet Mia?','missing')
select('Tom')
check('clear','ok')
select('Tom','false')
ask(who,'missing')
save(job,em,s=1)
ask(who,nova,1)
save(job,em)
save('Person: Tom','person|Tom|-|-|-')
select('Mia,Tom')
query(who,de)
check('close','ok')
choose('Mia','closed')
check('clear','ok')
select('Mia','false')
ask(who,'closed')
suggest(job)
ask(who,nova,1)
out=[]
for cmd in [['./coreferenceRun'],[os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp','coreference.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar'),'ExecKt']]:
 results=subprocess.run(cmd,input=''.join(x+'\n' for x,_ in cases),text=True,capture_output=True,check=True).stdout.splitlines()
 assert len(results)==len(cases)
 out.append(results)
 errors=[(x[:100],y,r) for (x,y),r in zip(cases,results) if y!=r]
 print(cmd[-1],len(cases)-len(errors),len(cases),errors)
assert out[0]==out[1] and not errors
with open('coreference-results.json','w') as f:json.dump([dict(input=x,expected=y,swift=a,kotlin=b) for (x,y),a,b in zip(cases,*out)],f,ensure_ascii=False,indent=2)
