# Gesperrte Sandboxaktionen — lokale Darstellungsrevision

Stand 08.11.2026, Europe/Berlin. Nachfolger des
[Nash-Bediennachweises](apple-sandbox-sealed-device-check-2026-11-08.md).

## Änderung

Nur die Darstellung im isolierten Sandbox-Testclient geändert, nicht die Haupt-App:

- Drei Aktionen verwenden dieselbe fokussierte `SandboxActionLabel`-View im vorhandenen UI-Modul.
- Gesperrt: Schloss statt blauem Aktionsicon, semantisch neutrale Schrift, ausgeschriebener
  Sperrgrund. Keine alleinige Farbcodierung oder künstlich stark reduzierte Textdeckkraft.
- Abschnitt „Prüfaktionen gesperrt“ erklärt: weder StoreKit-Abfragen noch Käufe; Antippen
  und Kontoauswahl können die Buildsperre nicht aufheben.
- Darstellung unterscheidet Buildsperre, laufenden Vorgang, fehlende Käuferbestätigung
  und noch fehlende Produktvorprüfung. Keine dieser Anzeigen erteilt eine Freigabe.
- VoiceOver-Wert „Gesperrt“/„Verfügbar“, kombinierter lesbarer Text; dekoratives Icon
  nicht separat vorlesen. Stabile Kennungen für die drei Aktionen.

Die ursprünglichen drei `.disabled`-Bedingungen, Aktionen, Bestätigungsdialog,
Kaufpolicy, Journal, Gateway und Speicheradapter bleiben unverändert. Keine neue
Abhängigkeit, Startabfrage, Animation oder automatische StoreKitaktion.
UI-Modul 140 Zeilen, weiter unter dem bestehenden 250-Zeilen-Modulbudget.
Sourceguard zusätzlich auf gemeinsame Sperrdarstellung und erhaltene Bedingungen geprüft.

## Tatsächliche Prüfung

- Offline-Sourceguard grün: elf Swiftmodule, ein unabhängiges Target, null Pakete,
  keine private Freigabedatei, Kaufstandard aus.
- Neuer **unsignierter arm64-Generic-iOS-Build** erfolgreich, null Compilerfehler,
  null Compiler- und Analyzerwarnungen; Swiftwarnungen als Fehler konfiguriert.
- Gebaute Bundle-ID `com.skydown.sandbox-receipt-client`, Run/Ablauf leer,
  Käuferfreigabe `NO`, keine Developer-Signatur.
- Neues Binary statisch disassembliert: Kaufgate weiterhin konstant false
  (`mov w8, #0x0; and w0, w8, #0x1; ret`). Keine Appausführung dafür.
- Originales signiertes Acht-Dateien-Bundle hashidentisch zu
  `dd417766e70218fe4fc3bb0b1af7d1c1c737e1a4454f899ea36ca05e0f87f1b3`.
- 10060-IPA/AAB erneut SHA-256-identisch; Shopgrenzenguard und Whitespacecheck grün.

Neue lokale Clientkennung (19 Dateien, einschließlich README):
`005c02b152203562640cae6ed2a968e696253eeab6d294d64b3f0cdd9b5aed93`.
Der frühere Signierungscheckpoint erwartet ausdrücklich den alten Quellenstand und
weist den geänderten Stand korrekt mit „re-review required“ zurück. Dieser Guard wurde
**nicht** gelockert oder auf den neuen Hash umgeschrieben. Der alte Gerätenachweis gilt
nicht automatisch für die neue UI. Vor einem späteren Einsatz neu prüfen/signieren.

Generierte Dateien ausschließlich auf Yotta:
`/Volumes/SkyOS-Workspace/IDE/AppleSandboxDisabledUI.2QHGrE/`
(`Build.log`, `Build.xcresult`, `DerivedData`, `ModuleCache`).

## Grenzen

Keine erneute funktionale Testsuite oder Simulator-/Geräteausführung freigegeben/gestartet.
Darstellung, Kontrast, Dynamic Type und VoiceOver der **neuen** UI sind daher noch nicht
gerendert bzw. bedient abgenommen; Kompilierung und Quellguard sind kein solcher Nachweis.
Der auf Nash installierte zuvor geprüfte Testclient ist unverändert und zeigt weiterhin
die alte Darstellung. Kein Gerätekontakt für diese lokale Änderung.

Keine Installation, Kauf-/Run-/Kontofreigabe, Signierung, Beleg-/Secret-/Backupabfrage,
Löschung, Restore, Deployment, Commit, Push, GitHub Actions oder Storeänderung.
Build 10060 bleibt geschützt. Ein späterer Kauf wäre unabhängig von dieser UIänderung
erneut ausdrücklich freizugeben.
