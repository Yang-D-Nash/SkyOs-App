#!/usr/bin/env bash
# Listet jedes im Gateway eingetragene Modell mit Preisen und Urteil "0 $" / "NICHT kostenlos".
set -euo pipefail
cd "$(dirname "$0")/.."
set -a; . ./.env; set +a
INFO="$(curl -fsS "http://127.0.0.1:${LITELLM_PORT:-4000}/model/info" -H "Authorization: Bearer $LITELLM_MASTER_KEY")"
MODEL_INFO="$INFO" python3 - <<'PY'
import json, os, sys
rows = json.loads(os.environ["MODEL_INFO"]).get("data", [])
keys = ("input_cost_per_token", "output_cost_per_token", "input_cost_per_image", "output_cost_per_image")
bad = 0
print("%-28s %-42s %-44s %s" % ("Alias", "Anbieter-Modell", "Preise", "Urteil"))
for r in rows:
    info = r.get("model_info") or {}
    model = (r.get("litellm_params") or {}).get("model", "?")
    prices = {k: info.get(k) for k in keys if info.get(k) is not None}
    free = (info.get("input_cost_per_token") == 0 and info.get("output_cost_per_token") == 0
            and all(v == 0 for v in prices.values()))
    bad += 0 if free else 1
    print("%-28s %-42s %-44s %s" % (r.get("model_name", "?"), model, json.dumps(prices),
                                     "0 $" if free else "NICHT kostenlos"))
print("Ergebnis:", "alle Modelle 0 $" if not bad else "%d Modell(e) NICHT kostenlos" % bad)
sys.exit(1 if bad else 0)
PY
