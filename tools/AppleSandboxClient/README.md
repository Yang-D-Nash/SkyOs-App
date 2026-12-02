# Skydown Apple Sandbox Client — lokaler, gesperrter Belegtest

Eigenständiges **Build-only**-Xcodeprojekt. Keine Produktionsdatei oder Paketabhängigkeit,
kein Firebase, Genkit, Server-API-Key, Upload, Analytics, Login oder Entitlementwrite.
Nicht mit dem normalen App-Target oder einem Storeupdate verwechseln.

Aktualisierung 08.11.2026: Der vorherige signierte, unveränderte Client wurde nach eigener
Freigabe auf Nash installiert und gesperrt geprüft; siehe
[Gerätenachweis](../../docs/release/apple-sandbox-sealed-device-check-2026-11-08.md).
Die folgenden ursprünglichen Nichtausführungsangaben beziehen sich auf die Vorbereitung.
Die aktuelle **lokale UI-Revision** zeigt gesperrte Aktionen mit neutraler Schrift,
Schloss statt aktivem Aktionsicon, ausgeschriebenem Sperrgrund und VoiceOver-Wert „Gesperrt“.
Kein Freischalten durch Antippen. Die ursprünglichen `.disabled`-Bedingungen, Policy und
Kaufpfade bleiben unverändert. Dieser neue Quellenstand ist **nicht** auf Nash installiert.
Der alte signierte Quellencheckpoint gilt nicht automatisch für diese UI-Revision;
seinen Fingerprintguard nicht abschalten oder auf den neuen Stand umschreiben.

## Was dieser Stand erlaubt

Quellen lesen, statisch prüfen und **ohne Developer-Signierung kompilieren**. Der Simulatorlinker
kann eine lokale Ad-hoc-Signatur ohne Teamidentität erzeugen; das ist keine Applefreigabe.
Kein Start, keine Installation,
Kontoanlage, Sandboxanmeldung, Produktabfrage, Kauf oder Belegaufnahme ist aus der bloßen
Existenz dieses Projekts freigegeben. Das gemeinsame Scheme enthält keine Launch-/Test-/
Archive-Aktion. Die erstellte App wurde nicht ausgeführt.

Zusätzlich ausdrücklich freigegeben und ausgeführt: isolierte lokale Zustands-/Speichertests
mit synthetischen Antworten. Sie starten nur ein separates macOS-Kommandozeilenprogramm,
nicht diese App. StoreKit, echte Keychain, Geräte-Dateischutz und Firebase werden dabei
nicht eingebunden. Das ist keine Kauf-, Geräte- oder Anbieterabnahme.

Standardwerte:

- Bundle-ID `com.skydown.sandbox-receipt-client`, Version `0.0.1 (1)`, iPhone / iOS 18.5+.
- Codesigning aus. Keine privaten Runwerte, keine lokale Freigabedatei vorhanden.
- Compilerfreigabe fehlt; Release und Simulator können den Kaufpfad nie freigeben.
- Selbst ein zukünftiger freigegebener Debug-Gerätebuild benötigt passende App-ID, eine
  eigene Run-UUID, maximal 24 Stunden gültige UTC-Freigabe, bestätigten eigenen Sandboxkäufer,
  aktive Ansicht und echte verifizierte Apple-Sandbox mit Storefront Deutschland.
- Für echte Skydown-Produkte wird später eine gesondert signierte passende Bundle-ID benötigt.
  Das kann auf einem Gerät dieselbe App ersetzen: vorher Datenerhalt und Installation autorisieren.

## Aufbau

| Datei | Verantwortung |
| --- | --- |
| `SandboxPolicy.swift` | Feste App-/Produkt-/Umgebungsgrenzen, geschlossene Build-/Runfreigabe, lokaler UUID-v5-Kontotoken |
| `SandboxCaptureContracts.swift` | SDK-freie Ports, Produkt-/Ergebnisvertrag, begrenzte kontogebundene Belegstruktur |
| `AttemptJournal.swift` | Exklusive Reservierungsregel vor Kauf über Speicherport, kein Reset-/Löschpfad |
| `DeviceKeychainStorage.swift` | Einziger echter Security-/Keychainadapter, lokale atomare Anlage |
| `ProtectedReceiptStore.swift` | Begrenzter Belegcodec, Konflikt-/Wiederaufnahmevertrag, Readback vor Abschluss |
| `LocalReceiptFiles.swift` | Exklusive Dateianlage, Größen-/Typ-/Pfadprüfung und Backupausschluss |
| `DeviceReceiptProtection.swift` | Echter iOS-Dateischutz und Prüfung der Dateirechte |
| `SandboxStoreKitGateway.swift` | StoreKit-IO, echte Sandbox-/Produkt-/Signatur-/Kontobindung, begrenzte vorhandene Vorgänge |
| `SandboxCaptureStore.swift` | Bestätigung, Einmalversuch, Vordergrund-/Generationsfence, explizite Wiederaufnahme |
| `SandboxClientApp.swift` | Verständliche native Form, Zustände und Bestätigungsdialog; keine Beleg-/Tokenanzeige |
| `SandboxClientComposition.swift` | Ausschließlich gesperrte reale Geräteadapter am App-Einstieg verdrahten |

Kein automatisches `.task`-Laden, Listener, Scheduler, `AppStore.sync`, Receipt-Refresh,
SDK-Fehlerdump, Teilen oder Clipboard. Apple-SDKs können bei einer **späteren freigegebenen
Ausführung** eigene Infrastruktur verwenden; diese Buildprüfung ist keine Netzwerkmessung.

## Nur kompilieren — SSD-Pfade verwenden

Vom Repositoryroot, ohne Simulator zu booten oder die App zu starten:

```sh
node scripts/check_apple_sandbox_client.mjs
xcodebuild -project tools/AppleSandboxClient/AppleSandboxClient.xcodeproj \
  -scheme AppleSandboxClient -configuration Debug -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath /Volumes/SkyOS-Workspace/IDE/AppleSandboxClient/Device-Debug \
  -disableAutomaticPackageResolution -skipPackageUpdates \
  CODE_SIGNING_ALLOWED=NO ARCHS=arm64 \
  CLANG_MODULE_CACHE_PATH=/Volumes/SkyOS-Workspace/IDE/AppleSandboxClient/ModuleCache \
  SWIFT_MODULE_CACHE_PATH=/Volumes/SkyOS-Workspace/IDE/AppleSandboxClient/ModuleCache build
```

Kein `run`, `test`, `archive`, `install`, automatisches Provisioning oder Provideraufruf.
Der Offline-Guard prüft die unveränderte geschlossene Ausgangskonfiguration; eine spätere
private Freigabe ist absichtlich kein grüner Standardguard mehr. Nicht den Guard abschalten,
um eine unfreigegebene Variante als sicher auszugeben.

## Gezielte lokale Zustands- und Speichertests

```sh
bash scripts/tests/run-apple-sandbox-client-local.sh
```

Der explizite Quellenumfang des Testprogramms enthält nur die echten Policy-/Ablauf-/Codec-/
Dateiregeln und Speicherfakes. Kein echter Gateway, Geräte-Keychainadapter, iOS-Protectionadapter,
App-Einstieg oder UI. Swift 6 mit vollständiger Concurrencyprüfung und Warnungen als Fehlern;
direkte StoreKit-/Security-/Firebase-/Genkit-Linkage wird vor Ausführung abgewiesen.

86 Fälle: 31 Policy-, 35 Ablauf-, 14 Speicher- und sechs echte temporäre Dateitests auf Yotta.
Abgedeckt sind unter anderem Zeitgrenzen nach wartenden Vorprüfungen, Doppeltippen, 64 parallele
Reservierungen im Speicherfake, Pending/Timeout/Wiederaufnahme, Kontextwechsel, Speicherfehler,
Konflikt-/Teildateien und 16 konkurrierende Dateischreiber. Eine rekonstruierte Storeinstanz ist
kein echter Prozessabsturz oder Geräteneustart. Synthetische Belege haben keine Apple-Signatur.

Artefakte bleiben in einem eigenen `mktemp`-Ordner unter
`/Volumes/SkyOS-Workspace/IDE/AppleSandboxClient-LocalTests.*/`: Testbinary, Modulcache,
synthetische Fixtures und `summary.json`. Kein Gerätecontainer und keine echten Daten.
POSIX-Rechte/Dateiexklusivität sind lokal geprüft; iOS Data Protection, Backupausschluss auf
Gerät, reale Keychain-CAS und Apple-SDK-Verhalten sind dadurch **nicht** nachgewiesen.

## Schutzverhalten und Grenzen

Der vor StoreKit angelegte Keychainmarker ist lokal, nicht synchronisierbar und nur bei
entsperrtem Gerät verfügbar. Er bleibt nach Abbruch/Pending/Fehler bestehen; Doppeltippen und
Neustart bieten keinen neuen Kaufpfad für denselben Run. Keine globale Exactly-once-Garantie
gegen Gerätezurücksetzung, Keychain-/Signierungsänderung oder manipulierte Builds behaupten.

Ein passender verifizierter Sandboxbeleg wird unter `Library/Application Support/AppleSandboxCapture/`
im Appcontainer gespeichert: Runordner 0700, Datei 0600, vollständiger Dateischutz, vom Backup
ausgeschlossen. Größenbegrenzung, exklusive Anlage und Readback vor `finish()`. Teil-/Konfliktdateien
bleiben geschützt zur Prüfung erhalten, werden nicht automatisch gelöscht/überschrieben.
Die Wiederaufnahme darf denselben Beleg erneut sicher prüfen und abschließen, niemals neu kaufen.

Einzige Belegdatei je Run: `receipt.json`. Enthält sensible JWS-/Transaktions-/lokale Testidentitäts-
daten, keine Applepasswörter oder Serverkeys. Keine Freigabe für Chat, Git, Clipboard oder Cloud.
Auch nach erfolgreichem Capture werden weder KI noch Apprechte freigeschaltet. Gezielte spätere
Containerübernahme/Retention/Löschung brauchen einen sicheren, ausdrücklich genehmigten Ablauf.

Vor Kauf werden verifiziertes `AppTransaction.shared`, feste App-/Sandboxidentität und Storefront
verlangt. Fehlende AppTransaction ist ein Blocker, kein Anlass für Refresh oder Productionfallback.
Die Sandbox-Käufer-E-Mail ist über diese APIs nicht verfügbar: Käuferwahl bleibt ausdrückliche
Bedienerbestätigung, **kein** programmatischer Identitätsnachweis. StoreKit-Unterbrechung kann
unklar bleiben; nur offene Vorgänge prüfen, keine automatischen Retries oder Prozentfortschritte.

## Noch nicht freigegeben oder abgenommen

Keine echte OS-Sicherheits-/Keychain-/Crash-/StoreKit-/Kauf-/Geräte-/Netzwerkprüfung dieses
Clients ausgeführt. Lokale Funktionsprüfungen sind auf die oben genannten synthetischen Adapter
und temporären Mac-Dateien begrenzt. Eigene Testadresse, Käuferkonto und Runfreigabe fehlen weiterhin. Reale
Sandboxumgebung, Protected-Data-Verhalten, Käuferwechsel, Appwechsel, Wiederaufnahme und
echte Belegaufnahme müssen nach separater Test-/Installationsfreigabe geprüft werden.

Vor einem echten Versuch zusätzlich Konto-/Geräte-/Signierungsentscheidung, spätere private
Freigabekonfiguration und Buildprüfung sowie den separaten Kaufauftrag bestätigen. Keine
Schritte zum Aktivieren in diesem README automatisieren. Die `.example.xcconfig` bleibt leer;
`Config/*.local.xcconfig` ist ignoriert und wird nicht als Beleg in Git übernommen.

Weiterführend: [Testkaufplan](../../docs/release/apple-sandbox-purchase-preparation-2026-11-07.md),
[Implementierungs-/Buildnachweis](../../docs/release/apple-sandbox-client-2026-11-07.md).
Aktuell: [Zustands-/Speicherabnahme und neue Builds](../../docs/release/apple-sandbox-client-local-tests-2026-11-07.md).
