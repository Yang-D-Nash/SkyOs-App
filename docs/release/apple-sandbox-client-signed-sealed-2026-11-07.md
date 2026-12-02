# Isolierter Sandboxclient — development-signiert, Kauf bleibt gesperrt

Stand 07.11.2026, Europe/Berlin. [Maschinenlesbarer Nachweis](apple-sandbox-client-signed-sealed-2026-11-07.json).
Nachfolger der [Konto-/Signierungsvorbereitung](apple-sandbox-account-signing-2026-11-07.md).

**Späterer Nachfolger:** [Nash-Geräteabnahme und Datenerhalt vorbereitet](apple-sandbox-device-preparation-2026-11-07.md).
Nash hat 1.0.6 (10058), keinen zugänglichen Datencontainer und noch keinen bestätigten Backup-/
Rückwegnachweis. Kein Ersetzen oder Installieren; dieser Signiernachweis bleibt unverändert.

**Ergebnis:** Ein isolierter iPhone-arm64-Debugclient ist mit dem vorhandenen Development-
Zertifikat signiert. Strenge Signaturprüfung, Zertifikatspinning, Profil-/Berechtigungsabgleich
und Prüfung des tatsächlich kompilierten Kaufgates erfolgreich. Keine Appausführung oder
Installation, kein Kauf, keine Funktions-/Cloudaktivierung oder Bereitstellung. Build 10060 unverändert.

## 1. Artefakt und tatsächlich verwendete Signierung

Artefakt, ausschließlich auf Yotta:

```text
/Volumes/SkyOS-Workspace/IDE/AppleSandboxSignedSealed.S7FpYJ/
  Signed-LocalManaged-DerivedData/Build/Products/Debug-iphoneos/AppleSandboxClient.app
  Signed-LocalManaged-Build.xcresult
  SigningOnly.Sealed.LocalManaged.xcconfig
```

- Getrenntes Projekt `tools/AppleSandboxClient`, unveränderte elf Module und null Pakete.
- Bundle `com.skydown.ios`, Anzeigename `Skydown Sandbox Lab`, Version `0.0.1 (1)`.
  Keine Änderung der Appversion, Quellen oder Binaries des Hauptprodukts.
- Team `F3BNLG6L7P`, tatsächlicher Signer **Apple Development**, kein Distribution-/Ad-hoc-Signer.
  Zertifikat SHA1 `19B6C1EDAE037BE06B7C227EE4A93E5007A9121C` kryptographisch als Leaf gepinnt;
  Apple-Anker und Team zusätzlich geprüft. Privater Schlüssel nur durch den autorisierten
  Signiervorgang verwendet, nicht exportiert, angezeigt oder als Datei abgelegt.
- Eingebettetes Profil `4ebc1b96-fcb9-4d73-b2a0-1a1f0db2ca3e`, explizite App-ID,
  Development/get-task-allow, gültig bis 02.06.2027 16:33:57 UTC. Enthält genau das Signierzertifikat
  und unter drei registrierten Geräten auch das zuvor geprüfte Nash-iPhone. Kein Geräte-UDID im Bericht.
- Automatische **lokale** Auswahl des vorhandenen Xcode-verwalteten Developmentprofils.
  Weder `-allowProvisioningUpdates` noch eine Geräteregistrierungsfreigabe verwendet; kein Profil,
  Zertifikat, Capability, Konto oder Developervertrag erstellt/geändert. Die separate ursprüngliche
  Vorbereitungsdatei mit `CODE_SIGNING_ALLOWED=NO` bleibt unverändert.

Die passende Bundle-ID wird für die vorhandenen Skydown-Sandboxprodukte benötigt. Derselbe
Identifier kann bei einer späteren Installation die normale App ersetzen: **nicht installieren**,
bevor Testgerät, Datenerhalt und eine ausdrückliche Installationsfreigabe feststehen.

## 2. Warum die ersten Läufe nicht als Signaturabnahme zählen

1. `Build.xcresult`: Kompilation erfolgreich, aber Signaturprüfung fehlgeschlagen: **unsigniert**.
   Die über `-xcconfig` geladene Vorbereitungsdatei erzwang weiterhin Signierung NO, trotz separater
   Kommandozeilenwerte. Daher keine Erfolgsmeldung allein aus „Build succeeded“ abgeleitet.
2. `Signed-Build.xcresult`: Signierung tatsächlich eingeschaltet, aber Xcode blockierte den
   manuellen Modus mit dem Xcode-verwalteten Profil. Profil nicht manipuliert, neu erstellt oder
   durch ein Store-/Wildcardprofil ersetzt.
3. `Signed-LocalManaged-Build.xcresult`: Separate signierberechtigte, weiterhin kaufgesperrte
   Konfiguration mit lokalem automatischem Profilmodus verwendet. Build **succeeded**, null
   Compilerfehler/-warnungen und null Analyzerwarnungen. Effektive Buildsettings und tatsächliches
   Artefakt anschließend geprüft. Alle früheren Läufe bleiben zur Nachvollziehbarkeit erhalten.

Xcode 27.2 / 27B52, SDK 27.2, Swift 6.4.2 / Sprachmodus 6. Nur generisches iPhone-Buildziel;
alle DerivedData-/Modulcache-/Ergebnisziele auf Yotta. Keine Simulator-, Test-, Launch-, Archive-,
Export-, Upload- oder Installationsaktion. Der bekannte generische Ziel-OS-Metadatenhinweis
steht weiterhin in der Konsole, ist keine Compilerwarnung und kein Gerätetest.

## 3. Tatsächliche Artefaktprüfung

Neuer **nur lesender** Inspector:

```sh
node scripts/check_apple_sandbox_signed_artifact.mjs \
  /Volumes/SkyOS-Workspace/IDE/AppleSandboxSignedSealed.S7FpYJ/Signed-LocalManaged-DerivedData/Build/Products/Debug-iphoneos/AppleSandboxClient.app \
  /Volumes/SkyOS-Workspace/IDE/AppleSandboxSignedSealed.S7FpYJ/Signed-LocalManaged-Build.xcresult
```

Der Inspector verwendet nur statische lokale Prüfwerkzeuge. Kein erneutes Signieren, Appstart,
StoreKit-Aufruf, Schlüssel-/Passwortread, Installations- oder Deploymentmodus darin.

| Prüfung | Tatsächliches Ergebnis |
| --- | --- |
| Bundleintegrität | `codesign --verify --deep --strict` erfolgreich |
| Erwarteter Signer | Zusätzliche Requirementprüfung mit Apple-Anker, gepinntem Development-Leaf und Bundle-ID erfolgreich |
| Einzelne Binärdateien | Launcher, `AppleSandboxClient.debug.dylib`, `__preview.dylib`: jeweils arm64, streng gültig signiert, gepinnter Development-Leaf und Team |
| Profil | Tatsächlich eingebettetes CMS-Profil dekodiert, UUID/Team/App-ID/Datum/Zertifikat/Nash-Geräteeinschluss abgeglichen; keine Roh-Geräte-IDs ausgegeben |
| Berechtigungen | Exakt vier beanspruchte Entitlementkeys, jeweils vom eingebetteten Profil erlaubt |
| Private Freigabe | Gebaute Info.plist: Run-ID leer, Ablauf leer, Käuferfreigabe NO |
| Kompiliertes Kaufgate | Getter im signierten arm64-Debugbinary statisch disassembliert: `mov w8, #0x0; and w0, w8, #0x1; ret`, also konstant false |
| Abhängigkeiten | Nur Apple-/eigene dynamische Bibliotheken, kein Firebase/Genkit, keine Erweiterung oder private Beleg-/Schlüsselkonfiguration eingebettet |
| Quellen/Projekt | Standardguard grün, unveränderte 19-Dateien-Clientkennung, null Pakete, kein privates `.local.xcconfig`, keine Launch-/Test-/Archiveaktion |

Die vier tatsächlichen Entitlements:

```text
application-identifier: F3BNLG6L7P.com.skydown.ios
com.apple.developer.team-identifier: F3BNLG6L7P
get-task-allow: true
keychain-access-groups: [F3BNLG6L7P.com.skydown.ios]
```

Kein APNs-, Apple-Login-, App-Attest-, iCloud- oder anderes Zusatzrecht aus dem umfangreicheren
Profil übernommen. `get-task-allow` gehört zum Developmentclient, nicht zu einem Storeupdate.
Apple unterscheidet Profil-Berechtigungsfreigaben von tatsächlich beanspruchten Appentitlements;
hier wurden beide verglichen. [Apple TN3125](https://developer.apple.com/documentation/technotes/tn3125-inside-code-signing-provisioning-profiles).
Die strenge lokale Signaturprüfung folgt Apples Code-Signing-Werkzeugen; macOS-Gatekeeper-
Notarisierung wurde nicht als iOS-Abnahme missverstanden.
[Apple Code Signing Guide](https://developer.apple.com/library/archive/documentation/Security/Conceptual/CodeSigningGuide/Procedures/Procedures.html).

## 4. Kauf bleibt technisch gesperrt

Nur das Signieren ist für diesen einen externen Build eingeschaltet. Effektive Swiftbedingungen
bleiben `DEBUG`, ohne `SKYOS_APPROVED_SANDBOX_CAPTURE`. Gebaute Run-/Ablauffelder leer,
Käuferfreigabe NO. Der Sourceguard und die konstant-false-Funktion im konkreten signierten Binary
belegen die geschlossene Ausgangskonfiguration; es wurde kein freigegebener Kaufbuild erzeugt.

Keine StoreKit-Anfrage oder Passwort-/Sandboxanmeldung durchgeführt. Käuferkonto und dessen
Schlüsselbundpasswort aus dem vorigen Auftrag unverändert. Kein Beleg-/Journal-/Firebase-Write.
Das Vorhandensein eines passenden Kontos, einer Developmentsignatur und eines Profils hebt
keine Laufzeitfreigabe auf und erzeugt keinen Transaktionsanker.

## 5. Grenzen und nächste gesonderte Entscheidungen

- Lokale Signaturgültigkeit ist **keine Geräteinstallations-/Start-/Sandbox-/Kaufabnahme**.
  Profilprüfung ist keine frische Portal-Capability-, Online-Revocation- oder Vertragsfreigabe.
  Der im vorigen Auftrag beobachtete Vertragshinweis bleibt vom Owner zu prüfen; hier keine
  Browser-/Vertragsaktion oder erneute Portalbestandsprüfung.
- Keine aktuelle Geräte-Keychain-/Data-Protection-/Backup-/Crash-/AppTransaction-/Produktabfrage.
  Die früheren 86 lokalen Zustands-/Speicherfälle wurden nicht erneut ausgeführt und ersetzen
  diese Geräte-/StoreKitprüfung nicht. Der neue Inspector ist statisch, kein Funktionstest.
- Nächster Schritt benötigt eigene Geräte-/Datenerhalt-/Installationsentscheidung. Ein später
  weiterhin gesperrter Gerätecheck kann noch keinen Kauf ausführen. Echte Sandboxverfügbarkeit,
  Käuferwahl und spätere kurze Run-/Kauffreigabe bleiben eigenständige Entscheidungen.
- Kein JWS-/Secret-/Kontotoken-/Passwortexport. Die gleiche Bundle-ID und Keychaingruppe sind
  kein vollständig isolierter Gerätespeicher; eigene Servicenamen ersetzen keinen Datenerhaltplan.

## 6. Integritätsnachweise und Produktivstand

Gesamtes signiertes Bundle: acht Dateien, Fingerprint über sortierte relative Pfade und SHA256
aller Dateien (einschließlich CodeResources und eingebettetem Profil):
`dd417766e70218fe4fc3bb0b1af7d1c1c737e1a4454f899ea36ca05e0f87f1b3`.
Die bloße Launcherkennung reicht nicht: Die tatsächliche Appimplementierung liegt im signierten
Debug-Dylib; dessen SHA256 ist ebenfalls im JSON erfasst.

Clientquellen unverändert `dcd79ebb017dd17807f89508a142ab386a5c4a9d81289e3b64a7cadac4b782e8`.
Runtime-/Rules-/Projektumfang unverändert `d872fa886f174cb0082bf7b5d89443aa78021d31717964f2695c05409487f7ed`
(151 Dateien). `main`, HEAD `78b2a29275e2a63de4ac06e35c7755ed6d644fd6`; vorhandenes WIP erhalten.
Nur separater Artefaktinspector und Dokumentation im Repository ergänzt. Haupt-App, Backend,
Rules und Standardkonfiguration des Testclients nicht geändert.

Original-Build 10060 nochmals per SHA256 bestätigt:

- IPA `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`
- AAB `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`

Kein Kauf, Installation, Start, App-/Cloudaktivierung, Deployment, Push, Commit, Actions,
Budget-/Store-/IAM-/Secret-/Kontenänderung. 37 vollständige echte Anbieterfälle weiter null;
Gesamtrelease weiter **NO-GO**. Das getrennte Gate „signierter und weiterhin gesperrter Client“
ist für den dokumentierten lokalen Umfang abgeschlossen.
