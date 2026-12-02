# Apple-Zugänge, Rechte und echte Anbieter-Abnahme — Read-only-Prüfung

**Historische Vorprüfung vor der genehmigten Einrichtung:** Im späteren
[Schlüssel-/Secretnachfolger](apple-iap-secret-provisioning-2026-11-07.md) wurde genau ein IAP-Key
erstellt und Secretversion 1 sicher gespeichert, jedoch nicht aktiviert oder deployed. Die folgenden
Read-only-Befunde und der JSON-Nachweis bleiben als damalige Momentaufnahme erhalten.

Stand 07.11.2026, Europe/Berlin. [Strukturierter Befund](apple-provider-preflight-2026-11-07.json).
Ergebnis: **Vorbereitung konkretisiert, echte Anbieter-Abnahme noch blockiert.**
Keine Schlüssel erstellt/heruntergeladen/widerrufen, keine Secretinhalte aus der Cloud gelesen,
keine IAM-/Funktions-/Store-/Preis-/Datenänderung, Testkäufe, Modellaufrufe, Installation oder Gitpush.
Apple-Konsole und ausgewählte Cloudmetadaten wurden tatsächlich frisch lesend geprüft; das ist
keine erneute Funktions- oder Zahlungsabnahme.

## 1. Konkrete Befunde

| Gegenstand | Frischer Befund | Bedeutung |
| --- | --- | --- |
| Applekonto / richtige App | Angemeldete Appsliste zeigt Skydown x 22, App-ID `6761268946`, Rollenlabel `Account Holder` | Passender sichtbarer Appzugang, nicht nur alter Uploadbeleg |
| App Store Connect API | Team-API-Schlüsselseite zeigt `Active (1)` | Vorhandener separater Connect-Zugang; keine bestätigte IAP-Statusberechtigung daraus abgeleitet |
| In-App Purchase | `/access/integrations/api/subs` zeigt `Active (0)`; „Generate In-App Purchase Key“ nicht deaktiviert | Kein aktiver dedizierter IAP-Schlüssel vorhanden; Erstellen wäre eine neue ausdrücklich freizugebende Änderung |
| Lokale Uploadkonfiguration | `ASC_KEY_PATH`, `ASC_KEY_ID`, `ASC_ISSUER_ID` im aktuellen Prozess nicht gesetzt; begrenzte P8-Suche ohne Treffer | Kein verwendbarer lokaler API-Schlüssel in den geprüften Quellen nachgewiesen; keine Aussage über sämtliche Speicherorte |
| Serversecret | Metadaten-GET für `APPLE_STATUS_CREDENTIALS` in `skydown-a6add`: HTTP 404 | Dieses benötigte Secret ist dort nicht vorhanden; kein Payloadzugriff versucht |
| Laufende iOS-Syncfunktion | `ACTIVE`, `nodejs22`, letzte Änderung `2026-10-13T20:34:24.660509937Z`; neue Secretreferenz fehlt | Neue lokale Authentifizierungsverdrahtung nicht als deployed belegt |
| Instanzgrenze | Live-Metadaten: maximal 20; lokale Zielvorgabe: 3 | Reale Abweichung für Kosten-/Rolloutprüfung; hier unverändert gelassen |
| Runtime-Projektrechte | Unter anderem unbedingte direkte Bindung `roles/editor` | Breiter als ein einzelner Secret-Lesezugriff; gesonderte Least-Privilege-Prüfung nötig |
| Secretpayload-Recht | Keine direkte projektweite Secret-Accessor-Bindung im gelesenen Treffer; Zielsecret fehlt | Effektiver Zugriff nicht bewiesen, weder aus Editor noch aus erfolgreichem Owner-Login ableiten |

Die Account-Holder-Rolle ist laut Apple für das Anlegen eines IAP-Schlüssels geeignet. Das ist
keine Zustimmung zum Anlegen. Ein In-App-Purchase-Schlüssel wird in der dafür vorgesehenen
Integrationskategorie erzeugt; seine private Hälfte ist nur einmal herunterladbar. Hier wurde
keiner dieser Schritte ausgelöst. Bestehender Xcode-/Uploadzugang, Connect-Team-Key oder Shared
Secret werden nicht ungeprüft zu einem Status-API-Zugang umgedeutet.
[Apple IAP-Schlüssel und Rollen](https://developer.apple.com/help/app-store-connect/configure-in-app-purchase-settings/generate-keys-for-in-app-purchases/),
[Apple Erzeugung und einmaliger Download](https://developer.apple.com/documentation/appstoreserverapi/creating-api-keys-to-authorize-api-requests).

## 2. Cloudrechte: belegter Teil und Grenzen

Die Runtimeidentität wurde aus genau der vorhandenen iOS-Syncfunktion gelesen und mit den
direkten Projektbindings verglichen. Im Bericht steht nur ihr SHA256, nicht die gesamte
IAM-Mitgliederliste. Gelesene direkte Rollen: `aiplatform.user`, `cloudbuild.builds.builder`,
`cloudtrace.agent`, `editor`, `eventarc.eventReceiver`, `logging.logWriter`,
`monitoring.metricWriter`, `run.invoker` (jeweils `roles/`). Keine dieser Bindungen wurde geändert.

Das ist keine vollständige Effektivrechteanalyse: geerbte, gruppenbasierte, bedingte,
ressourcenspezifische oder Deny-Regeln können zusätzlich wirken. Für das noch nicht vorhandene
Zielsecret konnte keine reale Versions-/Zugriffsabnahme stattfinden. Keine Serviceaccount-
Impersonation und keine pauschale neue Admin-/Editorberechtigung zur Umgehung eingerichtet.

Später erforderlichen Payloadzugriff möglichst am einzelnen Secret mit der dafür geeigneten
Rolle bestätigen. Änderungen bestehender Editor-/Build-/AI-Rechte erst nach Prüfung weiterer
Verbraucher dieser Runtimeidentität planen; nicht im laufenden Betrieb blind entfernen.
[Google Secret Manager Least Privilege](https://docs.cloud.google.com/secret-manager/docs/access-control),
[Secret Accessor versus Metadatenrechte](https://docs.cloud.google.com/iam/docs/roles-permissions/secretmanager).

Die bestehende Google-OAuth-Anmeldung wurde ausschließlich mit ihrer vorhandenen Autorisierung
für die lesenden Prüfungen verwendet/erneuert; keine neuen Scopes oder Rechte angefordert,
Tokenwerte nicht ausgegeben oder in Berichten gespeichert. IAM `getIamPolicy` verwendet technisch
einen read-only POST-RPC, keine Policyänderung. Die übrigen Cloudabrufe waren begrenzte GETs.

## 3. Konkreter Angebotsscope für die Abnahme

Genau fünf öffentliche Konfigurationsfelder unter `appConfig/paymentMethods` wurden mit
Feldmaske gelesen, keine Kundendokumente oder Kauf-/Nutzungsdaten:

| Feld | Aktueller Firebasewert |
| --- | --- |
| Apple App-ID | `6761268946` |
| Creator monatlich | `com.skydown.ai.creator` |
| Studio monatlich | `com.skydown.ai.studio` |
| Creator jährlich | leer |
| Studio jährlich | leer |

Zunächst nur diese zwei Monatskennungen als konfigurierte Kandidaten behandeln. Reale
Apple-Produktverfügbarkeit, Status, Storefront, Subscription Group, Laufzeit, Preise und
Vertragsstand wurden dadurch nicht bestätigt. Jahresangebote nicht aus Namen ableiten,
nicht ungefragt anlegen und nicht als verkaufbar ausgeben.

## 4. Echte Anbieter-Abnahme in zwei getrennten Stufen

### A. Erst echter authentifizierter Lesecheck, ohne neue Käufe

Nach gesonderter Freigabe: geeigneten IAP-Schlüssel erzeugen und dessen private Hälfte sicher
einmalig übernehmen; danach konkrete App-/Umgebungs-/Keyzuordnung bestätigen. Für einen ersten
Lesecheck kann der lokale vorbereitete Reader mit einem kontrolliert bekannten Sandbox-Anker
und tatsächlicher Appleantwort arbeiten, während Speichervorgänge lokal simuliert bleiben.
Das erfordert nicht automatisch ein neues kostenpflichtiges Cloud-Testprojekt oder eine neue
Handyinstallation. Der freigegebene Sandboxanker ist aber noch nicht ausgewählt; keine fremden
Kaufdaten durchsuchen und keine Transaktions-ID im Chat anfordern.

Für diesen späteren Schritt genau ein freigegebenes Ziel, einen begrenzten Aufruf und Belege
für HTTPstatus, echte JWS-Verifikation, passende App/Umgebung/Kontobindung sowie erwarteten
aktuellen Status festhalten. 401/403/404/429 führen nicht zu einem Kauf, einer automatischen
Umgebungsumleitung oder einer geratenen Berechtigung. Einen reinen Auth-Lesecheck nicht als
vollständigen Kauf-/Restore-/Webhooktest ausgeben. **Jetzt keine solche Status-API-Anfrage ausgeführt.**

### B. Danach vollständiger isolierter Store-/Serverablauf

Für die tatsächliche [Anbieter-Abnahme](payment-provider-acceptance-2026-11-06.md) weiterhin:

1. Isolierten Testweg und Mail-/Push-/Modell-/POD-Sperren bestätigen; aktuell kein Testprojekt
   im Rolloutplan ausgewählt. Testkonto allein isoliert Firebase nicht.
2. Geeignetes Serversecret/Version und minimale Runtimeberechtigung erst nach Freigabe einrichten;
   Credentialwerte nie in Git, Chat, Kundenbelegen oder Prüflogs ablegen. Neue Secretwerte und
   tatsächliche Funktionsbindung/Revisionsübernahme separat abnehmen.
3. Tatsächliche beiden Monatsprodukte/Storefront/Gruppe, Konto-/Storebindung und App Check prüfen.
4. APPLE-01 bis APPLE-07: Kauf, Abbruch, Pending, Restore, leere Historie, Ablauf, Auto-Renew aus,
   Grace/Retry, Widerruf, Rechte-/Löschrennen und Sandbox/App Review mit echten Belegen abnehmen.
5. Maximalinstanzen, Betriebskosten, Review-/Refundzuständigkeit und Hintergrundwiderrufs-/
   Frischepolitik ausdrücklich entscheiden. Der Node-22-Metadateneintrag ist keine Ausführung
   des neuen Codes auf dieser Runtime.

Die bestehende Vorlage bleibt unverändert `not_run`: **37 vorbereitete echte Anbieterfälle,
0 ausgeführt**. Kein Freigabeentscheid aus der UI-Rollenanzeige oder lokal simulierten Tests.
Ein Secret allein und ein Upload allein schließen diese Gates nicht.
[Firebase Funktionsbindung und Übernahme neuer Secretwerte](https://firebase.google.com/docs/functions/config-env?gen=2nd#secret_parameters).

## 5. Lokaler Abschluss und Grenzen

Das Arbeitsabbild auf Yotta war während der Prüfung ausgehängt. Nach ausdrücklicher Zustimmung
des Owners wurde ausschließlich das vorhandene `/Volumes/Yotta/SkyOS-Workspace.sparsebundle`
wieder eingebunden; keine Reparatur, Neuformatierung oder Projektkopie. Das Projekt liegt wieder
unter `/Volumes/SkyOS-Workspace/SkyOs-App`.

Danach Branch `main`, Basis `78b2a29275e2a63de4ac06e35c7755ed6d644fd6` und der unveränderte
Runtime-/Projekt-/Rules-Fingerprint mit 151 Dateien bestätigt:
`d872fa886f174cb0082bf7b5d89443aa78021d31717964f2695c05409487f7ed`.
Offline-Rolloutprüfer, Shop-Modulgrenze und `git diff --check` erfolgreich. Keine neuen funktionalen
oder Emulatorprüfungen in diesem Read-only-Auftrag. Die vorherigen 53 Auth-/122 Apple-/342
Zahlungsfälle bleiben die begrenzten lokalen [Authnachweise](apple-status-auth-source-2026-11-07.md),
nicht neu durchgeführte Tests oder echte Anbieterfälle.

Originalpakete von Build 10060 frisch unverändert geprüft:

- IPA SHA256 `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`.
- AAB SHA256 `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`.

Es wurden nur lokale Befund-/Abnahmeunterlagen ergänzt. Keine Runtimequelle, Preise, Budgets,
Konten, Rollen, Storefreigaben oder Liveflags geändert. Als nächster externer Schritt wäre eine
**gesonderte Freigabe für IAP-Schlüsselanlage/Download und anschließend Secret-/Testeinrichtung**
nötig; dieser Bericht erteilt sie nicht.
