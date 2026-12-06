#!/bin/bash
# Startet den lokalen Godai-Bilddienst (wird vom LaunchAgent com.skydown.godai-local aufgerufen).
# Laufzeit und Modell liegen auf Yotta. Fehlt die Platte, beendet sich der Dienst; launchd versucht es später neu.
# Der Token kommt aus ~/.skydown/ai-gateway/.env (GODAI_LOCAL_TOKEN), dieselbe Datei wie für den LiteLLM-Container.
set -euo pipefail
YOTTA="${GODAI_YOTTA:-/Volumes/Yotta/Godai Lokal}"
ENV_FILE="${SKYDOWN_GATEWAY_HOME:-$HOME/.skydown/ai-gateway}/.env"
[ -d "$YOTTA/Modelle" ] || { echo "Yotta nicht verbunden: $YOTTA" >&2; exit 1; }
token="$(grep -E '^GODAI_LOCAL_TOKEN=' "$ENV_FILE" | head -1 | cut -d= -f2-)"
[ -n "$token" ] || { echo "GODAI_LOCAL_TOKEN fehlt in $ENV_FILE" >&2; exit 1; }
export GODAI_LOCAL_TOKEN="$token"
export GODAI_MODEL_DIR="$YOTTA/Modelle/FLUX.2 Klein 4B"
export HF_HOME="$YOTTA/Cache/HuggingFace" HF_HUB_OFFLINE=1 TOKENIZERS_PARALLELISM=false PYTHONDONTWRITEBYTECODE=1
exec "$YOTTA/Cache/Laufzeit/bin/python" "$(dirname "$0")/godai_flux_service.py"
