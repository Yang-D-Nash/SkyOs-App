#!/usr/bin/env bash
# Abnahme des Gateways mit einem Testnutzer. Räumt danach auf (Zähler des Testnutzers, Testschlüssel).
#   ./scripts/smoke-test.sh            alle Schritte
#   ./scripts/smoke-test.sh chat|image|edit|fallback|minute|daily|paid|bundle
# "edit" prüft den Personenpfad mit einem synthetischen Quadrat (kein echtes Foto) und legt das Ergebnis
# zur Sichtprüfung ab: Kam die Vorlage an, ist das rote Quadrat grün, Kreis und Hintergrund bleiben.
# "paid" erwartet eine vorübergehend eingetragene Modellgruppe "paid-test-model" (siehe README).
set -uo pipefail
cd "$(dirname "$0")/.."
set -a; . ./.env; set +a
URL="http://127.0.0.1:${LITELLM_PORT:-4000}"
TEST_USER="skydown-smoketest-$(date +%s)"
PASS=0; FAIL=0
export OUT="$(mktemp)"
ok()   { echo "  OK   $*"; PASS=$((PASS+1)); }
bad()  { echo "  FEHL $*"; FAIL=$((FAIL+1)); }

# Kurzlebiger Testschlüssel mit denselben Rechten wie der App-Schlüssel (Budget 0 $).
KEY="$(curl -fsS "$URL/key/generate" -H "Authorization: Bearer $LITELLM_MASTER_KEY" -H "Content-Type: application/json" \
  -d '{"key_alias":"skydown-smoketest","max_budget":0,"duration":"1h","models":["skydown-chat","skydown-chat-groq","skydown-chat-cloudflare","skydown-image","skydown-image-edit","skydown-image-edit-freellm","skydown-image-cloudflare","skydown-image-pollinations","paid-test-model"]}' \
  | python3 -c 'import json,sys;print(json.load(sys.stdin)["key"])')" || { echo "Testschlüssel konnte nicht erzeugt werden (läuft das Gateway?)"; exit 1; }
cleanup() {
  curl -fsS "$URL/key/delete" -H "Authorization: Bearer $LITELLM_MASTER_KEY" -H "Content-Type: application/json" \
    -d "{\"keys\":[\"$KEY\"]}" >/dev/null 2>&1 || true
  docker compose exec -T db psql -U litellm -d litellm -qc \
    "DELETE FROM skydown_usage_counter WHERE user_id LIKE 'skydown-smoketest-%';" >/dev/null 2>&1 || true
}
trap cleanup EXIT

chat() { # $1 user, $2 extra json
  curl -sS -o $OUT -w '%{http_code}' "$URL/v1/chat/completions" -H "Authorization: Bearer $KEY" \
    -H "Content-Type: application/json" \
    -d "{\"model\":\"skydown-chat\",\"user\":\"$1\",\"max_tokens\":20,\"messages\":[{\"role\":\"user\",\"content\":\"Sag nur: Hallo $RANDOM\"}]${2:-}}"
}
# Bei 400 legt LiteLLM den Guard-Code nur in den Meldungstext; dann dort nach skydown_code suchen.
code_of() { python3 -c 'import json,re;d=json.load(open(__import__("os").environ["OUT"]));e=d.get("error") or {};f=e.get("provider_specific_fields") or {};m=re.search(r"skydown_code.{0,6}?([a-z_]+)",str(e.get("message") or ""));print(f.get("skydown_code") or (m.group(1) if m else None) or e.get("type") or "-")' 2>/dev/null; }

t_chat() {
  echo "Chat (normal, gestreamt, ohne Login)"
  [ "$(chat "$TEST_USER")" = 200 ] && ok "Chat-Antwort" || bad "Chat: $(code_of)"
  s=$(curl -sS -N "$URL/v1/chat/completions" -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" \
    -d "{\"model\":\"skydown-chat\",\"user\":\"$TEST_USER\",\"stream\":true,\"max_tokens\":20,\"messages\":[{\"role\":\"user\",\"content\":\"Zähle bis drei\"}]}" | grep -c '^data:')
  [ "${s:-0}" -gt 1 ] && ok "Streaming ($s Frames)" || bad "Streaming"
  c=$(curl -sS -o $OUT -w '%{http_code}' "$URL/v1/chat/completions" -H "Authorization: Bearer $KEY" \
    -H "Content-Type: application/json" -d '{"model":"skydown-chat","max_tokens":5,"messages":[{"role":"user","content":"Hi"}]}')
  [ "$c" != 200 ] && ok "ohne Nutzer-ID abgelehnt ($c)" || bad "ohne Nutzer-ID durchgelassen"
}
t_image() {
  echo "Bild"
  c=$(curl -sS -o $OUT -w '%{http_code}' --max-time 200 "$URL/v1/images/generations" -H "Authorization: Bearer $KEY" \
    -H "Content-Type: application/json" -d "{\"model\":\"skydown-image\",\"user\":\"$TEST_USER-img\",\"prompt\":\"Ein roter Ballon am Himmel\",\"n\":1,\"response_format\":\"b64_json\"}")
  [ "$c" = 200 ] && python3 -c 'import json;d=json.load(open(__import__("os").environ["OUT"]));assert len(d["data"][0]["b64_json"])>1000' 2>/dev/null \
    && ok "Bild erzeugt" || bad "Bild: $c $(code_of)"
}
t_edit() {
  echo "Bildbearbeitung (skydown-image-edit, synthetisches Quadrat)"
  local src="$(mktemp).json" result="${TMPDIR:-/tmp}/skydown-edit-test-$(date +%H%M%S).png"
  # Weißes 256er-Bild, rotes Quadrat links oben, blauer Kreis rechts unten. Reines Python, kein Foto.
  python3 - "$src" <<'PYSRC'
import base64, json, struct, sys, zlib
w = h = 256
rows = []
for y in range(h):
    row = bytearray(b"\x00")
    for x in range(w):
        if 32 <= x < 112 and 32 <= y < 112: px = (220, 30, 30)
        elif (x - 180) ** 2 + (y - 180) ** 2 <= 40 ** 2: px = (30, 60, 220)
        else: px = (255, 255, 255)
        row += bytes(px)
    rows.append(bytes(row))
chunk = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) \
    + chunk(b"IDAT", zlib.compress(b"".join(rows), 9)) + chunk(b"IEND", b"")
json.dump({"image": "data:image/png;base64," + base64.b64encode(png).decode()}, open(sys.argv[1], "w"))
PYSRC
  body=$(python3 -c 'import json,sys;d=json.load(open(sys.argv[1]));d.update(model="skydown-image-edit",user=sys.argv[2],n=1,response_format="b64_json",prompt="Edit the input image. Turn only the red square green. Keep the blue circle, the white background and the size and position of both shapes.");print(json.dumps(d))' "$src" "$TEST_USER-edit")
  c=$(printf '%s' "$body" | curl -sS -o $OUT -w '%{http_code}' --max-time 200 "$URL/v1/images/generations" \
    -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" --data-binary @-)
  if [ "$c" = 200 ] && python3 -c 'import base64,json,os,sys;d=json.load(open(os.environ["OUT"]));open(sys.argv[1],"wb").write(base64.b64decode(d["data"][0]["b64_json"]))' "$result" 2>/dev/null; then
    ok "Bild bearbeitet. Sichtprüfung: $result (Quadrat grün, Kreis blau, Hintergrund weiß = Vorlage kam an)"
  else bad "Bildbearbeitung: $c $(code_of)"; fi
  c=$(curl -sS -o $OUT -w '%{http_code}' "$URL/v1/images/generations" -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" \
    -d "{\"model\":\"skydown-image-edit\",\"user\":\"$TEST_USER-edit\",\"prompt\":\"Ein Ballon\",\"n\":1}")
  [ "$c" = 400 ] && [ "$(code_of)" = image_required ] && ok "ohne Referenzbild abgelehnt" || bad "ohne Referenzbild: $c $(code_of)"
  c=$(python3 -c 'import json,sys;d=json.load(open(sys.argv[1]));d.update(model="skydown-image",user=sys.argv[2],prompt="x",n=1);print(json.dumps(d))' "$src" "$TEST_USER-edit" \
    | curl -sS -o $OUT -w '%{http_code}' "$URL/v1/images/generations" -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" --data-binary @-)
  [ "$c" = 400 ] && [ "$(code_of)" = image_edit_route_required ] && ok "Referenzbild an Text-zu-Bild abgelehnt" \
    || bad "Referenzbild an skydown-image: $c $(code_of)"
  rm -f "$src"
}
t_fallback() {
  # LiteLLM sperrt mock_testing_fallbacks in Produktion (gut so). Deshalb jede Notfall-Gruppe direkt prüfen.
  echo "Notfall-Anbieter einzeln"
  for g in skydown-chat-groq skydown-chat-cloudflare; do
    c=$(curl -sS -o $OUT -w '%{http_code}' --max-time 60 "$URL/v1/chat/completions" -H "Authorization: Bearer $KEY" \
      -H "Content-Type: application/json" \
      -d "{\"model\":\"$g\",\"user\":\"$TEST_USER-fb\",\"max_tokens\":20,\"messages\":[{\"role\":\"user\",\"content\":\"Sag Hallo\"}]}")
    [ "$c" = 200 ] && ok "$g antwortet" || bad "$g: $c $(code_of) (Key gesetzt?)"
  done
  c=$(curl -sS -o $OUT -w '%{http_code}' --max-time 120 "$URL/v1/images/generations" -H "Authorization: Bearer $KEY" \
    -H "Content-Type: application/json" \
    -d "{\"model\":\"skydown-image-pollinations\",\"user\":\"$TEST_USER-fbimg\",\"prompt\":\"Ein roter Ballon\",\"n\":1,\"response_format\":\"b64_json\"}")
  [ "$c" = 200 ] && ok "skydown-image-pollinations liefert Bild" || bad "Pollinations: $c $(code_of)"
  echo "  Echter Fallback: FreeLLMAPI-App beenden, '$0 chat image' ausführen, App wieder starten (siehe README)."
}
t_minute() {
  echo "Minutenlimit (5/min)"
  u="$TEST_USER-min"; last=""
  for i in 1 2 3 4 5 6; do last=$(chat "$u"); done
  [ "$last" = 429 ] && [ "$(code_of)" = minute_limit ] && ok "6. Anfrage: 429 minute_limit" || bad "Minutenlimit: $last $(code_of)"
}
t_daily() {
  echo "Tageslimit (30 Chat): Zähler des Testnutzers auf 30 setzen"
  u="$TEST_USER-day"; day=$(TZ=Europe/Berlin date +%F)
  docker compose exec -T db psql -U litellm -d litellm -qc \
    "INSERT INTO skydown_usage_counter VALUES ('$u','chat:$day',30, now() + interval '2 days') ON CONFLICT (user_id,bucket) DO UPDATE SET count=30;" >/dev/null
  c=$(chat "$u"); [ "$c" = 429 ] && [ "$(code_of)" = daily_chat_limit ] && ok "429 daily_chat_limit" || bad "Tageslimit: $c $(code_of)"
  python3 -c 'import json;print("  Meldung:", json.load(open(__import__("os").environ["OUT"]))["error"]["message"])' 2>/dev/null
}
t_paid() {
  echo "Bezahlmodell-Sperre (Modellgruppe paid-test-model)"
  c=$(curl -sS -o $OUT -w '%{http_code}' "$URL/v1/chat/completions" -H "Authorization: Bearer $KEY" \
    -H "Content-Type: application/json" -d "{\"model\":\"paid-test-model\",\"user\":\"$TEST_USER-paid\",\"max_tokens\":5,\"messages\":[{\"role\":\"user\",\"content\":\"Hi\"}]}")
  # Erwartet: 422 budget_exceeded (LiteLLM-Budget 0 $ am Key) oder 403 model_not_free (skydown_guard).
  case "$c:$(code_of)" in
    422:budget_exceeded|403:model_not_free) ok "gesperrt ($c $(code_of)), kein Anbieteraufruf" ;;
    *) bad "Bezahlmodell: $c $(code_of)" ;;
  esac
}
t_bundle() {
  echo "Key nicht im Frontend (iOS, Android, Website, Functions-Code)"
  # Only meaningful inside the repo checkout (not in the runtime copy on the internal disk).
  [ -d ../../functions ] || { echo "  übersprungen: kein Repo-Checkout neben dieser Kopie"; return; }
  cd ../..
  hits=$(for k in "$LITELLM_MASTER_KEY" "$KEY" ${APP_GATEWAY_KEY:+"$APP_GATEWAY_KEY"}; do
    grep -rlF --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=ai-gateway --exclude=.env -- "$k" \
      "Skydown App" androidApp shared site functions build 2>/dev/null; done | sort -u)
  [ -z "$hits" ] && ok "kein Gateway-Key in App-, Web- oder Functions-Dateien" || bad "Key gefunden in: $hits"
  grep -rqE "AI_GATEWAY|LITELLM" "Skydown App" androidApp site 2>/dev/null && bad "Gateway-Verweis im Frontend" || ok "kein Gateway-Verweis im Frontend"
  cd - >/dev/null
}

steps=${1:-"chat image fallback minute daily bundle"}
for s in $steps; do "t_$s"; done
echo "Ergebnis: $PASS OK, $FAIL Fehler (Testnutzer und Testschlüssel werden entfernt)"
[ "$FAIL" = 0 ]
