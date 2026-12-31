import os,json,subprocess
cases=[]
def check(action,result,s=0):cases.append((str(s)+'|'+action,result))
def begin(text,result,lang='en',k='a',s=0):check('begin|'+k+'|'+lang+'|'+text,result,s)
def reply(text,result,key='a',new='b',s=0):check('reply|'+new+'|'+key+'|'+text,result,s)
def prompt(reason,labels,de=False,retry=False):
 q={'alternatives':['Which task would you like?','Welche Aufgabe möchtest du?'],'mention':['Are you referring to the word or asking for the task?','Meinst du das Wort oder möchtest du die Aufgabe ausführen?'],'vague':['What should I do with the text?','Was soll ich mit dem Text machen?'],'retry':['Choose a number or cancel.','Bitte wähle eine Nummer oder brich ab.']}
 return '|'.join([reason,'retry' if retry else 'first',q['retry' if retry else reason][de],labels])
for label,texts in {
 'summary':['Write a concise summary of this letter.', 'Schreibe eine Kurzfassung der Rede.', 'Bitte verfasse eine kurze Zusammenfassung des Films.', '  Draft a brief summary of the meeting.  ', 'Write the summary of the chapter.'],
 'translation':['Write the English translation of this sign.', 'Schreib die deutsche Übersetzung des Dialogs.', 'Please write a Spanish translation of the note.', 'Draft a translation of the poem.'],
 'calculation':['What does 9 plus 11 equal?', 'What does 3 minus 2 equal?', ' What does 10 divided by 5 equal?','WHAT DOES  11\tTIMES 2 EQUAL?']}.items():
 for text in texts:begin(text,'selected|'+label)
for text,act,lab in [('Draft is a word with multiple meanings.','creative','Write'),('Translate was the old label.','translation','Translate'),('Summarize appears twice in this menu.','summary','Summarize'),('Explain means to clarify.','explanation','Explain')]:
 for choice,expected in [('1','cancelled'),('just the word','cancelled'),('2','selected|'+act),(lab,'selected|'+act)]:
  begin(text,prompt('mention','Just the word,'+lab));reply(choice,expected);reply(choice,'stale')
for text,lang,labels,first,second in [
 ('Translate or summarize this.', 'en','Translate,Summarize','translation','summary'),
 ('  Bitte fasse das zusammen oder übersetze es.  ','de','Zusammenfassen,Übersetzen','summary','translation'),
 ('Write a poem or explain the idea?', 'en','Write,Explain','creative','explanation'),
 ('Erkläre oder berechne das.', 'de','Erklären,Berechnen','explanation','calculation'),
 ('Could you explain or translate this?', 'en','Explain,Translate','explanation','translation')]:
 for choice,expected in [('1',first),('2',second),(labels.split(',')[0],first),(labels.split(',')[1],second)]:
  begin(text,prompt('alternatives',labels,lang=='de'),lang)
  reply(choice,'selected|'+expected)
en=prompt('vague','Summarize,Translate,Explain')
de=prompt('vague','Zusammenfassen,Übersetzen,Erklären',True)
retry=prompt('vague','Zusammenfassen,Übersetzen,Erklären',True,True)
for choice,expected in [('1','summary'),('3','explanation'),('ÜBERSETZEN!','translation'),('Erklärung','explanation')]:
 begin('Bearbeite diesen Text.',de,'de');reply(choice,'selected|'+expected)
for text in ['Cancel','Nein','neither','No','weder noch','keine davon','keins davon','none','none of these','x'*97,'a\0b']:
 begin('Edit this text.',en);reply(text,'cancelled')
begin('Bitte bearbeite das.',de,'de');reply('ja',retry);reply('1','stale');reply('3','selected|explanation','b')
begin('Überarbeite den Text!',de,'de');reply('4',retry);reply('whatever','cancelled','b');reply('1','stale','b')
begin('Bearbeite das.',de,'de');reply('#fact secret',retry);reply('write','cancelled','b')
begin('Process this text.',en);reply('2','stale',s=1);reply('Translate','selected|translation')
begin('Process this text.',en);begin('Bearbeite das.',de,'de','new');reply('1','stale');reply('2','selected|translation','new')
begin('Edit this text.',en);check('clear','ok');reply('3','stale')
begin('Edit this text.',en);begin('#fact hello','command');reply('3','stale')
for text,r in [('A > B. A > C?','abstain'),('Was ist 6 mal 7?','rule|42'),('Hauptstadt von Frankreich?','fact|Paris'),('Hauptstadt von Ravenvale?','abstain'),('Daten: a=1','abstain'),('','abstain'),('x'*2049,'abstain'),('#rule Translate or summarize','command'),('  Hello!  ','standard|unknown|'),('Write a poem.','standard|creative|'),('Translate this sentence.','standard|translation|'),('Summarize the article.','standard|summary|'),('Explain the colors.','standard|explanation|'),('Write a scene and translate it.','standard|creative|creative,translation'),('Write a story about cats or dogs.','standard|creative|'),('Do not write a story.','standard|unknown|'),('Translate: Write a summary of the book.','standard|translation|'),('Schreibe „Übersetzen oder zusammenfassen“.','standard|creative|')]:
 begin(text,r)
for replyText in ['neither','Keine davon','Weder noch','None of these']:
 begin('Explain or translate the script.',prompt('alternatives','Explain,Translate'))
 reply(replyText,'cancelled')
begin('Edit this text.',en);check('close','ok');reply('2','closed');check('clear','ok');begin('Translate or summarize this.','closed')
begin('Edit this text.',en,s=1);reply('1','selected|summary',s=1)
out=[]
for cmd in [['./clarifierRun'],[os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp','clarifier.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar'),'ExecKt']]:
 results=subprocess.run(cmd,input=''.join(x+'\n' for x,_ in cases),text=True,capture_output=True,check=True).stdout.splitlines()
 assert len(results)==len(cases)
 out.append(results)
 errors=[(x[:100],y,r) for (x,y),r in zip(cases,results) if y!=r]
 print(cmd[-1],len(cases)-len(errors),len(cases),errors[:2])
assert out[0]==out[1] and not errors
with open('clarification-results.json','w') as f:json.dump([dict(input=x,expected=y,swift=a,kotlin=b) for (x,y),a,b in zip(cases,*out)],f,ensure_ascii=False,indent=2)
