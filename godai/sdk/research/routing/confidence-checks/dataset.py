# Synthetic only. Gold is the task requested, including misleading initial words.
def dataset(test):
 rows=[]
 def add(label,*items):
  rows.extend((s,label) for s in items)
 if not test:
  for obj in ['den Schnitt','die Szene','die Handlung','das Licht','das Bild','den Ton']:
   add('explanation','Erkläre mir '+obj+'.')
   add('creative','Schreibe einen Essay über '+obj+'.')
   add('translation','Übersetze den Satz über '+obj+' ins Englische.')
   add('summary','Fasse den Bericht über '+obj+' zusammen.')
  for obj in ['editing','the plot','composition','camera motion','the story','the score']:
   add('explanation','Explain '+obj+'.')
   add('creative','Write a poem about '+obj+'.')
   add('summary','Summarize the article about '+obj+'.')
   add('translation','Translate the passage on '+obj+' into German.')
  add('translation','Write the German translation of this text.', 'Schreibe die englische Übersetzung dieses Absatzes.')
  add('summary','Write a short summary of the book.', 'Schreibe eine Zusammenfassung des Briefes.')
  add('calculation','What does 16 plus 23 equal?', 'What does 18 times 2 equal?')
  add('unknown','Translate is the name of my tool.', 'Summarize is a button label.', 'Why is a song title.')
  add('creative','Mach ein Gedicht daraus.', 'A little story about winter please.')
 else:
  add('creative','Entwirf eine Reisefigur.', 'Erfinde einen Witz über Regen.', 'Draft a short invitation.', 'Please compose a bedtime story.', 'Schreib einen Monolog.', 'Brainstorm names for a garden.', 'Help me write a toast.', 'Gib mir Ideen für ein Hörspiel.', 'Ein Haiku bitte.', 'Could you make up a fable?')
  add('summary','Bitte fasse die Notizen zusammen.', 'Fasse das Protokoll zusammen!', 'Summarise this chapter.', 'Give me a summary of the meeting.', 'Could you summarize the following memo?', 'Zusammenfassung: Der Zug fällt aus.', 'Write a concise summary of this letter.', 'Schreibe eine Kurzfassung der Rede.', 'Bitte kürze dieses Dokument auf zwei Sätze.')
  add('translation','Can you translate this line?', 'Bitte übersetze die Nachricht.', 'Übersetze: Schönen Abend!', 'Translate: Where is the library?', 'UEBERSETZE das Rezept.', 'Could you please translate the poem into French?', 'Write the English translation of this sign.', 'Wie sagt man Baum auf Italienisch?')
  add('explanation','Wie funktioniert ein Kompass?', 'Warum gibt es Ebbe?', 'Was bedeutet Perspektive?', 'Erklär mir die Gezeiten.', 'How does a battery work?', 'Explain the water cycle.', 'Why do leaves change color?', 'What does orbit mean?', 'Could you clarify this word?')
  add('calculation','What does 9 plus 11 equal?', 'Compute 4 + 8.')
  add('unknown','Draft is a word with multiple meanings.', 'Translate was the old label.', 'Summarize appears twice in this menu.', 'Hallo Welt!')
  add('fact','Hauptstadt von Italien?','What is the capital of Ravenvale?')
  add('command','#rule Berechne 1 mal 2')
  add('multiple','Write a joke and translate it.')
 return rows
