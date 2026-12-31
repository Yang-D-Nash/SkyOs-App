from dataset import dataset
import collections,subprocess,json
rows=dataset(False)
assert not set(x.casefold() for x,_ in rows)&set(x.casefold() for x,_ in dataset(True))
raw=''.join('fit|'+x+'\n' for x,_ in rows)
p=subprocess.run(['./confidenceRun'],input=raw,text=True,capture_output=True,check=True)
stats=collections.defaultdict(list)
labels=p.stdout.splitlines()
assert len(labels)==len(rows)
for (_,gold),label in zip(rows,labels):
 if label in ('creative','explanation','translation','summary'):
  stats[label].append(label==gold)
counts={k:[sum(v),len(v)] for k,v in stats.items()}
print(len(rows),counts,len(dataset(True)))
with open('fit.json','w') as f:json.dump(counts,f,indent=2)
