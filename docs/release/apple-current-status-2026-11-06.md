# Apple-Abostatus — aktueller Stand, Ablauf und Widerruf

**Nachfolger 07.11.2026:** [Authentifizierte Statusquelle lokal angebunden](apple-status-auth-source-2026-11-07.md).
Die unten beschriebene ungebundene Quelle ist der frühere Checkpoint. Der Nachfolger bindet sie
im Code, aktiviert aber keine echten Credentials und schließt keine Anbieter-/Cloudgates.
Diese ursprüngliche Prüfung samt Fingerprint und 81 Fällen bleibt historisch unverändert.

Stand 06.11.2026. Lokaler Vertrags-/Code-/Testabschluss, **keine Livefreigabe**.
Keine echten Apple-/Firebaseanfragen, Käufe, Schlüssel, Modellaufrufe, Installation, Gitpush,
Cloud-/Storeänderungen oder Budgeterhöhung. Originale 10060-Artefakte unverändert.

**Konkrete Rolloutsperre:** Der neue Callable-Pfad benötigt eine authentifizierte aktuelle
Apple-Statusquelle. Diese ist im Composition Root absichtlich noch nicht gebunden (`readStatus`
fehlt). Bekannte Applekäufe brechen dort deshalb mit `unavailable` ab, nicht mit einer aus alten
Clientbelegen erfundenen Freigabe. **`syncIosAiSubscriptionStatus` in diesem Stand nicht live
bereitstellen**, bevor Quelle, Credentials, Umgebungs-/Reviewpolitik und Anbieterabnahme tatsächlich
geklärt sind. Der bestehende Liveserver wurde nicht verändert.

## 1. Was jetzt lokal abgesichert ist

Apple unterscheidet aktuelle Abozustände und signierte Transaktions-/Verlängerungsdaten. Eine
alte gültige Transaktionssignatur ist allein kein aktueller Widerrufsstatus. Der neue Vertrag
verwendet den vollständigen Statusabruf ohne Filter auf ausschließlich aktive Abos und prüft
die enthaltenen signierten Transaktions- und Renewal-Daten getrennt.
[Apple Statusabruf](https://developer.apple.com/documentation/appstoreserverapi/get-all-subscription-statuses),
[Renewal-Payload](https://developer.apple.com/documentation/appstoreserverapi/jwsrenewalinfodecodedpayload).

| Apple-Zustand | Lokales Verhalten |
| --- | --- |
| 1 — aktiv | Zugang nur bis zum belegten Ende; bereits abgelaufene signierte Laufzeit lokal als abgelaufen behandeln |
| 2 — abgelaufen | Kein aktiver Zugang; zukünftiges bezahltes Ende im selben widersprüchlichen Snapshot wird geprüft statt blind überschrieben |
| 3 — Billing Retry | `past_due`, kein aktiver Zugang; ein Retry ist keine neue Bezahlung |
| 4 — Grace Period | Zugang nur bis zum signierten Grace-Ende bei passendem Retrynachweis; kein verlängertes bezahltes KI-Budget erfinden |
| 5 — widerrufen | Signierten Widerruf prüfen und Zugang schließen; ein signierter Widerruf kann nicht durch einen aktiven Envelopewert verdeckt werden |
| Auto-Renew aus | Aktuelle bezahlte Restlaufzeit bleibt bestehen; Kündigung ist nicht sofortiges Ende |
| Fehler, Timeout, unbekannter/widersprüchlicher Status, leere Serverliste | Kein neuer Grant und keine erfundene Null-/Widerrufsentscheidung; vorherige Daten bleiben erhalten und der Vorgang meldet einen Fehler |

Effektiv interpretierter Status (`appleStatusCode`) und gemeldeter API-Status
(`appleReportedStatusCode`) bleiben unterscheidbar. Ein zeitlich bereits abgelaufener aktiver
Snapshot wird nicht als angeblich von Apple gemeldeter Expired-Wert umetikettiert.

## 2. Identität, Auswahl und Aktualität

- Statusabfrage nur anhand eines bereits verifizierten kontogebundenen Clientbelegs oder des
  authentifiziert gelesenen eigenen kanonischen Appleankers. Keine freie Transaktions-ID aus
  der Clientanfrage als neue Autorität. Leerer Clientverlauf allein widerruft nichts.
- Bundle, App-ID, Umgebung, Produkt, Gruppe, Originaltransaktion und Transaktion/Renewal müssen
  zusammenpassen. Transaktions-Account-Token ist Pflicht; ein zusätzlich geliefertes Renewal-Token
  muss ebenfalls passen. Das Produkt der nächsten Verlängerung ändert nicht die aktuelle Leistung.
- Nur eine eindeutig relevante konfigurierte Subscription Group. Mehrere relevante Gruppen,
  gleiche aktuelle Kaufzeitpunkte, doppelte Linien und unbekannte Produkte in der relevanten
  Gruppe werden nicht durch Auswahl des ersten Eintrags verdeckt. Jüngerer widerrufener Kauf
  darf nicht auf einen alten aktiven Kauf zurückfallen; als upgraded markierte Transaktionen
  werden nicht als aktueller Zugang gewählt.
- Der abgeleitete interne Nachweis ist an UID und Zustandsfingerprint gebunden. Er wird nicht
  aus `request.data.currentStatus`, einem Clientproof oder einer Client-Statusantwort gelesen.
- Store akzeptiert nur aktuelle Nachweise: höchstens 60 Sekunden seit Prüfung, begrenzte
  Abfragedauer und plausible Signatur-/Periodenwerte. Request-Wasserzeichen und signierte Revisionen
  verhindern spätes Überschreiben. Neuere signierte Widerrufe derselben Transaktion haben eine
  gezielte Schutzregel; das Request-Wasserzeichen wird dabei nicht zurückgesetzt.
- Gleiche bestätigte Finanzdaten behalten individuelle Limits. Wiederholte identische Prüfungen
  aktualisieren nur das Beobachtungswasserzeichen, nicht nochmals Limits/Ereignisse. Bei tatsächlichem
  Status-/Planwechsel gelten die bestehenden Rollen-/Plangrenzen.
- Aktuelle Rolle, Kontolöschung, Anbieterbindung, Admission und Produktkonfiguration werden
  weiterhin im bestehenden atomaren Speicherschritt frisch geprüft.

Sandbox ist standardmäßig nicht freigegeben. Eine spätere ausdrückliche Serverkonfiguration
kann einen isolierten Sandboxweg erlauben; daraus entstehen keine echten finanzierten KI-Mittel.
Produktions-/Sandboxhosts werden nicht bei Fehlern gegeneinander durchprobiert. App Review
braucht eine ausdrücklich abgenommene passende Umgebungsregel.
[Apple Umgebungswahl](https://developer.apple.com/documentation/appstoreserverapi).

## 3. Module und IO-Grenzen

| Modul | Zuständigkeit |
| --- | --- |
| `apple-current-status-policy.js` | Reine Response-/Identitäts-/Status-/Periodenprojektion |
| `apple-current-proof.js` | UID-/Zustandsbindung, Frische und Beobachtungsmetadaten |
| `apple-current-status-sync.js` | Injizierter aktueller Reader und gepinnter Verifier; Deadline/Abbruch, kein Belegfallback |
| `apple-status-client.js` | Vorbereiteter authentifizierter GET-Transport mit injiziertem Tokensupplier; nicht im Root aktiviert |
| `app-store-subscriptions.js` | Bestehende Apple-Bibliothek; zusätzlicher gepinnter Transaktions-/Renewal-JWS-Verifier ohne Umgebungsfallback |
| `apple-native-store.js` / `apple-reconciliation-policy.js` | Bestehender atomarer Store verlangt aktuellen Nachweis; keine Provideranfrage in der Transaktion |
| `functions/index.js` | Verdrahtung vor Speicherung; keine neue Statusfachlogik, kein neuer Functionexport |

Keine neuen npm-Abhängigkeiten oder SDK-Upgrades. Zertifikats-Onlinechecks bleiben im vorbereiteten
Verifier ausgeschaltet; lokale Negativfälle ersetzen keine echte Apple-JWS-/Zertifikats-/API-Abnahme.
Vor Einsatz Trust-/Zertifikatsprüfung und authentifizierten Transport zusammen abnehmen.

## 4. Grenzen und Kosten

Pro Sync höchstens ein APIabruf, keine automatischen Wiederholungen, kein Polling, Scheduler oder
Notificationsendpoint. Gesamter Reader-/Verifierpfad höchstens 12 Sekunden im vorbereiteten Sync,
Transport nur feste Applehosts, GET, keine Redirects, Abbruchsignal und maximal 600.000 Responsebytes.
Vor Signaturarbeit höchstens 16 Gruppen/16 Zeilen, je JWS 16 KiB und zusammen 512.000 JWS-Bytes.

Authentifizierte Quelle noch ungebunden; daher aktuell keine neuen echten APIaufrufe. Vor späterer
Freigabe API-/Aufrufkontingente, Runtimeidentität und Read-/Write-/Retrykosten abnehmen. Der neue
Pfad liest zusätzlich den eigenen kanonischen Anker; identische aktuelle Prüfungen benötigen einen
begrenzten Wasserzeichenwrite. Diese Begrenzungen sind **kein Gesamt-Eurodeckel**. Keine Änderung
der Betreiberbudgets, bezahlten KI-Pools, Preise, Storeangebote oder Finanzierungsflags.

**Keine Hintergrundgarantie:** Widerrufe bei geschlossener App kommen ohne neuen Sync hier nicht
automatisch an. App Store Server Notifications V2 oder ein ausdrücklich freigegebener begrenzter
Hintergrundabgleich samt Betriebs-/Kosten-/Entitlement-Frischepolitik bleiben ein gesonderter Schritt.
Weder solche Jobs noch eine neue Berechtigungsprüfung vor jedem KI-Aufruf wurden aktiviert.

Fehler lassen bestehende Daten bewusst unverändert. Das bedeutet nicht, dass ein zuvor aktiver
Zugang bei einem unklärbaren Widerruf automatisch entzogen ist. Zuständige Reviewperson und
sicherer Reparatur-/Erstattungsweg bleiben Pflicht; niemals erneut kaufen oder Daten löschen,
um einen unklaren Ausgang zu umgehen.

## 5. Tatsächliche lokale Nachweise

```sh
npm --prefix functions run test:apple-current:local
npm --prefix functions run test:payment-compatibility:local
node scripts/check_device_free_quality.mjs
node functions/scripts/check-syntax.mjs
node scripts/prepare_payment_rollout.mjs
git diff --check
```

- 81 gezielte Applefälle bestanden, enthalten in 301 lokalen Zahlungsfällen; keine Fehler/Skips.
- 101 registrierte Quellguards erfolgreich, 137 Produktionsmodule syntaktisch geparst.
- Status 1–5, Ende/Grace-Ende, Widerruf, Auto-Renew aus, Restore ohne Clienthistorie,
  alte/neue/verspätete Antworten, Mehrdeutigkeit, UID A/B, Fremdbelege, Rollen-/Löschwechsel,
  Wiederholung ohne Reset, Deadline und verspätete Timeoutauflösung geprüft.
- Transport nur mit Fake-Fetch und erfundenen Tokens. Verifikation für positive Fälle simuliert;
  der echte gepinnte Offline-Verifier verwirft lokale Nicht-JWS-Zeichenfolgen und ungültigen Scope.
  Kein erfolgreicher echter Apple-Signatur-/API-Nachweis daraus abgeleitet.
- Bestehende Store-Rollbackfälle im Lauf enthalten. Speicheradapter, keine erneut ausgeführten
  Firestore-Emulator-/Parallelitätsfälle. Die früheren 34 Emulatorfälle bleiben ein eigener Checkpoint.
- Vorhandener lokaler Node **v24.21.0**; tatsächliche deklarierte Cloud-Runtime **Node 22** nicht
  neu abgenommen. Kein zusätzlicher Runtime-Download oder nativer Build.

Logs: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/apple-current-status/`.
Branch `main`, Basis `78b2a29275e2a63de4ac06e35c7755ed6d644fd6`, uncommittierter WIP.
Runtime-/Projekt-/Rules-Fingerprint, 149 Dateien:
`241baa9714e8ed1290a44e81bb31b3411e83080dc179f6ed81728f43090cea73`.
Dieser Teilumfang ist kein vollständiger Uploadbundle oder freigegebener Commit.

Original-IPA SHA256 `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`.
Original-AAB SHA256 `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`.

## 6. Nächste Freigabegates

1. Geeignete Apple-Authentifizierung/Rechte und sichere Credentialsanbindung bestimmen; keine
   Finance-Credentials oder Clienttokens ungeprüft als IAP-Serverzugriff weiterverwenden.
2. Authentifizierten Reader tatsächlich binden, Zielumgebung und Review-/Sandboxpolitik freigeben;
   den absichtlichen „unbound reader“-Quellguard entsprechend überprüft nachführen.
3. Isolierte echte Anbieterfälle APPLE-01 bis APPLE-07 mit echten signierten Serverantworten,
   Legacykonten, Angeboten, Betrieb und Kosten abnehmen. Die 37 Providerfälle bleiben `not_run`.
4. Hintergrundwiderruf/Frische und Incident-/Reviewverantwortung entscheiden; keine automatische
   Vollständigkeit durch diese lokale On-demand-Vorbereitung behaupten.
5. Erst danach separat gezielten kompatiblen Serverrollout, Node-22-/Kandidatenabnahme und Stores
   freigeben. [Arbeitsfolge](compatible-server-rollout-runbook-2026-11-06.md) bleibt NO-GO.
