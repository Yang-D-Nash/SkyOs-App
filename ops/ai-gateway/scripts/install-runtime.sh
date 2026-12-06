#!/usr/bin/env bash
# Kopiert das Gateway aus dem Repo auf die interne Platte und startet es dort.
# Grund: Das Repo liegt auf einer externen Platte. Läuft das Gateway direkt von dort, fällt die KI
# aus, sobald die Platte fehlt. Die Laufzeitkopie braucht die Platte nicht.
#
#   ./scripts/install-runtime.sh            # Dateien aktualisieren und Container neu starten
#   ./scripts/install-runtime.sh --no-start # nur Dateien kopieren
#
# Die Laufzeit-.env liegt nur in der Kopie und wird nie überschrieben. Beim ersten Lauf wird sie
# aus ops/ai-gateway/.env übernommen. Danach Schlüssel und Admin-IDs dort pflegen.
set -euo pipefail
SRC="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${SKYDOWN_GATEWAY_HOME:-$HOME/.skydown/ai-gateway}"
case "$DEST" in /Volumes/*) echo "Ziel liegt auf einer externen Platte: $DEST" >&2; exit 1;; esac

mkdir -p "$DEST"
rsync -a --delete --exclude '.env' --exclude '__pycache__' --exclude '.DS_Store' \
  "$SRC/docker-compose.yml" "$SRC/.env.example" "$SRC/README.md" "$SRC/gateway" "$SRC/scripts" "$SRC/local-image" "$DEST/"
if [ ! -f "$DEST/.env" ]; then
  [ -f "$SRC/.env" ] || { echo "Keine .env gefunden. Erst ./scripts/setup-env.sh im Repo ausführen." >&2; exit 1; }
  cp "$SRC/.env" "$DEST/.env"
  echo "Laufzeit-.env aus dem Repo übernommen."
fi
chmod 755 "$DEST"; chmod 600 "$DEST/.env"  # .env is never mounted into a container
echo "Gateway-Dateien liegen in $DEST"

[ "${1:-}" = "--no-start" ] && exit 0
cd "$DEST"
docker compose up -d --remove-orphans
echo "Gestartet aus $DEST (Compose-Projekt skydown-ai-gateway, Datenbank-Volume bleibt erhalten)."
