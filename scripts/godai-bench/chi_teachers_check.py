"""Numerical gradient, packing and stability checks. Never selects a seed."""
import json
from pathlib import Path
import sys
import numpy as np
from chi_teachers_fit import load, cases, data
from chi_low_rank import NF4, projection, quantize, restore, fit, margin, gradients


def numerical():
    rng = np.random.default_rng(45)
    # Check every code and both nibble positions with unit-scale blocks.
    reference = np.tile(np.r_[NF4,NF4[::-1]],64).reshape(2,1024)
    packed,scales = quantize(reference)
    assert packed.shape==(32,32) and np.array_equal(restore(packed,scales),reference)
    h = rng.normal(size=(6,8))
    frozen = rng.normal(size=(6,2))
    y = np.arange(6)%2
    a,b = rng.normal(size=(8,1)),rng.normal(size=(1,2))
    def loss():
        logits = frozen + (h@a)@b
        z = logits[:,0]-logits[:,1]
        return np.mean(np.logaddexp(0,z)-y*z)
    errors = []
    eps = 1e-5
    for p,g in zip((a,b),gradients(h,frozen,y,a,b)):
        for idx in np.ndindex(p.shape):
            old = p[idx]
            p[idx] = old+eps
            hi = loss()
            p[idx] = old-eps
            lo = loss()
            p[idx] = old
            errors.append(abs((hi-lo)/(2*eps)-g[idx]))
    assert max(errors)<1e-7
    return float(max(errors))


def check(old, folder, models, out):
    original,extension = cases(),data()
    rows = original + extension
    x = np.vstack([load(old/'chi.npz',original)[0],load(folder/'chi-v2.npz',extension)[0]])[:,1:]
    y = np.array([r[-1] for r in rows])
    mask = np.array([r[0]=='fit' for r in rows])
    assert len(set(r[3] for r in rows)) == len(rows) == 160
    w = projection(folder,models)
    results = {'gradientMaxError':numerical()}
    for name,base in [('lora',w),('nf4',restore(*quantize(w)))]:
        initial = base.copy()
        scores = {}
        for seed in [42,13,71,151,257]:
            adapter = fit(x[mask],base,y[mask],seed)
            if seed==42:
                with np.load(out/(name+'.npz'),allow_pickle=False) as saved:
                    assert all(np.array_equal(saved[k],v) for k,v in zip(('a','b'),adapter))
            assert np.array_equal(initial,base)
            pred = margin(x[~mask],base,adapter)>0
            scores[seed] = int(sum(pred==y[~mask]))
        results[name] = scores
    print(results)
    with (out/'checks.json').open('x') as file:
        json.dump(results,file,indent=2)


if __name__ == '__main__':
    check(*map(Path,sys.argv[1:]))
