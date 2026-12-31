"""Replay the score/margin policy on fixed vectors, not end-to-end app output."""
import struct
import sys
import ctypes as c
from collections import Counter

lib = c.CDLL(sys.argv[2])
lib.godai_e5_open.restype = c.c_void_p
model = c.c_void_p(lib.godai_e5_open(sys.argv[3].encode()))
assert model

def read(fmt):
    return struct.unpack(fmt, file.read(struct.calcsize(fmt)))

def vector():
    n, = read("<i")
    assert 3 <= n <= 128
    ids = (c.c_int32 * n)(*read(f"<{n}i"))
    reference = read("<384f")
    result = (c.c_float * 384)()
    assert lib.godai_e5_encode(model, ids, n, result) == 0
    assert sum(a*b for a,b in zip(reference, result)) > 0.9999
    return result

counts = Counter()
with open(sys.argv[1], "rb") as file:
    for i in range(54):
        n, gold = read("<ii")
        query = vector()
        scores = [sum(a*b for a, b in zip(query, vector())) for _ in range(n)]
        if not 2 <= n <= 4:
            counts["outside"] += 1
            continue
        best, second = sorted(scores, reverse=True)[:2]
        if best < .85 or best - second < .015:
            counts["abstain"] += 1
        elif scores.index(best) == gold:
            counts["correct"] += 1
        else:
            counts["wrong"] += 1
    assert not file.read()
lib.godai_e5_close(model)
print(counts)
