# Isoliertes Zahlungslab auf Yotta — 09.11.2026

Nachfolger: [Firestore-Daten- und Rechte-Smoke bestanden](local-payment-firestore-smoke-2026-11-09.md).
Der unten genannte Timeout ist der historische Befund vor der Readiness-Korrektur.

**Vorbereitung abgelegt; Daten-/Rechte-Smoke noch offen. Keine Anbieterabnahme.**
Die [Node-22-Zahlungsprüfungen](local-payment-node22-2026-11-09.md) sind ein
separater lokaler Nachweis. Die 37 Fälle aus der Anbieterprotokollvorlage wurden
weder ausgeführt noch als bestanden markiert.

## Vorbereitet

- Lab und Anleitung: `/Volumes/SkyOS-Workspace/IDE/PaymentProviderLab-20261109.N2Pe74/`.
  `manifest-v6.json` erfasst **alle 37 Fälle** (5 Umgebung, 7 Apple, 8 Play,
  11 Stripe, 6 Betrieb), die jeweilige lokale Prüfreferenz, soweit vorhanden,
  und den noch erforderlichen Anbieternachweis. Die Originalvorlage ist unverändert.
- Firestore-Demoprojekt `demo-skydown-catalog`, frischer Prozess ohne Datenimport,
  kopierter Regelstand, synthetische Käufer A/B und ein synthetischer Bestell-,
  Kosten- und Kaufstartdatensatz im Smoke-Code. Keine echten Konten oder Daten.
- Node 22.23.4 und Java 21 aus vorhandenen Yotta-Toolchains; vorhandener
  Firestore-Emulator 1.20.4 per SHA256 abgeglichen und auf Yotta kopiert.
  Kein Firebase-CLI-Start, keine Functions-Runtime, keine Runtimeinstallation.
- Separate Sandboxprofile für Client und Emulator, bereinigte Prozessumgebung,
  feste API-/WebSocket-/WebChannel-Ports; interne Listener müssen ebenfalls an
  Loopback gebunden sein. Belegte Ports führen zum Abbruch, kein Stopp fremder Prozesse.
- Sechs lokale Marker für Mail, Push, Rechnung, POD, Modell und Automation
  ohne Empfänger oder Zustellung. Der lokale Providerport verweigert Aufrufe.
  Diese Stubs sind **nicht** an die tatsächlichen Backend-Dispatcher angeschlossen.

## Nachweis und Grenze

- **Bestanden:** Node-Syntax der vier Labmodule, 37 eindeutige `not_run`-Einträge,
  unveränderte Vorlagen-/Regel-Hashes und sechs inert bleibende Sinktypen.
  Clientprobe verweigerte eine nicht erlaubte Verbindung und Lesezugriff auf
  persönliche Codex-Daten; die Serversandbox verweigerte diesen Dateizugriff ebenfalls.
- **Bestanden:** Frischer Emulatorstart, Abgleich der Listener-PID und aller
  Adressen auf `127.0.0.1`, HTTP-Startantwort. Erste Startversuche wurden bei
  nicht genehmigten internen Bindings abgebrochen; keine Freigabe für externe
  Adressen. Frühe Protokolle bleiben im Lab erhalten.
- **Offen:** Der erste REST-Dokument-Read in `smoke-kZdoLf/rules.log` lief
  nach erfolgreicher Startantwort in einen Timeout. Kein Seed-Write und keine
  bestätigte Prüfung eigener/fremder Daten, privater Kosten oder Kaufstart-Sperren
  in diesem Lauf. Das Lab ist für diesen Teil noch nicht abgenommen. Die
  Ursache im lokalen Daten-API-Pfad ist nicht belegt.
- Eigener Emulator beendet; Ports 8187–8189 abschließend frei. Keine echten
  Zahlungen, Anbieteraufrufe, Auslieferung, Installation, Liveänderungen oder Pushs.
  Original-IPA und -AAB von **10060** stimmen mit den hinterlegten SHA256-Werten überein.

Nächster lokaler Schritt: Daten-API-Timeout eingrenzen und den synthetischen
Rules-Smoke wiederholen. Erst danach lokale Fallläufe getrennt freigeben.
Echte Anbieterfälle brauchen unabhängig davon ein genehmigtes isoliertes
Ziel samt Dispatcher-Isolation und Anbieterzugang. Kein Release-GO.
