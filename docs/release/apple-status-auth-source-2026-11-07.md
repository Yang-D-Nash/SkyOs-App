# Apple-Statusquelle — serverseitige Authentifizierung

Spätere Nachfolger: [historische Read-only-Vorabprüfung](apple-provider-preflight-2026-11-07.md),
[danach genehmigte Key-/Secretanlage, deaktiviert](apple-iap-secret-provisioning-2026-11-07.md),
[Runtimezugriff und Aktivierungsplan](apple-runtime-access-2026-11-07.md). Die untenstehenden Tests
bleiben lokale Nachweise, nicht echte Anbieterabnahme; kein Deployment oder aktivierter Statusabruf.

Stand 07.11.2026, Europe/Berlin; Umsetzung/Prüfung begonnen am 06.11.2026.
**Lokal angebunden und mit simulierten Antworten geprüft, nicht live freigegeben.**
Keine echten Zugangsdaten gelesen, angelegt oder verändert; kein Apple-/Firebaseaufruf,
Deployment, Gitpush, Storevorgang, Installation, Budgetanstieg oder neues natives Paket.
Originale 10060-Artefakte unverändert.

Der vorher ungebundene Reader ist jetzt im tatsächlichen Composition Root verdrahtet.
Das schließt die lokale Verdrahtungslücke, nicht die reale Rechte-/Credential-/Anbieterabnahme.
Ohne gültiges, ausdrücklich aktiviertes Serversecret bricht die Quelle sicher ab. Der neue
Apple-Sync darf vor dieser Freigabe weiterhin nicht auf den Liveserver deployed werden.

## 1. Authentifizierter Pfad

1. Bestehender Callable prüft App Check, Authentifizierung, Kontolifecycle und konfigurierte Produkte.
2. Aktueller Status-Sync wählt nur den bereits verifizierten/eigenen Appleanker und die freigegebene Umgebung.
3. `appleStatusCredentials.value()` lädt erst jetzt das funktionsgebundene Serversecret.
4. Strikte Konfiguration und P-256-Private-Key-Prüfung, anschließend neuer ES256-JWT mit fünf Minuten Laufzeit.
5. Begrenzter GET auf den festen passenden Applehost; Token nur im Authorization-Header.
6. Transaktions-/Renewalprüfung, UID-/Produkt-/Umgebungsbindung und bestehender atomarer Store.

Kein JWT, Private Key oder Secretinhalt wird aus der Clientanfrage übernommen, an den Client
zurückgegeben, ins Datenmodell geschrieben oder von den neuen Modulen geloggt. Kein Dateisuch-,
dotenv-, Finance-Token- oder Clientbelegfallback. Keine zusätzlichen npm-Abhängigkeiten.

Apple dokumentiert ES256 sowie `kid`, `iss`, `iat`, `exp`, `aud` und `bid`. Unser JWT verwendet
`appstoreconnect-v1`, die exakt gebundene Bundle-ID und 300 Sekunden Laufzeit; die Signatur ist
JOSE-kompatibles P1363 mit 64 Bytes. Die lokale Signaturprüfung verwendet temporäre Testschlüssel,
keine echte Appleberechtigung.
[Apple JWT-Vertrag](https://developer.apple.com/documentation/appstoreserverapi/generating-json-web-tokens-for-api-requests),
[Node-22-Signaturformat](https://nodejs.org/docs/latest-v22.x/api/crypto.html#cryptosignalgorithm-data-key-callback).

## 2. Secretvertrag, nur für spätere genehmigte Einrichtung

Referenz: **`APPLE_STATUS_CREDENTIALS`**, im Code nur für `syncIosAiSubscriptionStatus` gebunden.
`defineSecret` hält den JSONtext als String; der eigene begrenzte Parser validiert ihn vor Nutzung.
Die reine Quellcodedeklaration hat kein Secret erstellt oder dessen Existenz geprüft.

| Feld | Geprüfter Vertrag |
| --- | --- |
| `schemaVersion` | Zahl `1` |
| `enabled` | Nur boolesch `true` aktiviert; fehlend/false/Stringwert aktiviert nichts |
| `purpose` | Exakt `app_store_server_api`, keine stillschweigende Finance-Konfiguration |
| `environment` | Exakt passende `Production` oder `Sandbox`; Secret allein schaltet Sandbox nicht frei |
| `bundleId` | Exakt die serverseitig verwendete Bundle-ID |
| `appAppleId` | Positive sichere Ganzzahl, exakt die serverseitig verwendete App-ID |
| `issuerId` | Apple-Issuer im UUID-Format; reale Zuordnung separat bestätigen |
| `keyId` | Zehn Großbuchstaben/Ziffern; reale Zuordnung zum freigegebenen Schlüssel separat bestätigen |
| `privateKeyPEM` | Unverschlüsselter PKCS8-PEM-Private-Key, EC `prime256v1`/P-256; keine RSA-/P-384-/Ed25519-Ausweichsignatur |

Maximal 16 KiB JSONtext und 8 KiB PEMtext. Unbekannte Felder, fremde App/Umgebung,
Endpoint-Overrides und falsche Datentypen werden abgelehnt. PEM-Zeilenumbrüche müssen gültig
JSONkodiert sein; keine echten Werte in Chat, Git, Shell-History oder Prüflogs kopieren.

Ein ausgeschalteter Wert kann ohne Schlüsselmaterial so aussehen:

```json
{"schemaVersion":1,"enabled":false}
```

Die Zweckangabe ist ein lokaler Konfigurationsvertrag, kein kryptographischer Nachweis von
Apple-Rechten. Passende IAP-Keyart, Issuer, Key-ID, App, Runtimezugriff und tatsächliche API-
Berechtigung müssen später gegen die echte Umgebung abgenommen werden. Vorhandene Upload-/
Finanzbericht-Zugangsdaten werden nicht automatisch wiederverwendet.
[Apple API-Schlüssel](https://developer.apple.com/documentation/appstoreserverapi/creating-api-keys-to-authorize-api-requests).

## 3. Initialisierung, Rotation und Abschalten

`apple-status-source.js` verbindet den injizierten Tokensupplier mit dem vorhandenen begrenzten
HTTPclient. `apple-status-auth.js` prüft und signiert; es liest keine Dateien/Umgebungsvariablen
direkt und initialisiert keinen Provider-SDK. Der Root übergibt nur den verzögerten Secretcallback.
Auch der vor der Secretdeklaration konstruierte Reader greift beim Modulstart noch nicht darauf zu.

Jede Anfrage liest den bereitgestellten Credential-Snapshot und erzeugt ein Token neu; kein
zusätzlicher Anwendungs-Key-/Tokencache. Das bedeutet nicht, dass Cloud-Secretänderungen sofort
alle warmen Instanzen erreichen: referenzierende Funktionen müssen den freigegebenen neuen
Secretstand übernehmen. Revisions-/IAM-Readback und sichere Rotation gesondert durchführen.
Keine automatische Secretanlage oder IAM-Erweiterung aus diesem Auftrag.
[Firebase Secretbindung und Aktualisierung](https://firebase.google.com/docs/functions/config-env?gen=2nd#secret_parameters).

`enabled=false` stoppt neue Authentifizierungen, ersetzt aber keine Prüfung bereits laufender
Anfragen und widerruft schon ausgegebene JWTs nicht rückwirkend. Ein echter Keywiderruf und
Rollout/Readback sind eigene Betreiberaktionen. Secretwerte niemals pauschal anzeigen oder löschen.

## 4. Sicherheit und Kosten bleiben begrenzt

- Nur der vorhandene iOS-Synccallable erhält diese Secretreferenz; übrige Funktionsziele unverändert.
- Feste Applehosts, GET, keine Redirects, höchstens ein Abruf, keine automatischen Retries.
  Bestehende 12-Sekunden-/Body-/JWS-Grenzen und Sandbox-Standardverweigerung bleiben bestehen.
- Abbruch wird vor dem Credentialzugriff und nochmals vor dem HTTPabruf geprüft. Ein verspäteter
  Credentialabschluss darf nach Timeout nicht doch einen Request starten.
- Auth-/Transportfehler gewähren keinen neuen Zugang und werden nicht als Ablauf/Widerruf
  ausgegeben. Vorherige Daten bleiben erhalten; unklare Zahlungen weiter operativ betreuen.
- JWTs sind nicht durch diesen Code kryptographisch auf GET beschränkt. Der vorbereitete
  Transport bietet ausschließlich GET; geeignete Provider-/Runtime-Rechte bleiben Pflicht.
- Kein Polling, Scheduler, Notifications-V2-Endpoint, Modellaufruf oder neues KI-Budget.
  Secretversionen/Zugriffe und zusätzlicher späterer Betrieb können Kosten verursachen;
  weder Kostenfreiheit noch ein Gesamt-Eurodeckel aus dieser Quellbindung ableiten.

Hintergrundwiderrufe und die Frischepolitik bei geschlossener App bleiben aus dem
[vorigen Statusvertrag](apple-current-status-2026-11-06.md) ausdrücklich offen.

## 5. Tatsächlich ausgeführte lokale Prüfung

```sh
npm --prefix functions run test:apple-status-auth:local
npm --prefix functions run test:apple-current:local
npm --prefix functions run test:payment-compatibility:local
node functions/scripts/check-syntax.mjs
node scripts/check_device_free_quality.mjs
node scripts/prepare_payment_rollout.mjs
git diff --check
```

| Nachweis | Abschluss |
| --- | --- |
| Authentifizierungsgruppe | 53 Fälle bestanden, inklusive realer lokaler ES256-Signatur-/Claimprüfung und tatsächlicher Root-/Secretverdrahtung |
| Applegruppe | 122 Fälle bestanden; enthält die Authentifizierungsgruppe |
| Zahlungsregression | 342 Fälle bestanden; enthält die Applegruppe; keine Summierung der drei Gruppen |
| Statische Guards | 101 registrierte Prüfungen erfolgreich |
| Backendsyntax | 139 Produktionsmodule geparst, kein Start des echten Firebase-Roots |
| Rolloutvertrag | Edition `payment-rollout-2026-11-06-v2`, neue einzelne Secretreferenz geprüft; zehn Ziele/vier Gruppen, 37 Anbieterfälle weiterhin nicht ausgeführt, 13 Freigabe-/Nachweisgates weiterhin offen |

Geprüft sind Tokenformat/Signatur/TTL, frische Ausgaben, fehlende/falsche/disabled Credentials,
Schlüsselrotation ohne Zusatzcache, falsche Kurven/Algorithmen, App-/Umgebungsscope, redaktierte
Fehler, Abbruch während Credentialladung, 401/403/404/429/500, kein Sandboxfallback, expliziter
isolierter Sandboxweg ohne echte KI-Finanzierung, Client-Manipulationsversuche, App Check,
Authentifizierung und Rechtewechsel während IO. Schlüssel nur im Testprozessspeicher,
HTTPantworten und positive Apple-JWS-Verifikation simuliert. Kein erfolgreicher echter Apple-
API-/Zertifikats-/IAM-Nachweis, keine neuen Emulator- oder nativen Gerätetests.

Der erste volle Regressionslauf scheiterte an drei älteren VM-Test-Doubles ohne den neu gebundenen
Secrethandle. Diese ergänzt und Scope-Prüfungen beibehalten/erweitert; danach 342/342 erfolgreich.
Das ursprüngliche `payment-local.log` bleibt als fehlgeschlagener Erstlauf erhalten, nicht rückwirkend
grün gewertet. Abschlüsse: `auth-final.log`, `apple-final.log`, `payment-final.log`, `syntax-final.log`,
`static-final.log`, `plan-inspection.json` unter
`/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/apple-status-auth/`.
Verzeichnisdatum bezeichnet den Beginn; Abschluss nach Berliner Datumswechsel am 07.11.2026.

Lokaler Node v24.21.0; die deklarierte Cloud-Runtime Node 22 bleibt separat abzunehmen. Keine
neue Runtime installiert. Primärdokumentation der genutzten Node-22-APIs ist kein Ausführungstest.

## 6. Quellenidentität und nächste Entscheidung

Branch `main`, Basis `78b2a29275e2a63de4ac06e35c7755ed6d644fd6`, umfangreicher uncommittierter WIP.
Runtime-/Projekt-/Rules-Fingerprint, 151 Dateien:
`d872fa886f174cb0082bf7b5d89443aa78021d31717964f2695c05409487f7ed`.
Begrenzter Fingerprint, kein vollständiger Uploadbundle oder freigegebener Quellencommit.
Plan-SHA256 `3fe60886d391750e85d220a7428740d1ac660ba0a24fbd4c41111057a140e8f6`.
Unverwendete Abnahmevorlage SHA256 `a5218ec37cdcf5ff70adf2a53f650be28290134909648c8a4cb6486fab98cc3b`.
Die Editionen und Originalprüflogs früherer Schritte bleiben historische Belege.

Vor Livebereitstellung: tatsächliches Secret/Version und minimal erforderliche Runtime-/Apple-
Rechte bestätigen, Kosten/Review-/Sandboxpolitik freigeben, isolierte echte Providerabnahme
abschließen und anschließend einen gezielt genehmigten Serverrollout durchführen. Diese Arbeit
hat keinen dieser externen Schritte ausgeführt. Storefreigabe und Installation bleiben separat.
