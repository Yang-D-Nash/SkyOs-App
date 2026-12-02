# Isolierter StoreKit-Client — lokale Zustands- und Speicherprüfung

Stand 07.11.2026, Europe/Berlin. **86 lokale Fälle bestanden, null fehlgeschlagen.**
[Maschinenlesbarer Nachweis](apple-sandbox-client-local-tests-2026-11-07.json).
[Client und sichere Wiederholung](../../tools/AppleSandboxClient/README.md).
Nachfolger des [historischen Implementierungsnachweises](apple-sandbox-client-2026-11-07.md).

**Späterer Nachfolger:** [Eigener Sandboxkäufer und inaktive Signierungsvorbereitung](apple-sandbox-account-signing-2026-11-07.md)
inzwischen vorhanden. Die unten noch fehlende Käuferwahl beschreibt diesen früheren Prüfstand;
Quellenfingerprint unverändert, weiterhin kein Kauf, signierter Client oder Installation.

Freigabe dieses Auftrags: gezielte lokale Zustands-/Speichertests, notwendige lokale Korrekturen
und erneute Kompilierung. Keine echte Kauf-, Konto-, Beleg-, Cloud-, Aktivierungs-, Deployment-,
Installations-, Commit- oder Pushoperation. Die separate App wurde nicht gestartet; ausschließlich
ein macOS-Testprogramm mit synthetischen Daten wurde ausgeführt. Build 10060 unverändert.

## Ergebnis für Owner und Entwicklung

Die Zustands-/Speicherregeln sind lokal prüfbar und die geprüften Fälle grün. Damit ist **keine
echte Apple-, Geräte- oder Releaseabnahme** erteilt. Es fehlen weiterhin eigene Sandboxkäuferwahl,
Signierungs-/Geräteentscheidung und ein gesondert genehmigter echter Belegversuch. Die 37
vorbereiteten Zahlungsanbieterfälle bleiben bei null tatsächlich ausgeführten Anbieterfällen.

## 1. Gezielte Änderungen

- Elf statt sechs kleine Swiftmodule: reine Policy-/Beleg-/Portverträge, Ablaufsteuerung,
  Journal-/Codec-/Dateiregeln und tatsächliche StoreKit-/Keychain-/iOS-Schutzadapter getrennt.
  Eigenes Composition Root verdrahtet ausschließlich die gesperrten Geräteadapter.
  Testfakes/Runner gehören nicht zum App-Target. Größtes Swiftmodul: 168 Zeilen, Budget 250.
- Frischeprüfung repariert: Das 60-Sekunden-Fenster wird nicht nur vor der ersten wartenden
  Vorprüfung, sondern auch nach Umgebungs-/Bestandsprüfung und nach Speichervorbereitung
  vor der Reservierung kontrolliert. Simulierte langsame Antworten dürfen keinen veralteten
  Kaufstart ermöglichen. Negative Zeitdifferenz und abgelaufene Runfreigabe bleiben gesperrt.
- Produktdeskriptor vor Bereitschaft erneut auf die feste Kennung prüfen. Belegstruktur vor
  Speicherung/Abschluss zusätzlich gegen Run, Kontotoken, App, Produkt, Sandbox, kanonische
  positive Transaktionsnummern, Zweck, Version und Größen-/Zeichengrenzen absichern.
  Das ersetzt nicht die echte StoreKit-Signaturprüfung im Geräteadapter.
- Existierende Pfade müssen passende Dateitypen/Rechte besitzen; unbekannte oder widersprüchliche
  Dateien werden weder repariert noch überschrieben. Geschützte Readback-/Konfliktregeln werden
  von App und Tests gemeinsam verwendet. Kein neuer Reset-, Export- oder Löschpfad.
- Swift-6-Sendable-Hinweis beim Dateiadapter durch berechneten statt gespeicherten FileManager
  korrigiert. Kein `@unchecked Sendable` in Produktionsmodulen; nur gesperrte, NSLock-geschützte
  Speicherfakes verwenden dies im Testverzeichnis. Früher fehlgeschlagener Compileordner bleibt erhalten.

## 2. Tatsächlich ausgeführte Fälle

| Gruppe | Fälle | Abdeckung |
| --- | ---: | --- |
| Policy | 31 | Standardgate geschlossen, reine Runfreigabe, App-/Datums-/Käufergrenzen, deterministischer UUID-v5-Token, Fremd-/ungültige Belegfelder und Größen-/Zeichengrenzen |
| Ablauf | 35 | Erfolgsreihenfolge, fehlende Bestätigung/Vorabprüfung, 60-Sekunden-Grenzen, langsame Antworten, falsches Produkt, abgelaufene Freigabe, Doppeltippen, gemeinsames Journal, Pending/Abbruch/Timeout, Wiederaufnahme, Readback-/Finishfehler, Hintergrund-/Käufer-/Runwechsel und Taskabbruch |
| Speicherfakes | 14 | Journalrekonstruktion, 64 parallele Reservierungen mit einem Gewinner, unbekannte Speicherfehler, identischer/widersprüchlicher Beleg, Teil-/Lesefehler, bestehende beschädigte Daten und JSON-Größenwachstum |
| Temporäres SSD-Dateisystem | 6 | Store-Rekonstruktion mit erhaltenen Bytes und 0700/0600, 16 widersprüchliche Schreiber mit einem Gewinner, Teildatei erhalten, schwache Rechte nicht reparieren, bestehende Datei-/Ordnersymlinks abweisen |

Beide vollständigen 86-Fälle-Läufe erfolgreich: `AppleSandboxClient-LocalTests.tKhYmY` und
`AppleSandboxClient-LocalTests.aEPhQ3`, jeweils unter `/Volumes/SkyOS-Workspace/IDE/`.
Das sind 86 unterschiedliche Fälle, nicht 172. Ein früherer Lauf hatte 82 Fälle, bevor vier
zusätzliche Produkt-/Ablauf-/Wiederaufnahmeprüfungen ergänzt wurden.

Der finale Runner kompiliert mit Swift 6, vollständiger Concurrencyprüfung und Warnungen als
Fehlern. Er bindet explizit nur sechs gemeinsame Policy-/Ablauf-/Speicherquelldateien und sechs
Testdateien ein. **Kein echter StoreKit-Gateway, Securityadapter, iOS-Protectionadapter, App-Einstieg
oder SwiftUI-Screen ist im ausführbaren Testprogramm enthalten.** Direkte StoreKit-/Security-/
Firebase-/Genkit-Frameworklinkage wird vor dessen Ausführung abgewiesen. Das ist Quellen-/
Linkagekontrolle, keine Paketmitschnittmessung beliebiger Apple-Systembibliotheken.

Synthetische Transaktionsnummern und ausdrücklich ungültige Test-JWS; kein Applebeleg oder
Schlüssel gelesen/erzeugt. Testsummary enthält nur Namen und Zähler, keine Rohbelege/SDKfehler.
Die temporären Fixtures liegen außerhalb von Git auf Yotta. Kein Simulator oder Gerät gestartet.

## 3. Erneute gesperrte Builds und Artefakte

| Ziel | Ergebnisbundle unter `/Volumes/SkyOS-Workspace/IDE/AppleSandboxClient/` | Ergebnis |
| --- | --- | --- |
| Simulator arm64 Debug | `Simulator-Debug-local-state-tests-v1.xcresult` | Erfolg, 0 Compilerfehler/-warnungen |
| iPhone arm64 Debug | `Device-Debug-local-state-tests-v1.xcresult` | Erfolg, 0 Compilerfehler/-warnungen |
| iPhone arm64 Release | `Device-Release-local-state-tests-v1.xcresult` | Erfolg, 0 Compilerfehler/-warnungen |

Xcode 27.2 / 27B52, SDK 27.2, Apple Swift 6.4.2 / Sprachmodus 6. Nur generische Ziele;
keine Paketauflösung, Provisionierung, Test-/Launch-/Archiveaktion. DerivedData/Modulcaches/
Ergebnisbundles ausdrücklich auf Yotta. Der bekannte Konsolenhinweis über fehlende generische
Ziel-OS-Metadaten bleibt; `xcresulttool` meldet null Compiler-/Analyzerwarnungen und null Fehler.

Gebauten Info.plists: getrennte Bundle-ID, `0.0.1 (1)`, Run-ID/Datum leer, Käuferfreigabe NO.
Alle erzeugten ausführbaren Haupt-/Debug-/Previewbibliotheken geprüft: nur Apple-/eigene
dynamische Abhängigkeiten. Gerätebuilds unsigniert, Simulator nur Linker-Ad-hoc ohne Team.
Statischer Guard bestätigt elf Module, ein unabhängiges Target, null Pakete, keine private
Freigabedatei und keine aktivierte Compilerfreigabe. Plist-/Node-/Shellsyntax und Diffhygiene grün;
zusätzlicher Shop-Boundaryguard ebenfalls grün, kein Shop-Funktionstest daraus abgeleitet.

Clientfingerprint über 19 Projekt-/Quell-/README-Dateien:
`dcd79ebb017dd17807f89508a142ab386a5c4a9d81289e3b64a7cadac4b782e8`.
Harnessfingerprint über Guard, Runner und sechs Testdateien:
`ee8a23cac5c5b71fd33cc9a668a43175f07f3eb54f93f0017440eb44f06faa8d`.
Bildet keine Livekonfiguration oder zukünftige private Freigaben ab.

## 4. Grenzen und verbleibende Abnahmen

1. Der Speicherfake prüft die gemeinsame Journalregel, **nicht** echte Keychain-Verfügbarkeit,
   Keychain-CAS, Geräteentsperrung, Signierungswechsel oder Resetverhalten.
2. Mac-Dateitests prüfen Exklusivität, Inhalte, Größen-/Konfliktregeln, Rechte und die getesteten
   vorhandenen Symlinks. iOS Data Protection und Backupverhalten sind nicht auf Gerät geprüft.
   Kein Schutzversprechen gegen beliebige gleichzeitige Pfadmanipulation/kompromittierte Geräte.
3. Rekonstruktion einer Store-/Adapterinstanz mit erhaltenem Speicher ist kein echter
   Prozessabsturz, Stromausfall oder App-/Geräteneustart. Solche Gerätefälle bleiben offen.
4. Synthetische Signaturfelder sind keine positive kryptographische Appleabnahme. StoreKit-
   Verifikation, Produktverfügbarkeit, AppTransaction, deutsche Storefront, reale Systemdialoge,
   Käuferwechsel, Pending und tatsächliche Hintergrundzustellung sind nicht ausgeführt.
5. Selbst bei späterer Belegaufnahme bleiben KI-/Abo-/Apprechte unverändert. Kein automatischer
   Receipt-Upload, Secretzugriff oder Statusaufruf. Bestehende separate Kauf-/Lesecheckvorlagen
   wurden nicht aktiviert. Unsicherer Legacy-Reviewerbootstrap weiterhin nicht verwendet.

Nächster Schritt erst nach separater Freigabe: eigene Testadresse/Käufer, Signierung/Testgerät/
Datenerhalt bestimmen, kontrollierten Build separat prüfen und genau einen Sandboxversuch
genehmigen. Keine Wiederverwendung einer normalen Appbestellung als angeblich Firebasefreier Test.

## 5. Unveränderter Produktivstand

Branch `main`, HEAD `78b2a29275e2a63de4ac06e35c7755ed6d644fd6`, vorhandenes umfangreiches WIP
erhalten. Keine Änderung der Haupt-App, Backendquelle, Rules, Zahlungs-/Kosten-/Storekonfiguration
durch diesen Auftrag. Lokaler Runtime-/Rules-/Projektfingerprint (151 erfasste Dateien) erneut
`d872fa886f174cb0082bf7b5d89443aa78021d31717964f2695c05409487f7ed`.
Das ist keine vollständige Runtime-/Livekonfigurationsabnahme.

Geschützte Originale erneut bytegleich per SHA256:

- IPA: `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`
- AAB: `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`

Null echte Käufe, StoreKit-/Keychain-/Anbieteraufrufe, Aktivierungen, Deployments, Installationen,
Commit-/Gitpush-/Actions-Läufe. Keine Kosten-/Budgeterhöhung oder neue Livefreigabe. Gesamtstand
weiter **NO-GO**, lokales Testclientgate für den oben begrenzten Umfang grün.
