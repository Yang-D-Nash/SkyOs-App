"""Build the bilingual topic index into the two standalone V4 encoders."""
from pathlib import Path
root=Path(__file__).resolve().parent
data=(root/'contexts.txt').read_text().strip()
rows=[line.split('|') for line in data.splitlines()]
base=(root.parent/'embedding-checks/corpus.txt').read_text().splitlines()
assert [r[0] for r in rows]==[line.split('|')[0] for line in base]
for row,line in zip(rows,base):
    assert len(row)==5 and len(row[1].split())==2
    assert set(row[1].split())<=set(' '.join(line.split('|')[1:]).split()),row[:2]
for ext in ('swift','kt'):
    s=(root/'v3'/('GodaiLocalEmbedding.'+ext+'.txt')).read_text().replace('topic24-v3','topic24-v4')
    part=(root/('context.'+ext+'.txt')).read_text().replace('CONTEXT_TABLE',data)
    start=s.index('    public static func encode' if ext=='swift' else '    fun encode')
    s=s[:start]+part+'\n'+s[start:]
    if ext=='swift':
        s=s.replace('guard words.isDisjoint(with: unrelated)', 'guard words.isDisjoint(with: unrelated.union(outside))')
        s=s.replace('        guard rows.count >= 2 else { return nil }','''        if rows.count < 2 {
            return infer(words, text)
        }''')
    else:
        s=s.replace('words.any { it in unrelated }','words.any { it in unrelated || it in outside }')
        s=s.replace('        if (rows.size < 2) return null','''        if (rows.size < 2)
            return infer(words, text)''')
    (root.parent/('GodaiLocalEmbedding.'+ext)).write_text(s)
