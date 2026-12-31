"""Old 48 labels + 48 new examples. Teachers never see a test row in this comparison."""
from pathlib import Path
import sys
import json
import numpy as np
from chi_adapt_fit import train, sigmoid, report
from chi_teachers_data import cases, data
from chi_low_rank import projection, quantize, restore, fit, margin


def load(file, rows):
    with np.load(file, allow_pickle=False) as t:
        assert str(t['rows']) == json.dumps(rows)
        array = t['values']
        assert np.isfinite(array).all() and len(array)==len(rows)
        return array, str(t['prompt_hash'])


def experiment(old, folder, models, out):
    orig, extra = cases(), data()
    old_x, _ = load(old/'chi.npz',orig)
    new_x, _ = load(folder/'chi-v2.npz',extra)
    taught = [r for r in extra if r[0]=='fit']
    ka, ka_hash = load(folder/'ka-v2.npz',taught)
    ku, ku_hash = load(folder/'ku-v2.npz',taught)
    assert ka_hash == ku_hash
    rows = orig+extra
    subset, lang, family, _, labels = map(np.array,zip(*rows))
    seen = subset=='fit'
    prior = seen & (np.arange(len(rows))<len(orig))
    assert prior.sum()==len(taught)==48 and seen.sum()==96
    features = np.vstack([old_x,new_x])
    base,h = features[:,0],features[:,1:]
    y = labels[seen]
    assert np.array_equal(y[48:],[r[-1] for r in taught])
    scores = {'chi':base}
    def head(name, mask, targets):
        center = h[mask].mean(axis=0)
        scale = np.linalg.norm(h[mask]-center,axis=1).mean()
        x = np.column_stack(((h[mask]-center)/scale, np.ones(mask.sum())))
        w = train(x,targets)
        packed = np.r_[w[:-1]/scale,w[-1]-center@w[:-1]/scale].astype('float32')
        path = out/(name+'.npy')
        with path.open('xb') as f:
            np.save(f,packed,allow_pickle=False)
        saved = np.load(path,allow_pickle=False)
        scores[name] = h.astype('float32')@saved[:-1]+saved[-1]
    head('old',prior,labels[prior])
    head('gold',seen,y)
    p,q = sigmoid(ka[:,0]/2),sigmoid(ku[:,0]/2)
    avg = (p+q)/2
    for name,t in [('ka',p),('ku',q),('ensemble',avg)]:
        head(name,seen,np.r_[y[:48],t])
        head(name+'Mix',seen,np.r_[y[:48],.75*y[48:]+.25*t])
    agreed = ((p>.5)==y[48:]) & ((q>.5)==y[48:])
    head('verified',seen,np.r_[y[:48],np.where(agreed,.75*y[48:]+.25*avg,y[48:])])
    w = projection(folder,models)
    packed,scales = quantize(w)
    nf4 = restore(packed,scales)
    for name,frozen in [('lora',w),('nf4',nf4)]:
        scores[name+'Base'] = margin(h,frozen)
        a,b = fit(h[seen],frozen,y)
        file = out/(name+'.npz')
        with file.open('xb') as f:
            np.savez(f,a=a,b=b)
        with np.load(file,allow_pickle=False) as saved:
            scores[name] = margin(h,frozen,(saved['a'],saved['b']))
        assert np.allclose(scores[name],margin(h,frozen+((a@b).T)),atol=.001)
    masks = {s:subset==s for s in ('fit','transfer','novel','fresh')}
    masks.update({s:(lang==s)&~seen for s in ('de','en')})
    masks['allTest'] = ~seen
    groups = []
    for group in [cases(paired=True),extra]:
        for i,row in enumerate(group):
            if row[0]=='fit' or not row[4]:
                continue
            opposite = group[i+(1 if row[0]=='novel' else 3)]
            assert row[:3]==opposite[:3] and opposite[4]==0
            groups.append((rows.index(row),rows.index(opposite)))
    assert len(groups)==32 and len(set(k for g in groups for k in g))==64
    details = dict(teachers={'ka':int(sum((p>.5)==y[48:])), 'ku':int(sum((q>.5)==y[48:])),
                             'bothCorrect':int(sum(agreed)), 'disagree':int(sum((p>.5)!=(q>.5))),
                             'hash':ka_hash},
                   projection=dict(correlation=float(np.corrcoef(scores['loraBase'],base)[0,1]),
                                   switches=int(sum((scores['loraBase']>0)!=(base>0))),
                                   nf4Bytes=packed.nbytes+scales.nbytes),
                   results={})
    print(details)
    for name,pred in scores.items():
        stats = {k:report(pred,m,labels) for k,m in masks.items()}
        hits = sum(int(pred[i]>0 and pred[j]<=0) for i,j in groups)
        print(name, *(s['correct'] for s in stats.values()), hits)
        stats.update(pairHits=hits, decisions=''.join('1' if v>0 else '0' for v in pred))
        details['results'][name] = stats
    with (out/'results.json').open('x') as file:
        json.dump(details,file,indent=2)


if __name__ == '__main__':
    experiment(*map(Path,sys.argv[1:]))
