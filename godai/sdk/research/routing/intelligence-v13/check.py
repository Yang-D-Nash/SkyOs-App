from pathlib import Path
import re, json, unicodedata
root=Path(__file__).resolve().parent
routing=root.parent
profiles=json.loads((routing/'holdout-results.json').read_text())['profiles']
labels=list(profiles)
def norm(text):
    return ' '.join(re.findall(r'\w+',unicodedata.normalize('NFC',text.casefold())))
known=set()
for path in [*routing.glob('*-checks/*.txt'),routing/'quality-v6/questions.txt',routing/'quality-v6/followups.txt']:
    for line in path.read_text().splitlines():
        known.update(map(norm,line.split('|')))
for record in json.loads((routing/'embedding-results.json').read_text())['checks']:
    known.update(map(norm,record['input'].split('|')))
rows=[]
seen=set()
for i,line in enumerate((root/'questions.txt').read_text().splitlines()):
    label,*qs=line.split('|')
    assert labels[i//2]==label and len(qs)==8
    for q in qs:
        assert q.endswith('?') and len(q.encode())<=384
        if norm(q) in seen or norm(q) in known: print('duplicate',q)
        seen.add(norm(q))
    rows.append((i//2,['de','en'][i%2],qs))
assert len(rows)==64 and len(seen)==512 and seen.isdisjoint(known)
