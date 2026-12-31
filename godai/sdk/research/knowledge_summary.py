"""Exact-text scoring for the normal route, evidence/status checks for strict queries."""
import csv
from pathlib import Path
import sys


def report(path, version, profile):
    with path.open(encoding="utf-8") as file:
        rows = list(csv.DictReader(file))
    if len(rows) != 18:
        raise ValueError(f"{path}: incomplete")
    strict = profile == "strict"
    for i, row in enumerate(rows):
        if (row["id"] != str(i) or row["group"] != ["prior", "new", "missing"][i//6]
                or row["lang"] != ("de" if i % 2 == 0 else "en")
                or row["match"] not in ("0","1") or row["status"] != ("10" if strict and i >= 12 else "0")
                or (strict and row["source"] == "native/godai_answer")
                or (row["source"] == "native/godai_answer" and row["revision"] != version)):
            raise ValueError(f"{path}: inconsistent row {i}")
    hits = [sum(int(r["match"]) for r in rows[i:i+6]) for i in [0,6,12]]
    return [version, profile, *hits, sum(r["source"] == "native/godai_answer" for r in rows)]


if __name__ == "__main__":
    folder = Path(sys.argv[1])
    current = "1.0.0-RC.1" if any(folder.glob("100-RC1-*.csv")) else "0.9.0"
    result = [report(folder / f"{v.replace('.', '')}-{m}.csv", v, m)
              for v in ("0.8.0",current) for m in ("chi","ka","ku")]
    result.append(report(folder / "facts.csv", current, "strict"))
    out = csv.writer(sys.stdout, lineterminator="\n")
    out.writerow(["sdk","route","prior_exact","new_exact","missing_expected","engine_calls"])
    out.writerows(result)
