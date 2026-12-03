# Übergabe an Claude Code: SKYDOWN-Deep-Modernisierung der SkyOS App (Stand 03.12.2026, 22:45)

Du übernimmst eine laufende Arbeit. Lies zuerst `AGENTS.md`, dann `git status`, danach `docs/modernization-execution-checklist.md` (der neueste Stand steht ganz unten), `docs/hero-moments-plan.md` und `docs/ki-ein-chat-plan.md`.

**Repository:** `/Volumes/SkyOS-Workspace/SkyOs-App`, Branch `main`. Letzter Commit `4f154153`, alles danach ist uncommitted.
- iOS: SwiftUI in `Skydown App/`.
- Android: Compose in `androidApp/`.
- Server: `functions/`. Nicht deployen, das macht der Owner selbst.

## Harte Regeln (Owner + AGENTS.md)
- Arbeite auf `main` und respektiere die vorhandenen Änderungen. Der Arbeitsbaum enthält viele nicht committete Änderungen: erhalten, nichts zurücksetzen, nichts überschreiben, nichts ungefragt committen.
- Keine funktionalen Testsuiten ohne erneute Freigabe. Kein Push, kein Deployment, keine Store-Einreichung.
- Proportionale statische Checks; bei Änderungen die passenden Builds.
- Nur `scripts/check_*.mjs` ausführen und dabei jedes Skript überspringen, dessen Kopf `firebase-tools`, `--apply` oder `deploy` erwähnt:
  ```
  for f in scripts/check_*.mjs; do head -40 "$f" | grep -qE "firebase-tools|--apply|deploy" && continue; timeout 30 node "$f" >/dev/null 2>&1 || echo "$f"; done
  ```
  Erwartet rot und bekannt:
  - `check_apple_sandbox_signed_artifact`: braucht `APP_PATH` und `RESULT_BUNDLE`.
  - `check_apple_sandbox_client`: auf dem Mac grün, rot nur ohne `plutil`.
- Keine Feature-Logik in `functions/index.js` oder in den Composition Roots (`MainTabView.swift`, `SkydownApp.kt`). Fokussierte Module bauen und dort nur verdrahten.
- Preise, Zahlungszustände und Commerce-Regeln nicht anfassen. Die Bestell-Mail-Vorlage `cart.mail.*` nicht ändern.
- Keys und Secrets nie wiederholen und nirgends eintragen.
- Nicht committen: `docs/release/apple-iap-secret-provisioning-2026-11-07.*`, `tmp/`, `functions/.env`.
- Originaldateien auf der Yotta-SSD nie verändern.
- Zeilenbudgets beachten, die Checks erzwingen sie (z. B. `check_screen_components`, `DirectChatScreen.kt` ≤ 300 Zeilen, `ArtistVideoCatalogContent.swift` ≤ 120 Zeilen, `AIView.swift` ≤ 1750 Zeilen).
- Neue Ergebnisse und offene Punkte immer in `docs/modernization-execution-checklist.md` eintragen.

## Designziel „SKYDOWN Deep“ (Owner-Worte)
- „Wirklich high end“, „premium cinematisch“, „interaktiv, lebendig“.
- „Keine Kanten in der App“: keine Boxen, Rahmen oder Doppellinien; Fotos laufen weich aus. „Clean, nicht Prototyp“: keine bunten Deko-Striche.
- Buttons haben sichtbare Zustände. Jede Interaktion fühlt sich lebendig an (Haptik, Feder).
- „Bis ins Detail“: Umbrüche, Texte, Abstände. Beschriftungen möglichst einzeilig.
- Home ist der Maßstab.
- Deutsche Texte mit echten Umlauten, keine englischen Fallbacks in der deutschen App.
- Reduce Motion überall respektieren. Kein `repeatForever` oder `infiniteRepeatable`, kein animierter Blur. Animation nur in der Render-Phase.
- Stabilität und Tempo gehen parallel vor: kein Hauptthread-Hänger über 250 ms.
- iOS und Android immer paarweise umsetzen.

## Bauen und Prüfen (du läufst jetzt direkt auf dem Mac)
- **Android:** Kompiliere selbst:
  ```
  J="$HOME/.gradle/jdks/jetbrains_s_r_o_-21-aarch64-os_x.2/jbrsdk_jcef-21.0.10-osx-aarch64-b1163.110/Contents/Home"; cd /Volumes/SkyOS-Workspace/SkyOs-App && JAVA_HOME="$J" bash scripts/gradle_local_ssd.sh :androidApp:compileDebugKotlin --no-daemon --max-workers=2 --console=plain -Dorg.gradle.java.installations.paths="$J"
  ```
  Letzter Lauf: BUILD SUCCESSFUL am 03.12. um ~22:41, deckt den gesamten aktuellen Android-Stand ab.
- **iOS kompilieren:** Ohne Installation geht das mit `xcodebuild -project "Skydown App.xcodeproj" -scheme "Skydown App" -configuration Release -destination 'generic/platform=iOS' build`.
- **iOS aufs Gerät:** Das macht der Owner mit dem Run-Button in Xcode (Scheme steht auf Release, Build dauert ~3 Minuten). Gerät: „iPhone von Yang D.  Nash“ (zwei Leerzeichen), UDID `00008140-000A05163E98801C`. Die Spiegelung läuft über Device Hub.
- **Performance messen** (Time Profiler, ganzes Gerät, 20 s, dabei die langsame Aktion ausführen):
  ```
  xcrun xctrace record --template 'Time Profiler' --device 00008140-000A05163E98801C --all-processes --time-limit 20s --output tmp/perf/lagN.trace
  xcrun xctrace export --input tmp/perf/lagN.trace --xpath '/trace-toc/run[@number="1"]/data/table[@schema="potential-hangs"]'
  xcrun xctrace export --input tmp/perf/lagN.trace --xpath '/trace-toc/run[@number="1"]/data/table[@schema="time-profile"]'
  ```
  Attach per Prozess scheitert, solange der Xcode-Debugger hängt.

## Erledigt (alles in der Checkliste)
- Hero-Phasen 0–7 umgesetzt, Phase 8 (Gesamtabnahme) läuft. Kino-Titel-Intro, neutrale Haarlinien, ziehbare Zeitleiste, Druck-Feedback, ruhige Karten, Toast-Bestätigungen, Sheet-Vokabular, ruhige Einstellungen, Chat-Zoom.
- Performance: Hänger von 4,2 s / 3,5 s behoben (`VideoCatalogTitleCredits` cached Regex, statische Datumsformatierer).
- Profil-Hänger behoben (Layout-Schleife durch `containerRelativeFrame`).
- **Phase 9, KI-Seite als ein Chat:**
  - Router `AIIntentRouter.swift` / `AiIntentRouter.kt` und Chip `AIIntentChip` / `AiIntentChip`.
  - Das Agent-Panel öffnet sich über dem Chat (`AIHubAgentPanel.swift` als Sheet, `AiHubAgentPanel.kt` als ModalBottomSheet).
  - Check `scripts/check_ai_unified_chat.mjs`.
- **„Ideen zum Start“ (03.12. 22:40), am iPhone geprüft:**
  - Sechs einzeilige Vorschläge, darunter „Ein Bild erstellen“, „Aufgabe & Erinnerung“ (nur mit Agent-Zugang) und „Automationen“ (öffnet die Workflow-Karte).
  - Die iOS-Eingabeleiste hat einen weich auslaufenden Hintergrund, damit der Inhalt nicht mehr durch sie hindurchläuft.
  - „Ein Bild erstellen“ füllt das Feld mit „Mach ein Bild von“ und zeigt den Chip.

## Offen, in dieser Reihenfolge
1. Chip und Agent-Panel mit echter Eingabe am Gerät prüfen. Das tippt der Owner, z. B. „Erinnere mich morgen an den Release“; dabei sollte sich das Agent-Panel öffnen.
2. Die App-Tour (`GuidedToolsTour`, Schritte 0–5) zeigt noch auf die alten Modus-Buttons. Auf den neuen Chat umstellen, Android analog.
3. Auf der KI-Seite erscheint die „Fertig“-Leiste über der Tastatur doppelt. Vermutlich hängen mehrere gleichzeitig geladene Screens je eine `skydownKeyboardDismissToolbar()` an. Das bestand schon vorher.
4. Ungenutzte alte Modus-Komponenten entfernen: `AIHubCompactHeader` (iOS und Android) und `AIHubBackToChatButton`, falls ungenutzt. Achtung: `check_refined_brand_surfaces.mjs` liest den Körper von `AiHubCompactHeader`.
5. Den Android-Profilkopf auf dasselbe Layout-Schleifen-Muster prüfen.
6. Inhalt, nicht Code: Die Bio von JANNO in Firestore enthält „Gefuehl“, „fuer“ und „Hoerer“. Das korrigiert der Owner selbst im Artist-Editor.
7. Phase 8, Gesamtabnahme:
   - Restliche Screens durchgehen.
   - Time Profiler.
   - Android-Geräteabnahme für alle Phasen.
   - Die in der Checkliste offenen Gerätefälle aus den Phasen 3–7.

## Klären mit dem Owner
- Agent-Zugang: In der Checkliste (Router, Schritt 1) steht „Agent nur für Owner“. Code und letzte Übergabe sagen dagegen: jeder mit KI-Zugang (`allowsAgent` folgt dem heutigen Agent-Zugang). Bitte bestätigen lassen und die Checkliste entsprechend angleichen.
- Server-Altlasten (nicht deployen, nur erinnern):
  - Ist der Retry/Timeout-Fix für `generateAiText` live?
  - Soll die KI für alle kostenlos sein (`authorizeAiUsage`, Remote Config `ai_access_mode`)?
  - Soll ElectronHub im Gateway abgeschaltet werden?
  - App-Update mit den neuen Einwilligungstexten veröffentlichen.
  - Die KI hängt am MacBook Air (Tailscale Funnel).

## Arbeitsweise mit dem Owner
- Er schreibt kurz („weiter“) und erwartet zügige, sichtbare Fortschritte.
- Jede Antwort endet mit einer kurzen deutschen Zusammenfassung: was geändert wurde, was am Gerät geprüft ist, was offen ist.
- Bei Android-Änderungen selbst kompilieren und das Ergebnis nennen.
- Teure oder riskante Weichen vorher mit ihm klären.
