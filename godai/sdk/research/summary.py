"""Summarize complete synthetic engine runs, never partial successes."""
import csv
import statistics
import sys
from pathlib import Path


def summarize(directory, profile):
    with (directory / (profile + ".csv")).open(encoding="utf-8") as file:
        rows = list(csv.DictReader(file))
    if len(rows) != 18:
        raise ValueError(f"{profile}: expected 18 rows")
    for i, row in enumerate(rows):
        if (row["sdk"] not in ("0.7.0", "0.8.0", "0.9.0", "1.0.0-RC.1") or row["sdk"] != rows[0]["sdk"] or row["profile"] != profile or
                (int(row["round"]), int(row["case"])) != divmod(i, 6) or
                row["status"] != "0" or row["engine"] != "1" or row["exact"] not in ("0", "1") or
                int(row["elapsed_us"]) <= 0 or int(row["process_peak_rss_bytes"]) <= 0):
            raise ValueError(f"{profile}: inconsistent observation {i}")
    hits = [sum(int(r["exact"]) for r in rows[i:i+6]) for i in range(0, 18, 6)]
    elapsed = [int(r["elapsed_us"])/1000 for r in rows]
    peak = max(int(r["process_peak_rss_bytes"]) for r in rows) / 2**20
    stable = sum(len({r["exact"] for r in rows[i::6]}) == 1 for i in range(6))
    return [profile, *hits, stable, round(elapsed[0], 1),
            round(statistics.median(elapsed[6:]), 1), round(max(elapsed[6:]), 1), round(peak, 1)]


if __name__ == "__main__":
    data = [summarize(Path(sys.argv[1]), p) for p in ("chi", "ka", "ku")]
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(["profile", "hits_0", "hits_1", "hits_2", "stable_hit_flags",
                     "first_ms", "median_rounds_1_2_ms", "max_rounds_1_2_ms", "peak_MiB"])
    writer.writerows(data)
