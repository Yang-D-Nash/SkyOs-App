# Zahlungs- und Releaseprüfung — 09.11.2026, ausschließlich lokal

Nachfolger: [Lokale Node-22-Prüfung bestanden](local-payment-node22-2026-11-09.md).
Die unten genannte Node-24-Grenze beschreibt diesen ursprünglichen Lauf.

**Ergebnis: lokale Nachweise erneuert; weiterhin NO-GO für Veröffentlichung des neuen Gesamtstands.**
Die Prüfung verändert keine Produktlogik, Preise, Kontingente, Anbieter-, Konto- oder Serverdaten.
Keine Installation, Signierung, Käufe, Modellaufrufe, Pushs, Gitoperationen mit Schreibwirkung,
GitHub Actions, Deployment oder Storeaktion. Die beiden Originalpakete 1.0.8/10060 bleiben erhalten.

## 1. Nachweisidentität

- Repository `/Volumes/SkyOS-Workspace/SkyOs-App`, Branch `main`, Basiscommit
  `78b2a29275e2a63de4ac06e35c7755ed6d644fd6`, umfangreiches bestehendes WIP unverändert erhalten.
- Backend-/Metadaten-Fingerprint vor und nach dem Node-Prüfblock identisch:
  `d872fa886f174cb0082bf7b5d89443aa78021d31717964f2695c05409487f7ed`.
- Der Fingerprint deckt den im vorhandenen Rolloutinspector beschriebenen Runtimeumfang ab,
  nicht alle Client-, Dokumentations-, ignorierten Konfigurations- oder installierten Paketdateien.
- Evidenz: `/Volumes/SkyOS-Workspace/IDE/PaymentReleaseRecheck-20261109.JD0S0q/attempt-2/`.
  `source-before.json`, `source-after.json` und `summary.json` enthalten die abgegrenzten Befunde.
- Lokale Node-Laufzeit **v24.21.0**, deklarierte Functions-Runtime **Node 22**.
  Diese Prüfung ist ausdrücklich kein Node-22-Laufzeitnachweis. Kein Runtimepaket heruntergeladen
  oder installiert; keine Produktionsruntime umgestellt.
- Zeitbezug: Node-Prüfblock 08.11.2026, 23:12:28–23:12:34 UTC, also **09.11.2026,
  00:12:28–00:12:34 Europe/Berlin**. Keine aktuelle Cloud-/Storeinventur Bestandteil dieses Berichts.

## 2. Ausgeführte lokale Prüfungen

| Prüfung | Tatsächlicher Befund | Grenze |
| --- | --- | --- |
| Gezielte Zahlungsfälle aus `test:payment-compatibility:local` | **342 bestanden**, 0 fehlgeschlagen, 0 übersprungen; 18 Testdateien | In-Memory-Daten und simulierte Providerantworten, keine echten Anbieterfälle |
| Apple-Sandboxclient, lokaler Zustands-/Speichervertrag | **86 bestanden**, 0 fehlgeschlagen: Policy 31, Workflow 35, Storage 14, Dateisystem 6 | macOS-Testprogramm mit Fakes; keine StoreKit-/Keychainadapter, kein iOS-Datenschutz- oder Gerätenachweis |
| `check_apple_current_status.mjs` | Erfolgreich | Statische Verdrahtung, keine echten Credentials, Signaturen oder Appleantworten |
| `check_payment_reconciliation.mjs` | Erfolgreich | Begrenzte Quellguardprüfung, keine Sicherheitszertifizierung |
| `check_shop_boundaries.mjs` | Erfolgreich | Modul-/Schichtregeln, kein nativer Build |
| `check_apple_sandbox_client.mjs` | Erfolgreich | Quellen-/Projektvertrag bleibt gesperrt; kein erneuter signierter Client |
| Backend-Syntax | **139 Module** erfolgreich geparst | Syntax allein beweist keine funktionierende Zahlung |
| `prepare_payment_rollout.mjs --json` | Vorher/nachher konsistent: zehn Ziele, vier Gruppen, 13 offene Gates | Vorbereitung gültig, keine Deploymentfreigabe |
| `git diff --check` | Erfolgreich | Kein vollständiges Review des umfangreichen vorhandenen WIP |

Die Zahlungsfälle umfassen insbesondere Apple-Status/Abbruch/Widerrufsprojektion, Google-
Kontobindung und Pending-/RTDN-Verträge, Stripe-Periodenformen und atomare öffentliche/private
Projektionen, Kaufstart-Sperren, Idempotenz sowie Merch-Timeout-/Wiederaufnahmeverhalten.
Diese Stichworte sind keine Behauptung, sämtliche realen Anbieterzustände getestet zu haben.

Swift-Evidenz: `/Volumes/SkyOS-Workspace/IDE/AppleSandboxClient-LocalTests.RhWRp4/summary.json`.
Compiler-/Testlog im obigen Node-Evidenzordner: `sandbox-client-local.log`.
Das Testbinary wurde auf verbotene Frameworkverknüpfungen geprüft: kein StoreKit, Security,
Firebase oder Genkit. Der bestehende Runner kompiliert nur ausdrücklich aufgelistete lokale
Vertragsmodule; geschützte Belege und Keychainzugriffe sind durch Fakes ersetzt.

## 3. Isolation und Buildschutz

Die Testprozesse liefen mit leerem Ausgangsenvironment und expliziten lokalen PATH-/HOME-/TMPDIR-
Werten auf der SSD. Eine Betriebssystem-Sandbox verbot sämtliche Netzwerkzugriffe sowie Lesezugriffe
auf persönliche Codex-Daten, gcloud-/AWS-Konfiguration, Schlüsselbund und Application Support.
Vor dem Node-Teststart bestätigte ein separater Probeprozess die verweigerte TCP-Verbindung und
den verweigerten Verzeichniszugriff auf `.codex`. Keine Authentifizierungsdaten gelesen.

Das ist eine Begrenzung dieses lokalen Laufs, keine Sandbox-/Stagingisolation des Produktbackends.
Kein Firestore-Emulatorlauf wurde neu gestartet. Die früheren 34 Emulatorfälle sind historische
Nachweise, keine frisch ausgeführten Fälle dieses Berichts.

| Geschütztes Original | SHA256 vor und nach Node-Prüfblock |
| --- | --- |
| IPA 1.0.8/10060 | `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9` |
| AAB 1.0.8/10060 | `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5` |

Ein erster Vorlauf stoppte noch vor Tests, weil im neu erstellten lokalen Hilfsrunner das letzte
Zeichen der erwarteten AAB-Prüfsumme fehlte. Abgleich mit bestehendem Releasenachweis und separatem
`shasum` bestätigte das unveränderte Original. Nur die falsch übertragene Vergleichskonstante
wurde korrigiert; kein Paket neu gebaut, ersetzt oder verändert. Der erfolgreiche Lauf liegt
getrennt unter `attempt-2`; ältere Evidenz wurde nicht überschrieben.

## 4. Welche Releasegates weiter offen bleiben

1. **Node-22-Laufzeit:** gezielte Zahlungsfälle unter der deklarierten Backendruntime erneut
   ausführen. Node-24-Erfolg ist dafür kein Ersatz; in diesem Auftrag keine Installation.
2. **Isolierte Anbieterumgebung:** freigegebenes Testziel, ausgeschaltete Mail-/Push-/POD-/KI-
   Folgewirkungen und klare Sandbox-/Produktionspolitik vor echten Anbieterfällen nachweisen.
3. **Apple:** der gesperrte Client wurde am 08.11. auf Nash geprüft; anschließend nur die lokale
   Sperrdarstellung geändert. Die neue UI ist nicht signiert/installiert oder gerendert abgenommen.
   Ein echter verifizierter Transaktionsanker und der begrenzte Status-Lesecheck fehlen weiter.
   Gesperrte Clienttests erlauben weder einen Kauf noch Aktivierung oder Deployment.
4. **Serverkompatibilität:** drei in der letzten Liveinventur fehlende Endpunkte und kompatible
   Altpfade müssen gezielt freigegeben, bereitgestellt und abgenommen werden. Der jetzige Offline-
   Test bestätigt nur lokale Verträge, nicht ihr Fehlen oder Vorhandensein am heutigen Livebackend.
5. **Anbieterabnahme:** **37 vorbereitet, 0 echte Fälle ausgeführt**. Apple, Google, Stripe und
   betriebliche Fälle nach tatsächlicher Testkonfiguration abnehmen; Vorlage nicht mit lokalen
   Erfolgen ausfüllen. Produkt-/Währungs-/Angebotszuordnung und effektive Rechte bleiben separat.
6. **Releasecheckpoint:** bestehendes WIP vollständig prüfen/sichern; neuer Commit/Push und neuer
   Kandidat mit eigener Versions-/Buildidentität erst nach gesondertem Auftrag. 10060 nicht ersetzen.
7. **Unternehmerische Freigabe:** Kostenquelle/-alter, Support, Recht/Rechnung und Kandidatenumfang
   weiter durch die zuständigen Personen bestätigen. Keine erfundenen Angaben oder Kosten-Garantien.

Verbindliche Arbeitsmittel: [Rolloutplan](payment-rollout-plan.json),
[Runbook](compatible-server-rollout-runbook-2026-11-06.md),
[Anbieterprotokoll](payment-provider-acceptance-2026-11-06.md),
[Releaseakte](company-release-dossier-2026-11-06.md).

**Nächster rein lokaler technischer Schritt:** die passende Node-22-Prüflaufzeit bereitstellen
und denselben Testumfang wiederholen; dafür keine echte Zahlung oder Cloudfreigabe erforderlich.
Bereitstellen/Herunterladen ist hier noch nicht ausgeführt. Erst danach folgt ein gesondert
freizugebender isolierter Anbieter-/Rolloutschritt, kein stilles Aktivieren aus diesem Bericht.
