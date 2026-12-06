#!/bin/bash
# Richtet den lokalen Godai-Bilddienst als LaunchAgent ein (startet mit der Anmeldung, nur Loopback-Port 8765).
#   ./local-image/install.sh            einrichten bzw. aktualisieren und starten
#   ./local-image/install.sh --remove   LaunchAgent entfernen (Modell und Laufzeit auf Yotta bleiben)
# Voraussetzung: ./scripts/install-runtime.sh hat local-image/ nach ~/.skydown/ai-gateway kopiert und
# GODAI_LOCAL_TOKEN steht in ~/.skydown/ai-gateway/.env.
set -euo pipefail
LABEL=com.skydown.godai-local
TARGET="$HOME/Library/LaunchAgents/$LABEL.plist"
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
if [ "${1:-}" = "--remove" ]; then rm -f "$TARGET"; echo "LaunchAgent $LABEL entfernt."; exit 0; fi
RUNTIME="$HOME/.skydown/ai-gateway"
[ -x "$RUNTIME/local-image/start.sh" ] || { echo "Erst ./scripts/install-runtime.sh ausführen." >&2; exit 1; }
grep -q '^GODAI_LOCAL_TOKEN=.\{32,\}' "$RUNTIME/.env" || { echo "GODAI_LOCAL_TOKEN fehlt in $RUNTIME/.env" >&2; exit 1; }
mkdir -p "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
sed "s#HOME_DIR#$HOME#g" "$(dirname "$0")/$LABEL.plist" > "$TARGET"
plutil -lint "$TARGET" >/dev/null
launchctl bootstrap "gui/$(id -u)" "$TARGET"
for _ in $(seq 1 20); do
  curl -fsS --max-time 2 http://127.0.0.1:8765/health >/dev/null 2>&1 && { echo "Godai lokal läuft (Port 8765)."; exit 0; }
  sleep 1
done
echo "Dienst antwortet noch nicht. Log: ~/Library/Logs/skydown-godai-local.log" >&2; exit 1
