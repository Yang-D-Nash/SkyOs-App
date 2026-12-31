"""Generate lab-only packed ARM64 weights and synthetic reference vectors."""
from pathlib import Path
import sys
import struct
import hashlib
from e5_mobile import FIXTURES, WORD, digest, restore, Tokenizer, load_file, t


def pack(src, out):
    if digest(src) != "4941a51fea1725b27509388e367bc0015a89ef385057ca9acea76f6ae05f8bbb":
        raise ValueError("unexpected W4FP16 model")
    weights = load_file(src)
    with out.open("xb") as file:
        file.write(b"GODAI-E5-W4H-v1\0")
        def emit(key, shape, dtype=t.float16):
            data = weights[key]
            if tuple(data.shape) != shape or data.dtype != dtype:
                raise ValueError(key)
            if key.startswith("encoder.") and data.ndim == 2:
                # Block eight output channels for a row-major NEON microkernel.
                data = data.view(-1, 8, shape[1]).transpose(1, 2).contiguous()
            file.write(data.numpy().tobytes())

        emit(WORD, (250037, 192), t.uint8)
        emit(WORD + ".scale", (250037, 12), t.float32)
        emit("embeddings.position_embeddings.weight", (512, 384))
        emit("embeddings.token_type_embeddings.weight", (2, 384))
        emit("embeddings.LayerNorm.weight", (384,))
        emit("embeddings.LayerNorm.bias", (384,))
        for i in range(12):
            def layer(name, width=384, output=384):
                prefix = f"encoder.layer.{i}.{name}"
                emit(prefix + ".weight", (output, width) if width else (output,))
                emit(prefix + ".bias", (output,))
            for op in ("query", "key", "value"):
                layer("attention.self." + op)
            layer("attention.output.dense")
            layer("attention.output.LayerNorm", 0)
            layer("intermediate.dense", 384, 1536)
            layer("output.dense", 1536)
            layer("output.LayerNorm", 0)
    print(out.stat().st_size, digest(out), flush=True)


@t.inference_mode()
def references(root, src, out):
    if digest(root / "tokenizer.json") != "0b44a9d7b51c3c62626640cda0e2c2f70fdacdc25bbbd68038369d14ebdf4c39":
        raise ValueError("unexpected tokenizer")
    if hashlib.sha1(b"blob 655\0" + (root / "config.json").read_bytes()).hexdigest() != "60a2a84020f1d74cc53ea9e8c4e91cf4af6c2b68":
        raise ValueError("unexpected config")
    model = restore(root, src, "w4fp16")
    tok = Tokenizer.from_file(str(root / "tokenizer.json"))
    with out.open("xb") as file:
        for name in FIXTURES:
            for line in Path(__file__).with_name(name).read_text().splitlines():
                expected, question, *facts = line.split("\t")
                gold = -1 if expected == "~" else next(i for i, f in enumerate(facts) if f.endswith(" " + expected + "."))
                file.write(struct.pack("<ii", len(facts), gold))
                for text in ["query: " + question] + ["passage: " + fact for fact in facts]:
                    ids = t.tensor([tok.encode(text).ids])
                    assert ids.shape[1] <= 128 and ids[0, 0] == 0 and ids[0, -1] == 2
                    h = model(input_ids=ids, attention_mask=t.ones_like(ids)).last_hidden_state
                    vec = t.nn.functional.normalize(h.float().mean(1), dim=1)
                    file.write(struct.pack("<i", ids.shape[1]))
                    file.write(ids.int().numpy().tobytes())
                    file.write(vec.numpy().tobytes())
    print(digest(out))


if __name__ == "__main__":
    root, src, out = map(Path, sys.argv[1:])
    t.set_num_threads(2)
    pack(src, out / "e5.bin")
    references(root, src, out / "reference.bin")
