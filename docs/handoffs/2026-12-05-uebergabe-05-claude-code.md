# Übergabe 05 an Claude Code · 05.12.2026

Repo: `/Volumes/SkyOS-Workspace/SkyOs-App`. Zuerst diese Übergabe, dann
[Übergabe 04](2026-12-05-uebergabe-04.md) für die weiterhin gültigen Entscheidungen,
`AGENTS.md`, Git-Status und die neuesten Einträge in der Ausführungscheckliste lesen.
Danach auf den Auftrag des Owners warten. Bereits geprüfte Fälle nur bei einer Änderung wiederholen.

## Git und Arbeitsregeln

- `main` und der lokale Ref `origin/main` stehen auf `a9bcd401`. Die unten genannten Änderungen liegen lokal ohne Commit. Vorhandene Änderungen erhalten.
- Neu und noch ungetrackt: `functions/src/ai/public-artist-context.js` sowie diese Übergabe. Diese Dateien gehören zum Arbeitsstand. `docs/release/`, `output/pdf/`, `tmp/` und `functions/.env` bleiben aus Commits heraus.
- Nur auf `main` arbeiten. Commit und Push jeweils erst nach einem eigenen ausdrücklichen Ja. Der Owner deployt. FreeLLMAPI-Gateway und Anbieter unverändert lassen.
- iOS und Android gemeinsam bearbeiten. Keine Testsuiten ohne neue Freigabe. Statische Checks, Kompilierung und Sichtprüfung getrennt berichten. Keine Passwörter oder PINs eingeben, keine Berechtigungsdialoge bestätigen und keine Secrets abrufen.

## Aktueller KI-Arbeitsstand

- `functions/src/ai/public-artist-context.js` liefert bei passenden Namen oder Aliasen ausgewählte öffentliche Felder aus `artistPages`. Enthalten sind Name, Kurztext sowie hinterlegte Spotify-, YouTube- und Instagram-Links. Die Abfrage ist je Functions-Instanz fünf Minuten zwischengespeichert und begrenzt. Chat und FAQ erhalten dieselben Künstlerfakten über `generateAiText` in `functions/index.js`.
- `functions/src/ai/text-quality.js` präzisiert gewünschte Länge, Prüfung von Terminplänen und einen dezenten, professionellen SKYDOWN-Ton. Der gespeicherte Owner-Wortlaut wurde nicht gelesen oder verändert.
- Nach dem vom Owner bestätigten Deploy zeigte der angemeldete iPhone-Chat den korrekten Spotify-Link für JANNO, gruppierte bei „JANNO oder TANGAJOE007“ beide Profile und erfand keinen TikTok-Link. Er bot beim fehlenden Link aber an, ihn zu „ergänzen“.
- **Neueste lokale Korrektur:** Bei fehlenden oder zu korrigierenden Künstlerlinks bittet die KI um Künstlernamen und offiziellen Link per Mail an die konfigurierte SKYDOWN-Supportadresse. Standardadresse im Code ist `skydownent@gmail.com`. Der Chat soll keine Änderung am Künstlerprofil anbieten. Deploy-Befehl wurde dem Owner gegeben, sein Erfolg für **diese neueste Korrektur** wurde noch nicht bestätigt. Keine Mail versendet.
- iOS `AIView.swift` und Android `AiScreen.kt` zeigen das vorhandene KI-Kontingent antippbar am Eingabefeld. Es öffnet „Tarif & Nutzung“. Ist kein Stand verfügbar, erscheint keine Zahl. Beide Debug-Builds kompiliert. Diese neuen Builds wurden für den Kontingentstand nicht installiert oder angemeldet gesichtet.

## Gerätebefunde und offene Arbeit

- Der Release-Build mit „Das weiß die KI über dich“ wurde auf dem iPhone 16 Pro des Owners installiert und geöffnet. Die Seite wurde im angemeldeten Chat erreicht. Die lokale Bankdatenwarnung erschien bei einer Test-IBAN und verschwand nach Leeren des Entwurfs. Die Nummer wurde nicht gesendet.
- Eine lange KI-Antwort mit Python-Codeblock erschien. Der Codeblock war länger als gewünscht und enthielt einen Fehler in der Terminlogik. Co-Writer erzeugte und speicherte eine 16-zeilige Teststrophe zum Thema „Nachtfahrt“. Die App bestätigte „In deiner Bibliothek“. Einzelne Zeilen waren holprig.
- **Offen:** Der Hinweis auf erneuten Versuch in rund 30 Sekunden erscheint neben fertigen Chatantworten. Ursache nicht bestätigt. Anhand einer einzelnen Anfrage reproduzieren und Client-/Serverzustand prüfen, bevor die Meldung geändert wird.
- **Offen:** Mail-Verweis nach bestätigtem Owner-Deploy im Chat prüfen. Danach angemeldete Credit-Anzeige auf iOS und Android sichten. Im Co-Writer Kosten und Rest beim Schreiben zusammen anzeigen.
- Owner-Ziel: Die KI soll weitere relevante **öffentliche** App-Inhalte wie Musik, Videos und Shopdaten aus den gepflegten Quellen ziehen. Bei Fakten und Links präzise bleiben, SKYDOWN im Ton dezent einsetzen. Keine neuen Gateway-Anbieter. Weitere Quellen sind noch nicht angebunden.
- Letzte statische Nachweise: Functions-Syntax, KI-Antwortqualität, Komponenten, einheitlicher KI-Chat und `git diff --check` grün. Keine Testsuite. Der aktuelle Stand und frühere Details stehen in [der Ausführungscheckliste](../modernization-execution-checklist.md).
