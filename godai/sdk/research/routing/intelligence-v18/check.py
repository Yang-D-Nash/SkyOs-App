from pathlib import Path
import re, json, unicodedata
root=Path(__file__).resolve().parent
routing=root.parent
profiles=json.loads((routing/'holdout-results.json').read_text())['profiles']
labels=list(profiles)
def norm(text):
    return ' '.join(re.findall(r'\w+',unicodedata.normalize('NFC',text.casefold())))
known=set()
def ingest(value):
    if isinstance(value,dict):
        for x in value.values():ingest(x)
    elif isinstance(value,list):
        for x in value:ingest(x)
    elif isinstance(value,str):
        for part in value.split('|'):
            known.add(norm(part))
            m=re.fullmatch(r'([^\[]*)\[(\w+)/(\w+)\](.*)',part)
            if m:
                for word in [m[2],m[3]]:
                    known.add(norm(m[1]+word+m[4]))
for path in [*routing.glob('*-checks/*.txt'),routing/'quality-v6/questions.txt',routing/'quality-v6/followups.txt',routing/'intelligence-v13/questions.txt']:
    for line in path.read_text().splitlines():ingest(line)
for path in [*routing.glob('v[0-9]*-results.json'),*routing.glob('v[0-9]*-checks/*.json'),routing/'embedding-results.json']:
    ingest(json.loads(path.read_text()))
rows=[]
seen=set()
for i,line in enumerate((root/'questions.txt').read_text().splitlines()):
    label,*qs=line.split('|')
    assert labels[i//4]==label and len(qs)==8,(i,label)
    for q in qs:
        assert q.endswith('?') and q.count('?')==1 and len(q.encode())<=160 and q==q.strip(),q
        if norm(q) in seen or norm(q) in known: print('duplicate',q)
        seen.add(norm(q))
    rows.append((i//4,['de','en'][i%2],qs))
assert len(rows)==128 and len(seen)==1024 and seen.isdisjoint(known)
print('1024 unique questions, 32 topics, 512 DE, 512 EN')
