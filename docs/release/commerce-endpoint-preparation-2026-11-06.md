# Drei Commerce-Endpunkte — lokale Vorbereitung, 06.11.2026

Status: lokal vorbereitet und gezielt getestet, **nicht live bereitgestellt**. Ausgangspunkt ist
die [lesende Releaseinventur](release-readiness-2026-11-06.md): dort fehlten drei Pflichtnamen.
In diesem Schritt kein neuer Liveabruf, keine Installation, kein Storeupload, Gitpush oder Actionslauf.
Der aktuelle Änderungsstand ist kein neuer Releasecheckpoint; `main` bleibt auf Basis `78b2a292`.
Nachfolger: [atomare Zahlungs-/Serverkorrekturen und aktuelle Nachweise](payment-compatibility-2026-11-06.md).

## Für Nutzer und Owner

- Ein Checkoutstart erzeugt eine zu Konto und Auswahl gehörende Vorgangs-ID. Nach einem Timeout
  wird dieselbe Anfrage geprüft, nicht unbemerkt erneut bestellt oder mit aktuellen Preisen ersetzt.
- Wiederaufnahme bestätigt keine Zahlung. `pending` bleibt ausstehend; allein verifizierte
  Zahlungsereignisse dürfen den Zahlungsstatus ändern. Ein leerer Lookup ist keine Freigabe für
  einen zweiten Kauf. Der explizite Abschluss ohne Bestellung ist eine getrennte Serverquittung.
- Der Abo-Kaufstart reserviert einen offenen Storevorgang über Anbietergrenzen hinweg. Das ist
  weder ein aktives Abo noch ein neues KI-Budget. Unklarer Storeausgang bleibt wiederherstellungs-
  bzw. prüfpflichtig, statt nach Zeitablauf automatisch einen weiteren Kauf zu erlauben.
- Eigener Katalog und manuelle PODpartner-Produktion bleiben bestehen. Kein Shopify, automatischer
  Produktionseinkauf, Preiswechsel, Betreiberbudgetanstieg oder neue kostenpflichtige Integration.

## Öffentliche Verträge und lokale Verdrahtung

Alle drei: Gen-2-Callable, `us-central1`, `enforceAppCheck: true`, `maxInstances: 3`,
`timeoutSeconds: 60`. Der Timeout am Abo-Gate ist jetzt explizit gesetzt; er war zuvor implizit.
Das sind technische Laufzeit-/Parallelgrenzen, **kein Gesamt-Eurodeckel**.

| Endpunkt | Eingabe / Ergebnis | Zuständigkeit |
| --- | --- | --- |
| `aiSubscriptionPurchaseGate` | Auth-UID muss `accountID` entsprechen; `reserve` mit UUID-v4, Anbieter, Plan, Periode und exakter Produktkennung; `cancel` nur exakter nativer Vorgang; `inspect` nur eigener minimierter Status | `subscription-purchase-exports`, `subscription-purchase-gate`, `subscription-purchase-recovery`; keine Stripe-Secretbindung |
| `startMerchCheckoutV2` | `checkoutRequestProtocolVersion: 2`, UUID-v4 `checkoutRequestID`, unveränderte Checkoutauswahl; ursprüngliche `orderId`, `sessionId`, `checkoutUrl` | `merch-checkout-handlers`, atomare `merch-order-persistence`; bestehendes Stripe-Secret benötigt |
| `recoverMerchCheckoutRequest` | Eigene UUID; `recover` oder `close_without_order` mit Protokoll 2; `{found:false}`, ursprüngliche Session oder streng gebundene Abschlussquittung | gleicher Handler und `merch-checkout-request-closure`; bestehendes Stripe-Secret, weil Recovery eine vorbereitete Session fertigstellen kann |

Die nativen Swift-/Kotlinadapter referenzieren diese Namen bereits. Keine Client-API geändert,
kein V1-Fallback hinzugefügt. Auth/App Check/Lifecycle bleiben Voraussetzungen. Die Runtimeprüfung
für V2 delegiert weiterhin an den bestehenden `startMerchCheckout`-Sicherheitsoperationsnamen;
die eigenständige V2-Callable erzwingt zusätzlich SDK-seitig App Check. Kein Soft-Fail ergänzt.

Die Factory nimmt jetzt einen optionalen `createCheckoutSession`-Port an. Ohne Injection wird
unverändert `createHostedCheckoutSession` aus dem bestehenden Stripeadapter verwendet. Tests
injizieren ausschließlich einen Fake; Kunden können keinen Adapter über den Request setzen.
Provider-IO bleibt außerhalb von Firestoretransaktionen. Keine Bibliothek installiert oder aktualisiert.

## Erhaltene Checkoutgrenzen

- Bestell-, private Finanz-, Bestands- und Anfragezuordnung werden gemeinsam geschrieben.
  Ein wiederholter gleicher Vorgang reserviert den Bestand nicht erneut. Veränderte Auswahl mit
  gleicher ID wird abgelehnt; die Wiederaufnahme verwendet gespeicherte Providerparameter.
- Derselbe Provider-Idempotenzschlüssel wird im begrenzten 20-Stunden-Fenster wiederverwendet.
  Pause, veränderte Schlüsselbindung, unbekannte Parameterversion oder zu alte offene Vorbereitung
  stoppen eine neue Provideranfrage. Bereits gespeicherte Sessionresultate bleiben abfragbar.
- Abschlussmarker und Start prüfen dasselbe Requestdokument atomar. Ein angenommener Auftrag
  wird durch „ohne Bestellung schließen“ weder storniert noch erstattet; verwaiste/inkonsistente
  Finanz-/Requestdaten gehen in Prüfung. Löschmarker blockieren weitere Annahmen.
- Anfragejournale bleiben server-only. Kunden dürfen ihre Bestellansicht lesen, nicht private Kosten.
  Der tatsächliche Owner darf Finanzdaten lesen; auch er darf sie nicht direkt per Client schreiben.
  Kosten verbleiben in `orderFinancials`, nicht im kundenlesbaren Auftragsdokument.

## Warum die drei Namen allein nicht ausreichen

| Bestehender Pfad | Zu prüfende gekoppelte Änderung vor Freigabe |
| --- | --- |
| `syncIosAiSubscriptionStatus` | Verifizierten Apple-Beleg speichern und passende Admission über `confirmVerified` bestätigen; keine Freischaltung durch Clientbehauptung |
| `syncAndroidAiSubscriptionStatus` | Gemeinsamen Google-Native-Store mit exaktem Konto-/Produktnachweis, geprüftem ACK und atomarem Profil-/Canonical-/Admission-Write verwenden |
| `startAiSubscriptionCheckout` | Nur falls Web-Stripe-Abos angeboten werden: gleiche Reservierung und zugeordnete stabile Session verwenden; mobile Umgehung bleibt gesperrt |
| `stripeMerchWebhook` | Signatur und Originalereignis prüfen; Merchzahlungen korrekt binden; bei Stripe-Abos passende Admission nur nach verifiziertem Abschluss/Ablauf abgleichen |
| `deleteCurrentUserAccount` | Offene Bestell-/Finanz-/Abovorgänge vor Löschung prüfen; Lifecyclebarriere und operationgebundene Journal-/Admissionbereinigung erhalten |
| Bestehende Merch-/Direktbestellpfade | Kompatibilität von Bestandsreservierung, Finanzschema, Lifecycle und Legacyclients separat abnehmen; keine Rückstufung auf ungesicherten V1-Retry |

Die letzte Inventur bestätigt nur das Vorhandensein der bestehenden Funktionsnamen, nicht diese
Codeversion. Ein späteres Funktionsziel deployed den ganzen aktuellen Handler, nicht nur seine
hier erwähnte Zeile. Deshalb zuerst die zugehörigen WIP-Diffs prüfen und den gezielten Umfang
festlegen; kein pauschales `functions`-Komplettdeployment aus diesem Dokument ausführen.

Der vorbereitete RTDN-Worker ist **nicht** erforderlich, um allein den nativen Kaufabgleich bei
offener App bereitzustellen. Er bleibt standardmäßig nicht exportiert/aktiviert. Empfang bei
geschlossener App, Pub/Sub/IAM und API-Kontingent benötigen eigene Freigabe. Nettoimport,
Paid-AI-Policy, Owner-Nettofreigabe und Billingexport bleiben ebenfalls unangetastet.

## Lokale Nachweise und Wiederholbarkeit

Evidenz: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/server-endpoint-preparation/`.

- `backend-local.log`: **87 Nodefälle**, null Fehler/Skips. Darunter zwölf neue Memory-/Compositionfälle
  am tatsächlichen Handler bzw. den tatsächlichen drei Exportausdrücken. Bestehende Sicherheits-,
  Abo-, Closure- und Checkoutberechnungstests sind eingeschlossen.
- `backend-emulator.log`: **20 Fälle**, null Fehler/Skips; fünf neue Checkoutfälle plus bestehende
  Abo-/Google-Abgleichsfälle. Sechs gleichzeitige Starts: genau ein Auftrag, ein Finanzsnapshot,
  eine Bestandsreservierung und dieselbe simulierte Session. Verlust der Providerantwort,
  Abschluss-gegen-Start und Löschung-gegen-Start geprüft. Private Zugriffe erwartungsgemäß verweigert;
  tatsächlicher Owner-Finanzlesezugriff ausdrücklich erlaubt und geprüft.
- `android-gate.log`: kombinierter Abschluss erfolgreich, **475 JVM-Tests / 92 Suiten**,
  Detekt, Lint, Testquellen sowie Shared-Host/Metadaten erfolgreich. Die zwei Safe-Call-Hinweise
  sind weg; der separate SDK-XML-v3/v4-Toolinghinweis ist weiterhin offen.
- `static.log`: enthält den fehlgeschlagenen formatabhängigen Admissionguard; die frühere Aussage
  „99 Guards erfolgreich“ war falsch und ist zurückgenommen. Der Nachfolger dokumentiert den
  korrigierten erfolgreichen 100-Guard-Lauf. `syntax.log`: 126 Backendmodule geparst.
  Keine Behauptung eines laufenden Functions-Emulators oder vollständigen Backendstarts.

Aus `functions/` mit bereits vorhandenen Abhängigkeiten:

```sh
npm run test:commerce-entrypoints:local
JAVA_HOME='/Applications/Android Studio.app/Contents/jbr/Contents/Home' npm run test:commerce-entrypoints:emulator
```

Emulator: ausschließlich `demo-skydown-catalog`, Firestore auf `127.0.0.1:8187`, UI aus,
Dateien seriell gegen frische erfundene Daten. Keine echte Authanmeldung, Provideranfrage,
Store-/Stripezahlung, Benachrichtigung oder Modellanfrage. Der Compose-/SwiftUI-Kaufdialog und
echte App-Check-Tokens wurden nicht getestet. Simulierte Provider-Idempotenz beweist nicht
die Konfiguration des echten Stripekontos oder Ende-zu-Ende-Zustellung echter Webhooks.

## Spätere Freigabereihenfolge — nicht ausgeführt

1. Versionierten Quellencheckpoint, Zielprojekt und begrenzten Funktionsumfang freigeben;
   Änderungen an den oben genannten bestehenden Handlern gesondert prüfen. Wiederaufnahme
   bekannter offener Vorgänge und sichere Reihenfolge im Umstellungsfenster planen.
2. Vorhandene App-Check-Registrierungen, Zahlungs-/Webhook-Secrets, Anbieterrechte und aktuelle
   Produktzuordnungen read-only abgleichen. Letzte Inventur: Android-/Jahreskennungen fehlen;
   solche Angebote geschlossen lassen, keine Kennungen/Preise aus Testfixtures übernehmen.
3. Kompatible Reconciliation-/Lifecyclepfade und benötigte private Rules/Schemata zusammen planen,
   anschließend die drei Callables gezielt bereitstellen. Kein blindes Rules-/Indexdeployment;
   Transaktionsdokumentzugriffe benötigen keinen neuen Composite-Index. Vorhandene Löschqueries
   und das restliche WIP benötigen ihre eigene Abnahme. Keine ungeprüften Live-Sperrflags ändern.
4. Nach Freigabe reale App-Check-/Authfehler, eigene/fremde Wiederaufnahme, Provider-Timeout,
   nativen Storebeleg und signierten Webhook mit ausdrücklich genehmigten Testkonten/Sandbox
   prüfen. Neue Verkäufe nicht freigeben, wenn Settlement oder Recovery unklar bleibt.
5. Erst dann getrennt neuen signierten Appkandidaten festlegen und abnehmen. Keine neue
   Buildnummer oder Uploadfreigabe in diesem Schritt; Originalartefakte 10060 bleiben unverändert.

Rücknahme: neue Starts kontrolliert pausieren, bestehende Vorgänge weiter abgleichen; Journale,
Bestellungen und Finanzdaten nicht löschen und keine offenen Zahlungen aus Lookup-Fehlern ableiten.
Ein Rückrollen allein des Gates bei bereits reservierten Käufen ist kein vollständiger Rollback.
Konkrete Liveaktion, Kosten und Freigabe vor Durchführung separat vereinbaren.

## Kosten und unveränderter Stand

Kein echter Kostenimport, keine neue Mindestinstanz, kein Scheduler, keine Preis-/Modell-/
Budgetänderung. Emulator-/Memoryprüfungen verursachen keine Firebase-/Providerabrechnung;
die Entwicklungs-SSD verwendet lokalen Speicher. Späterer Cloudbetrieb kann trotz begrenzter
Instanzen und Wiederholungsschutz Kosten erzeugen; diese Vorbereitung garantiert keinen 1-/5-€-Deckel.

Build-10060-Originale erneut per SHA256 prüfen und unverändert lassen:

- IPA: `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`
- AAB: `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`
