# Isoliertes Zahlungslab — lokale Zahlungsflows, 22.11.2026

**34 Emulatorfälle bestanden; keine Freigabe der 37 echten Anbieterfälle.**
Geprüft wurde der lokale Stand auf Yotta, nicht ein bereitgestelltes Backend oder Storepaket.
Branch `main`, Basiscommit `78b2a29275e2a63de4ac06e35c7755ed6d644fd6`, vorhandenes WIP erhalten.
Die Produktionslogik, Preise, Budgets und App-Oberflächen wurden in diesem Schritt nicht geändert.

## 1. Tatsächlich ausgeführte Fälle

| Fokussierte Suite | Bestanden | Lokal nachgewiesene Aspekte |
| --- | ---: | --- |
| `merch-checkout-recovery.emulator.test.js` | 5 | Parallele identische Starts erzeugen einen Auftrag, einen privaten Finanzstand und eine Reservierung. Verlorene Anbieterantwort wird aus demselben Vorgang wiederaufgenommen. Abbruch-/Löschrennen und private Journal-/Kostenrechte geprüft. |
| `subscription-purchase-gate.emulator.test.js` | 7 | Nur eine konkurrierende Apple-/Play-/Stripe-Kaufreservierung; alte Abbruchantwort räumt keine neuere Reservierung ab. Widersprüchliche Abozustände sperren einen neuen Kauf. Gesicherte Wiederaufnahme und serverexklusive Journale geprüft. |
| `payment-compatibility.emulator.test.js` | 14 | Apple-/Stripe-Duplikate, veraltete Antworten, providerübergreifende Konkurrenz, atomare Profil-/Berechtigungs-/Journalprojektion und Rollback bei ungültigem Write. Bezahlte/abgelaufene Merch-Zahlung und Bestandsfreigabe laufen nicht unbemerkt auseinander. |
| `google-play-rtdn.emulator.test.js` | 8 | Doppelte simulierte RTDN-Nachrichten, einmalige simulierte ACK-Bestätigung, paralleler nativer Abgleich, Kontolöschung während ACK und private Zuordnungs-/Tokenhash-/Lease-Rechte. Fehlende Kontobindung führt zur Prüfung statt Freischaltung. |

Abschließender Lauf: **34 bestanden, 0 fehlgeschlagen, 0 übersprungen/abgebrochen**,
Node **22.23.4**, reale lokale Firestore-Transaktionen und Regeln, Anbieterports ausdrücklich Fakes.
Keine echte StoreKit-/Google-/Stripe-API, Signatur-, 3DS-, Geräte- oder Checkoutbrowser-Abnahme.
Ein erfolgreicher simulierter ACK ist kein tatsächlich bei Google bestätigter Kauf.

Readiness und vorheriger Daten-/Rechte-Smoke bestanden erneut: sieben unzulässige
Kunden-/Admin-/Owneroperationen abgewiesen und anschließend unveränderte Werte bestätigt.
Der Kaltstart wurde wie im [vorigen Nachweis](local-payment-firestore-smoke-2026-11-09.md)
separat abgewartet; der erste Datenabruf antwortete im Abschlusslauf nach rund 9,2 Sekunden.

## 2. Isolation und kleine Labkorrektur

- Vorhandener Workspace und vorhandene Toolchains auf Yotta regulär eingebunden;
  keine Installation, neuen Pakete oder Toolchainupdates.
- Frischer Emulator `demo-skydown-catalog`, ausschließlich nach Prozess-ID geprüfte
  `127.0.0.1`-Listener. Keine Portübernahme, keine Datenimporte oder Verbindung zu Live-Firestore.
  Zwischen den Suites nur Daten des eigenen Emulatorprozesses zurückgesetzt.
- Client-/Server-Netzprofile und vollständiger Rules-Snapshot **SHA256-identisch**
  zu `manifest-v6.json`. Keine Netzfreigabe erweitert, keine Regeln gelockert.
- Ein erster Lauf bestand bereits alle 34 Fälle, zeigte aber eine vom Betriebssystem
  abgeblockte Metadaten-Suche des Google-SDK. Im Lab wird jetzt mit der vorhandenen
  SDKoption `METADATA_SERVER_DETECTION=none` die Erkennung ausdrücklich ausgeschaltet.
  Der vollständige Abschlusslauf bestand erneut und enthält keine solche Warnung.
  Keine Fehlerunterdrückung: MetadataLookup-Warnungen, fehlende/übersprungene Tests,
  nicht passende Testzahlen oder Timeouts lassen den lokalen Block scheitern.
- Keine echten Zugangsdaten geladen. Jeder Testprozess hatte ein bereinigtes Environment
  mit isoliertem HOME/TMPDIR; Clientzugriffe sind durch die bestehende Sandbox begrenzt.
- Eigener Emulator beendet; Ports 8187–8189 am Ende frei. Keine Mails, Pushs,
  Modellaufrufe, POD-Aufträge, echten Käufe oder automatischen Produktionsprozesse.

## 3. Quellen- und Buildschutz

Der Backend-/Metadaten-Fingerprint vor/nach dem Abschlusslauf ist unverändert:
`d872fa886f174cb0082bf7b5d89443aa78021d31717964f2695c05409487f7ed`.
Er umfasst den vorhandenen Rolloutinspector-Scope, nicht sämtliche Clientdateien,
ignorierte Konfiguration, Geheimnisse oder den späteren Deploymentbundle.

Build **10060** wurde weder gebaut noch signiert, installiert, ersetzt oder hochgeladen.
Die Originalpakete stimmen weiterhin mit den Referenzprüfsummen überein:

- IPA: `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`.
- AAB: `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`.

## 4. Evidenz und nächste Grenze

Lab: `/Volumes/SkyOS-Workspace/IDE/PaymentProviderLab-20261109.N2Pe74/`.
Abschlusslauf `flows-20261122-JEzKwt/`: `summary.json`,
`local-flow-results.json`, die vier TAP-Logs, `case-evidence.json`,
Quellenfingerprints und Readiness-/Rechtelogs. Abschluss 22.11.2026,
20:29:26 Uhr Europe/Berlin. Erster Lauf `flows-20261122-dVeCKD/` historisch erhalten.

`case-evidence.json` ordnet verwandte lokale Teilaspekte zu, ohne Anbieterfälle als
bestanden zu deklarieren. **Alle 37 behalten `not_run`; die Originalvorlage ist unverändert.**
Weder 34 zusätzliche Tests noch lokale Referenzen sind 34 bzw. 17 erledigte Anbieterfälle.

Nächste sinnvoll lokal prüfbare Aspekte: manuelle Versandabwicklung und Benachrichtigungs-
Outbox mit isolierten Sinks sowie verbleibende negative Perioden-/Betrags-/Statusfälle.
Eine spätere echte Anbieterabnahme braucht weiterhin genehmigte Testzugänge/-ziele,
verifizierte Belege und Versandisolation. Keine Cloud-/Store-/Rechts-/Rechnungsabnahme aus
diesem Emulatornachweis ableiten. Kein Deployment, Commit/Push oder GitHub Actions ausgeführt.
