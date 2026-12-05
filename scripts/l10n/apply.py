# usage: python3 apply.py es fr ...   (languages whose 4 chunks validate)
import json,os,re,sys
sys.path.insert(0,os.path.dirname(__file__)); from common import *
D=WORK
items=json.load(open(D+'/items.json')); aen=and_kv('en')
for l in sys.argv[1:]:
    tr={}
    for c in range(1,5): tr.update(json.load(open(f'{D}/out/{l}/chunk_{c}.json')))
    ios={};andr={}
    for it in items:
        p,lang=it['p'].split(':')
        if lang!=l: continue
        if re.match(r'legal_(privacy|tc|tos|subscription|imprint|ai_notice)_',it['key']): continue  # binding legal texts: no unreviewed machine translation
        t=restore(tr[str(it['u'])],it['toks'])
        (ios if p=='ios' else andr)[it['key']]=t
    # iOS
    path=IOS%l; txt=open(path).read(); seen=set()
    def rep(m):
        k=m.group(1)
        if k in ios: seen.add(k); return f'"{k}" = "{ios_esc(ios[k])}";'
        return m.group(0)
    txt=iosrx.sub(rep,txt)
    add=[k for k in ios if k not in seen]
    if add: txt=txt.rstrip('\n')+'\n\n/* Ergänzte Übersetzungen (05.12.2026) */\n'+''.join(f'"{k}" = "{ios_esc(ios[k])}";\n' for k in add)
    open(path,'w').write(txt)
    # Android
    path=AND%('-'+l); x=open(path).read(); seen=set()
    def rep2(m):
        k=m.group(1)
        if k in andr: seen.add(k); return f'<string name="{k}"{m.group(2)}>{and_esc(andr[k])}</string>'
        return m.group(0)
    x=andrx.sub(rep2,x)
    add=[k for k in andr if k not in seen]
    if add:
        i=x.rindex('</resources>')
        x=x[:i]+'    <!-- Ergänzte Übersetzungen (05.12.2026) -->\n'+''.join(
            f'    <string name="{k}"{aen[k][0]}>{and_esc(andr[k])}</string>\n' for k in add)+x[i:]
    open(path,'w').write(x)
    print(l,'ios',len(ios),'(new',len([k for k in ios if k not in seen or True]) ,')','android',len(andr))
