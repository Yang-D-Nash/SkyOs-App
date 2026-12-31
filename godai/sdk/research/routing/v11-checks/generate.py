"""Fit an abstention policy on historical decisions and generate separate Swift/Kotlin routers."""
from pathlib import Path
import sys,json,itertools
root=Path(__file__).resolve().parent
routing=root.parent
sys.path.insert(0,str(routing/'v10-checks'))
from train import normalize,scores,labels,profiles
history=json.loads((routing/'v10-results.json').read_text())['v10']
domains=[]
for line in (routing/'GodaiEmbeddingV10.swift').read_text().splitlines():
    if line.split('|')[0] in profiles.values():
        label,strong,weak,pairs=line.split('|')
        assert label==profiles[labels[len(domains)]]
        domains.append((set(strong.split()),set(weak.split()),[set(p.split()) for p in pairs.split(',') if p]))
assert len(domains)==32
def features(text,p):
    q=normalize(text)
    words=set(q.split())
    row=scores(q)
    i=labels.index(p)
    strong,weak,pairs=domains[i]
    hits=len(words & (strong|weak))
    anchored=bool(words&strong) or any(pair<=words for pair in pairs) or hits>=3
    joined=bool(words&{'und','and','both','plus','sowie','versus'})
    return row[i],max(row[:i]+row[i+1:32]),row[32],anchored,joined,hits

def assess(f,cfg):
    own,other,reject,anchor,joined,hits=f
    floor,rival,gap=cfg
    if joined and other>=rival and (own-other<gap or hits<2): return 'ambiguous'
    if reject>=max(100,own) or (not anchor and (own<floor or own<=other+reject)): return 'weak'
    if own>=370 and own-max(other,reject)>=290: return 'strong'
    return 'supported'

records=[q for key in ['development','pilot','previous','blind','novel'] for q in history[key]['records']]
data=[(features(q['text'],q['prediction']),q['prediction']==q['expected']) for q in records if q['prediction']]
def evaluate(cfg):
    lost=prevented=0
    for f,correct in data:
        if assess(f,cfg) in ('weak','ambiguous'):
            lost+=correct
            prevented+=not correct
    return (5*prevented-lost,-lost,prevented)
grid=itertools.product([0,100,150,200,250,300,350,400],[200,150,100,75],[50,100,150,200,250])
cfg=max(grid,key=evaluate)
_,loss,prevented=evaluate(cfg)
fit=dict(rows=len(records),assigned=len(data),floor=cfg[0],rival=cfg[1],gap=cfg[2],lost=-loss,prevented=prevented)
if __name__=='__main__':
    print(fit)
    (root/'fit.json').write_text(json.dumps(fit,indent=2)+'\n')
    for ext in ('swift','kt'):
        src=(routing/f'GodaiEmbeddingV10.{ext}').read_text().replace('V10','V11')
        body=(root/f'gate.{ext}.txt').read_text()
        for key in ['floor','rival','gap']: body=body.replace('@'+key+'@',str(fit[key]))
        if ext=='swift':
            src=src.replace('case missing, ambiguous, mismatch, limit','case missing, ambiguous, mismatch, limit, uncertain')
            src=src.replace('            case .missing: return language','''            case .uncertain: return language == .de ? "Kannst du das Thema mit einem Beispiel präzisieren?" : "Could you clarify the topic with an example?"
            case .missing: return language''')
            src=src.replace('    private static func resolve(_ text:',body+'    private static func candidate(_ text:')
            src=src.replace('let evidence = Self.resolve(text)','let (evidence, confidence) = Self.assessment(text)')
            src=src.replace('return .needsContext(.ambiguous)','return .needsContext(confidence == .weak ? .uncertain : .ambiguous)')
        else:
            src=src.replace('        MISSING("','''        UNCERTAIN("Kannst du das Thema mit einem Beispiel präzisieren?", "Could you clarify the topic with an example?"),
        MISSING("''')
            src=src.replace('    sealed class Result {','    enum class Confidence { UNSCORED, WEAK, AMBIGUOUS, SUPPORTED, STRONG }\n    sealed class Result {')
            src=src.replace('        private fun resolve(text:',body+'        private fun candidate(text:')
            src=src.replace('val evidence = resolve(text)','val (evidence, confidence) = assessment(text)')
            src=src.replace('return Result.NeedsContext(Reason.AMBIGUOUS)','return Result.NeedsContext(if (confidence == Confidence.WEAK) Reason.UNCERTAIN else Reason.AMBIGUOUS)')
        (routing/f'GodaiEmbeddingV11.{ext}').write_text(src)
