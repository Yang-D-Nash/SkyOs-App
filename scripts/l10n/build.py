import json,os,sys
sys.path.insert(0,os.path.dirname(__file__)); from common import *
D=WORK
en=ios_kv('en'); aen=and_kv('en')
units={}  # neutral -> {id, ctx}
items=[]  # platform items
def add(platform,key,text,toks):
    if text not in units: units[text]={'id':len(units),'key':key}
    items.append({'p':platform,'key':key,'u':units[text]['id'],'toks':toks})
for l in LANGS:
    lk=ios_kv(l); ak=and_kv(l)
    for k,v in en.items():
        if k in lk and (lk[k]!=v or len(v)<=3): continue
        t,toks=neutral(ios_plain(v)); add('ios:'+l,k,t,toks)
    for k,(attr,v) in aen.items():
        if 'translatable="false"' in attr: continue
        if k in ak and (ak[k][1]!=v or len(v)<=3): continue
        t,toks=neutral(and_plain(v),'formatted="false"' not in attr); add('and:'+l,k,t,toks)
U=sorted(units.items(),key=lambda x:x[1]['id'])
os.makedirs(D,exist_ok=True)
json.dump(items,open(D+'/items.json','w'),ensure_ascii=False)
os.makedirs(D+'/in',exist_ok=True)
N=4; size=(len(U)+N-1)//N
for c in range(N):
    part=[{'id':u['id'],'key':u['key'],'en':t} for t,u in U[c*size:(c+1)*size]]
    json.dump(part,open(f'{D}/in/chunk_{c+1}.json','w'),ensure_ascii=False,indent=0)
print('units',len(U),'items',len(items),'chars',sum(len(t) for t,_ in U))
