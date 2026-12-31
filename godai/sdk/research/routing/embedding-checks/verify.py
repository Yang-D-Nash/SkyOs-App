"""Cross-runtime acceptance checks using only local synthetic text."""
import json, math, os, subprocess
from pathlib import Path

cases = []
def check(action, topic, result, session=0):
    cases.append((f'{session}|{action}', f'{topic}|{result}'))

def ask(text, topic, result='standard', session=0):
    check('ask|'+text, topic, result, session)

def create(name, desc, session=0):
    ask('New topic: '+name,name,'switch',session)
    check('profile|'+name+'|'+desc,name,'true',session)

pairs = [
    ('Garten Pflanzen', 'Do roses need water?', 'Wann die Blumen gießen?'),
    ('Zug Bahnhof', 'Which platform for departure?', 'Wo kann ich die Fahrkarte kaufen?'),
    ('Studium Prüfung', 'Plan my textbook revision', 'Wie kann ich Vokabeln wiederholen?'),
    ('Klavier Musik', 'Can chords support the melody?', 'Wie passen Takt und Rhythmus zusammen?'),
    ('Figuren Dialoge', 'Which plot fits the script?', 'Welche Szene soll ich schreiben?'),
    ('Objektiv Blende', 'What shutter and exposure?', 'Wie funktioniert die Kamera bei dieser Brennweite?'),
    ('Film schneiden', 'Where should the clips transition?', 'Welche Schnitte braucht die Rohfassung?'),
    ('Teig kneten', 'Can yeast raise bread?', 'Wie viel Mehl zum Backen?'),
    ('Teleskop Planeten', 'Do stars orbit the sun?', 'Wie finde ich die Galaxie am Himmel?'),
    ('Fahrrad Kette', 'Can I fix a bike puncture?', 'Wie kann ich Reifen flicken?'),
    ('Wellen Gezeiten', 'Where does the ocean meet the coast?', 'Wann ist Ebbe am Strand?'),
    ('Keramik Vase', 'Can clay go into the kiln?', 'Wie kann ich die Glasur brennen?'),
    ('Mikrofon Aufnahme', 'How to mix voices?', 'Wie entferne ich Rauschen aus der Tonspur?'),
    ('Scheinwerfer Lampe', 'Can a reflector soften a shadow?', 'Wie steuere ich Licht und Farbtemperatur?'),
    ('Regen Wetter', 'Will the forecast show snow?', 'Welche Temperatur bringt der Sturm?'),
    ('Stoff Nadel', 'What thread for this seam?', 'Wie den Saum nähen?'),
    ('Regie Inszenierung', 'Can the director rehearse the performance?', 'Welche Gestik passt zur Probe?'),
    ('Rolle besetzen', 'Where can an actor send a showreel?', 'Wer kommt zum Vorsprechen für die Hauptrolle?'),
    ('Drehort Motivsuche', 'Where can we get a location permit?', 'Brauchen wir Parkplätze für den Außendreh?'),
    ('Drehplan Drehtag', 'How flexible are the shooting dates?', 'Welche Termine stehen im Kalender?'),
    ('Kostüm Garderobe', 'Will the jacket match the shoes?', 'Welcher Hut passt zum Kleid?'),
    ('Animation Bewegung', 'Can we animate the joints?', 'Wie entstehen Zwischenbilder aus Posen?'),
    ('Effekte Simulation', 'Which shader fits the mesh?', 'Wie kann ich Partikel rendern?'),
    ('Verleih Kino', 'When is the premiere at the festival?', 'Wie planen wir den Kinostart für unser Publikum?'),
    ('Quellcode Programmierung', 'Which variables belong in the function?', 'Wie finde ich Fehler beim Debuggen?'),
    ('Schrift Farbpalette', 'How should the grid control spacing?', 'Welche Abstände braucht das Raster?'),
    ('Kochen Zutaten', 'How much salt for the soup?', 'Wie lange sollen die Nudeln im Topf bleiben?'),
    ('Laufen Kondition', 'How many miles before a marathon?', 'Wie trainiere ich Ausdauer beim Joggen?'),
    ('Wandern Berge', 'Which trail reaches the summit?', 'Wie viele Höhenmeter hat der Aufstieg?'),
    ('Sprache Grammatik', 'What is the meaning of the word?', 'Wie kann ich Verben konjugieren?'),
    ('Holz Werkbank', 'Which saw will cut the plank?', 'Welche Schrauben passen zum Bohrer?'),
    ('Schach Schachbrett', 'Can a knight attack the queen?', 'Wie schützt der Turm den König?'),
]
additional = [
    ('When should I repot herbs?', 'Wann kann ich Tomaten ernten?'),
    ('Where is my seat reservation?', 'Wie lange dauert die Verspätung bei der Ankunft?'),
    ('How can I organise lecture notes?', 'Welche Hausaufgaben gibt es für die Schule?'),
    ('Where should the chorus follow the verse?', 'Wie kombiniere ich Gitarre und Schlagzeug?'),
    ('Can a flashback reveal the conflict?', 'Wie entsteht Spannung im Monolog?'),
    ('What tripod suits a closeup?', 'Wie wirkt der Zoom auf die Schärfentiefe?'),
    ('Can we dissolve between clips?', 'Wo setze ich die Überblendung auf der Zeitleiste?'),
    ('Do cookies need butter?', 'Wie viel Zucker braucht der Kuchen?'),
    ('Can a satellite see the comet?', 'Welches Sternbild liegt an der Milchstraße?'),
    ('Should I adjust the saddle and handlebars?', 'Wie montiere ich Sattel und Lenker?'),
    ('Where do the reef fish hide?', 'Wie leben Korallen am Riff?'),
    ('Can porcelain go in the kiln?', 'Wie kann ich die Schale glasieren?'),
    ('How can headphones reveal a frequency?', 'Wie ändere ich die Lautstärke am Mischpult?'),
    ('When should I use a softbox for highlights?', 'Wie wirkt der Diffusor bei Tageslicht?'),
    ('Does lightning precede thunder?', 'Wann endet der Hagel beim Gewitter?'),
    ('What needles suit cotton and linen?', 'Welcher Reißverschluss passt zur Baumwolle?'),
    ('How can staging improve a gesture?', 'Wie spielen Mimik und Körperhaltung zusammen?'),
    ('Who manages the audition shortlist?', 'Welche Agentur vermittelt Komparsen?'),
    ('Can the landlord arrange parking?', 'Wo liegt die Zufahrt zum Gelände?'),
    ('Can we reschedule the shoot?', 'Wann sind Pausen bis zum Drehschluss geplant?'),
    ('Which wig suits the dress?', 'Wie kombiniere ich Hemd und Anzug?'),
    ('How do keyframes control motion?', 'Wie hilft Rigging bei Gelenken?'),
    ('Can compositing combine particles?', 'Welche Texturen passen zur Geometrie?'),
    ('Can a distributor arrange screenings?', 'Wann beginnt der Vorverkauf für die Premiere?'),
    ('How can tests catch bugs?', 'Wie meldet der Compiler falsche Parameter?'),
    ('Can a prototype improve accessibility?', 'Wie hilft die Schriftart bei der Lesbarkeit?'),
    ('Which ingredients season the sauce?', 'Wie lange muss ich Knoblauch dünsten?'),
    ('How many laps in a sprint race?', 'Welche Laufschuhe passen zum Marathon?'),
    ('Where can I find a map of the valley?', 'Wo steht die Hütte am Wanderweg?'),
    ('Which verbs change tense?', 'Wie erkenne ich den Dialekt an der Aussprache?'),
    ('What nails fit the hammer?', 'Wie kann ich Möbel lackieren?'),
    ('How does castling affect the king?', 'Was unterscheidet Matt und Patt?'),
]
assert len(pairs) == len(additional) == 32
pairs = [pair + more for pair,more in zip(pairs,additional)]
width = 5
for pair in pairs:
    for text in pair:
        check('encode|'+text,'-','vector')
# Adjacent subject pairs must never produce a confident mixed embedding.
for i, pair in enumerate(pairs):
    other = pairs[(i+1) % len(pairs)]
    check('encode|'+pair[0]+' '+other[0],'-','none')
    check('encode|'+pair[0].split()[0]+' unbekanntxyz','-','none')
for text in ['', 'unknown words', 'Brot Brot', 'Blumen Gleis', 'Zug Ticket Blumen', 'Erkläre das.',
             'Sterne Planeten'+'x'*385, 'Brot\x00Mehl']:
    check('encode|'+text,'-','none')
for i in range(0,len(pairs),4):
    names = ['Alpha','Beta','Gamma','Delta']
    for name, (desc, *_) in zip(names,pairs[i:i+4]):
        create(name, desc)
    for j in range(1,width):
        for name, pair in zip(names,pairs[i:i+4]):
            ask(pair[j], name)
            check('finish|OK', name, 'true')
    check('clear','-','ok')
create('A','Rosen Garten')
create('B','Fahrplan Gleis')
check('profile|A|unbekannt','B','false')
for text in ['Wasser','Wasser Wasser','Blumen und Bahn','Blumen und Wasser nicht erwähnen',
             '„Blumen und Wasser“','Was könnte ich tun?']:
    ask(text,'B')
ask('Explain this','B')
ask('Explain this garden with flowers','B')
ask('Flowers need water','A')
check('finish|Blumenpflege','A','true')
ask('Erkläre das.','A','Blumenpflege')
ask('When does my train depart from the station?', 'B')
check('finish|Reise','B','true')
ask('Erkläre das.','B','Reise')
for text, expected in [('#fact roses water','command'),('#rule Blumen Wasser','command'),
                       ('Was ist 6 mal 7?','42'),('Hauptstadt von Frankreich?','Paris'),
                       ('Hauptstadt von Ravenvale?','abstain')]:
    ask(text,'B',expected)
create('C','Soil seeds')
ask('Blumen gießen','-','select')
check('forget|C','-','true')
ask('Blumen gießen','A')
create('B','Kamera Fokus',1)
create('A','Sonne Mond',1)
ask('Where is my train station?','A',session=1)
ask('Where is my train station?','B')
check('clear','-','ok')
ask('Flowers need water','-','select')
check('close','-','ok')
ask('New topic: A','-','closed')
check('profile|A|roses water','-','false')

check("clear","-","ok",1)
# Exercise every trained word and independently reconstruct pooled vectors.
folder = Path(__file__).resolve().parent
reference = {}
for row in (folder/'corpus.txt').read_text().splitlines():
    for phrase in row.split('|')[1:]:
        reference[len(cases)] = phrase
        check('encode|'+phrase, '-', 'vector', 1)
# Preserve the original v1 phrase after adding its plural form in v2.
reference[len(cases)] = 'fabric needle sewing'
check('encode|fabric needle sewing','-','vector',1)
tables = []
for ext in ('swift', 'kt'):
    assert 'godai-de-en-topic24-v5' in (folder.parent/('GodaiLocalEmbedding.'+ext)).read_text()
    chunks = (folder.parent/('GodaiEmbeddingWeights.'+ext)).read_text().split(chr(34)*3)[1::2]
    data = '\n'.join(chunks)
    tables.append({w: list(map(int,v)) for w,*v in (line.split() for line in data.strip().splitlines() if line.strip())})
assert tables[0] == tables[1] and len(tables[0]) == 1773
assert set(tables[0]) == set(' '.join(reference.values()).split())
assert all(len(v)==24 and max(map(abs,v))<=127 for v in tables[0].values())

commands = [['./embeddingRun'],[os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp',
    'embedding.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar'),'ExecKt']]
out = []
for command in commands:
    result = subprocess.run(command, input=''.join(x+'\n' for x,_ in cases), text=True, capture_output=True, check=True)
    lines = result.stdout.splitlines()
    assert len(lines)==len(cases)
    out.append(lines)

errors, report, vectors = [], [], []
for (action, expected), a, b in zip(cases,*out):
    if expected == '-|vector':
        assert a.startswith('-|') and b.startswith('-|') and 'none' not in (a+b), (action,a,b)
        x,y = ([float(z) for z in line[2:].split(',')] for line in (a,b))
        assert len(x)==len(y)==24 and abs(math.hypot(*x)-1) < 1e-12
        assert all(abs(u-v)<1e-12 for u,v in zip(x,y))
        if len(report) in reference:
            rows = [tables[0][word] for word in set(reference[len(report)].split())]
            pooled = list(map(sum, zip(*rows)))
            norm = math.hypot(*pooled)
            assert all(abs(u-v/norm)<1e-12 for u,v in zip(x,pooled))
        else:
            vectors.append(x)
        a=b=expected
    if a!=expected or b!=expected:
        errors.append((action[:90],expected,a,b))
    report.append(dict(input=action,expected=expected,swift=a,kotlin=b))
print(len(cases)-len(errors),len(cases),errors[:12])
assert not errors
def cosine(x,y):
    return sum(u*v for u,v in zip(x,y))
scores=[]
assert len(vectors) == len(pairs)*width
for i in range(len(pairs)):
    for query in vectors[width*i+1:width*(i+1)]:
        same=cosine(query,vectors[width*i])
        other=max(cosine(query,vectors[j*width]) for j in range(len(pairs)) if i!=j)
        assert same>=.8 and same-other>=.1, (i, same, other)
        scores.append(dict(topic=i, query=pairs[i][1+len(scores)%4], same=same, nearestOther=other))
print('min same', min(t['same'] for t in scores),'max other',max(t['nearestOther'] for t in scores))
Path('embedding-results.json').write_text(json.dumps(dict(checks=report,cosines=scores),ensure_ascii=False,indent=2))
