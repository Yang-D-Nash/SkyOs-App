"""Replay packed token IDs, without loading Torch or any network client."""
import ctypes as c
from pathlib import Path
import struct
import sys
import unicodedata

lib, vocab, reference = sys.argv[1:]
tokens = c.CDLL(lib).godai_e5_tokens
ids = (c.c_int32 * 128)()
total = 0
with open(reference, "rb") as file:
    for name in ("phase04-embedding-probe", "phase04-e5-probe", "phase04-e5-transfer"):
        for line in Path(__file__).with_name(name + ".tsv").read_text().splitlines():
            _, query, *facts = line.split("\t")
            assert struct.unpack("<ii", file.read(8))[0] == len(facts)
            for text in ["query: " + query] + ["passage: " + f for f in facts]:
                n = struct.unpack("<i", file.read(4))[0]
                expected = struct.unpack(f"<{n}i", file.read(4*n))
                normalized = " ".join(unicodedata.normalize("NFKC", text).split())
                count = tokens(vocab.encode(), normalized.encode(), ids)
                assert tuple(ids[:count]) == expected, (text, ids[:count], expected)
                assert len(file.read(1536)) == 1536
                total += 1
    assert not file.read()
assert tokens(vocab.encode(), b"a"*257, ids) == 0
print(total, "token sequences matched")
