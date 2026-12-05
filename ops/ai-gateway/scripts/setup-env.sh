#!/usr/bin/env bash
# Legt ops/ai-gateway/.env an (falls fehlend) und füllt leere Pflicht-Secrets mit Zufallswerten.
# Gibt keine Secrets aus. Vorhandene Werte bleiben unverändert (Salt-Key nie rotieren!).
set -euo pipefail
cd "$(dirname "$0")/.."
[ -f .env ] || { cp .env.example .env; echo "ops/ai-gateway/.env aus Vorlage angelegt."; }
chmod 600 .env
fill() {
  local name="$1" value="$2"
  if grep -qE "^${name}=$" .env; then
    local tmp; tmp="$(mktemp)"
    awk -v n="$name" -v v="$value" 'BEGIN{FS=OFS="="} $1==n && $2=="" {print n"="v; next} {print}' .env > "$tmp"
    cat "$tmp" > .env && rm -f "$tmp"
    echo "${name}: zufällig erzeugt."
  else
    echo "${name}: schon gesetzt, unverändert."
  fi
}
fill LITELLM_MASTER_KEY "sk-$(openssl rand -hex 32)"
fill LITELLM_SALT_KEY "sk-$(openssl rand -hex 32)"
fill POSTGRES_PASSWORD "$(openssl rand -hex 24)"
missing=$(grep -E '^(FREELLMAPI_API_KEY|GROQ_API_KEY|CLOUDFLARE_API_KEY|CLOUDFLARE_ACCOUNT_ID|SKYDOWN_ADMIN_USER_IDS)=$' .env | cut -d= -f1 | tr '\n' ' ' || true)
[ -z "$missing" ] || echo "Noch leer (bitte selbst eintragen): $missing"
