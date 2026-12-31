"""E5 weight conversion and single-process CPU lab. Never opens user conversations."""
import argparse
import hashlib
import json
import math
import os
from pathlib import Path
import resource
import statistics
import time

os.environ.update(HF_HUB_OFFLINE="1", TRANSFORMERS_OFFLINE="1", HF_HUB_DISABLE_TELEMETRY="1",
                  TOKENIZERS_PARALLELISM="false")
import torch as t
from safetensors.torch import load_file, save_file
from tokenizers import Tokenizer
from transformers import BertConfig, BertModel

WORD = "embeddings.word_embeddings.weight"
MODES = ("fp32", "w8", "w4", "w8fp16", "w4fp16")
FIXTURES = ("phase04-embedding-probe.tsv", "phase04-e5-probe.tsv", "phase04-e5-transfer.tsv")


def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def pack_words(matrix, bits):
    # Bound conversion scratch. 4-bit uses one scale per 32 weights, 8-bit per row.
    width = matrix.size(1)
    groups = 32 if bits == 4 else width
    limit = (1 << (bits - 1)) - 1
    packed, scales = [], []
    for block in matrix.split(2048):
        x = block.reshape(len(block), -1, groups)
        scale = (x.abs().amax(-1) / limit).clamp_min(1e-8)
        q = (x / scale.unsqueeze(-1)).round().clamp(-limit, limit).to(t.int8).flatten(1)
        if bits == 4:
            q = (q + 8).to(t.uint8)
            q = q[:, ::2] | (q[:, 1::2] << 4)
        packed.append(q)
        scales.append(scale)
    return t.cat(packed), t.cat(scales)


def export(root, out, modes=MODES[1:]):
    src = root / "model.safetensors"
    if digest(src) != "1a55775f53449dac10a2bcbc312469fac40b96d53198c407081a831f81c98477":
        raise ValueError("Unexpected original")
    original = load_file(src)
    for mode in modes:
        dest = out / (mode + ".safetensors")
        if dest.exists():
            raise FileExistsError(dest)
        data = {}
        for key, x in original.items():
            if key == WORD:
                data[key], data[key + ".scale"] = pack_words(x, 4 if mode.startswith("w4") else 8)
            elif mode.endswith("fp16") and x.is_floating_point():
                data[key] = x.half()
            elif x.ndim == 2 and key.startswith(("encoder.", "pooler.")):
                scale = (x.abs().amax() / 127).clamp_min(1e-8)
                data[key] = (x / scale).round().clamp(-127, 127).to(t.int8)
                data[key + ".scale"] = scale
            else:
                data[key] = x
        save_file(data, dest, metadata={"format": "godai-e5-lab-v1", "mode": mode})
        print(mode, dest.stat().st_size, digest(dest), flush=True)


class Lookup(t.nn.Module):
    def __init__(self, q, scale, dtype):
        super().__init__()
        self.register_buffer("q", q)
        self.register_buffer("scale", scale)
        self.dtype = dtype

    def forward(self, ids):
        rows = self.q[ids]
        if rows.dtype == t.uint8:
            rows = t.stack((rows & 15, rows >> 4), dim=-1).to(t.int8).flatten(-2) - 8
        scale = self.scale[ids]
        return (rows.unflatten(-1, (scale.size(-1), -1)) * scale.unsqueeze(-1)).flatten(-2).to(self.dtype)


class Linear8(t.nn.Module):
    def __init__(self, q, scale, bias):
        super().__init__()
        weight = t._make_per_tensor_quantized_tensor(q, float(scale), 0)
        self.packed = t.ops.quantized.linear_prepack(weight, bias)

    def forward(self, x):
        return t.ops.quantized.linear_dynamic(x.contiguous(), self.packed)


def restore(root, model_path, mode):
    config = BertConfig.from_pretrained(str(root), local_files_only=True)
    with t.device("meta"):
        model = BertModel(config)
    data = load_file(model_path)
    positions = data.pop("embeddings.position_ids")
    model.embeddings.position_ids = positions
    model.embeddings.token_type_ids = t.zeros_like(positions)
    if mode != "fp32":
        dtype = t.float16 if mode.endswith("fp16") else t.float32
        model.embeddings.word_embeddings = Lookup(data[WORD], data[WORD + ".scale"], dtype)
        if not mode.endswith("fp16"):
            t.backends.quantized.engine = "qnnpack"
            for name, module in list(model.named_modules()):
                if isinstance(module, t.nn.Linear):
                    key = name + ".weight"
                    model.set_submodule(name, Linear8(data.pop(key), data.pop(key + ".scale"),
                                                      data.pop(name + ".bias")))
        # Keep buffers under their own names for strict state validation.
        data["embeddings.word_embeddings.q"] = data.pop(WORD)
        data["embeddings.word_embeddings.scale"] = data.pop(WORD + ".scale")
    model.load_state_dict(data, assign=True, strict=True)
    return model.eval()


@t.inference_mode()
def bench(root, out, mode):
    path = root / "model.safetensors" if mode == "fp32" else out / (mode + ".safetensors")
    t.set_num_threads(2)
    start = time.perf_counter()
    tok = Tokenizer.from_file(str(root / "tokenizer.json"))
    model = restore(root, path, mode)
    load_ms = 1000 * (time.perf_counter() - start)

    def embed(text):
        ids = t.tensor([tok.encode(text).ids])
        if ids.size(1) > 128:
            raise ValueError("unexpected fixture length")
        hidden = model(input_ids=ids, attention_mask=t.ones_like(ids)).last_hidden_state
        return t.nn.functional.normalize(hidden.float().mean(1), dim=1)[0]

    start = time.perf_counter()
    embed("query: warmup")
    first_ms = 1000 * (time.perf_counter() - start)
    rows = []
    for name in FIXTURES:
        for i, line in enumerate(Path(__file__).with_name(name).read_text().splitlines(), 1):
            expected, question, *facts = line.split("\t")
            matches = [j for j, text in enumerate(facts) if text.endswith(" " + expected + ".")]
            if expected != "~" and len(matches) != 1:
                raise ValueError((name, i))
            gold = -1 if expected == "~" else matches[0]
            rows.append((question, t.stack([embed("passage: " + fact) for fact in facts]), gold))
    latencies, cpu, results = [], [], []
    for lap in range(3):
        for question, vectors, gold in rows:
            before = time.process_time()
            start = time.perf_counter()
            scores = vectors @ embed("query: " + question)
            best = int(scores.argmax())
            latencies.append(1000 * (time.perf_counter() - start))
            cpu.append(1000 * (time.process_time() - before))
            if lap == 0:
                if not t.isfinite(scores).all():
                    raise ValueError("nonfinite similarity")
                results.append((gold, best, float(scores[best]), len(scores)))
    print(json.dumps(dict(mode=mode, size=path.stat().st_size, load_ms=load_ms, first_ms=first_ms,
                          peak_rss=resource.getrusage(resource.RUSAGE_SELF).ru_maxrss,
                          median_ms=statistics.median(latencies), cpu_ms=statistics.median(cpu),
                          p95_ms=sorted(latencies)[math.ceil(.95 * len(latencies))-1],
                          top1=sum(g == b for g, b, _, _ in results),
                          competitive=sum(g == b and n > 1 for g, b, _, n in results),
                          multi=sum(g >= 0 and n > 1 for g, _, _, n in results),
                          accepted=sum(g == b and s >= .85 for g, b, s, _ in results),
                          wrong=sum(g != b and s >= .85 for g, b, s, _ in results),
                          negative_pass=sum(g < 0 and s >= .85 for g, _, s, _ in results),
                          ranking=[b for _, b, _, _ in results],
                          scores=[round(s, 6) for _, _, s, _ in results])))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("root", type=Path)
    parser.add_argument("out", type=Path)
    parser.add_argument("mode", choices=("export", *MODES))
    args = parser.parse_args()
    t.set_num_threads(2)
    if args.mode == "export":
        export(args.root, args.out)
    else:
        bench(args.root, args.out, args.mode)
