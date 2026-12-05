#!/usr/bin/env bash
# Erzeugt den virtuellen LiteLLM-Key für die Cloud Functions (nur skydown-Modelle, Budget 0 $).
# Ausgabe auf stdout: NUR der Key, damit er direkt in Firebase Secret Manager geleitet werden kann:
#   ./scripts/create-app-key.sh | (cd ../../functions && npx firebase functions:secrets:set AI_GATEWAY_API_KEY --data-file=-)
set -euo pipefail
cd "$(dirname "$0")/.."
set -a; . ./.env; set +a
URL="http://127.0.0.1:${LITELLM_PORT:-4000}"
body='{"key_alias":"skydown-functions","max_budget":0,
 "models":["skydown-chat","skydown-chat-groq","skydown-chat-cloudflare",
           "skydown-image","skydown-image-edit","skydown-image-cloudflare","skydown-image-pollinations"],
 "metadata":{"purpose":"Skydown Cloud Functions (serverseitig)"}}'
curl -fsS "$URL/key/generate" -H "Authorization: Bearer $LITELLM_MASTER_KEY" \
  -H "Content-Type: application/json" -d "$body" \
  | python3 -c 'import json,sys; print(json.load(sys.stdin)["key"])'
echo "Key erzeugt (Alias skydown-functions). Nur serverseitig verwenden." >&2
