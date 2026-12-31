from pathlib import Path
import csv,json
root=Path(__file__).parent
q=json.loads((root/'results.json').read_text())['questions']
assert len(q)==1024
with (root/'topics.csv').open('w',encoding='utf-8-sig',newline='') as f:
    w=csv.writer(f,delimiter=';')
    w.writerow(['Thema','Direkt von 8','Indirekt von 8','Falsch von 16','Enthaltung von 16','Einstieg von 4','Erster Bezug nach Einstieg von 4','Komplett von 4'])
    for start in range(0,len(q),32):
        group=q[start:start+32]
        topic=group[0]['expected']
        direct,indirect=[[r for r in group if r['kind']==k] for k in ('direct','indirect')]
        assert all(r['expected']==topic for r in direct+indirect)
        opened=first=both=0
        for n in range(0,32,8):
            idx=(start+n)//8
            i=start//32
            ok=group[n]['router']=='correct'
            one=ok and group[n+4]['live'].removesuffix('|context')==f'T{i}|standard|A{idx}|1'
            two=one and group[n+5]['live'].removesuffix('|context')==f'T{i}|standard|B{idx}|2'
            opened+=ok
            first+=one
            both+=two
        w.writerow([topic,*[sum(r['score']=='correct' for r in items) for items in [direct,indirect]],*[sum(r['score']==s for r in direct+indirect) for s in ['wrong','abstain']],opened,first,both])
