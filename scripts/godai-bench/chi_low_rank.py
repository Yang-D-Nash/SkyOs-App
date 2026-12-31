"""Only the Yes/No projection, not full-transformer LoRA. One latent direction."""
import hashlib
import json
import subprocess
from pathlib import Path
import numpy as np
from chi_adapt_fit import sigmoid

NF4 = np.array([-1., -.69619, -.52507, -.39492, -.28444, -.18477, -.09105, 0.,
                .07958, .16093, .24611, .33792, .44071, .56262, .72296, 1.], dtype=np.float32)


def projection(folder, models):
    pin = next(p for p in json.loads(Path('godai/model-candidates.json').read_text())
               if p['profile']=='Lite')
    model = models / pin['file']
    digest = hashlib.sha256()
    with model.open('rb') as f:
        for chunk in iter(lambda: f.read(1024*1024),b''):
            digest.update(chunk)
    if digest.hexdigest()!=pin['sha256']:
        raise ValueError('model pin')
    lines = subprocess.check_output([folder/'output',model],text=True).splitlines()
    w = np.loadtxt(lines, dtype=np.float32)
    assert w.shape==(2,1024) and np.isfinite(w).all()
    return w


def quantize(w):
    blocks = w.reshape(-1,64)
    scales = np.max(abs(blocks),axis=1,keepdims=True)
    codes = abs(blocks[:,:,None]-scales[:,:,None]*NF4).argmin(axis=2).astype(np.uint8)
    return codes[:,::2] | (codes[:,1::2]<<4), scales


def restore(packed,scales):
    codes = np.stack((packed & 15,packed>>4),axis=-1).reshape(-1,64)
    return (NF4[codes]*scales).reshape(2,1024)


def gradients(h, frozen, y, a, b):
    z = h @ a
    scores = frozen + z @ b
    err = (sigmoid(scores[:,0]-scores[:,1])-y)/len(y)
    grad = np.column_stack((err,-err))
    return h.T @ (grad @ b.T), z.T @ grad


def fit(h, w, y, seed=42):
    # Binary CE over both logits; W is frozen. Adam, fixed step count, no validation selection.
    h = h.astype(np.float32)
    y = y.astype(np.float32)
    a = np.random.default_rng(seed).normal(0,.001,(1024,1)).astype(np.float32)
    b = np.zeros((1,2),dtype=np.float32)
    m = [np.zeros_like(p) for p in (a,b)]
    v = [np.zeros_like(p) for p in (a,b)]
    frozen = h @ w.T
    for step in range(1,151):
        grads = gradients(h, frozen, y, a, b)
        for i,p in enumerate((a,b)):
            m[i] = .9*m[i]+.1*grads[i]
            v[i] = .999*v[i]+.001*grads[i]**2
            p -= .002 * (m[i]/(1-.9**step)) / (np.sqrt(v[i]/(1-.999**step))+1e-8)
    assert np.isfinite(a).all() and np.isfinite(b).all() and np.linalg.norm(b)>0
    return a,b


def margin(h,w,adapter=None):
    raw = h.astype(np.float32) @ w.T
    if adapter is not None:
        a,b = adapter
        raw += (h.astype(np.float32) @ a) @ b
    return raw[:,0]-raw[:,1]
