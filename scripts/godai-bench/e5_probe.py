"""Offline retrieval probe. Only the two synthetic, repository-owned fixtures are read."""
import hashlib
import os
import statistics
import sys
import time
from pathlib import Path

os.environ.update(HF_HUB_OFFLINE="1", TRANSFORMERS_OFFLINE="1",
                  HF_HUB_DISABLE_TELEMETRY="1", TOKENIZERS_PARALLELISM="false")
import torch
from tokenizers import Tokenizer
from transformers import BertModel

root = Path(sys.argv[1])
fixtures = Path(__file__).parent
for filename, expected in {
    "model.safetensors": "1a55775f53449dac10a2bcbc312469fac40b96d53198c407081a831f81c98477",
    "tokenizer.json": "0b44a9d7b51c3c62626640cda0e2c2f70fdacdc25bbbd68038369d14ebdf4c39",
}.items():
    with (root / filename).open("rb") as stream:
        if hashlib.file_digest(stream, "sha256").hexdigest() != expected:
            raise ValueError(filename)
torch.set_num_threads(2)
start = time.perf_counter()
tok = Tokenizer.from_file(str(root / "tokenizer.json"))
model = BertModel.from_pretrained(str(root), local_files_only=True, use_safetensors=True).eval()
print("load_ms", round((time.perf_counter() - start) * 1000))


@torch.inference_mode()
def embed(text):
    ids = torch.tensor([tok.encode(text).ids])
    if ids.shape[1] > 128:
        raise ValueError("fixture too long")
    # No padding: include every encoded position in the E5 mean.
    hidden = model(input_ids=ids, attention_mask=torch.ones_like(ids)).last_hidden_state
    return torch.nn.functional.normalize(hidden.mean(1), dim=1)[0]


embed("query: warmup")
latencies = []
for name in ["phase04-embedding-probe.tsv", "phase04-e5-probe.tsv", "phase04-e5-transfer.tsv"]:
    hits = false = negatives = positives = accepted = wrong = 0
    for i, line in enumerate((fixtures / name).read_text().splitlines(), 1):
        expected, question, *facts = line.split("\t")
        candidates = torch.stack([embed("passage: " + fact) for fact in facts])
        start = time.perf_counter()
        query = embed("query: " + question)
        scores = candidates @ query
        best = int(scores.argmax())
        latencies.append((time.perf_counter() - start) * 1000)
        passes = float(scores[best]) >= 0.85
        if expected == "~":
            wrong += int(passes)
            negatives += 1
            false += 1  # Unfiltered top-1 always returns something.
        else:
            positives += 1
            matches = [j for j, fact in enumerate(facts) if fact.endswith(" " + expected + ".")]
            if len(matches) != 1:
                raise ValueError((name, i))
            hits += int(matches[0] == best)
            accepted += int(passes and matches[0] == best)
            wrong += int(passes and matches[0] != best)
        print(i, "negative" if expected == "~" else "positive", best, [round(x, 4) for x in scores.tolist()])
    print("gate 0.85", accepted, "correct,", wrong, "wrong")
    print(name, "top1", hits, "/", positives, "false selections", false, "/", negatives)
print("warm_query_ms", "median", round(statistics.median(latencies), 2),
      "p95", round(sorted(latencies)[int(.95 * len(latencies))], 2))
