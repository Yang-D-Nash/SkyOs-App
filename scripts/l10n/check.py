# usage: python3 check.py <lang> <chunk_no>   -> validates out/<lang>/chunk_<n>.json against in/chunk_<n>.json
import json,re,sys,os,collections
sys.path.insert(0,os.path.dirname(__file__)); from common import WORK
D=WORK; l,c=sys.argv[1],sys.argv[2]
src=json.load(open(f'{D}/in/chunk_{c}.json'))
try: out=json.load(open(f'{D}/out/{l}/chunk_{c}.json'))
except Exception as e: print('INVALID JSON:',e); sys.exit(1)
bad=0
for x in src:
    t=out.get(str(x['id']))
    if not isinstance(t,str) or not t.strip(): print('MISSING',x['id']); bad+=1; continue
    a=collections.Counter(re.findall(r'⟦\d+⟧',x['en'])); b=collections.Counter(re.findall(r'⟦\d+⟧',t))
    if a!=b: print('TOKENS',x['id'],dict(a),dict(b)); bad+=1
    if x['en'].count('\\n')!=t.count('\\n'): print('NEWLINES',x['id']); bad+=1
extra=set(out)-{str(x['id']) for x in src}
if extra: print('EXTRA ids',len(extra)); bad+=1
print('OK' if not bad else f'{bad} problems', len(src),'items')
sys.exit(1 if bad else 0)
