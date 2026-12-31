"""Build the read-only, sorted XLM-R Unigram index for local GODAI E5."""
import hashlib
import json
from pathlib import Path
import struct
import sys

source = Path(sys.argv[1]).read_bytes()
if hashlib.sha256(source).hexdigest() != "0b44a9d7b51c3c62626640cda0e2c2f70fdacdc25bbbd68038369d14ebdf4c39":
    raise ValueError("unexpected tokenizer")
pieces = sorted((s.encode(), i, score) for i, (s, score)
                in enumerate(json.loads(source)["model"]["vocab"]) if 4 <= i < 250001)
blob = bytearray()
index = bytearray()
for piece, token, score in pieces:
    index.extend(struct.pack("<IIf", len(blob), token, score))
    blob.extend(piece)
result = index + blob
with Path(sys.argv[2]).open("xb") as f:
    f.write(result)
print(len(result), hashlib.sha256(result).hexdigest(), max(len(p) for p, _, _ in pieces))
