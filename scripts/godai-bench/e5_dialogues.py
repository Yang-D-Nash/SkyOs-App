"""Synthetic fixtures only. Compare distinct contexts and replay actual replies."""
from pathlib import Path
import subprocess
import json
import sys
import hashlib

host, models, lab, tier = sys.argv[1:5]
assert hashlib.sha256(Path(host).read_bytes()).hexdigest() == "f550737ec71474a699fd1e59f307e084bcd2931a4aa483de910aa6e2521b5314"
root = Path(lab)
items = json.loads((root / "on.json").read_text())
baseline = json.loads((root / "off.json").read_text())

def run(batch, name):
    path = root / (tier + name + ".json")
    with path.open("x") as f:
        json.dump(batch, f, ensure_ascii=False)
    result = []
    with subprocess.Popen([host, models, tier, str(path), "--full"], stdout=subprocess.PIPE, text=True) as proc:
        for line in proc.stdout:
            index, _, raw = line.strip().split(" ", 2)
            assert int(index) == len(result)
            text = json.loads(raw)
            assert text.strip()
            result.append(text)
            print(name, index, text[:180], flush=True)
        assert not proc.wait() and len(result) == len(batch)
    with path.with_suffix(".answers.json").open("x") as out:
        json.dump(result, out, ensure_ascii=False, indent=2)
    return result

# Only score free prompts. Atlas is answered by deterministic memory.
ids = [0, 2, 4, 6, 7]
diff = [i for i in ids if items[i]["history"] != baseline[i]["history"]]
if len(sys.argv) > 5:
    directory = root / tier
    directory.mkdir()
    subprocess.run([sys.argv[5], sys.argv[6], directory, root / (tier + "compare.answers.json")], check=True)
    batch = json.loads((directory / "replay.json").read_text())
    if tier != "2":
        for i, count in zip(ids, [3, 3, 4, 3, 3]):
            turns = items[i]["history"]
            block = ". ".join(t[0] for t in turns[-count:]) + "."
            batch.append(dict(items[i], history=turns[:-count] + [[block, "OK"]]))
    run(batch, "replay")
    sys.exit(0)
answers = run([items[i] for i in ids] + [baseline[i] for i in diff], "compare")
follow = []
for k, i in enumerate([0, 2]):
    # Model-level continuity probe: keep earlier evidence and actual generated reply.
    follow.append(dict(items[i+1], group="free",
                       history=items[i]["history"][-7:] + [[items[i]["question"], answers[k]]]))
run(follow, "follow")
