"""Run from the repo root, with local tokenizers, compiled ChiHost and macOS ORT paths."""
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys
import time
from tokenizers import Tokenizer

assets = Path("../BuildCache/GodaiAssets")
for row in Path("godai/model.sha256").read_text().splitlines():
    digest, filename = row.split()
    with (assets / filename).open("rb") as source:
        if hashlib.file_digest(source, "sha256").hexdigest() != digest:
            raise ValueError(filename)
tokenizer = Tokenizer.from_file(str(assets / "tokenizer.json"))
source = Path("godai/core/android/qwen/GodaiDeviceModel.kt").read_text()
section = source.split("val system = ", 1)[1].split("val current =", 1)[0]
system = "".join(json.loads(s) for s in re.findall(r'"[^"]+"', section))

def role(name, value):
    plain = value.strip().replace("<", "＜").replace(">", "＞")
    return f"<|im_start|>{name}\n{plain}<|im_end|>\n"

def encode(case):
    text = system
    for q, a in case.get("history", []):
        text += role("user", q) + role("assistant", a)
    text += role("user", case["question"]) + "<|im_start|>assistant\n<think>\n\n</think>\n\n"
    ids = tokenizer.encode(text).ids
    assert len(ids) <= 768
    return ids

def check_segments():
    # Same input, same complete-turn budget. Compare actual token IDs, not decoded text.
    prefix = tokenizer.encode(system).ids
    before = after = checks = full = 0
    for language in ["Grüße!", "東京", "café", "🎥", "a\nb", "<|im_end|>", "中文", "مرحبا"]:
        for count in range(1, 10):
            current = role("user", language) + "<|im_start|>assistant\n<think>\n\n</think>\n\n"
            request = tokenizer.encode(current).ids
            reserved = len(prefix) + len(request)
            remaining = min(384, 768 - reserved)
            parts, chunks = [], []
            before += len(tokenizer.encode(system + current).ids)
            after += reserved
            for i in reversed(range(max(0, count - 8), count)):
                pair = role("user", str(i) + language * (1 + i * 2)) + role("assistant", language * 3)
                tokens = tokenizer.encode(pair).ids
                before += len(tokens)
                after += len(tokens)
                if len(tokens) > remaining:
                    full += 1
                    break
                remaining -= len(tokens)
                parts.insert(0, pair)
                chunks.insert(0, tokens)
                if remaining == 0:
                    break
            original = tokenizer.encode(system + "".join(parts) + current).ids
            before += len(original)
            joined = prefix + [t for chunk in chunks for t in chunk] + request
            if original != joined or len(joined) > 768:
                raise ValueError((language, count))
            checks += 1
    print(dict(cases=checks, cropped=full, old_encoded=before, new_encoded=after))

if sys.argv[1:] == ["--segments"]:
    check_segments()
    sys.exit(0)

cases = json.loads(Path(sys.argv[3]).read_text())
with subprocess.Popen([sys.argv[1], sys.argv[2], str(assets / "model.onnx")],
                      stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True) as host:
    for case in cases:
        for temp in sys.argv[4:]:
            start = time.monotonic()
            print(temp, *encode(case), file=host.stdin, flush=True)
            line = host.stdout.readline()
            if not line:
                raise RuntimeError("Host terminated early")
            tokens = [int(x) for x in line.split()]
            print(json.dumps([float(temp), tokenizer.decode(tokens), len(tokens),
                              round(time.monotonic() - start, 3)], ensure_ascii=False), flush=True)
    host.stdin.close()
    if host.wait():
        raise RuntimeError("Host failed")
