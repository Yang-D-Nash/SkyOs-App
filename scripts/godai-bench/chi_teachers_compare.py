"""Audit cache sensitivity and replay 8 previously known examples without refitting."""
import json
from pathlib import Path
import sys
import numpy as np
from chi_low_rank import margin, projection, quantize, restore
from chi_teachers_data import cases, data


def compare(old, warm, cold, models):
    result = {}
    for role in ['ka','ku','chi']:
        archives = [np.load(folder/(role+'-v2.npz'),allow_pickle=False) for folder in (warm,cold)]
        a,b = archives
        assert str(a['rows'])==str(b['rows']) and str(a['prompt_hash'])==str(b['prompt_hash'])
        x,y = a['values'][:,0],b['values'][:,0]
        result[role] = dict(seconds=[float(t['elapsed']) for t in archives],
                            maxMarginShift=float(abs(x-y).max()), changed=int(sum((x>0)!=(y>0))))
    w = projection(cold,models)
    nf4 = restore(*quantize(w))
    with np.load(old/'chi-replay.npz',allow_pickle=False) as replay:
        original = replay['values']
        labels = np.array([r[-1] for r in json.loads(str(replay['rows']))])
        prior = {r[3] for r in json.loads(str(replay['rows']))}
        assert len(labels)==8 and not prior.intersection(r[3] for r in cases()+data())
    h = original[:,1:].astype(np.float32)
    rows = cases()+data()
    truth = np.array([r[4] for r in rows if r[0]!='fit'])
    details = {}
    for mode,folder in [('prefix',warm),('independent',cold)]:
        scores = json.loads((folder/'results.json').read_text())['results']
        details[mode] = {}
        for name,stats in scores.items():
            decisions = np.array([int(bit) for bit,r in zip(stats['decisions'],rows) if r[0]!='fit'])
            assert len(decisions)==64 and int(sum(decisions==truth))==stats['allTest']['correct']
            if name=='chi':
                values = original[:,0]
            elif name in ('lora','nf4','loraBase','nf4Base'):
                base = w if name.startswith('lora') else nf4
                if name.endswith('Base'):
                    values = margin(h,base)
                else:
                    with np.load(folder/(name+'.npz'),allow_pickle=False) as adapter:
                        values = margin(h,base,(adapter['a'],adapter['b']))
            else:
                params = np.load(folder/(name+'.npy'),allow_pickle=False)
                values = h@params[:-1]+params[-1]
            details[mode][name] = dict(replay=int(sum((values>0)==labels)),
                                      yes=int(sum(values>0)), correct=int(sum(decisions==truth)))
    return dict(inference=result,metrics=details)


if __name__ == '__main__':
    print(json.dumps(compare(*map(Path,sys.argv[1:])),indent=2))
