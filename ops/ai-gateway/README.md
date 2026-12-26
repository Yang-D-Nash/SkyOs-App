# SKYDOWN · KI-Gateway (LiteLLM)

Dieses Runbook dokumentiert die vorbereitete Gateway-Konfiguration. Der hier beschriebene
Gratisbetrieb ist ein Konfigurationsziel für Modellanbieter, **kein Nachweis von 0 € Gesamtkosten**
und kein Firebase-Kostendeckel. Aktive Provider, Limits, Fallbacks und Abrechnung vor einer
Produktivänderung separat prüfen. Diese Anleitung belegt weder die öffentliche Verfügbarkeit
noch freigegebene Persona-Funktionen; für den App-Kandidaten gilt die
[Godai-Abnahme](../../docs/release/godai-parity-acceptance.md).

```
App ─► Cloud Functions ─► LiteLLM (Login-Pflicht, Limits pro Nutzer, Cache, optionaler Fallback)
                              ├─ 1. FreeLLMAPI (Mac, Port 31415)  [Personenbilder: zuerst lokales FLUX, Port 8765]
                              └─ 2. Notfall: Groq (Free) → Cloudflare Workers AI (Free)   [Chat]
                                            Cloudflare FLUX (Free) → Pollinations (anonym) [Bild]
```

Der LiteLLM-Key liegt nur in Secret Manager (`AI_GATEWAY_API_KEY`) und in `~/.skydown/ai-gateway/.env`. Die App
selbst kennt ihn nie. Jede Anfrage trägt die Firebase-UID im Feld `user`.

## Dateien

| Datei | Zweck |
|---|---|
| `docker-compose.yml` | LiteLLM + Postgres, `restart: unless-stopped`, Port nur auf `127.0.0.1` |
| `.env` (git-ignoriert) | **alle** Secrets und Admin-IDs. Vorlage: `.env.example` |
| `gateway/config.yaml` | Modelle, Fallbacks, Timeouts, Cache, Budget |
| `gateway/limits.yaml` | **Limits pro Nutzer** (zentral, ohne Neustart änderbar) |
| `gateway/skydown_guard.py` | Türsteher: Login-Pflicht, Tages- und Minutenlimits, Admin-Ausnahme, 0-$-Sperre, Verlauf kürzen |
| `gateway/skydown_images.py` | Gratis-Bildanbieter, die LiteLLM nicht kennt (Cloudflare FLUX, Pollinations) |
| `scripts/setup-env.sh` | legt `.env` an und erzeugt Master-Key, Salt-Key und DB-Passwort zufällig |
| `scripts/create-app-key.sh` | erzeugt den virtuellen Key für die Functions |
| `scripts/check-zero-cost.sh` | listet jedes Modell mit dem Urteil „0 $“ |
| `scripts/smoke-test.sh` | Abnahme mit Testnutzer, räumt danach auf |
| `scripts/install-runtime.sh` | kopiert das Gateway auf die interne Platte (`~/.skydown/ai-gateway`) und startet es dort |

## Einmalige Einrichtung

1. **Docker-Laufzeit** (kostenlos, Open Source):
   ```bash
   brew install colima docker docker-compose
   ```
   ```bash
   mkdir -p ~/.docker && echo '{"cliPluginsExtraDirs": ["/opt/homebrew/lib/docker/cli-plugins"]}' > ~/.docker/config.json
   ```
   ```bash
   colima start --cpu 2 --memory 2
   ```
   Das Repo liegt auf einer externen Platte. Das Gateway läuft deshalb **nicht aus dem Repo**, sondern aus einer
   Kopie auf der internen Platte: `~/.skydown/ai-gateway` (siehe „Laufzeitkopie“ unten). Diesen Ordner einmalig
   schreibgeschützt für Colima freigeben (wird in `~/.colima/default/colima.yaml` gespeichert):
   ```bash
   colima stop && colima start --cpu 2 --memory 2 --mount "$HOME/.skydown/ai-gateway"
   ```
   Damit Colima nach einem Neustart des Macs mitstartet: `colima stop && brew services start colima`.
   Ohne Freigabe startet LiteLLM mit „Config file not found: /app/gateway/config.yaml“. Keinen Ordner unter
   `/Volumes/…` freigeben: Fehlt die Platte, startet sonst Colima nicht.
2. **Secrets anlegen:**
   ```bash
   cd ops/ai-gateway && ./scripts/setup-env.sh
   ```
   Danach in `ops/ai-gateway/.env` selbst eintragen (beim ersten `install-runtime.sh` wird sie in die
   Laufzeitkopie übernommen; danach gilt nur noch `~/.skydown/ai-gateway/.env`):
   - `FREELLMAPI_API_KEY`: der Zugangs-Token aus der FreeLLMAPI-App (derselbe Wert wie das Firebase-Secret
     `FREELLMAPI_API_KEY`).
   - `GROQ_API_KEY`: kostenloses Konto ohne Kreditkarte, Key unter https://console.groq.com/keys anlegen.
     Nicht auf den „Developer“-Plan upgraden.
   - `CLOUDFLARE_API_KEY` und `CLOUDFLARE_ACCOUNT_ID`: https://dash.cloudflare.com/profile/api-tokens →
     Vorlage „Workers AI“. Account-ID steht im Dashboard rechts. Konto bleibt auf **Workers Free**: über
     10.000 Neurons pro Tag gibt es dann Fehler, keine Rechnung.
   - `SKYDOWN_ADMIN_USER_IDS`: deine Firebase-UID(s), kommagetrennt. Für diese IDs gelten keine Limits.
   - `GEMINI_API_KEY` leer lassen (siehe „Google AI Studio“ unten).
3. **Auf die interne Platte kopieren und starten:**
   ```bash
   ./scripts/install-runtime.sh
   ```
   ```bash
   ~/.skydown/ai-gateway/scripts/check-zero-cost.sh
   ```
4. **Öffentlich erreichbar machen** (HTTPS über Tailscale Funnel, Port 10000; 8443 belegt schon FreeLLMAPI):
   ```bash
   tailscale funnel --bg --https=10000 --set-path /v1 http://127.0.0.1:4000/v1
   ```
   Nur `/v1` ist öffentlich; Admin-UI (`/ui`) und Key-Verwaltung bleiben lokal. Kontrolle: `tailscale funnel status`. Die Adresse lautet `https://<dein-mac>.<tailnet>.ts.net:10000`.
5. **Functions umstellen** (du deployst selbst):
   ```bash
   ./scripts/create-app-key.sh | (cd ../../functions && npx firebase functions:secrets:set AI_GATEWAY_API_KEY --data-file=-)
   ```
   In `functions/.env` eintragen: `AI_GATEWAY_BASE_URL=https://<dein-mac>.<tailnet>.ts.net:10000/v1`.
   Danach `generateAiText`, `generateAiVisual`, `songwritingCoWriter` und `skydownAgent` deployen (auch nach jeder Änderung des Secrets, weil Functions den Secret-Stand beim Deploy übernehmen).
   **Wichtig:** Die vier Functions binden das Secret `AI_GATEWAY_API_KEY` immer, weil die Firebase-CLI den Code vor
   `functions/.env` analysiert. Das Secret muss deshalb vor dem ersten Deploy existieren (seit 05.12.2026 der Fall).
   Zur Laufzeit entscheidet nur `AI_GATEWAY_BASE_URL`.
   **Zurück auf FreeLLMAPI direkt:** `AI_GATEWAY_BASE_URL=` leeren und neu deployen.

## Laufzeitkopie (unabhängig von der externen Platte)

| Was | Wo |
|---|---|
| Quelle (versioniert) | `ops/ai-gateway/` im Repo auf der externen Platte |
| Was wirklich läuft | `~/.skydown/ai-gateway/` auf der internen Platte |
| Secrets, Admin-IDs | nur `~/.skydown/ai-gateway/.env` (wird von `install-runtime.sh` nie überschrieben) |

- Änderungen an `config.yaml`, `limits.yaml`, den Hooks oder `docker-compose.yml` im Repo machen, dann
  `ops/ai-gateway/scripts/install-runtime.sh`. Das Script kopiert alles außer `.env` und startet neu.
- Ist die Platte gerade nicht angesteckt, läuft das Gateway trotzdem weiter. Eilige Änderungen dann direkt in
  `~/.skydown/ai-gateway/` machen und später ins Repo übernehmen.
- Das Compose-Projekt heißt fest `skydown-ai-gateway`. Das Datenbank-Volume bleibt beim Umzug erhalten.

## Start, Stopp, Logs

Alle Befehle im Ordner `~/.skydown/ai-gateway`:

| Aktion | Befehl |
|---|---|
| Starten | `docker compose up -d` |
| Status | `docker compose ps` (beide Container „healthy“) |
| Logs live | `docker compose logs -f litellm` |
| Stoppen | `docker compose stop` |
| Neustart (nach Änderung an `config.yaml` oder `.env`) | `docker compose up -d --force-recreate litellm` |
| Update auf neue LiteLLM-Version | Tag in `docker-compose.yml` ändern (nur stabile Releases), dann `docker compose pull && docker compose up -d` |

Daten (Schlüssel, Nutzung, Zähler) liegen im Docker-Volume `litellm_pg` und überleben Neustarts.
`docker compose down -v` würde sie löschen: nicht verwenden.

## Wo ändere ich was?

- **Limits** (30 Chats, 5 Bilder pro Tag, 5 pro Minute, Verlaufslänge, `max_tokens`): `gateway/limits.yaml` im
  Repo, dann `./scripts/install-runtime.sh`. Greift nach spätestens 5 Sekunden.
- **Admin-IDs ohne Limits:** `SKYDOWN_ADMIN_USER_IDS` in `~/.skydown/ai-gateway/.env`, dann
  `docker compose up -d --force-recreate litellm` in diesem Ordner.
- **Crew ohne Limits (in der App):** In der Kontoverwaltung der App die Person auf Rolle **Admin** und
  Kontingentmodell **Internal Team** stellen. Die Functions markieren Anfragen von Owner und Crew dann
  serverseitig (`metadata.skydown_unlimited`), und das Gateway zählt sie nicht. Zurück: anderes
  Kontingentmodell wählen. Ein Neustart des Gateways ist nicht nötig.
- **Modelle und Fallback-Reihenfolge:** `gateway/config.yaml` (`model_list`, `router_settings.fallbacks`), dann
  Neustart. Jedes Modell braucht `input_cost_per_token: 0` und `output_cost_per_token: 0`. Fehlt das, lehnt
  der Türsteher es ab. Danach immer `./scripts/check-zero-cost.sh` ausführen.
- **Timeouts:** pro Modell `timeout` (Chat 30 s, Bild 90 s). Retries: `router_settings.num_retries` (2) und
  `retry_policy`. Bei Timeout und 429 geht es sofort zum nächsten Anbieter, weil FreeLLMAPI intern schon rotiert.

## Warum diese Limit-Lösung?

- Die Nutzer-ID kommt über das LiteLLM-Standardfeld `user` (End-User-Tracking). Virtuelle Keys pro Nutzer
  hätten bedeutet, für jeden App-Nutzer einen Key anzulegen, zu speichern und zu rotieren. Ein serverseitiger
  Key plus `user` ist einfacher und sicherer.
- LiteLLM begrenzt Endnutzer nur in **Dollar** (`max_budget`) oder per rpm/tpm. Bei Gratis-Modellen kostet
  jeder Aufruf 0 $: Ein Dollar-Budget zählt nie hoch, und „Anfragen pro Tag“ gibt es in LiteLLM nicht. Deshalb
  zählt der Hook `skydown_guard.py` Tag und Minute atomar in Postgres (Tabelle `skydown_usage_counter`).
- Nicht eingeloggt: ohne `user` lehnt das Gateway ab (`enforce_user_param` und Hook). Die Functions verlangen
  ohnehin Firebase-Login.
- Fehlschläge (alle Anbieter down) zählen nicht gegen das Tageslimit (`refund_failed_requests`).

## Die 0-$-Sperre

1. **Harte Sperre (Hook):** Vor jeder Anfrage prüft `skydown_guard.py` die angefragte Modellgruppe **und alle
   ihre Fallbacks**. Vor jedem einzelnen Anbieterversuch prüft er zusätzlich das gewählte Deployment. Ohne
   ausdrückliche 0-$-Preise kommt `403 model_not_free`, und kein Anbieter wird aufgerufen.
2. **App-Key mit `max_budget: 0`:** Modelle mit ausdrücklich 0 $ laufen. Alle anderen fallen unter das Budget.
3. **Globales Budget:** `litellm_settings.max_budget` steht auf `0.000001` statt `0`. **`0` schaltet die Prüfung
   in LiteLLM ab** (Quellcode v1.112.2, `proxy_server.py`: Prüfung nur bei `max_budget > 0`).
4. **Auf Anbieterseite:** Bei keinem Anbieter ist eine Zahlungsart hinterlegt (Groq Free, Workers Free,
   Pollinations anonym, FreeLLMAPI nur mit Gratis-Keys). Ohne Zahlungsart gibt es dort über dem Limit Fehler,
   keine Rechnung.

## Nutzung pro Nutzer ansehen

- **LiteLLM-UI:** http://127.0.0.1:4000/ui. Anmeldung: Benutzer `admin`, Passwort = `LITELLM_MASTER_KEY` aus
  `.env`. Unter **Usage → Customer Usage** bzw. **Customers** stehen die Anfragen je Firebase-UID. Unter
  **Logs** lässt sich nach „End User“ filtern.
- **Zählerstand heute** (Tageslimits):
  ```bash
  docker compose exec db psql -U litellm -d litellm -c "SELECT user_id, bucket, count FROM skydown_usage_counter WHERE bucket NOT LIKE 'minute:%' ORDER BY count DESC LIMIT 50;"
  ```
- **Einem Nutzer das Tageslimit zurücksetzen:**
  ```bash
  docker compose exec db psql -U litellm -d litellm -c "DELETE FROM skydown_usage_counter WHERE user_id = '<UID>';"
  ```

## Tests

```bash
./scripts/smoke-test.sh
```
Geprüft werden Chat (auch Streaming, ohne Login abgelehnt), Bild, Fallback, Minuten- und Tageslimit und ob ein
Key im Frontend steht. Testnutzer und Testschlüssel werden danach entfernt.

- **Fallback:** `./scripts/smoke-test.sh fallback` prüft jeden Notfall-Anbieter einzeln (der Testmodus `mock_testing_fallbacks` ist in LiteLLM für Produktion gesperrt und bleibt es). **Echter Fallback-Test:** FreeLLMAPI-App beenden, `./scripts/smoke-test.sh chat image` ausführen, App wieder starten.
- **Bezahlmodell-Test:** Vorübergehend in `gateway/config.yaml` eintragen:
  ```yaml
  - model_name: paid-test-model
    litellm_params: {model: openai/gpt-4o-mini, api_key: "nicht-noetig"}
  ```
  Dann Neustart, `./scripts/smoke-test.sh paid` (erwartet `403 model_not_free`), Block wieder löschen und neu
  starten. Es entsteht kein Anbieteraufruf.

## Bildbearbeitung mit Personen (`skydown-image-edit`)

Für die Personen-Auswahl der Bild-KI schickt `generateAiVisual` das freigegebene Referenzbild plus Szene an den Alias
`skydown-image-edit`. FreeLLMAPI leitet Anfragen mit `image` nur an Anbieter, die ein Ausgangsbild annehmen. Der Alias hat
keine Fallbacks; `skydown_guard.py` lehnt ein Bild auf anderen Modellen (`image_edit_route_required`), einen Aufruf ohne
Bild (`image_required`) und jede Ersatzgruppe ohne Quellbild-Support (`edit_fallback_forbidden`) ab. So fällt eine Personen-Anfrage nie auf
Text-zu-Bild zurück.

```bash
./scripts/install-runtime.sh                       # Laufzeitkopie aktualisieren
~/.skydown/ai-gateway/scripts/allow-image-edit.sh  # Alias am App-Key der Functions ergänzen (Key wird nicht angezeigt)
./scripts/smoke-test.sh edit                       # Testquadrat bearbeiten, Ergebnis-PNG ansehen
```
`smoke-test.sh edit` speichert das Ergebnis unter `$TMPDIR/skydown-edit-test-*.png`. Nur wenn rotes Quadrat und blauer
Kreis darin wiederzuerkennen sind, ist das Ausgangsbild tatsächlich angekommen.

### Lokales FLUX auf dem Mac (`local-image/`)

`skydown-image-edit` läuft zuerst über den lokalen Dienst `godai-flux-local`
(FLUX.2 Klein 4B über mflux, Modell und Python-Laufzeit auf Yotta unter `/Volumes/Yotta/Godai Lokal`),
als Ersatz über `skydown-image-edit-freellm` (FreeLLMAPI, nur Anbieter mit Quellbild). Lokal gibt es kein Tageslimit eines Anbieters, und die Referenzfotos verlassen den Mac nicht. Ist der
Dienst aus, belegt oder Yotta nicht verbunden, nimmt LiteLLM in derselben Anfrage FreeLLMAPI.

- Bindet nur an `127.0.0.1:8765`; der Container erreicht ihn über `host.docker.internal`. Bearer-Token
  `GODAI_LOCAL_TOKEN` steht nur in `~/.skydown/ai-gateway/.env`.
- Lädt das Modell pro Auftrag frisch (~4 s) und entlädt es danach sofort; gemessen ~44 s pro Bild in 512 × 512. Ein
  dauerhaft geladenes Modell wurde auf dem 16-GB-Mac ausgelagert und brauchte ~100 s. LiteLLM wartet höchstens 55 s auf den lokalen Dienst (Budget der Function: 100 s);
  bei voll ausgelastetem Mac (viel Swap) übernimmt deshalb häufiger FreeLLMAPI. Ein Auftrag zur Zeit; ein zweiter bekommt sofort 503 und geht an FreeLLMAPI.
- Prompts, Referenzen und Ergebnisse werden nicht gespeichert oder geloggt. Log: `~/Library/Logs/skydown-godai-local.log`.

```bash
openssl rand -hex 32                      # einmalig als GODAI_LOCAL_TOKEN in ~/.skydown/ai-gateway/.env eintragen
./scripts/install-runtime.sh              # kopiert local-image/ mit und startet LiteLLM neu
./local-image/install.sh                  # LaunchAgent com.skydown.godai-local einrichten und starten
./local-image/install.sh --remove         # LaunchAgent entfernen (Modell auf Yotta bleibt)
```
Beim ersten Start fragt macOS, ob der Dienst auf das Wechsellaufwerk Yotta zugreifen darf. Ohne Freigabe startet er
nicht; Personenbilder laufen dann weiter über FreeLLMAPI.

## Google AI Studio (deaktiviert)

Der Gemini-Notfallweg steht auskommentiert in `config.yaml`. Grund: Laut den Gemini API Additional Terms
darf die Gratisstufe keine Nutzer in EWR, UK oder der Schweiz bedienen. Außerdem gilt deine Entscheidung vom
03.12.2026 (siehe `functions/index.js`). Nur mit ausdrücklicher Freigabe wieder aktivieren.

## Umzug auf einen eigenen Server

Ziel: Das Gateway läuft auch, wenn der Mac zu ist. FreeLLMAPI kann vorerst auf dem Mac bleiben und ist per
Tailscale erreichbar.

1. **Server wählen.**
   - Kostenlos: Oracle Cloud „Always Free“ (Ampere A1). Für die Anmeldung braucht es eine Karte zur
     Verifizierung, berechnet wird nur nach einem Upgrade.
   - Sehr günstig: ein kleiner VPS mit 2 GB RAM, z. B. Hetzner CX22, ca. 4–5 € im Monat (aktuellen Preis prüfen).
   - LiteLLM mit Postgres braucht etwa 1–2 GB RAM.
2. **Grundsetup:** Ubuntu LTS, SSH-Key-Login, Firewall nur SSH (`ufw allow OpenSSH && ufw enable`), Docker nach
   der offiziellen Anleitung (docs.docker.com/engine/install/ubuntu), Tailscale (`curl -fsSL
   https://tailscale.com/install.sh | sh && tailscale up`).
3. **Dateien kopieren:** `rsync -a ops/ai-gateway/ server:/opt/ai-gateway/`. Die `.env` getrennt und sicher
   kopieren (`scp`), danach auf dem Server `chmod 600 .env`.
4. **FreeLLMAPI-Adresse anpassen:** In der Server-`.env` `FREELLMAPI_BASE_URL=https://<dein-mac>.<tailnet>.ts.net/v1`
   setzen (tailnet-intern, nicht öffentlich). Auf dem Server `extra_hosts` stehen lassen, es schadet nicht.
5. **Daten mitnehmen** (Keys, Nutzung, Zähler):
   - Mac: `docker compose exec db pg_dump -U litellm litellm > litellm.sql`
   - Server: nach `docker compose up -d db` einspielen mit `docker compose exec -T db psql -U litellm litellm < litellm.sql`.
   - Gleichen `LITELLM_SALT_KEY` verwenden!
6. **Starten:** `docker compose up -d`, dann `./scripts/check-zero-cost.sh` und `./scripts/smoke-test.sh`.
7. **Öffentlich machen:** auf dem Server `tailscale funnel --bg --https=10000 http://127.0.0.1:4000`. Alternativ
   eine eigene Domain mit Caddy davor (automatisches HTTPS).
8. **Functions umhängen:** `AI_GATEWAY_BASE_URL` in `functions/.env` auf die neue Adresse setzen und deployen.
   Danach auf dem Mac `docker compose stop` und dort den Funnel für Port 10000 entfernen
   (`tailscale funnel --https=10000 off`).
9. **Backup:** täglich `pg_dump` per Cron, z. B. `0 4 * * * cd /opt/ai-gateway && docker compose exec -T db
   pg_dump -U litellm litellm | gzip > /opt/backup/litellm-$(date +\%F).sql.gz`.
