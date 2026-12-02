# Zahlungslab: Firestore-Daten- und Rechteprüfung — 09.11.2026

**Bestanden, ausschließlich lokal auf Yotta.** Die [vorige Lab-Vorbereitung](local-payment-provider-lab-2026-11-09.md)
bleibt der historische Ausgangsstand. Die 37 echten Anbieterfälle bleiben `not_run`.

## Ursache und Korrektur

Der HTTP-Startendpunkt meldet den erreichbaren Server, nicht die bereite Daten-API.
Zwei Thread-Dumps des eigenen Emulatorprozesses zeigen beim ersten Dokumentabruf
erst den Regelparser, dann die semantische Validierung in
`EmulatorRulesCompiler.makeAuthorizer`. Der vollständige Rules-Snapshot wurde
erst bei diesem Zugriff initialisiert. Im erfolgreichen Lauf antwortete der
erste Dokumentabruf nach **36,494 Sekunden** und überschritt damit das alte
35-Sekunden-Limit.

Das Lab trennt jetzt den lesenden Kaltstart von der Rechteprüfung: erst den
erwarteten `404 NOT_FOUND` für das ungesäte Testdokument abwarten, maximal
150 Sekunden, danach normaler Smoke mit maximal 10 Sekunden pro Anfrage.
Keine Regeländerung und keine Lockerung der Client-/Server-Netzprofile. Kein
Fallback auf offene Regeln oder auf ein anderes Ziel.

## Mit synthetischen Daten nachgewiesen

- Nur der Emulator `demo-skydown-catalog`, alle vier verifizierten Listener auf
  `127.0.0.1`. Netz-/Dateizugriffsproben bestanden.
- Drei synthetische Seed-Dokumente lokal geschrieben: Bestellung, private
  Kosten und Kaufstart-Sperre. Käufer liest eigene Bestellung ohne Lieferantenkosten;
  synthetischer Owner liest die Kosten separat.
- Sieben Operationen erhielten `403 PERMISSION_DENIED`: fremde/anonyme
  Bestellabfrage, Kostenabfrage durch Käufer/Admin, Zahlungsstatusänderung durch
  Käufer, Kostenänderung durch Owner und Kaufstart-Änderung durch Käufer.
  Kontrollabfragen belegen unveränderte Zustände nach den Schreibversuchen.
- Sechs lokale, nicht sendende Sinks erneut geprüft. Emulator beendet, Ports frei.

Evidenz auf Yotta: `/Volumes/SkyOS-Workspace/IDE/PaymentProviderLab-20261109.N2Pe74/`.
Diagnose `smoke-VBoky0/firestore.log`, erfolgreicher Lauf `smoke-OXFHu5/`
(`ready.log`, `rules.log`, `summary.json`). Regeln und Netzprofile stimmen
mit `manifest-v6.json` überein.

Kein Anbieteraufruf, Kauf, Deployment, Push, App-Build oder echte Auslieferung.
Original-IPA/-AAB von Build 10060 hashidentisch. Der lokale Nachweis ist keine
Anbieter-, Cloud-Runtime- oder Releasefreigabe.
