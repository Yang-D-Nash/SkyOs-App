"""Measure reference delivery, not generated answer quality or topic classification."""
import hashlib
from verify import root, runs, json, os, subprocess, Path
for line in (root/'v6-checks/model.sha256').read_text().splitlines():
    digest,name=line.split()
    assert hashlib.sha256((root/name).read_bytes()).hexdigest()==digest
queries=(root/'v6-checks/followups.txt').read_text().splitlines()
assert len(set(queries))==32
actions,baseline,rows=[],[],[]
for line in queries:
    language,query=line.split('|')
    for topic,description,de,en in [
        ('A','Teig kneten','Lass den Teig ruhen.','Leave the dough to rest.'),
        ('B','Keramik Vase','Lass die Vase trocknen.','Let the vase dry.')]:
        answer=de if language=='de' else en
        for action in ['clear','ask|New topic: '+topic,'profile|'+topic+'|'+description,
                       'ask|'+description,'finish|'+answer,'ask|'+query]:
            baseline.append('0|'+action)
            if action.startswith('ask|'):
                action='ask|w|'+action[4:]+'|'+language
            elif action.startswith('finish|'):
                action='finish|w|'+answer
            actions.append('0|'+action)
        rows.append(dict(topic=topic,language=language,query=query,expected=answer))

def old(cmd):
    lines=subprocess.run(cmd,input='\n'.join(baseline)+'\n',text=True,stdout=subprocess.PIPE,check=True).stdout.splitlines()
    assert len(lines)==len(baseline)
    return lines
cp='embedding.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar')
a=old(['./embeddingRun'])
assert a==old([os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp',cp,'ExecKt'])
b,c=runs(actions)
for i,r in enumerate(rows):
    t=r['topic']
    p=i*6
    for output in (a,b,c):
        assert output[p:p+3]==['-|ok',t+'|switch',t+'|true'] and output[p+4]==t+'|true'
    assert a[p+3]==t+'|standard' and b[p+3].startswith(t+'|ready|0|-|')
    assert a[p+5] in (t+'|standard',t+'|'+r['expected'])
    fields=b[p+5].split('|')
    assert fields[:5]==c[p+5].split('|')[:5] and fields[:2]==[t,'ready']
    assert fields[4]==r['query'] and fields[3] in ('-',r['expected'])
    r['v5']=a[p+5]==t+'|'+r['expected']
    r['v6']=fields[3]==r['expected']
print('Reference delivery out of',len(rows), {k:sum(r[k] for r in rows) for k in ('v5','v6')})
assert all(r['v6'] for r in rows if r['v5'])
Path('v6-comparison.json').write_text(json.dumps(rows,ensure_ascii=False,indent=2)+'\n')
