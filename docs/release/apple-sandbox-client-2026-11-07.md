# Isolierter StoreKit-Testclient — lokal implementiert, nicht ausgeführt

**Historischer Implementierungsstand.** Nachfolgend wurden die ausdrücklich genehmigten
[lokalen Zustands-/Speichertests und drei erneuten gesperrten Builds](apple-sandbox-client-local-tests-2026-11-07.md)
ausgeführt. Der Client besteht nun aus elf Modulen; die folgenden sechs Module und Fingerprints
bezeichnen den früheren Stand. Kein Appstart, echter Kauf oder Deployment daraus ableiten.

Stand 07.11.2026, Europe/Berlin. [Maschinenlesbarer Nachweis](apple-sandbox-client-2026-11-07.json).
Projekt: [AppleSandboxClient](../../tools/AppleSandboxClient/README.md), getrennt vom App-Target.
Nachfolger der [Sandbox-Testvorbereitung](apple-sandbox-purchase-preparation-2026-11-07.md).
Freigabe: lokal umsetzen, statisch prüfen und kompilieren; **kein Kauf, Aktivierung, Deployment,
Installation, Appstart oder Push**. Kein Store-/Firebase-/Konto-/IAMzugriff in diesem Auftrag.

## 1. Umgesetzt

- Eigenständiges Xcodeprojekt mit genau einem Target und sechs fokussierten Swiftmodulen;
  keine Source-/Target-/Workspace-/Paketreferenz auf die produktive App. Apple-SDKs ausschließlich:
  Foundation, SwiftUI, StoreKit, CryptoKit, Security, Combine. Keine Paketauflösung aus dem Netz.
- Eigene Standard-Bundle-ID `com.skydown.sandbox-receipt-client`, Version `0.0.1 (1)`, iPhone /
  iOS 18.5+. Keine Produktionsversionsänderung oder automatisch aktivierte Signierung. Das
  geteilte Scheme enthält nur Build/Analyze, keine Launch-, Test-, Profile- oder Archive-Aktion.
- Geschlossener Compilervertrag: nur ein künftig ausdrücklich freigegebener physischer
  Debugbuild kann die zweite Prüfung überhaupt erreichen. Release/Simulator bleiben geschlossen.
  Kein Compilefreigabeflag gesetzt, keine private `.local.xcconfig` vorhanden. Run-ID/Datum leer,
  Käuferfreigabe `NO`. Keine URL-, Remote-, Runtime-Environment- oder UI-Abkürzung zur Freigabe.
- Für die spätere separate Freigabe: passende Bundle-ID, feste Creator-Monatskennung, eigene
  Run-UUID, gültige Freigabe bis maximal 24 Stunden, bestätigter eigener Sandboxkäufer und
  aktive Ansicht. Dann verifiziertes `AppTransaction.shared` mit echter Sandbox/Appbindung,
  deutsche Storefront, eindeutiges Monatsprodukt sowie Prüfung bestehender/offener Abos.
- Kauf nur nach eigenem Bestätigungsdialog und frischem Vorabcheck. Atomarer, nicht
  synchronisierbarer Keychainmarker **vor** dem einzigen StoreKit-Kaufaufruf. Abbruch, Pending,
  unklarer Ausgang und Neustart geben keinen zweiten Versuch für denselben Run frei. Keine
  Reset-/Löschfunktion. Wiederaufnahme liest nur passende offene Transaktionen.
- Verifizierte Transaktion muss Sandbox, App, Produkt, Eigentumsart, Menge und lokal erwarteten
  UUID-v5-Kontotoken erfüllen. Kontotoken-Namespace entspricht statisch dem Serververtrag;
  das lokale Testkonto ist **kein** echtes Firebase-Login oder Produktionsnutzer.
- Belegaufnahme maximal 16 KiB JWS / 32 KiB Envelope. Geschützter lokaler Appcontainer,
  Runordner 0700 / Datei 0600, vollständiger Dateischutz und Backupausschluss. Exklusive Anlage,
  keine automatische Konflikt-/Teilfilelöschung oder Überschreibung. Geschützter Readback vor
  `transaction.finish()`. Identischer Beleg kann nach Neustart erneut geprüft/abgeschlossen werden.
- Verständliche native Prüfoberfläche mit gesperrtem Ausgangszustand, Lade-/Bestätigungs-/Pending-/
  Abbruch-/Fehler-/Capturezuständen. Keine Rohbelege, Konto-/Transaktions-IDs oder Tokens im UI,
  keine SDK-Fehlerdumps, Logs, Share-/Clipboard-/Uploadfunktion oder automatische Startabfrage.
  Hintergrundwechsel entwertet Versuche; kurzzeitige Inaktivität einer Systemkaufansicht ist von
  echtem Hintergrund getrennt. Nach jeder asynchronen Grenze bleibt die Kontextprüfung maßgeblich.

## 2. Tatsächliche lokale Prüfung

| Prüfung | Ergebnis |
| --- | --- |
| Projekt-/Plistsyntax | `plutil -lint` erfolgreich |
| Offline-Source-/Projektguard | `node scripts/check_apple_sandbox_client.mjs` erfolgreich, sechs Module / ein Target / null Pakete, Standardfreigabe geschlossen |
| Guardsyntax | `node --check scripts/check_apple_sandbox_client.mjs` erfolgreich |
| Simulator arm64 Debug | Kompilation/Link erfolgreich, Ergebnisbundle `Simulator-Debug-final-v3.xcresult`, 0 Fehler / 0 Warnungen |
| iPhone arm64 Debug | Kompilation/Link erfolgreich, `Device-Debug-final-v3.xcresult`, 0 Fehler / 0 Warnungen |
| iPhone arm64 Release | Kompilation/Link erfolgreich, `Device-Release-final-v3.xcresult`, 0 Fehler / 0 Warnungen |
| Ergebnisartefakte | Info.plists: getrennte Bundle-ID, `0.0.1 (1)`, leere Run-/Ablauffelder, Käuferfreigabe NO |
| Signierung/Abhängigkeiten | iPhonebuilds unsigniert, Simulator nur Linker-Ad-hoc ohne Team; nur Apple-/eigene dynamische Bibliotheken, keine Firebasebibliothek |

SDK/Xcode `27.2` / Build `27B52`, Apple Swift `6.4.2`, Sprachmodus Swift 6 / vollständige
Concurrencyprüfung. Nur generische Buildziele, kein Simulatorboot/-install und kein Appstart.
Alle DerivedData-/Modulcache-/Resultbundleziele explizit auf Yotta unter
`/Volumes/SkyOS-Workspace/IDE/AppleSandboxClient/`. Buildanleitung im Projekt-README.

Der erste Compilelauf scheiterte an StoreKit-Property `quantity` statt `purchasedQuantity`
und einem SwiftUI-ShapeStyle-Ternärtyp. Korrigiert, nicht durch deaktivierte Prüfungen umgangen.
Die frühe iPad-Orientierungswarnung durch Begrenzung dieses Diagnosetargets auf iPhone behoben.
Frühe fehlgeschlagene Ergebnisbundles bleiben erhalten; `*-final-v3` sind die erfolgreichen
abschließenden Nachweise. Der generische Xcode-Zielplatzhalter meldet weiterhin fehlende
OS-Metadaten in der Konsole; das ist kein Compilerfehler und wurde nicht als Gerätetest ausgegeben.

Quellfingerprint des separaten Clients (14 Dateien einschließlich README/Projektkonfiguration):
`59e6c4caf294fefad67c63eff45dcebf4a1cf4857fe8af741f1d81cb375c3d42`.
Der neue Inspector liest nur Quellen und plistet das Projekt; keine Appausführung, SDK-
Initialisierung, Receipt-/Keychain-/Provider-/Kontenoperation daraus ableiten.

## 3. Was ausdrücklich noch nicht nachgewiesen ist

- **Keine funktionalen oder Emulator-/StoreKit-Simulationstests ausgeführt.** Compiler-/Source-
  Guards sind kein Funktions-/Sicherheits-/OS-Nachweis. Neue lokale Zustands-/Adaptertests vor
  Testfreigabe gesondert genehmigen; danach weiterhin keine echten Käufe oder Installation daraus ableiten.
- Noch kein eigener Apple-Sandboxkäufer, keine Signierungs-/Installations-/Kauf-/Belegfreigabe.
  Eine später passende Skydown-Bundle-ID kann die normale App auf einem Gerät ersetzen:
  Datenerhalt und Testgerät separat entscheiden. Keine aktuelle 10060-Installation verändern.
- Käufer-E-Mail ist über diesen StoreKitpfad nicht auslesbar; Bedienerattest ist kein technischer
  Identitätsnachweis. AppTransaction-/Storefront-/Produktverfügbarkeit vor realer Durchführung
  prüfen. Bei fehlender Sandbox-AppTransaction geschlossen bleiben, kein Refresh/Fallback.
- Keychain, Data Protection/Backupausschluss, Absturz-/Neustart, Hintergrund-/Systemsheet-
  Verhalten, Pending und verspätete Antworten sowie Schutz vor doppelten Vorgängen müssen
  praktisch geprüft werden. Kein Versprechen gegen Keychainlöschung, geänderte Signierung,
  Geräte-/Appzurücksetzung, manipulierte Builds oder beliebige OS-/Storeänderungen.
- Kein eigener HTTPtransport oder Firebasepfad. Das ist Source-/Linkage-Isolation, keine
  Netzwerkmessung der Apple-/OS-SDKs bei späterer Ausführung. Keine KI-/Abofreischaltung.
- Kein automatischer Belegexport; später geschützte Containerübernahme und Retention separat
  genehmigen. Kein JWS, Token oder Passwort in Chat/Git ablegen. Bestehendes unsicheres
  Reviewerbootstrap bleibt unbenutzt und unverändert, Rotation/Bereinigung weiter offen.

## 4. Nächste sichere Reihenfolge

1. Gezielte lokale Zustands-/Adaptertests mit Speicher-/StoreKit-Fakes separat freigeben.
2. Eigene unbenutzte Testadresse, Passwortmanager, Testidentität und Testgerät festlegen;
   Kontoanlage und gegebenenfalls private Run-/Signierungskonfiguration separat genehmigen.
3. Kontrollierten passenden Build prüfen, Installation und echten Sandboxversuch ausdrücklich
   freigeben; Standardguard nicht als Abnahme einer absichtlich geänderten Konfiguration ausgeben.
4. Genau einen Testbeleg geschützt aufnehmen, erst danach den [isolierten Apple-Lesecheck](apple-provider-readcheck.request.template.json)
   mit explizitem Sandboxscope und ohne Cloudaktivierung ausführen. Vollständige App-/Runtime-/
   Kaufabnahme bleibt ein weiterer Schritt, 37 vorbereitete Anbieterfälle weiterhin 0 ausgeführt.

## 5. Unberührter Produktivstand

Keine Quelle, Xcodekonfiguration oder Version der normalen App, kein Backend-/Rules-/Rolloutplan
geändert. Nur neuer separater Client, Offline-Guard und Dokumentation. Branch `main`, Basis
`78b2a29275e2a63de4ac06e35c7755ed6d644fd6`, umfangreiches bestehendes WIP erhalten.
Bestehender Runtime-/Rules-/Projektfingerprint der 151 erfassten Dateien bleibt
`d872fa886f174cb0082bf7b5d89443aa78021d31717964f2695c05409487f7ed`.
Originale 10060-IPA/AAB erneut per SHA256 unverändert bestätigt (JSON-Nachweis).
Keine Cloud-/IAM-/Secret-/Konten-/Preis-/Budget-/Storeänderung, kein Kauf, Aktivieren,
Deployment, Installation, Push oder GitHub Actions. Neuer Gesamtstand weiterhin NO-GO.
