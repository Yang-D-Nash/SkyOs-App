# Kompatibler Serverrollout - ausführbare Arbeitsfolge, noch nicht autorisiert

Stand 06.11.2026, Europe/Berlin. Dieses Runbook bereitet konkrete Änderungen vor, führt aber
keine aus. Keine Installation, Gitpush, Cloudmutation, echten Käufe, Anbieteranfragen oder
kostenpflichtigen Actions. Neue Quelle auf `main`, Basis 78b2a292 mit umfangreichem WIP.
**Rolloutentscheidung bleibt NO-GO.** Eine vollständig vorbereitete Checkliste ist keine Abnahme.

Maschinenlesbarer Umfang: [payment-rollout-plan.json](payment-rollout-plan.json).
Anbieterfälle: [Abnahmeprotokoll](payment-provider-acceptance-2026-11-06.md).
Vorige Korrekturen: [Zahlungs-/Servernachweis](payment-compatibility-2026-11-06.md).
Lokaler Prüfumfang und Quellenidentität: [Vorbereitungsnachweis](payment-rollout-preparation-2026-11-06.md).
Frische Credential-/Rechteinventur 07.11.: [Apple-Provider-Vorabprüfung](apple-provider-preflight-2026-11-07.md).
Damals IAP `Active (0)`, Secret HTTP 404. Danach [genehmigte Schlüssel-/Secretanlage](apple-iap-secret-provisioning-2026-11-07.md):
ein IAP-Key, Secretversion 1 rückgelesen, jedoch Anwendungsfreigabe `false`, keine Livebindung oder
Bereitstellung. Runtimezugriff und echte Abnahme weiter offen.
Nachfolgende [Runtime-/Aktivierungsvorbereitung](apple-runtime-access-2026-11-07.md): keine passende
Payloadfreigabe in geprüften Policies/Rollen, gemeinsame Identität bei 75/76 regionalen Functions;
keinen gemeinsamen Grant automatisch setzen. Identitätsentscheidung und begrenzten echten
Providercheck separat freigeben, keine automatische Erweiterung dieses Rolloutplans.
Später [eigene Apple-Identität gezielt eingerichtet](apple-dedicated-runtime-2026-11-07.md): bedingte
Vier-Rechte-Datenrolle und einzelner Secretgrant. Noch keinem Ziel zugewiesen; vor Rollout den
einzelnen Serviceaccountparameter, exakten Quellencheckpoint, Start-/Rechteabnahme und
Versionsübernahme separat vorbereiten/freigeben. Keine globale Identitätsänderung ausführen.

## 1. Was jetzt konkret vorliegt

- Zehn ausdrücklich begrenzte Funktionsziele in vier abhängigen Gruppen, statt Gesamtdeployment.
- Lokale Prüfung von Namen, Region, Timeout, vorhandenen Secretreferenzen und den expliziten
  App-Check-/Instanzvorgaben. Keine SDKinitialisierung für die Prüfung.
- Fingerprint der versionierten und nicht ignorierten neuen Runtimequellen plus lokaler
  Projekt-/Rulesmetadaten. Ein Commit allein beschreibt den aktuellen WIP nicht vollständig.
- 37 vorbereitete Anbieter-/Betriebsfälle mit erwarteten Zuständen und leeren Nachweisfeldern.
- 13 offene Freigabe-/Nachweisgates; kein automatisches Umstellen auf GO durch ein Script.

```sh
node scripts/prepare_payment_rollout.mjs
node scripts/prepare_payment_rollout.mjs --json
```

Das Script besitzt keinen Apply-/Deploymodus, importiert keine Firebase-/Provider-SDKs und
liest keine dotenv-/Credentialdateien. Es verwendet nur fest vorgegebene lesende Gitbefehle,
ohne Fsmonitorhook und ohne optionale Indexlocks. Exit 0 bedeutet: Vorbereitungsvertrag lokal
konsistent. Es bedeutet ausdrücklich nicht: Cloud bereit oder Zahlungen freigegeben.

## 2. Zuständigkeit und Freigabeumfang festlegen

Owner bestätigt Releaseumfang, Kostenrahmen, rechtliche Verantwortung, Support und Zeitpunkt.
Entwicklung benennt Quellencheckpoint, technische Targets, Daten-/Clientverträglichkeit und
Rücknahme. Ein Betreiber übernimmt Reviewfälle und ungeklärte Zahlungen; keine unbeaufsichtigte
Ausführung ohne erreichbare zuständige Person.

Vor Durchführung schriftlich festhalten:

1. Produktionsprojekt `skydown-a6add`, Region `us-central1`; das ist hier nur die erwartete Identität.
2. **Separates Testziel noch offen** (`testProjectID: null`). Kein erfundenes Projekt als vorhandene Stagingumgebung ausgeben.
3. Exakte zehn Ziele und freigegebene Stage; Rules, Indexes, Secrets, API-/Produktänderungen sind eigene Freigaben.
4. Geprüfter Commit und aktueller lokaler Fingerprint; danach neue Änderungen führen zum erneuten Abgleich.
5. Erlaubte Sandboxkonten, erlaubte Fälle, maximale Versuchszahl, Kostenrahmen und Abbruchkriterien.
6. Benannte Abnahme-/Reviewperson und tatsächliche protokollierte Entscheidung.

Auch ein späterer Sandboxlauf erzeugt Provider-/Datenbankeinträge und gegebenenfalls Gebühren
für Infrastruktur. Er ist nicht durch die jetzige Erlaubnis zur reinen Vorbereitung autorisiert.

## 3. Vorbedingungen: jetzt noch offen

### Isolierte Sandbox statt Testzahlung in Produktion

Testkonten allein isolieren Firebase nicht. Der Code akzeptiert derzeit Apple-Sandbox- und
Google-Testbelege; der Merch-Webhook ist kein vollständiger Test-/Live-Namensraumfilter.
Eine simulierte Zahlung könnte in einem Liveprojekt reale Aufträge, E-Mails, Pushjobs oder
KI-Berechtigungen auslösen. Deshalb kein Stripe-Testkeywechsel im Produktionsbackend.

Vor echten Anbieterfällen eine freigegebene isolierte Server-/Datenumgebung und tatsächliche
Mail-/Push-Sinks bzw. ausgeschaltete Versandwege nachweisen. Keine echten Empfänger, POD-Aufträge
oder Modellaufrufe. Erforderliche Testressourcen zuerst kalkulieren und genehmigen, nicht hier anlegen.
App Review/Sandbox in einer späteren Produktion braucht zusätzlich eine explizit geprüfte
Umgebungspolitik, nicht bloß eine pauschale Sandboxfreigabe.

### Aktuelle Konfiguration nur gezielt lesen

Bei später erlaubter Inventur nur benötigte Metadaten erfassen: vorhandene Zielnamen/-revisionen,
Region, Runtimeidentität, Secretversionsreferenzen, explizite Limits und genehmigte Flag-Namen.
Keine vollständigen Environmentmaps, Benutzerlisten oder Credentialinhalte ausgeben.

Prüfen: `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET` sind die erwarteten Secret-Namen;
Materialwerte niemals ins Protokoll. Test-/Live-Präfix nur als Modus, Name und Versionsreferenz
belegen. Google-API-Berechtigungen über die tatsächliche Runtimeidentität, nicht über lokalen
Owner-Login ableiten. Apple Bundle/App-ID und exakte Produktzuordnung mit Storeinformationen vergleichen.

`appConfig/paymentMethods`: native Produktkennungen, Perioden und reale Angebote prüfen.
Die letzte Inventur hatte Android-/Jahreslücken. Keine Werte aus Fixtures kopieren. Quelle ist
nicht automatisch vollständig, weil ein Schalter aktiviert ist.

### Zwei besonders wichtige offene Adaptergates

**Stripe-Perioden:** Der [lokale Adapternachfolger](stripe-period-adapter-2026-11-06.md) unterstützt
jetzt geprüfte alte Abo-Level- und neue Item-Level-Perioden. Mehrere/fehlende/widersprüchliche
Positionen werden nicht still ausgewählt; 77 gezielte lokale Stripefälle sind bestanden.
Das schließt nur den lokalen Adapterteil: tatsächlich konfigurierte Snapshot-Webhookversion und
Request-API-Version, Runtime und echte Anbieterlieferung sind weiterhin gesondert zu bestätigen.
Keine API-Version in diesem Vorbereitungsschritt umstellen.
[Stripe Breaking Change](https://docs.stripe.com/changelog/basil/2025-03-31/deprecate-subscription-current-period-start-and-end).

**Apple-Status:** Der [lokale aktuelle Statusnachfolger](apple-current-status-2026-11-06.md)
verlangt vor Speicherung geprüfte aktuelle Status-/Transaktions-/Renewaldaten. Der
[Authentifizierungsnachfolger vom 07.11.](apple-status-auth-source-2026-11-07.md) bindet den Reader
jetzt lazy an `APPLE_STATUS_CREDENTIALS`; 122 Applefälle sind lokal grün. Manifestedition v2
führt diese einzelne Secretreferenz ausschließlich für `syncIosAiSubscriptionStatus`.
**Echte Secret-/Versions-/Rechte- und Anbieterabnahme noch nicht bestätigt: den Stand vorher nicht deployen
und keine automatische Secretanlage oder Aktivierung im Deployprompt bestätigen.**
Kein Rückfall auf alte Clientbelege. Notifications/Hintergrundwiderruf, Frische und Sandbox-/
App-Reviewpolitik weiter abnehmen; dieser Auftrag aktiviert nichts.
[Apple Server API](https://developer.apple.com/documentation/appstoreserverapi),
[Testumgebungen](https://developer.apple.com/documentation/storekit/testing-at-all-stages-of-development-with-xcode-and-the-sandbox).

### Bestehende Clients und Daten

Buildnummer 10060 allein beweist keine Protokollkompatibilität. Unterstützte installierte
Altclients und den künftigen Kandidaten getrennt prüfen: App Check, Konto-/Storebindung,
Admission, Direktbestell-ID, V1/V2 und Recovery. Bei fehlender sicherer Altbelegbindung keine
Zuordnung per Name/E-Mail und keinen ungesicherten V1-Fallback erfinden.

Gezielte bereits bekannte Vorgänge prüfen statt kompletten Nutzer-/Bestellbestand ungefragt
zu scannen. Öffentliche Bestellung und privater Finanzsnapshot müssen zusammenpassen;
verwaiste Journale, fehlende Belege oder widersprüchliche Zustände brauchen dokumentierte
Reparaturfreigabe. Keine automatischen Datenmigrationen oder Löschungen aus diesem Runbook.

## 4. Schreibpause ohne offene Zahlungen auszusperren

Vor späterem Wechsel kontrolliert nur **neue** Verkäufe pausieren. Bereits vorhanden sind:

- `appConfig/merchandiseStore.isOpen = false` für neue normalisierte Merchbestellungen.
- `appConfig/paymentMethods.aiSubscriptions.enabled = false` für neue Abo-Admissions.

Das sind vorhandene Vertragsstellen, **keine hier gesetzten Werte**. Vor jedem späteren Write
aktuellen Stand, Revision und betroffene Altpfade prüfen und Freigabe einholen. Ein bereits
laufender Kauf oder zuvor gestarteter Aufruf ist durch einen Schalter nicht rückwirkend storniert.

Nicht einfach `system/runtimeConfig.userWritesEnabled=false` oder Lockdown verwenden: Recovery,
Lifecycle- und andere Funktionen prüfen diese Grenzen ebenfalls. Eine globale Sperre kann
bezahlte Vorgänge und den übrigen Betrieb blockieren. Reconciliation und bekannte Wiederaufnahme
müssen im genehmigten Umstellungsfenster weiter funktionieren.

Aktive Vorgänge und Rückläufer beobachten. Kein behaupteter fester 60-Sekunden-Stillstand:
Caches, vorangegangene Aufrufe und externe Zahlungszustände benötigen tatsächliche Beobachtung.
Nach jeder Gruppe auf Fehler, veränderte Bindungen und Reviewfälle prüfen, bevor es weitergeht.

## 5. Reihenfolge der gezielten Bereitstellung - nur später nach Freigabe

| Gruppe | Targets | Warum zuerst / Bedingung |
| --- | --- | --- |
| settlement | `syncIosAiSubscriptionStatus`, `syncAndroidAiSubscriptionStatus`, `stripeMerchWebhook` | Neue Annahme darf nie vor passender sicherer Verifikation aktiv werden. App Check und echte Providerpayloads vorher abnehmen. |
| legacy-lifecycle | `deleteCurrentUserAccount`, `submitMerchOrder`, `startMerchCheckout`, `startAiSubscriptionCheckout` | Gekoppelte bestehende Start-, Journal- und Löschverträge übernehmen; Altclients nicht blind übergehen. |
| recovery-admission | `recoverMerchCheckoutRequest`, `aiSubscriptionPurchaseGate` | Wiederaufnahme und gemeinsame Admission vor neuem V2-Einstieg verfügbar machen. |
| v2-entry | `startMerchCheckoutV2` | Erst nach vorherigem Readback/Smoke und weiter kontrolliert geschlossenen neuen Verkäufen. |

Einige bestehende Targets haben im aktuellen Code keine explizite eigene `maxInstances`-
Vorgabe. Das Manifest kennzeichnet das als nicht bestätigt, nicht als kostenlos oder auf drei
begrenzt. Tatsächliche Deploymentoptionen, Parallelität, Timeout, Rechte und Kosten vorab abnehmen.

Manuelles Kommandoschema, **nicht ausgeführt und nicht als jetzt freigegebener Befehl verwenden**:

```text
firebase deploy --project <ausdrücklich bestätigtes Zielprojekt> \
  --only functions:<einzeln bestätigter Name>,functions:<weiterer Name derselben Gruppe>
```

Kein `--only functions` ohne Namen, kein `--force`, keine automatische Bestätigung, kein
Project-Alias als Ersatz für eine bestätigte Zielidentität. Ein Functions-Target deployed dessen
gesamten aktuellen Code samt Packaging/Init-Abhängigkeiten, nicht nur eine einzelne geänderte Zeile.
[Firebase Funktionsverwaltung](https://firebase.google.com/docs/functions/manage-functions).

Vorhandene private Rules und Indizes separat gegen die benötigten Verträge vergleichen.
Kein pauschales `firestore`, `storage` oder Hostingdeployment. Client-Rules ersetzen keine
Admin-SDK-Autorisierung. Dokumenttransaktionen benötigen nicht automatisch einen neuen
Composite-Index; bestehende Querypfade müssen dennoch nachgewiesen sein.

Nur Vertragsreview, kein automatisches Mitdeployment: `confirmMerchOrderPayment`,
`saveManualMerchFulfillment`, `stripeCheckoutReturn`, vorhandene Auftrags-/Mail-/Pushtrigger.
Insbesondere Kundenbestätigung ist nicht die fertig ausgestellte Rechnung. Versand-/Rechts- und
Rechnungsprozess brauchen eine eigene Betriebsfreigabe.

## 6. Readback, Beobachtung und Abbruch

Pro Target Deploymentoperation, tatsächliche Revision, Zeitpunkt, Runtimeidentität, relevante
Limits und Secretversionsreferenzen dokumentieren. Danach gezielt bekannte sichere Testfälle
ausführen, keine realen Modellrequests oder Produktionen als „Smoke“ verwenden. Ein grüner
Upload und ein existierender Funktionsname belegen keinen funktionierenden Kauf.

Sofort Stopp vor nächster Gruppe bei: App-Check-Fehlern legitimer Clients, nicht passenden
Providerumgebungen, falscher Preis-/Periodenabbildung, auseinanderlaufenden Finanzdaten,
Bestandsabweichung, unerwartetem Versand/Modellaufruf, wachsender Retryschleife oder fehlendem
verantwortlichem Reviewprozess. Keine automatische Erhöhung der Quoten zur Fehlerbehebung.

Neue Starts geschlossen halten, bekannte Vorgänge erhalten und korrekt abgleichen. Webhook-
Retry bei Reparaturfall nicht endlos ignorieren. Eine private Reviewablage ist nur dann eine
Betriebslösung, wenn zuständige Person, Frist und sichere nächste Aktion tatsächlich feststehen.

### Gateabschluss: welcher konkrete Beleg fehlt?

Die IDs entsprechen dem Manifest. Alle sind aktuell offen; die Gruppenprüfung ersetzt keinen
Einzelnachweis. Stagingbereitstellung und echte Sandboxläufe sind spätere autorisierte Schritte;
deren Ergebnisse liegen vor einer Produktionsfreigabe, nicht vor ihrer eigenen Testbereitstellung.

| Gate-ID | Benötigter Abschlussbeleg | Verantwortung |
| --- | --- | --- |
| `source_checkpoint_and_bundle_review` | Geprüfter vollständiger Quellencheckpoint/Fingerprint, tatsächlicher Uploadumfang und Initialisierungsabhängigkeiten | Entwicklung |
| `isolated_test_environment_and_delivery_sinks` | Bestätigtes Testprojekt, Provider-Testmodi, Mail-/Push-Sinks, keine KI-/Lieferantenwirkung; ENV-01/05 | Entwicklung + Owner |
| `stripe_webhook_version_and_item_period_adapter` | Tatsächliche Event-/Requestversion, passende Periodenextraktion und STRIPE-01/08/09 | Entwicklung |
| `apple_current_status_expiry_and_environment_policy` | Verbindliche Status-/Widerrufsquelle, Umgebungspolitik und APPLE-05/07 | Entwicklung + Produkt |
| `legacy_client_and_legacy_data_review` | Belegte Altclient-/Neukandidatenmatrix, Konto-/Belegbindung und sichere Behandlung bekannter Altfälle; ENV-03 | Entwicklung |
| `actual_app_check_and_runtime_identity` | Echte gültige/ungültige Attestierung, Runtime-/API-Rechte und revisionsbezogene Konfiguration; ENV-02/05 | Entwicklung |
| `provider_product_currency_period_and_offer_mapping` | Freigegebene tatsächliche Angebote mit Produkt, Währung, Laufzeit und Storefront; ENV-04, APPLE-02, PLAY-07 | Owner + Entwicklung |
| `private_rules_and_existing_indexes_review` | Benötigte tatsächlich geltende Rules-/Indexrevisionen und Fremdzugriffsprüfung; OPS-01 | Entwicklung |
| `bounded_runtime_and_operating_cost_review` | Abgezeichnete Instanz-/Concurrency-/Aufrufgrenzen und Beobachtungs-/Stoppregeln; OPS-06, kein versprochener Gesamt-Eurodeckel | Owner + Entwicklung |
| `review_and_refund_operations_owner` | Zuständige Person, Frist und dokumentierter Reparatur-/Refundweg; STRIPE-11, OPS-05 | Betrieb / Owner |
| `explicit_staging_or_production_change_authority` | Getrennte ausdrückliche Freigabe für Ziel, Stage, Umfang und Zeitpunkt; Vorbereitung genügt nicht | Owner |
| `sandbox_acceptance_and_signature_evidence` | Ausgefülltes internes Protokoll der relevanten 37 Fälle mit tatsächlichen Ergebnissen, Revisionen und Abzeichnung | Entwicklung + Reviewer |
| `legal_invoice_support_and_candidate_approval` | Geprüftes Angebot/Rechnungs-/Supportverfahren, benannter signierter Kandidat und Freigabeentscheidung | Owner + Fachberatung |

Nicht benötigte Zahlungsangebote nur durch ausdrückliche Umfangsentscheidung ausschließen.
Ein nicht freigegebenes Feature geschlossen halten; keine grüne Gesamtfreigabe aus einem
Teilrelease ableiten. Die Geräte-/Storefreigabe ist weiterhin ein eigener Auftrag.

## 7. Rücknahme und eigentliche Freigabe

Rücknahme ist kein Löschen neuer Journale. Gegebenenfalls genehmigte neue Verkäufe erneut
pausieren; Settlement/Recovery möglichst erhalten. Letzten nachweislich kompatiblen Quellen-
und Serverstand verwenden oder gezielt vorwärts korrigieren. Alte Handler können neue Journal-
oder Canonicalverträge nicht notwendigerweise lesen; blindes Zurückdeployen ist nicht sicher.

Vorher genehmigten letzten Stand, Konfigurationsrevisionen, Secretversionsreferenzen und
Unverträglichkeitsgrenzen festhalten. Keine hier neu erzeugten Datenbackups behaupten.
Originale 10060-Artefakte bleiben erhalten. Keine Cloud-Billing-Abschaltung, keine Order-/
Finanzlöschung, keine zweite Zahlung oder Lieferantenbestellung als generische „Recovery“.

GO erst nach nachgewiesenen abgeschlossenen relevanten Gates, verantwortlicher Abzeichnung und
eindeutigem Kandidaten-/Servercheckpoint. Storesignierung, Installation, Upload, Review und
öffentliche Veröffentlichung bleiben getrennte, später zu beauftragende Schritte.
