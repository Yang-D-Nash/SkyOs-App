"""Independent expected results, no app code. Write to a new file only."""
from itertools import product
from pathlib import Path
import random
import sys

rng = random.Random(int(sys.argv[1]))
cases = []
for en in (True, False):
    for _ in range(60):
        labels = rng.sample(["Atlas", "Nova", "Echo", "Luna", "Iris", "Delta"], 5)
        rules = [(rng.sample(range(5), rng.randint(1, 2)), rng.randrange(5)) for _ in range(5)]
        fact, target = rng.sample(range(5), 2)
        worlds = [w for w in product([False, True], repeat=5) if w[fact] and
                  all(w[b] or not all(w[a] for a in left) for left, b in rules)]
        proven = all(w[target] for w in worlds)
        lines = [labels[fact]]
        for left, b in rules:
            cond = (" and " if en else " und ").join(labels[a] for a in left)
            lines.append(f"If {cond}, then {labels[b]}" if en else f"Wenn {cond}, dann {labels[b]}")
        rng.shuffle(lines)
        question = ("Does it follow that " if en else "Folgt daraus, dass ") + labels[target] + "?"
        cases.append((("Yes," if en else "Ja,") if proven else ("Unproven" if en else "Nicht belegt"), ". ".join(lines + [question])))
    for _ in range(40):
        budget, days = rng.randint(20, 90), rng.randint(1, 8)
        opts = {name: (rng.randint(10, 95), rng.randint(1, 9)) for name in ("Amber", "Beryl", "Cobalt")}
        valid = {k:v for k,v in opts.items() if v[0] <= budget and v[1] <= days}
        if not valid:
            result = "None" if en else "Keine"
        else:
            best = [k for k,v in valid.items() if v == tuple(map(min, zip(*valid.values())))]
            result = best[0] if len(best) == 1 else ("Priority" if en else "Priorität")
        unit = "days" if en else "Tage"
        segments = [f"Budget: {budget} €, max. {days} {unit}"]
        segments.extend(f"{k}: {v[0]} €, {v[1]} {unit}" for k,v in opts.items())
        segments.append("Which option?" if en else "Welche Option?")
        if "--prose" in sys.argv:
            numbers = ("zero one two three four five six seven".split() if en
                       else "null einen zwei drei vier fünf sechs sieben".split())
            def duration(n):
                word = numbers[n] if n < len(numbers) else str(n)
                return word + (" day" if en else " Tag") + ("" if n == 1 else ("s" if en else "e"))
            phrases = [f"I have {budget} euros and {duration(days)}" if en
                       else f"Ich habe {budget} Euro und {duration(days)}"]
            for name, (cost, length) in opts.items():
                phrases.append(f"{name} costs {cost} euros and takes {duration(length)}" if en
                               else f"{name} kostet {cost} Euro und dauert {duration(length)}")
            phrases.append("Which option fits?" if en else "Welche Option passt?")
            cases.append((result, ". ".join(phrases)))
        else:
            cases.append((result, "; ".join(segments)))
rng.shuffle(cases)
with Path(sys.argv[2]).open("x", encoding="utf-8") as out:
    for expected, prompt in cases:
        print(expected, prompt, sep="\t", file=out)
