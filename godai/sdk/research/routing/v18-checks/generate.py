"""Generate V18 from the frozen V17 router and common lexical tables."""
from pathlib import Path
root=Path('v18-checks')
adv=' '.join(sorted(set((root/'adverbs.txt').read_text().split())))
aliases={}
for line in (root/'aliases.txt').read_text().splitlines():
    base,items=line.split('|')
    for item in items.split():
        assert item not in aliases
        aliases[item]=base
for ext in ('swift','kt'):
    src=Path(f'GodaiEmbeddingV17.{ext}').read_text().replace('V17','V18')
    def replace(old,new):
        global src
        assert src.count(old)==1,old
        src=src.replace(old,new)
    sep=': ' if ext=='swift' else ' to '
    entries=',\n'.join(f'            "{w}"{sep}"{k}"' for w,k in sorted(aliases.items()))
    code=(root/f'model.{ext}.txt').read_text().replace('@ADV@',adv).replace('@MAP@',entries)
    if ext=='swift':
        marker='    private static func role('
        replace('if Self.transfer(tokens, i, frame.role)', 'if Self.implied(tokens, i, frame) || Self.transfer(tokens, i, frame.role)')
        replace('if Self.mismatch(original, previous.agreement)', '''if Self.mismatch(original, previous.agreement) ||
                    Self.mismatch(Self.tokens17(original).filter { !Self.incidental.contains($0) }.joined(separator: " "), previous.agreement)''')
        begin='        let words = Set(original.'
        end='        let ids = roles.indices'
        new='        let words = focus(original)\n'
    else:
        marker='        private fun role('
        replace('if (transfer(tokens, i, frame.role)', 'if (implied(tokens, i, frame) || transfer(tokens, i, frame.role)')
        replace('if (mismatch(decision.original, previous.agreement))','''if (mismatch(decision.original, previous.agreement) ||
                    mismatch(tokens17(decision.original).filterNot { it in incidental }.joinToString(" "), previous.agreement))''')
        begin='            val words = java.text.Normalizer.'
        end='            return roles.indices'
        new='            val words = focus(original)\n'
    i=src.index(begin,src.index(marker))
    j=src.index(end,i)
    assert 0<j-i<300
    src=src[:i]+new+src[j:]
    replace(marker,code+marker)
    Path(f'GodaiEmbeddingV18.{ext}').write_text(src)
