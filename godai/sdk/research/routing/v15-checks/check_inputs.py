from pathlib import Path
import re,unicodedata,json
def norm(q):
    return ' '.join(re.findall('[a-zäöüß]+',unicodedata.normalize('NFC',q.lower())))
rows=[s.split('|') for s in Path('v15-checks/dialogs.txt').read_text().splitlines()]
assert [r[0] for r in rows]==list(json.loads(Path('holdout-results.json').read_text())['profiles'])
dialogs=[(k,l,q,r) for k,a,b,c,d in rows for l,q,r in [('de',a,b),('en',c,d)]]
fresh=[norm(q) for _,_,a,b in dialogs for q in (a,b)]
seen={norm(x) for path in [*Path('.').glob('*-checks/*.txt'),Path('quality-v6/questions.txt'),Path('quality-v6/followups.txt'),Path('intelligence-v13/questions.txt')] if path.parent.name!='v15-checks' for line in path.read_text().splitlines() for x in line.split('|')}
assert len(set(fresh))==128 and not set(fresh)&seen,(set(fresh)&seen,[s for s in fresh if fresh.count(s)>1])
