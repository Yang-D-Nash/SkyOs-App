"""Summarize only complete, aligned synthetic runs. Exact match is not semantic accuracy."""
import csv
import sys
from pathlib import Path
from statistics import median

GROUPS = ["legacy", "language", "facts", "math", "logic", "missing", "present"]


def load(folder, version, model):
    with (folder / f"{version.replace('.', '')}-{model}.csv").open(encoding="utf-8") as file:
        rows = list(csv.DictReader(file))
    if len(rows) != 40:
        raise ValueError(f"{version}/{model}: incomplete run")
    for i, row in enumerate(rows):
        if (row["sdk"] != version or row["profile"] != model or int(row["id"]) != i or
                row["language"] != ("de" if i % 2 == 0 else "en") or row["group"] != GROUPS[i//6] or
                row["status"] != "0" or row["exact"] not in ("0", "1") or not row["source"] or
                not bytes.fromhex(row["preview_hex"]) or int(row["us"]) < 0 or int(row["peak_bytes"]) <= 0):
            raise ValueError(f"{version}/{model}: invalid row {i}")
    return rows


def summary(rows):
    def hits(subset):
        return sum(int(r["exact"]) for r in subset)
    engine = [int(r["us"]) for r in rows if r["source"] == "native/godai_answer"]
    return [rows[0]["sdk"], rows[0]["profile"], hits(rows), hits(rows[6:]), hits(rows[::2]), hits(rows[1::2]),
            *[hits(r for r in rows if r["group"] == g) for g in GROUPS],
            len(engine), round(sum(int(r["us"]) for r in rows)/1e6, 3),
            round(median(engine)/1000, 1), round(max(int(r["peak_bytes"]) for r in rows)/2**20, 1)]


if __name__ == "__main__":
    folder = Path(sys.argv[1])
    versions = ["0.7.0", "0.8.0"]
    if any(folder.glob("090-*.csv")):
        versions.append("0.9.0")
    if any(folder.glob("100-RC1-*.csv")):
        versions.append("1.0.0-RC.1")
    data = [summary(load(folder, version, model)) for model in ("chi", "ka", "ku")
            for version in versions]
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(["sdk","model","hits","new_hits","de","en",*GROUPS,"engine_calls",
                     "total_s","engine_median_ms","peak_MiB"])
    writer.writerows(data)
