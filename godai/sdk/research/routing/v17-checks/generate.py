"""Generate the two V17 variants from the frozen V16 and shared morphology."""
from pathlib import Path
from collections import defaultdict
root=Path('v17-checks')
def rows(name):
    for line in (root/(name+'.txt')).read_text().splitlines():
        yield line.split('|')
# German masculine/feminine/neuter/plural, English singular/plural.
forms=defaultdict(int)
for mask,words in rows('forms'):
    for w in words.split():
        forms[w] |= int(mask)
for ext in ('swift','kt'):
    src=Path(f'GodaiEmbeddingV16.{ext}').read_text().replace('V16','V17')
    def replace(old,new):
        global src
        assert src.count(old)==1,old
        src=src.replace(old,new)
    sets=[]
    for name,words in rows('grammar'):
        if ext=='swift':
            sets.append(f'    private static let {name} = Set("{words}".components(separatedBy: " "))')
        else:
            sets.append(f'        private val {name} = "{words}".split(\' \').toSet()')
    sep=': ' if ext=='swift' else ' to '
    entries=',\n'.join(f'            "{w}"{sep}{mask}' for w,mask in sorted(forms.items()))
    code=(root/f'model.{ext}.txt').read_text().replace('@FORMS@',entries).replace('@SETS@','\n'.join(sets))
    if ext=='swift':
        marker='    private static let roles:'
        replace('        let role: Int?', '        let role: Int?\n        let agreement: Int')
        replace('role: Self.role(item, vector))','role: Self.role(item, vector), agreement: Self.agreement(item))')
        replace('                ref = previous.reference','''                if Self.mismatch(original, previous.agreement) { return missing(.mismatch) }
                ref = previous.reference''')
    else:
        marker='        private val roles ='
        replace('val role: Int?)','val role: Int?, val agreement: Int)')
        replace('role(item, item.vector))','role(item, item.vector), agreement(item))')
        replace('                ref = previous.reference','''                if (mismatch(decision.original, previous.agreement)) return missing(Reason.MISMATCH)
                ref = previous.reference''')
    replace(marker,code+marker)
    Path(f'GodaiEmbeddingV17.{ext}').write_text(src)
print(len(forms),'noun forms')
