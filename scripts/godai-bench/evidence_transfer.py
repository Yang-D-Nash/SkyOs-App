"""Generate synthetic transfer inputs after freezing the implementation. No service calls."""
import json
import random
import sys
from pathlib import Path

out = Path(sys.argv[1])
rng = random.Random(int(sys.argv[2]))
names = "Fina Boris Yuna Noel Sami Nori Dario Mila Riko Zola Arlo Vega Imani".split()
cities = "Pisa Dortmund Bremen Osaka Fulda Coburg Linz Porto Hamburg Madrid".split()
rows = []
host = []

def add(expected, question, *facts, model=False):
    rows.append("\t".join((expected, question, *facts)))
    if model:
        host.append(dict(group="free", question=question, expected=expected,
                         history=[[f, "OK"] for f in facts]))

for i, (q, verb) in enumerate([
    ("Wo arbeitet #?", "arbeitet in"), ("Where does # work?", "works in"),
    ("Où habite # ?", "habite à"), ("¿Dónde vive #?", "vive en"),
    ("Dove lavora #?", "lavora a"), ("Onde mora #?", "mora em"),
    ("Waar werkt #?", "werkt in"), ("Gdzie mieszka #?", "mieszka w"),
    ("# nerede yaşıyor?", "yaşıyor"), ("#はどこに住んでいますか？", "に住んでいます")
]):
    name, other = rng.sample(names, 2)
    a, b = rng.sample(cities, 2)
    def fact(n, place):
        if i == 9: return f"{n}は{place}{verb}。"
        if i == 8: return f"{n} {place}’da {verb}."
        return f"{n} {verb} {place}."
    if i == 8:
        a, b = rng.sample(["Osaka", "Ankara", "Antalya"], 2)
    add(a, q.replace("#", name), fact(name, a), fact(other, b), model=i in (2, 6, 9))

for i in range(8):
    a, b, c, d = rng.sample(names, 4)
    x, y = rng.sample(cities, 2)
    add(x, f"Wo arbeitet die Mentorin von {a}?", f"Die Mentorin von {a} ist {b}.",
        f"{b} arbeitet in {x}.", f"{a} arbeitet in {y}.", model=i == 0)
    add(x, f"Where does the editor of the author of {a} live?",
        f"The author of {a} is {b}.", f"The editor of {b} is {c}.",
        f"{c} lives in {x}.", f"{b} lives in {y}.", model=i == 0)
    add(y, "Und wo arbeitet sie?", f"{a} wohnt in {x}.", f"{a} arbeitet in {y}.", f"Wo wohnt {a}?")
    add("~", "Und wo arbeitet sie?", f"{a} arbeitet in {y}.", f"Wo wohnen {a} und {d}?")
    add("~", f"Wo wohnt {a} nicht?", f"{a} wohnt in {x}.")
    add("~", f"Where does {a} work?", f"{a}son works in {x}.")
    add("?", f"Where does the editor of {a} live?", f"The editor of {a} is {b}.",
        f"{a} lives in {y}.", model=i == 0)
    add("?", f"Wo wohnt die Mentorin von {a}?", f"Die Mentorin von {a} ist {b}.",
        f"{b} lebt in {x}.", f"{b} lebt in {y}.")
    add("?", f"Where does the editor of {a} live?", f"The editor of {a} is {a}.",
        f"{a} lives in {x}.")
    add(x, f"Wo wohnt {a}?", f"{a} vive en {y}.", f"Korrektur: {a} wohnt in {x}.",
        *[f"Was ist Thema {j}?" for j in range(rng.randint(10, 25))])

rng.shuffle(rows)
for name, data in [("transfer.tsv", "\n".join(rows)+"\n"), ("probe.json", json.dumps(host, ensure_ascii=False))]:
    with (out / name).open("x") as f:
        f.write(data)
