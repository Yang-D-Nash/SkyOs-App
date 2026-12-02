# Eigener Apple-Sandboxkäufer und Signierung — vorbereitet, kein Kauf

Stand 07.11.2026, Europe/Berlin. [Redigierter maschinenlesbarer Nachweis](apple-sandbox-account-signing-2026-11-07.json).
Nachfolger der [86 lokalen Zustands-/Speichertests](apple-sandbox-client-local-tests-2026-11-07.md).

**Späterer Nachfolger:** [Development-signierter, weiterhin gesperrter Client](apple-sandbox-client-signed-sealed-2026-11-07.md)
inzwischen lokal erstellt/geprüft. Der untenstehende manuelle Profilmodus war nur Vorbereitung:
Xcode verlangte für das Xcode-verwaltete vorhandene Profil später lokale automatische Auswahl.
Vorbereitungsdateien und Quellen bleiben unverändert; weiterhin kein Kauf, Start oder Installation.

**Ergebnis:** Ein eigener Sandboxkäufer ist angelegt und zurückgelesen. Vorhandenes Development-
Zertifikat, explizites Appprofil und Zielgerät passen zusammen. Eine separate Signierungskonfiguration
liegt vorbereitet auf Yotta, ist aber nicht im Projekt eingebunden und lässt Signierung/Käufe aus.
Keine Installation, Kauf-, Geräte-, Signatur- oder vollständige Anbieterabnahme daraus ableiten.

## 1. Auftrag und tatsächliche Änderungen

Der Auftrag umfasst eigenes Sandboxkonto und passende Signierungsvorbereitung. Nach Rückfrage
hat der Owner die Auswahl einer eigenen Testadresse delegiert und sich in Chrome angemeldet.
Die bestehende Skydown-Kontaktadresse wurde durch einen neuen zweckgebundenen Plus-Alias
ergänzt; kein fremder Tester, Teamkollege oder bestehender Apple-Account wurde dafür verändert.

Tatsächlich geschrieben:

- Genau **ein** Apple-Sandboxkonto, Anzeigename **Skydown Sandbox**, Storefront **DEU / Deutschland**.
- Genau ein eigenes, nicht synchronisierbares Passwortobjekt im lokalen Mac-Schlüsselbund.
- Lokale Vorbereitungsdateien auf Yotta sowie dieser Bericht; keine Produktionsquelle geändert.

Keine produktive Apple-/Firebase-Kontoanlage, Rolle, Appberechtigung oder KI-/Abo-/Serverfreigabe.
Sandboxkontoanlage ist eine echte externe Vorbereitungsänderung, nicht bloß eine lokale Simulation.
Es wäre deshalb falsch, diesen Auftrag pauschal als „null externe Schreibvorgänge“ auszugeben.

## 2. Konto und sichere Passwortablage

Apple erlaubt eigenständige Sandboxkonten und Plus-Aliase; die verwendete Adresse darf keinem
normalen Apple-Account zugeordnet sein. Vorhandene persönliche Apple-Accounts bleiben unberührt.
[Apple: Sandboxkonto erstellen](https://developer.apple.com/help/app-store-connect/test-in-app-purchases/create-a-sandbox-apple-account/).

Das neue Passwort wurde mit dem Betriebssystem-Zufallsgenerator ausschließlich im Arbeitsspeicher
erzeugt, einmal als eigenes Generic-Password-Objekt gespeichert und sofort bytegleich zurückgelesen.
Keine Passwortdatei, kein Chat-/Git-/Clipboardeintrag, kein Shellargument mit Passwortwert und
kein Übernehmen eines alten Reviewpassworts. Übergabe an die angemeldete Apple-Seite ausschließlich
über eine Prozesspipe; kein Passwort-/SDK-/Interpreterdump. Keine bestehenden Schlüsselbundeinträge
überschrieben oder gelöscht. Die Käuferfreigabe des StoreKit-Testclients wurde nicht gesetzt.
Keychain-Anlageparameter: Synchronisierung aus, `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`
angefragt. Nachgewiesen sind erfolgreiche Anlage und Datenreadback, keine eigenständige
Abnahme der Accessibility-Semantik des verwendeten macOS-Schlüsselbundbackends.

Auf dem Mac in der **Schlüsselbundverwaltung** nach dem Label suchen:
`Skydown Apple Sandbox Test 2026-11-07`.
Service: `com.skydown.apple-sandbox.credentials.20261107`.
Account-/Aliaszuordnung liegt zusätzlich ohne Passwort außerhalb von Git:
`/Volumes/SkyOS-Workspace/IDE/AppleSandboxAccountPreparation.tbnhQI/OwnedSandboxAccount.prepared.json`.
Der übergeordnete temporäre Ordner hat 0700, die Zuordnungsdatei 0600. Kein separates Postfach
angelegt, kein E-Mailversand oder Zustell-/Sandboxlogin-Test durchgeführt. Schlüsselbund und
Metadatendatei sind keine automatisch bestätigte externe Sicherung; nichts davon bereinigen,
bevor sichere Aufbewahrung und der spätere Testabschluss geklärt sind.

Die Anlage wurde genau einmal abgeschickt. Die Apple-Ressourcenanzeige meldete HTTP 200 für
die Anlage, die Oberfläche zeigte danach zunächst weiterhin den leeren Erstellungszustand.
**Kein erneutes Anlegen:** Den bereits beobachteten Listen-GET einmal lesend verwendet,
exakten eigenen Alias/Name/Region bestätigt, dann die Seite neu geladen. Der eigene Datensatz
ist anschließend auch als sichtbare Tabellenzeile vorhanden. HTTP 200 allein wäre kein ausreichender
Erfolgsbeleg gewesen. Keine fremden Konten verändert, keine Historie gelöscht oder erneuert.

## 3. Tatsächlicher Signierungsabgleich

| Merkmal | Frischer lokaler Befund |
| --- | --- |
| Team | `F3BNLG6L7P`, auch als OU im Development-Zertifikat bestätigt |
| Development-Identität | In `security find-identity -v -p codesigning` als gültig mit zugehöriger Schlüsselidentität vorhanden; Zertifikat SHA1 `19B6C1EDAE037BE06B7C227EE4A93E5007A9121C` |
| Zertifikatszeitraum | 02.06.2026 16:23:52 UTC bis 02.06.2027 16:23:51 UTC |
| Passendes lokales Profil | `iOS Team Provisioning Profile: com.skydown.ios`, UUID `4ebc1b96-fcb9-4d73-b2a0-1a1f0db2ca3e` |
| Appbindung | `F3BNLG6L7P.com.skydown.ios`, explizit, kein Wildcard-Appprofil |
| Profiltyp | `get-task-allow: true`, drei registrierte Geräte; enthält das genannte Development-Zertifikat |
| Profilablauf | 02.06.2027 16:33:57 UTC |
| Zielgerät | „iPhone von Yang D. Nash“, iPhone 16 Pro / iOS 27.0.1, lokal verfügbar; Geräte-ID nur im Speicher mit Profil verglichen, nicht im Bericht offengelegt |
| Abgrenzung Distribution | Ebenfalls vorhandenes Storeprofil hat `get-task-allow: false`, keine registrierten Geräte und andere Zertifikate; nicht als Developmentprofil ausgewählt |

Die Kennung im persönlichen Zertifikatsnamen ist nicht die Team-ID: maßgeblich sind Team-OU,
Profilteam, Appbindung und enthaltene Zertifikatsidentität. Keine privaten Signierschlüssel
exportiert, kein neues Zertifikat/Profil beantragt, widerrufen oder heruntergeladen.

Apple verlangt für echte Sandboxprodukte die passende registrierte Bundle-ID und ein gültiges
Profil mit expliziter Appbindung; eine beliebige neue Test-Bundle-ID liefert nicht automatisch
die Skydown-Produkte. [Apple TN3186](https://developer.apple.com/documentation/technotes/tn3186-troubleshooting-in-app-purchases-availability-in-the-sandbox).
Die lokale Profil-/Identitätsprüfung ist keine erneute Online-Capability-, Revocation- oder
tatsächliche Signaturabnahme. Die App-ID-/IAP-Portalrechte vor dem späteren Signieren erneut prüfen.

## 4. Inaktive lokale Signierungsvorbereitung

Dateien außerhalb von Git:

- `/Volumes/SkyOS-Workspace/IDE/AppleSandboxSigningPreparation/SandboxSigning.prepared.xcconfig`
- `/Volumes/SkyOS-Workspace/IDE/AppleSandboxSigningPreparation/SandboxSigning.prepared.entitlements`

Konfiguration: eigenes isoliertes Projekt, Bundle `com.skydown.ios`, festes Team/Development-
Zertifikat/Profil, manueller Modus. Nur minimale vorgesehene Developmententitlements: App-ID,
Team-ID, `get-task-allow` und eigener App-Keychainzugriffsbereich. Keine APNs-, Apple-Login-,
App-Attest-, iCloud- oder Firebaseintegration aus dem umfangreicheren Profil kopiert.
Das Profil kann solche Berechtigungen erlauben; daraus folgt keine Nutzung durch den Client.
Die vier vorbereiteten Entitlementwerte wurden zusätzlich gegen das ausgewählte lokale Profil
verglichen, einschließlich erlaubtem Keychainbereich, Team und enthaltenem Zertifikat.

`xcodebuild -showBuildSettings -json` hat diese externe Datei erfolgreich eingelesen und die
erwarteten Bindungen bestätigt. **Keine `build`-, `codesign`-, Provisionierungs-, `archive`-,
Installations- oder Startaktion ausgeführt.** `CODE_SIGNING_ALLOWED=NO`, kein Kauf-Compilerflag,
Run-/Ablaufwerte leer, Käuferfreigabe NO. Die Standard-Bundle-ID und Konfiguration des eingecheckten
Testclients bleiben unverändert; kein `.local.xcconfig` im Projekt angelegt. Kein automatisch
ausführbarer Kaufstart und keine vorbereitete Runfreigabe aus einem Konto-Setup ableiten.

Gleiche Bundle-ID bei späterer Installation kann die normale App ersetzen und ihren Container
beeinflussen. Der gleiche App-Keychainbereich ist kein isolierter Ersatz für Gerätedatenschutz:
der Testclient hat eigene Servicenamen, aber eine Installation muss weiterhin gesondert samt
Datenerhalt/Testgerät entschieden werden. „Noch nicht installiert“ ist hier eine wesentliche Grenze.

## 5. Noch zu erledigen — keine stillen Freigaben

1. Apple-Konsole zeigt aktuell erneut **Apple Developer Program License Agreement Updated**.
   Status/erforderliche Zustimmung durch Account Holder selbst prüfen; keine Zustimmung ausgeführt.
   Der Hinweis wurde beobachtet, nicht als neuer rechtlicher Vertragsstatus autoritativ bewertet.
2. Vor späterer Signierung frische Portal-/Profil-/Zertifikats- und isolierte Entitlementprüfung;
   danach gesondert einen weiterhin gesperrten signierten Client erstellen/prüfen. Ein erfolgreicher
   Buildsettings-Abgleich ist noch kein erfolgreich signiertes Binary.
3. Testgerät/Datenerhalt, Installation und Sandboxlogin gesondert freigeben. Keinen persönlichen
   iCloud-Account abmelden. Apples Development-Sandbox-Verhalten und Verfügbarkeit einer
   verifizierten Sandbox-AppTransaction vor einem Kauf prüfen; fehlender Nachweis bleibt Blocker.
   [Apple: Development-/Sandbox-Test](https://developer.apple.com/documentation/storekit/testing-in-app-purchases-with-sandbox).
4. Erst später eigene kurze Runfreigabe und genau einen Creator-Monatsversuch ausdrücklich
   genehmigen. Keine automatische Wiederholung, kein Production-/Xcode-Sandboxfallback.
5. Erst nach sicherer Belegaufnahme den separaten einmaligen Apple-Status-Lesecheck durchführen.
   Dieses Sandboxkonto ist weder Firebase-UID noch Transaktionsanker oder Beweis eines Appabos.

Vorhandene 86 lokale Fälle wurden nicht erneut ausgeführt; kein neuer funktionaler iOS-/StoreKit-
Test. Nur der lokale Passwort-Vorbereitungshelfer wurde mit Swift 6 kompiliert und einmal ausgeführt,
nach Korrektur eines veralteten Keychain-UI-Parameters. Der Helfer enthält keinen StoreKit-/Firebase-
oder Signierungspfad und speichert keinen Passwortwert in seiner Quelle. Prüfartefakte bleiben auf Yotta.

## 6. Unveränderter Produktivstand

Clientfingerprint weiterhin `dcd79ebb017dd17807f89508a142ab386a5c4a9d81289e3b64a7cadac4b782e8`
über 19 Dateien; Sourceguard grün. Runtime-/Rules-/Projektfingerprint weiterhin
`d872fa886f174cb0082bf7b5d89443aa78021d31717964f2695c05409487f7ed` über 151 Dateien.
Branch `main`, HEAD `78b2a29275e2a63de4ac06e35c7755ed6d644fd6`, vorhandenes WIP erhalten.
Original-10060-IPA/AAB erneut per SHA256 unverändert bestätigt; keine Veröffentlichung oder
Storeänderung an dieser Version. Keine neuen Preise, Budgets, Firebase-/IAM-/Secretänderungen,
Käufe, signierten Clients, Installationen, Aktivierungen, Deployments, Commits, Pushs oder Actions.
37 vollständige Anbieterfälle weiterhin nicht ausgeführt; Gesamtfreigabe bleibt **NO-GO**.
