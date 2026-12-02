# Apple-Secret: Runtimezugriff und Aktivierungsplan

**Historischer Prüfstand:** Danach wurden im [separat genehmigten Identitätsnachfolger](apple-dedicated-runtime-2026-11-07.md)
eigene Identität und zwei Minimalgrants eingerichtet, jedoch keiner Funktion zugewiesen. Keine
Aktivierung/Bereitstellung oder effektive Runtime-/Anbieterabnahme. Die folgenden Befunde und der
JSON-Nachweis bleiben die Momentaufnahme vor dieser gezielten Einrichtung.

Stand 07.11.2026, Europe/Berlin. [Redigierter Befund und gesperrter Ausführungsplan](apple-runtime-access-2026-11-07.json).
Nachfolger der [genehmigten Schlüssel-/Secretanlage](apple-iap-secret-provisioning-2026-11-07.md).
Auftrag: **lesend prüfen und konkret vorbereiten**, nicht Rechte vergeben, aktivieren oder deployen.

## 1. Entscheidung für den Owner

Der Schlüssel ist sicher hinterlegt, **die Runtime-Lesefreigabe ist nicht belegt**. Die gelesenen
Secret-/Projektpolicies und acht Rollendefinitionen enthalten keinen passenden Payloadgrant.
Die aktive Funktion und die aktive Cloud-Run-Revision verwenden nachweislich dieselbe Identität.
Diese Identität teilen sich aber **75 der 76 Functions der Region**. Daher **keine automatische
Secret-Accessor-Bindung an dieses gemeinsame Konto** setzen.

Empfehlung für die spätere Freigabe: eigene Apple-Runtimeidentität, Zugriff nur auf dieses Secret
und fachlich erforderliche Backendressourcen. Die Identität ist **noch nicht angelegt**, der genaue
Firestore-/Betriebsrechteumfang noch nicht abgenommen. Das benötigt einen separat genehmigten
Quell-/IAM-/Revisionswechsel und darf den bisherigen Zahlungsabgleich nicht still unterbrechen.

## 2. Frisch belegter lesender Prüfumfang

| Prüfung | Ergebnis |
| --- | --- |
| Funktion | `syncIosAiSubscriptionStatus`, `ACTIVE`, Node 22, letzte Änderung weiterhin `2026-10-13T20:34:24.660509937Z` |
| Cloud Run | Servicekonto stimmt mit Funktionsmetadaten überein; letzte bereite Revision stimmt mit Funktionsrevision überein |
| Identitätsreferenz | Nur SHA256 im JSON-Nachweis; keine vollständigen IAM-Mitgliederlisten im Bericht |
| Secretmetadaten | `APPLE_STATUS_CREDENTIALS`, genau Version 1, Zustand `ENABLED`; keine weitere Ergebnisseite |
| Secretpolicy, Version-3-Anforderung | HTTP 200, **0 Bindings**, keine lokale Runtime- oder öffentliche Freigabe |
| Projektpolicy | HTTP 200, acht direkte unbedingte Rollen dieser Runtime; keine `group:`, `domain:`, `principalSet:` oder `principal:`-Bindings und keine öffentlichen Bindings in dieser Policy |
| Projektvorfahren | Projektmetadaten liefern kein `parent`; kein Folder-/Organisationspfad daraus abgeleitet |
| Acht Rollendefinitionen | Alle HTTP 200, keine enthält `secretmanager.versions.access` |
| IAM Troubleshooter v3 | HTTP **403**, strukturierter Grund **`SERVICE_DISABLED`**; keine effektive Zugriffsentscheidung geliefert |
| Regionale Identitätsinventur | 76 Functions, 75 mit der Zielidentität, keine weitere Ergebnisseite; keine Aussage über sämtliche anderen Workloads/Regionen |
| Aktive Funktionsbindung | Weiterhin **kein** `APPLE_STATUS_CREDENTIALS`; maximal 20 Instanzen statt lokal geplant 3 |

Die acht gelesenen Rollen sind `aiplatform.user`, `cloudbuild.builds.builder`, `cloudtrace.agent`,
`editor`, `eventarc.eventReceiver`, `logging.logWriter`, `monitoring.metricWriter`, `run.invoker`
(jeweils `roles/`). Insbesondere ist Editor **kein** Secret-Payload-Leserecht.
[Google: Secretrollen und minimale Bindungsebene](https://docs.cloud.google.com/secret-manager/docs/access-control).

**Beweisgrenze:** Kein Secretpayloadzugriff als Runtime versucht, keine Servicekonto-Impersonation,
kein neuer Google-Token für die Runtime, kein tatsächlicher Denied-/Success-Request dieser Identität.
Der fehlgeschlagene Troubleshooter prüft nicht erfolgreich Deny-/Conditional-/Effektivrechte.
Die statische Policyauswertung belegt die fehlende erlaubende Bindung im beschriebenen Umfang,
aber ersetzt keinen erfolgreichen Runtimezugriff und keine End-to-End-Abnahme. Den Troubleshooter
nicht wegen HTTP 403 als Runtime-403 missverstehen.
[Google: Ergebnisse und Grenzen des Troubleshooters](https://docs.cloud.google.com/policy-intelligence/docs/reference/policytroubleshooter/rest/v3/iam/troubleshoot).

## 3. Kleinster sicherer Rechteplan — noch nicht ausführen

1. **Identitätsentscheidung:** Empfohlen ist eine eigene Apple-Runtime. Alternative wäre das
   bewusste Akzeptieren der gemeinsamen Identität; dann gilt die Secretfreigabe auch für die
   anderen Workloads mit diesem Konto, selbst ohne automatische Secret-Umgebungsvariable.
   Ein einzelnes `secrets: [...]` im Funktionscode isoliert IAM nicht pro Funktion.
2. **Vorbedingungen erneut lesen:** Funktions-/Runidentität und Revision, Secretname/Version,
   IAM-Etags, Quellcheckpoint, vorhandene Bindings und das tatsächliche Deploybundle prüfen.
   Aktuelle Hashreferenzen sind Momentaufnahmen, keine dauerhafte Berechtigung.
3. **Genaue Rechte bestimmen:** Für den Secretpayload `roles/secretmanager.secretAccessor`
   ausschließlich am einzelnen Secret, nicht projektweit. Keine neue Owner-/Editor-/Secret-Admin-
   Rolle und kein Token-Creator-Grant als Umgehung. Bestehende breite gemeinsame Rollen nicht
   blind entfernen. Für eine eigene Runtime die tatsächlich benötigten Firestore-, App-Check-
   und Betriebszugriffe des Callables gesondert abnehmen, keine Rollenliste ungeprüft kopieren.
4. **Bei später genehmigter Policyänderung:** Version-3-Policy und tatsächlichen Etag frisch lesen,
   genau die notwendige Bindung ergänzen, alle anderen Bindings/Conditions erhalten. Bei Konflikt
   stoppen und neu vergleichen; kein unbedingtes Überschreiben oder automatischer Retry.
5. **Rechteabnahme:** Policy-/Identitätsreadback und autorisierter effektiver Zugriffscheck.
   Ein Zugriff des eingeloggten Operators gilt nicht als Runtime-Nachweis. Falls ein zusätzliches
   Diagnosesystem oder Impersonation nötig ist: ausdrücklich genehmigen lassen, nicht aktivieren.

Es wurde **keine** Servicekontoanlage, IAM-Änderung, APIaktivierung, Secretversion oder Revision
aus diesem Plan erzeugt. Secretversion 1 bleibt unverändert; deren Anwendungsflag ist seit dem
letzten sicheren Payloadreadback `false`. Heute nur unveränderte Versionsmetadaten gelesen.

## 4. Echte Apple-Vorprüfung ohne Deployment vorbereiten

Ein begrenzter Operator-Lesecheck kann später separat stattfinden, **ohne** zunächst ein aktiviertes
Cloudsecret zu veröffentlichen. Er beweist Apple-Authentifizierung und Antwortprüfung, nicht die
Cloud-Runtimeidentität oder vollständige Kauf-/Restore-/Widerrufsfunktion.

### Vor dem ersten Aufruf verbindlich auswählen

- Genau einen kontrolliert bekannten, für diesen Zweck freigegebenen eigenen Transaktionsanker
  und zugehörigen pseudonymen Kontokontext. Keine Firebase-Kaufbestände durchsuchen, IDs raten
  oder Originalbelege im Chat/Git anfordern. Keine neue Zahlung als Authentifizierungstest.
- Exakte Umgebung. Gespeicherter Secretvertrag ist **Production**; ein Sandboxanker ist deshalb
  kein passender Default. Ein Sandboxversuch benötigt eine ausdrücklich genehmigte, nur im
  Prozess gehaltene Sandbox-Konfiguration und einen bereits vorhandenen echten Sandboxbeleg.
  Der Produktionsroot hat `allowSandbox: false`; dieser isolierte Check ändert ihn nicht.
- App `com.skydown.ios` / `6761268946`, tatsächliche Produktzuordnung und erwarteten Kontotoken
  prüfen. Leere Jahreskennungen nicht ergänzen; gültiger HTTPstatus ist keine Angebotsfreigabe.
- Gesonderte Erlaubnis für genau diesen echten Applekontakt und das begrenzte Lesen der
  erforderlichen Belegdaten/Secretversion. Ohne diese Erlaubnis bleibt der Plan `NOT_RUN`.

### Begrenzung des späteren Checks

| Grenze | Verbindlicher Vorschlag |
| --- | --- |
| Secret | Genau geprüfte Version, kein unkontrolliertes `latest`; höchstens ein Payloadread |
| Aktivierung | Nur genehmigte temporäre Prozesskonfiguration; kein Cloudwrite, kein persistierter Klartext, kein stilles `enabled`-/Umgebungsoverride |
| Transport | Ein GET auf `/inApps/v1/subscriptions/{knownOriginalTransactionId}` am festen passenden Applehost |
| Hosts | Production `api.storekit.apple.com`, Sandbox nur nach eigener Freigabe `api.storekit-sandbox.apple.com` |
| Zeit / Größe | Insgesamt höchstens 12 Sekunden, höchstens 600.000 HTTPbytes, 16 Statuszeilen / 512.000 JWSbytes gemäß bestehenden Modulen |
| Wiederholung | Null automatische Retries, keine Redirects oder Umgebungs-/Ankerwechsel; bei Timeout erst Ursache prüfen |
| Signatur | Bestehende Apple-Rootzertifikate, echte Transaktions-/Renewal-JWS-Verifikation; derzeit `enableOnlineChecks: false`, keine OCSP-/Online-Zertifikatsabnahme daraus ableiten |
| Bindung | App, Umgebung, Anker, Produkt, Kontotoken, aktuelle Status-/Perioden-/Widerrufsdaten und Frische prüfen |
| Persistenz | Nur begrenzter redigierter Ergebnisbeleg; keine Profil-, Entitlement-, Admission-, Bestell-, Finanz- oder Kontowrites |
| Ausschlüsse | Keine Callables aufrufen: der echte Sync schreibt. Keine E-Mail, Push, KI, POD, Scheduler oder Kaufaktion |

Die vorhandenen Module `apple-status-auth.js`, `apple-status-client.js`,
`apple-current-status-sync.js` und `verifyAppStoreStatusPayload` sind die zu verwendenden
Bausteine; keinen unvalidierten Testfetch als Ersatz für den echten Parser/Verifier verwenden.
Ein späterer isolierter Treiber darf den produktiven Composition Root nicht laden.
[Apple Status-API](https://developer.apple.com/documentation/appstoreserverapi/get-all-subscription-statuses),
[Apple JWT-Vertrag](https://developer.apple.com/documentation/appstoreserverapi/generating-json-web-tokens-for-api-requests).

Protokoll nur mit UTC, Source-Fingerprint, exakter Secretversion, Host/Umgebung, HTTPstatus,
Signatur-/Bindungs-/Statusprüfergebnis und Begründung. Keine JWTs, PEM, Roh-JWS, Transaktions-IDs
oder vollständigen UIDs. `401/403` = Auth-/Rechteproblem; `404` = kein erfolgreicher passender
Statusnachweis; `429`, `5xx`, Timeout = blockiert, nicht automatisch inaktiv oder widerrufen.
Auch HTTP 200 ist ohne gültige JWS-/Kontobindung **nicht bestanden**.

## 5. Spätere Cloudaktivierung und Rücknahme

Erst nach separater Freigabe von Identität/Rechten, Umgebung, Anbieterabnahme, Kosten und dem
[kompatiblen Rollout](compatible-server-rollout-runbook-2026-11-06.md) eine neue aktivierte
Secretversion erzeugen. Die vorhandene deaktivierte Version 1 als Referenz erhalten. Genau diese
genehmigte neue Version in die Zielrevision übernehmen; die Firebase-CLI-Versionierung und
das erzeugte Deployment vorher prüfen, `latest` nicht als stabilen Versionsbeleg behandeln.

Keine eigenmächtige dauerhafte Aktivierung für einen Test. Vorherige Revision und deren
Kompatibilität mit bereits übernommenen Zahlungsdaten als Rücknahmekandidat festhalten.
Ein Secretwrite alleine erreicht laufende Instanzen nicht zuverlässig; `enabled:false` in einer
neuen Version stoppt weder alte Instanzen noch bereits ausgegebene JWTs sofort. IAM-Entzug,
Keywiderruf, Revisionsrücknahme und Betreuung offener Käufe sind getrennte Betreiberaktionen.
Nicht pauschal alle Synczugriffe sperren und damit offene Zahlungen unbemerkt hängen lassen.
[Firebase: Secretbindung und Versionsübernahme](https://firebase.google.com/docs/functions/config-env?gen=2nd#secret_parameters).

Nach späterem Rollout müssen Runtimekonto, exakte Secretversion, Revision, App Check, Node-22-
Ausführung, Maximalinstanzen (lokal 3 / live derzeit 20), Logs ohne Credentials sowie begrenzte
Laufzeit abgenommen werden. Keine KI-Budgeterhöhung oder kostenlosen Gesamtbetrieb daraus ableiten.
Die 37 echten Anbieterfälle der [Abnahmevorlage](payment-provider-acceptance.template.json)
bleiben **0 ausgeführt**; der bloße Auth-Lesecheck ersetzt keinen dieser vollständigen Fälle.

## 6. Abschluss dieses Auftrags

Nur lesende Cloudmetadaten-/IAM-/Rollenprüfungen mit bestehendem Operatorgrant, keine Secret-
Payloads oder Apple-Statusdaten gelesen. Ein Read-only-Troubleshooter-POST scheiterte wegen
deaktivierter API; keine Aktivierung oder erneuter Versuch über erweiterte Rechte.
Nur Dokumentation geändert, keine neue Runtimequelle, kein Funktionstestlauf oder Build.
Offline-Rolloutprüfung, Shop-Modulgrenze, JSON-/Dokumentlinks und Whitespace geprüft;
Runtimefingerprint und Original-10060-Hashes unverändert. Kein Commit, Push, Deployment,
Installation, GitHub Actions oder Storeeingriff. Neuer Gesamtstand bleibt **NO-GO**.
