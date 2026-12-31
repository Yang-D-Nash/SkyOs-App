"""Generate V13 from immutable V12 and the shared language resources."""
from pathlib import Path
import json
root=Path(__file__).resolve().parent
routing=root.parent
def read(name): return (root/name).read_text().strip()
profiles=json.loads((routing/'holdout-results.json').read_text())['profiles']
base=[x.split('|') for x in (routing/'v12-checks/cues.txt').read_text().splitlines()]
domains=[x.split('|') for x in (routing/'GodaiEmbeddingV12.swift').read_text().splitlines()
         if x.split('|')[0] in profiles.values()]
extra=[x.split('|') for x in read('lexicon.txt').splitlines()]
assert len(extra)==len(base)==len(domains)==32
vocab=[]
for (name,terms),(label,hints),(desc,strong,weak,_) in zip(extra,base,domains):
    assert name==label and profiles[name]==desc
    words=set((terms+' '+hints+' '+strong+' '+weak).split())
    # German dative plural for listed plural nouns with the endings -e, -er, -el.
    for w in terms.split():
        if w.endswith(("e","er","el")) and w in read('dative.txt').split(): words.add(w+'n')
    vocab.append(words)
# A strong indicator of another topic cannot be imported through a synonym.
for i,words in enumerate(vocab):
    for j,(_,strong,_,_) in enumerate(domains):
        if j!=i: words.difference_update(strong.split())
resources={'LEX':'\n'.join(' '.join(sorted(w)) for w in vocab),
           'PAT':'^('+'|'.join(read('grammar.txt').splitlines())+')$'}
for tag,file in [('GEN','generic'),('FUNC','grammar-words'),('ACT','actions'),('QUAL','qualifiers')]:
    resources[tag]=' '.join(sorted(set(read(file+'.txt').split())))
exp=[line.split('|') for line in read('expand.txt').splitlines()]
assert len(set(a for a,b in exp))==len(exp)
for ext in ('swift','kt'):
    s=(routing/f'GodaiEmbeddingV12.{ext}').read_text().replace('V12','V13')
    body=read(f'language.{ext}.txt')+'\n\n'
    if ext=='swift':
        body=body.replace('@EXP@','\n'.join(f'        case "{a}": return "{b}".components(separatedBy: " ")' for a,b in exp))
        marker='    private func canResolve('
        old='let contextual = canResolve(text, confidence, link)'
        new=old+' || linguistic(text, confidence, link)'
    else:
        props='''        private val vocabulary = """
@LEX@
""".trim().lines().map { it.split(' ').toSet() }
        private val phrase = Regex("@PAT@")
        private val generic = "@GEN@".split(' ').toSet()
        private val functional = "@FUNC@".split(' ').toSet()
        private val qualifiers = "@QUAL@".split(' ').toSet()
        private val actions = "@ACT@".split(' ').toSet()
        private fun expand(token: String): List<String> = when (token) {
'''+ '\n'.join(f'            "{a}" -> "{b}".split(\' \')' for a,b in exp)+'''
            else -> listOf(token)
        }
'''
        marker='    companion object {'
        body+=marker+'\n'+props
        old='val contextual = canResolve(text, confidence, relation)'
        new=old+' || linguistic(text, confidence, relation)'
    for tag,value in resources.items(): body=body.replace('@'+tag+'@',value)
    assert s.count(marker)==s.count(old)==1
    s=s.replace(marker,body+(marker if ext=='swift' else '')).replace(old,new)
    (routing/f'GodaiEmbeddingV13.{ext}').write_text(s)
