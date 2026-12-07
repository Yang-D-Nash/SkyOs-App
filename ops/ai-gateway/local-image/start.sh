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
# Gesichtserkennung (Apple Vision) für den Referenz-Ausschnitt; neu übersetzt, wenn die Quelle neuer ist. Ohne Xcode-
# Werkzeuge läuft der Dienst trotzdem, nur ohne Ausschnitt.
# Im Benutzer-Cache statt auf Yotta: Der Linker darf aus dem LaunchAgent nicht auf das externe Volume schreiben.
face_box="$HOME/Library/Caches/skydown-godai/face_box"
mkdir -p "$(dirname "$face_box")"
if [ ! -x "$face_box" ] || [ "$(dirname "$0")/face_box.swift" -nt "$face_box" ]; then
  /usr/bin/swiftc -O "$(dirname "$0")/face_box.swift" -o "$face_box" 2>&1 || rm -f "$face_box"
fi
[ -x "$face_box" ] && export GODAI_FACE_BOX="$face_box"
export GODAI_MODEL_DIR="$YOTTA/Modelle/FLUX.2 Klein 4B"
export HF_HOME="$YOTTA/Cache/HuggingFace" HF_HUB_OFFLINE=1 TOKENIZERS_PARALLELISM=false PYTHONDONTWRITEBYTECODE=1
exec "$YOTTA/Cache/Laufzeit/bin/python" "$(dirname "$0")/godai_flux_service.py"
