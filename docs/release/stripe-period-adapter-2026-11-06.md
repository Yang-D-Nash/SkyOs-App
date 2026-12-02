# Stripe-Periodenadapter — lokaler Kompatibilitätsnachweis

Stand 06.11.2026. Lokale Codekorrektur und gezielte Tests, **keine Livefreigabe**.
Kein Anbieteraufruf, Kauf, Modellaufruf, Firebasezugriff, Emulatorstart, Secret-/API-Versionswechsel,
Installation, Gitpush, Storevorgang oder Budgetanstieg. Originale 10060-Artefakte unverändert.

## 1. Vertrag und Änderung

Stripe verschob die Abo-Perioden mit Basil 2025-03-31 von der Subscription zu den einzelnen
Subscription Items. Der neue SDKfreie Adapter unterstützt die beiden konkreten Payloadformen,
nicht pauschal alle Stripe-API-Änderungen oder Thin Events.
[Stripe-Änderungsnachweis](https://docs.stripe.com/changelog/basil/2025-03-31/deprecate-subscription-current-period-start-and-end),
[aktuelles Subscriptionobjekt](https://docs.stripe.com/api/subscriptions/object).

| Eingang | Verhalten |
| --- | --- |
| Vollständiger alter Snapshot mit Start/Ende an der Subscription | Strikte positive ganzzahlige Sekunden, Ende nach Start; genau eine passende Position |
| Neuer Snapshot mit Start/Ende an der Position | Dieselbe Validierung; Position bestimmt Produkt und Laufzeit gemeinsam |
| Beide vollständigen Formen vorhanden | Nur übereinstimmende Werte übernehmen; widersprüchliche oder teilweise vorhandene Felder werden nicht verdeckt |
| Versionsdatum ab 2025-03-31, aber nur alte Felder | Prüffall `stripe_item_period_missing`, kein stiller Legacy-Fallback |
| Versionsangabe fehlt/null | Konkrete Payloadform prüfen; keine erfundene Anbieter-/Endpointversion |
| Mehrere/fehlende Positionen, abgeschnittene Liste, widersprüchliche Anzahl, mehrere Einheiten | Privater Prüffall; nicht einfach Position 0 auswählen oder Perioden zusammenfassen |
| Unpassender Preis, Position eines anderen Abos, ungültige Zeiten/Versionsangabe | Kein neuer Berechtigungs-/Kontingentwrite, privater Reviewgrund |
| Checkout mit Abo-ID, aber ohne expandiertes Abo | Keine Laufzeit aus Sessionablauf, Erstellungszeit oder Schätzung ableiten; unbekannt bleibt unbekannt |
| Später Checkout für dieselbe bereits belegte Stripe-Subscription und dasselbe Produkt | Bestehendes vollständiges Start-/Endepaar erhalten; keine fremde/andere Produktlaufzeit übernehmen |
| Expandiertes Abo im Checkout | Derselbe Positionsadapter; Preis-/Kundenkonflikt und bezahlter Checkout mit widersprechendem Abostatus werden geprüft statt überschrieben |
| Unbezahlter/abgelaufener Checkout ohne Subscription | Kein Zugang; bestehende Wiederaufnahme beziehungsweise passende Admissionfreigabe erhalten |

Die Versionskennung wird nur zur Formprüfung und bereinigten Ereignismetadokumentation verwendet.
Es gibt keinen automatischen API-Upgrade und keinen nachgeladenen Stripe-Snapshot. Eine synthetische
spätere datierte Kennung in einem Test beweist keine vollständige zukünftige API-Kompatibilität.
Das tatsächliche Format und die Version des Webhookziels bleiben vor Freigabe abzugleichen.
[Stripe Webhooks: Snapshotformat und Version](https://docs.stripe.com/webhooks).

## 2. Technische Integration

- `functions/src/payments/stripe-subscription-period.js`: reine Form-/Periodenvalidierung, ohne IO.
- `subscription-account-review.js`: ruft den Adapter innerhalb des bestehenden atomaren
  Profil-/Canonical-/Ereignis-/Admissionabgleichs auf. Gewählter Preis ist auch im Profil konsistent;
  expandierte Abo-/Kundenreferenzen werden konsistent als IDs übernommen. Unbekannter
  Lifecycle-Status wird nicht über einen alten normalisierten Fallback übernommen.
- `functions/index.js`: überholte zweite Subscription-Level-Periodenextraktion entfernt; keine neue
  Fachlogik im Composition Root. Der vorhandene Lifecycle-Wrapper delegiert weiterhin an den Store.
- Bereinigte erfolgreiche Ereignismetadaten enthalten tatsächliches `api_version`, falls geliefert,
  sowie die verwendete Periodenquelle. Keine Belege oder Schlüssel hinzugefügt.
- Die vorhandenen Produkt-/Konto-/Anbieterbindungen, Transaktion, Wiederholungssperre und individuell
  gepflegten Kontingente bleiben bestehen. Kein zusätzlicher Erlös, kein bezahltes KI-Budget und
  keine Preis-/Angebotsänderung aus einem signierten Zeitraum abgeleitet.

Ungültige Snapshots landen im bestehenden privaten Reviewprozess und lassen vorherige Projektionen
unverändert. Das ist kein automatisches Rückerstattungs-/Widerrufssystem: Ein dort blockierter
Kündigungs-/Widerrufsvorgang muss operativ geklärt werden; vorhandener Zugang wird dabei nicht
heimlich als erfolgreich entzogen ausgegeben. Sichere Reviewzuständigkeit bleibt Releasepflicht.

## 3. Tatsächlich ausgeführte lokale Prüfungen

```sh
npm --prefix functions run test:stripe-period:local
npm --prefix functions run test:payment-compatibility:local
node functions/scripts/check-syntax.mjs
node scripts/check_device_free_quality.mjs
node scripts/prepare_payment_rollout.mjs
git diff --check
```

| Prüfung | Ergebnis / Grenze |
| --- | --- |
| Gezielte Stripefälle | 77 bestanden, 0 fehlgeschlagen/übersprungen; neue Form-/Integrationsfälle und vorhandene atomare Stripefälle |
| Lokale Zahlungsregression | 232 bestanden, 0 fehlgeschlagen/übersprungen; enthält die 77 Stripefälle, nicht zusätzlich dazu zählen |
| Quellguards | Alle 100 registrierten Guards erfolgreich; keine Laufzeit-/Securityzertifizierung |
| Backendsyntax | 133 Produktionsmodule geparst, ohne Initialisierung des Firebase-Roots |
| Rolloutprüfer | Begrenzte zehn Ziele weiterhin konsistent; 13 kombinierte Freigabe-/Nachweisgates weiterhin offen, 0 echte Anbieterfälle |
| Whitespace / Originalpakete | Ohne Befund; IPA-/AAB-Hashes identisch zum geschützten 10060-Checkpoint |

Geprüft: alte/neue und übereinstimmende doppelte Felder, fehlende/ungültige Zeiten, API-Marker,
mehrere Positionen/Einheiten und Pagination, Preis-/Abo-/Kundenbindung, Checkout ohne Laufzeit,
Nullsubscription bei Ablauf/unbezahltem Ausgang, Erhalt derselben Laufzeit, Kündigung, echter
konfigurierter Planwechsel, Wiederholung ohne Kontingentreset und Projektion mit Rollback.
Lokale Signaturen laufen durch die vorhandene HMAC-Prüfung bis zum tatsächlichen Store;
der reale Legacy-Lifecycle-Funktionskörper wird isoliert gegen diesen Store ausgeführt.

Nur synthetische Snapshots, Fake-Secrets und Speicherdaten. Der Speicheradapter ersetzt keinen
Nachweis realer Firestoreparallelität. Keine erneuten Emulatorfälle oder echten Providerlieferungen.
Ausgeführt mit vorhandenem **Node v24.21.0**; Functions deklariert **Node 22**. Dessen tatsächliche
Laufzeit-/Cloudabnahme ist damit nicht behauptet, kein weiterer Runtime-Download vorgenommen.

## 4. Checkpoint und verbleibende Freigabe

Branch `main`, Basiscommit `78b2a29275e2a63de4ac06e35c7755ed6d644fd6`, uncommittierter WIP.
Lokaler Runtime-/Projekt-/Rules-Fingerprint, 145 Dateien:
`2b6c2c2e19fa5b005b7fe5fc69c1ec9c6b33a8b096fd4dffab5286d4ce5798f7`.
Sein Umfang ist der im Rolloutprüfer definierte Teilumfang, kein vollständiges Uploadbundle.
Frühere Nachweise behalten ihren damaligen Fingerprint; sie werden nicht rückwirkend ersetzt.

Logs und neuer Planbericht:
`/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/stripe-period-adapter/`.
Original-IPA SHA256 `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`.
Original-AAB SHA256 `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`.

Der lokale Adapterteil des Stripe-Gates ist erledigt. Tatsächliche Endpoint-/Request-API-Version,
Angebotskonfiguration, isolierte Anbieterabnahme, Runtime und gezielt autorisierter Rollout fehlen
weiterhin. Apples Status-/Umgebungspolitik ist ein eigener offener Punkt. Keine neue
Release-/Cloudfreigabe durch erfolgreiche lokale Tests.
