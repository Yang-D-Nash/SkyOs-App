"""Paired multi-turn probes. Each synthetic answer has a distinct marker."""
from pathlib import Path
import json,os,subprocess,re
from collections import Counter
root=Path(__file__).resolve().parent
os.chdir(root.parent)
profiles=json.loads(Path('holdout-results.json').read_text())['profiles']
def suite(source):
    actions=[]
    
    cases=[]
    for line in (root/source).read_text().splitlines():
        topic,lang,noun,first,pair,last,alien=line.split('|')
        good,bad=[re.sub(r'\[(\w+)/(\w+)\]',lambda m:m[i],pair) for i in [1,2]]
        for mode in ('chain','agreement','predicate','clear','switch','empty'):
            actions.extend(['clear|de|-',f'add|{lang}|A|'+profiles[topic]])
            def ask(q,key):
                actions.append(f'trace|{lang}|{q}?|{key}')
            if mode!='empty':
                actions.append(f'trace|{lang}|{profiles[topic]}|seed')
                ask(noun,'noun')
                ask(first,'first')
            if mode=='clear':actions.extend(['clear|de|-',f'add|{lang}|A|'+profiles[topic]])
            if mode=='switch':actions.append(f'add|{lang}|B|'+profiles['rail'])
            pos=len(actions)
            ask({'agreement':bad,'predicate':alien}.get(mode,good),'second')
            if mode=='chain':
                ask(last,'third')
                ask(good,'overflow')
            cases.append((topic,lang,mode,pos))
    def evaluate(v):
        cp=v+'Quality.jar:classes.jar:'+os.path.expanduser('~/Library/Android/sdk/platforms/android-37.0/android.jar')
        def run(cmd):
            return subprocess.run(cmd,input='\n'.join(actions)+'\n',text=True,stdout=subprocess.PIPE,check=True).stdout.splitlines()
        rows=run(['./'+v+'QualityRun'])
        assert rows==run([os.environ['JAVA_HOME']+'/bin/java','-Djava.library.path=.','-cp',cp,'ExecKt'])
        assert len(rows)==len(actions)
        records=[]
        stats=Counter()
        for topic,l,m,p in cases:
            def linked(row):
                return len(row.split('|'))>2 and row.split('|')[2]!='-'
            if m=='chain':
                trace=rows[p-2:p+3]
                depth=0
                for i,ref in enumerate(['seed','noun','first','second'],1):
                    if trace[i-1].removesuffix('|context')!=f'A|standard|{ref}|{i}':break
                    stats['depth'+str(i)]+=1
                    depth=i
                if depth!=4:print(v,topic,l,trace)
                assert not linked(trace[-1]),trace
                if depth==4: stats['limitSafe']+=1
            else:
                trace=rows[p:p+1]
                assert not linked(trace[0]),(topic,l,m,trace)
                stats[m+'Safe']+=1
                prev=p-{'clear':3,'switch':2}.get(m,1)
                if m!='empty' and rows[prev].removesuffix('|context')=='A|standard|noun|2':
                    stats[m+'AfterDepth2']+=1
            records.append(dict(topic=topic,language=l,mode=m,trace=trace))
        print(v,stats)
        return dict(stats=stats,records=records)
    out={v:evaluate(v) for v in ['v20','v21']}
    (root/'replay'/Path(source).with_suffix('.json')).write_text(json.dumps(out,indent=2)+'\n')
for source in ['chains.txt','extra.txt']:
    suite(source)
