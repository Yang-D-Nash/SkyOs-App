"""Train binary adapters, not the transformer. No test-set tuning or app export."""
import json
from pathlib import Path
import sys
import numpy as np
from chi_adapt_data import cases


def sigmoid(x):
    return 1 / (1 + np.exp(-np.clip(x, -40, 40)))


def train(x, target, weights=None, offset=0.):
    # Unit-normalized rows, full-batch binary cross-entropy, fixed L2 penalty.
    weights = np.ones(len(x)) if weights is None else weights
    w = np.zeros(x.shape[1])
    for _ in range(400):
        gradient = x.T @ ((sigmoid(x @ w + offset) - target) * weights) / weights.sum()
        w -= 3 * (gradient + 0.003 * w)
    return w


def report(scores, mask, labels):
    truth = labels[mask]
    raw = scores[mask]
    return dict(n=len(raw), correct=int(((raw > 0) == truth).sum()),
                yes=int((raw > 0).sum()), brier=round(float(np.mean((sigmoid(raw)-truth)**2)), 5))


def main(folder):
    chi, ka = [np.load(folder / f'{role}.npz', allow_pickle=False) for role in ('chi','ka')]
    rows = cases()
    assert str(chi['rows']) == str(ka['rows']) == json.dumps(rows)
    assert str(chi['prompt_hash']) == str(ka['prompt_hash'])
    split, lang, family, _, labels = map(np.array, zip(*rows))
    fit = split == 'fit'
    assert fit.sum() == 48 and labels[fit].sum() == 24
    base = chi['values'][:,0]
    teacher = ka['values'][:,0]
    h = chi['values'][:,1:]
    mean = h[fit].mean(axis=0)
    scale = np.linalg.norm(h[fit]-mean,axis=1).mean()
    assert scale > 0
    x = np.column_stack(((h-mean)/scale, np.ones(len(h))))
    y = labels[fit]
    soft = sigmoid(teacher[fit]/2)
    hard = (teacher[fit]>0).astype(float)
    inputs = x[fit]
    weights = {
        'rankOne': train(inputs,y,offset=base[fit]),
        'supervised': train(inputs,y),
        'distillHard': train(inputs,hard),
        'distillSoft': train(inputs,soft),
        'mixed': train(inputs,0.75*y+0.25*soft),
        'targeted': train(inputs,y,np.where((base[fit]>0)!=y, 2., 1.))
    }
    # Fold centering into the bias; one FP32 dot product per decision.
    output = {'chi':base, 'ka':teacher}
    for name,w in weights.items():
        packed = np.r_[w[:-1]/scale,w[-1]-mean @ w[:-1]/scale].astype('float32')
        with (folder/(name+'.npy')).open('xb') as f:
            np.save(f,packed,allow_pickle=False)
        model = np.load(folder/(name+'.npy'),allow_pickle=False)
        scores = h.astype('float32') @ model[:-1] + model[-1]
        offset = base if name == 'rankOne' else 0.
        scores = scores + offset
        assert np.isfinite(scores).all() and np.array_equal(scores>0, x@w+offset>0)
        output[name] = scores
    masks = {s:split==s for s in ('fit','transfer','novel')}
    masks.update({s:(family==s)&(split=='transfer') for s in ('order','limits','implication')})
    masks.update({s:(lang==s)&~fit for s in ('de','en')})
    results = {name:{key:report(scores,mask,labels) for key,mask in masks.items()} for name,scores in output.items()}
    # Separate replay: load saved heads, never refit on the older question set.
    replay = np.load(folder/'chi-replay.npz',allow_pickle=False)
    test = replay['values']
    targets = np.array([r[-1] for r in json.loads(str(replay['rows']))])
    for name in ['chi',*weights]:
        scores = test[:,0]
        if name != 'chi':
            head = np.load(folder/(name+'.npy'),allow_pickle=False)
            delta = test[:,1:].astype('float32') @ head[:-1] + head[-1]
            scores = scores + delta if name == 'rankOne' else delta
        results[name]['replay'] = report(scores,np.ones(len(test),dtype=bool),targets)
    # Evaluate both polarities of each matched scenario without feeding the pair to the model.
    ordered = [rows.index(r) for r in cases(paired=True)]
    pairs = []
    for i, index in enumerate(ordered):
        if fit[index] or not labels[index]:
            continue
        other = ordered[i + (1 if split[index] == 'novel' else 3)]
        assert not labels[other] and split[other] == split[index] and family[other] == family[index]
        pairs.append((index,other))
    assert len(set(i for pair in pairs for i in pair)) == 40
    pair_hits = {name:sum(int(scores[a]>0 and scores[b]<=0) for a,b in pairs) for name,scores in output.items()}
    print("Pairs / 20",pair_hits)
    for name,stats in results.items():
        print(name, *(f"{k}={v['correct']}/{v['n']}" for k,v in stats.items()))
    details = dict(results=results, pair_hits=pair_hits, prompt_hash=str(chi['prompt_hash']),
                   feature_seconds=[float(chi['elapsed']),float(ka['elapsed'])],
                   predictions={k:''.join('1' if v>0 else '0' for v in scores) for k,scores in output.items()})
    with (folder/'scores.json').open('x') as f:
        json.dump(details,f,indent=2)


if __name__ == '__main__':
    main(Path(sys.argv[1]))
