#!/usr/bin/env bash
# Erlaubt dem bestehenden Functions-Key (Alias skydown-functions) zusätzlich den Personenpfad
# skydown-image-edit. Der Key selbst bleibt gleich und wird nie angezeigt; kein neues Firebase-Secret nötig.
#   ./scripts/allow-image-edit.sh
set -euo pipefail
cd "$(dirname "$0")/.."
set -a; . ./.env; set +a
URL="http://127.0.0.1:${LITELLM_PORT:-4000}"
MODELS='["skydown-chat","skydown-chat-groq","skydown-chat-cloudflare","skydown-image","skydown-image-edit","skydown-image-edit-freellm","skydown-image-cloudflare","skydown-image-pollinations"]'
LIST="$(curl -fsS "$URL/key/list?key_alias=skydown-functions&return_full_object=true" -H "Authorization: Bearer $LITELLM_MASTER_KEY")"
TOKENS="$(LIST="$LIST" python3 -c '
import json, os
data = json.loads(os.environ["LIST"])
keys = data.get("keys") or []
print("\n".join(k["token"] for k in keys if isinstance(k, dict) and k.get("key_alias") == "skydown-functions" and k.get("token")))')"
[ -n "$TOKENS" ] || { echo "Kein Key mit Alias skydown-functions gefunden." >&2; exit 1; }
count=0
while IFS= read -r token; do
  curl -fsS "$URL/key/update" -H "Authorization: Bearer $LITELLM_MASTER_KEY" -H "Content-Type: application/json" \
    -d "{\"key\":\"$token\",\"models\":$MODELS}" >/dev/null
  count=$((count+1))
done <<< "$TOKENS"
echo "Personenpfad skydown-image-edit für $count Functions-Key(s) freigeschaltet."
