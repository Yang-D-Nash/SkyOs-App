# Zahlungsanbieter-Abnahme - Arbeitsanweisung und Nachweisvertrag

**Aktueller lokaler Nachweis 09.11.2026:**
[342 Zahlungsfälle und 86 Sandboxclient-Vertragsfälle erneut bestanden](local-payment-recheck-2026-11-09.md).
Das sind keine echten Anbieterfälle. Der gesperrte Client wurde zwischenzeitlich auf Nash
geprüft; die nachfolgende Sperrdarstellung blieb ausschließlich lokal. Die unten beschriebenen
älteren Vorbereitungsstände sind historisch, keine aktuelle Behauptung einer noch fehlenden
Installation. Node-22-Abnahme, Transaktionsanker, echte Anbieterprüfung und Rollout bleiben offen.

Historische [Apple-Vorabprüfung vom 07.11.](apple-provider-preflight-2026-11-07.md): Account-Holder-Zugang
bestätigt, damals noch kein dedizierter IAP-Key/Secret. Danach [genehmigt eingerichtet](apple-iap-secret-provisioning-2026-11-07.md):
ein IAP-Key und rückgelesene Secretversion 1, jedoch `enabled: false`, keine Livebindung oder
Runtimefreigabe. Applefälle weiterhin nicht ohne gesonderte Freigabe starten. Secretanlage und
Metadatenprüfung sind keine bestandenen Providerfälle.
Die [aktuelle Runtimeprüfung und echte Lesecheck-Vorbereitung](apple-runtime-access-2026-11-07.md)
grenzt Policybefund, effektive Runtimeabnahme, Operator-Auth-Lesecheck und vollständige Anbieterfälle
getrennt ab. Keine gemeinsame Secretfreigabe an die von 75 regionalen Functions genutzte Identität
ohne bewusste Entscheidung; eigene Apple-Runtime empfohlen, noch nicht eingerichtet.
Nachfolgend gesondert genehmigt [eigene Identität mit Minimalgrants eingerichtet](apple-dedicated-runtime-2026-11-07.md),
aber nicht verwendet oder aktiviert. Die [Ein-GET-Freigabevorlage](apple-provider-readcheck.request.template.json)
bleibt leer/nicht freigegeben: reale Transaktions-/Kontoreferenzen nur außerhalb von Chat/Git.
Keine Runtime- oder Anbieterabnahme aus der IAM-Einrichtung ableiten.
Die nachfolgend [genehmigte eigene Ankersuche](apple-owner-anchor-check-2026-11-07.md) fand im
verifizierten Ownerprofil/Canonical und der eigenen Apple-Ereignishistorie keinen Anker. Der damit
bedingt freigegebene echte Einmal-Lesecheck bleibt blockiert, 0 Providerrequests. Die leere Vorlage
bleibt leer; kein eigener/anderer Kauf oder fremde Referenz als Ersatz verwendet.
Der folgende [Sandbox-Testkaufplan](apple-sandbox-purchase-preparation-2026-11-07.md) trennt
Applekonto, eigene App-Testidentität, Firebasefreie Beleggewinnung, API-Lesecheck und vollständige
Kaufabnahme. Zwei Monatsprodukte/10060-Konsole lesend bestätigt, kein Kauf oder Konto angelegt.
Neuer Kaufgate-Endpunkt weiterhin fehlend; deshalb keine normale Appbestellung als isolierter Test.
Nachfolgend [separaten StoreKit-Belegclient lokal implementiert/kompiliert](apple-sandbox-client-2026-11-07.md),
mit geschlossenem Standardbuild und ohne Firebase. Noch keine funktionale oder echte Anbieter-
abnahme, Appausführung oder Installation; diese Vorbereitung bleibt außerhalb der 37 echten Fälle.
Danach [86 lokale Zustands-/Speicherfälle bestanden](apple-sandbox-client-local-tests-2026-11-07.md),
mit synthetischen Fakes und temporären Mac-Dateien, ohne StoreKit-/Keychainaufrufe. Das ist
keiner der 37 echten Anbieterfälle; echte Signatur-/Sandbox-/Kaufabnahme bleibt offen.
Nun [eigener DEU-Sandboxkäufer angelegt und Development-Signierung vorbereitet](apple-sandbox-account-signing-2026-11-07.md),
ohne Kauf oder Installation. Ein Accountsetup und lokaler Profilabgleich sind weiterhin keiner
der echten Anbieterfälle; kein Transaktionsanker entstanden, Kaufgate bleibt geschlossen.
Danach [Client development-signiert und das Artefakt streng geprüft](apple-sandbox-client-signed-sealed-2026-11-07.md),
weiterhin ohne Installation/Appstart/Kauf. Das ist lokale Signaturabnahme, kein StoreKit-/
Anbieterfall oder Transaktionsanker; 37 vollständige Anbieterfälle weiterhin nicht ausgeführt.
Neuester [Nash-Gerätevorbereitungsnachweis](apple-sandbox-device-preparation-2026-11-07.md) findet
1.0.6 (10058) mit unzugänglichem Container. Sicheren Backup-/App-Rückweg erst belegen; keine
Installation oder Geräteabnahme. Reine Metadaten-/Signaturprüfung zählt nicht als Anbieterfall.

37 konkrete Fälle sind in der [Protokollvorlage](payment-provider-acceptance.template.json)
vorbereitet, **keiner davon ist als echter Anbieterfall ausgeführt**. Vorhandene 162 lokalen
und 34 Firestore-Emulatorfälle bleiben wertvolle begrenzte Nachweise, aber keine Zahlungsanbieter-
abnahme. Jetzt ausschließlich Vorbereitung, ohne Installation, Push oder Liveänderungen.

## 1. Ablauf pro Fall

1. Testumgebung und Source-Fingerprint festhalten; Testmail-/Pushwege und deaktivierte Produktion/KI prüfen.
2. Ein freigegebenes pseudonymes Appkonto A und bei Bindungsfällen Konto B auswählen.
3. Genau die geplante Aktion einmal starten. Bei unklarem Ausgang zuerst den existierenden Vorgang prüfen.
4. Tatsächliche Anbieteransicht und serverseitigen Status mit UTC-Zeit erfassen, keine Erfolgsmeldung allein glauben.
5. Zusammengehörige Datenquellen vergleichen: Profil, Canonical, Admission, Bestellung, privater Finanzstand und gegebenenfalls Bestand.
6. Ergebnis `passed`, `failed` oder `blocked` begründen und den bereinigten Nachweis referenzieren.
7. Reviewperson zeichnet ab. Unklare Zahlungen bleiben offen; kein weiterer Kauf als improvisierter Test.

Die Vorlage bleibt unveränderte leere Vorlage; für echte spätere Runs eine getrennte interne
Protokollkopie verwenden. Keine echten Belegdaten ins Repository kopieren. `not_run` ist nicht
`passed`, ein blockierter Test kein erlaubtes Überspringen. Pflichtfälle nur durch explizit
bestätigte Einschränkung des Produktumfangs ausschließen, niemals still als erfolgreich markieren.

## 2. Sicherheit vor dem ersten Providerkontakt

Freigegebenes isoliertes Firebase-/Serverziel noch nicht festgelegt. Testempfänger und Sinks,
Konfiguration, Rollen, App Check, funktionierende Testidentität und Kostenfreigabe zuerst bestätigen.
Testkarten in einem Livekonto oder normale Kreditkarten sind kein Ersatz. Keine Sandboxtransaktion
in Produktion, solange Test-/Live-Daten- und Berechtigungsisolation nicht tatsächlich belegt ist.

App-ID iOS `com.skydown.ios`, Androidpaket `com.nash.skyos`; die Zuordnung im tatsächlich verwendeten
Testclient muss geprüft sein. Ein alter installierter Build oder generierter Screenshot beweist
keine neue Server-/Clientkompatibilität. Aktuelle Installation ist in diesem Auftrag ausgeschlossen.

Keine Modellaufrufe, echten Mails/Pushs, Lieferantenaufträge, Lasttests oder Brute-Forceversuche.
Testauszahlung und Testnetto sind keine realen Mittel für bezahlte KI. Die Nettoimport-/Finanzierungs-
flags und RTDN bleiben unverändert; Aktivierung braucht gesonderte Entscheidung und Abnahme.

## 3. Apple - APPLE-01 bis APPLE-07

### Vorbereitung

Sandboxkonto/Storefront, tatsächlich verfügbare Produkte, Laufzeiten, Vertrags-/Anbieterstatus
und verwendete Appversion dokumentieren. Apple unterscheidet lokale StoreKit-Tests und echte
App-Store-Sandbox/TestFlight-Transaktionen. Für die Serververifikation wird ein von Apple
signierter Beleg benötigt; Xcode-eigene Testsignaturen sind kein gleichwertiger Servernachweis.
[Apple Testumgebungen](https://developer.apple.com/documentation/storekit/testing-at-all-stages-of-development-with-xcode-and-the-sandbox).

Keine normale Zahlung als vermeintlichen Sandboxfall freigeben. Testmodus und echte Produktdaten
vor Kauf bestätigen. Sandboxkäufe verursachen laut Apple keine tatsächliche Kundenzahlung;
Server-/Datenbankbetrieb bleibt davon getrennt.
[Apple Sandboxübersicht](https://developer.apple.com/help/app-store-connect/test-in-app-purchases/overview-of-testing-in-sandbox/).

### Nachweise und Erwartungen

Zu APPLE-01/02: Produkt-ID, Monat/Jahr, Appkonto-/App-Account-Token-Zuordnung, verifizierte
Umgebung, Transaktionsreferenz nur bereinigt, belegte Perioden und Status notieren. Profil,
Canonical und reservierte Admission müssen dasselbe Ergebnis tragen.

Zu APPLE-03/04: Abbruch, Unterbrechung, Wiederherstellung und Neustart prüfen. Keine zweite
Zahlung aus einer leeren Clientliste. Eine erfolgreich signierte alte Transaktion nicht als
unabhängigen aktuellen Widerrufs-/Verlängerungsnachweis ausgeben.

Zu APPLE-05/07: Quelle für aktuellen Status, Grace/Billing Retry, Ablauf und Widerruf sowie
Sandbox/Production-Regeln explizit abnehmen. Der [Authentifizierungsnachfolger](apple-status-auth-source-2026-11-07.md)
hat den Reader lokal angebunden und 122 Applefälle simuliert geprüft. Echtes Secret, Rechte,
Serverrevision und Anbieterantworten sind nicht abgenommen, kein Notificationspfad ist aktiviert.
Vor deren Freigabe den neuen Sync nicht deployen. Ist die aktuelle Wahrheit nicht überprüfbar,
diesen Fall blockieren und den Zahlungsrelease nicht freigeben.
APPLE-06 prüft Konto B, Rechtewechsel und Löschung.

## 4. Google Play - PLAY-01 bis PLAY-08

### Testerrolle korrekt unterscheiden

Mitglied einer Play-Testgruppe zu sein bedeutet nicht automatisch Lizenztester für Abrechnungs-
tests zu sein. Paket, tatsächlich kaufendes Google-Konto und explizites Testzahlungsinstrument
kontrollieren. Sonst kann ein Testtrack durchaus reale Käufe ermöglichen. Lizenztester können
von Google angebotene Testzahlungswege verwenden.
[Google Billingtests](https://developer.android.com/google/play/billing/test).

Für Android braucht die spätere native Abnahme einen freigegebenen Android-Testweg und passenden
Client; ein iPhone allein oder eine in den Play-Track eingetragene E-Mail ersetzt das nicht.
Hier wird kein Gerät installiert oder Tester-/Lizenzkonto geändert.

### Reihenfolge und Ergebnis

Produkt/Offer wählen, Kauf starten, APIverifizierte Konto-/Paket-/Produktbindung prüfen, nur
endgültig berechtigten Zustand übernehmen und ACK nachvollziehen. Pending gewährt nichts.
Abbruch, verzögerte Freigabe und abgelehnte Zahlung sind unterschiedliche Ergebnisse.
Bei ACK-Timeout den Providerstatus erneut kontrollieren statt neu zu kaufen.
[Google Integration](https://developer.android.com/google/play/billing/integrate).

Erwartete echte Werte sind Status aus `subscriptionsv2.get`, gebundene Kontohashidentität,
Offer/Produkt, aktuelle Laufzeit, ACK-Zustand und passende Canonical-/Admissiondaten. Rohkauftoken
nicht in Screenshots/Protokollen speichern. Hold, Pause, Grace, gekündigte Restlaufzeit und Ablauf
mit echten Testzuständen prüfen; die einzelnen Gerätebenachrichtigungen sind nicht die Wahrheit.
[Google Abo-Lifecycle](https://developer.android.com/google/play/billing/lifecycle/subscriptions).

PLAY-08 ist ein eigenes Produktgate: Ohne freigegebenen RTDN-Betrieb keinen garantierten
Closed-App-Abschluss behaupten. Entweder gesondert aktivieren/abnehmen oder den begrenzten
Vordergrund-Recoveryumfang ausdrücklich akzeptieren. Keine automatische Topic-/IAMeinrichtung.

## 5. Stripe - STRIPE-01 bis STRIPE-11

### Richtiger Testmodus

Vor Beginn Sandbox/Testmodus, tatsächlich ausgewähltes Konto, ausschließlich Testkeys und
zugehöriges Signingsecret kontrollieren. Keine echten Karten und keine Live-Keys. Testmodus
simuliert Geldbewegungen; er verhindert nicht automatisch App-E-Mails, Produktion oder KI.
[Stripe Testing](https://docs.stripe.com/testing).

Capture der tatsächlichen Webhookversion und Snapshotform ist Pflicht. Der vorbereitete
Handler verarbeitet klassische `event.type`/`data.object`-Ereignisse; Thin-Events nicht
ungeprüft auf denselben Vertrag umstellen. Keine automatische CLI-/Endpointregistrierung.
[Stripe Webhooks](https://docs.stripe.com/webhooks).

### Merch

STRIPE-02/03 nur für tatsächlich freigegebene und verfügbare Zahlungswege ausführen. Kreditkarte,
Klarna oder PayPal nicht allein aus einem UI-Wunsch als aktiviert deklarieren. Die vorhandene
Startpolicy kann auf Deutschland/Stripe begrenzen; Testplan erweitert sie nicht.

STRIPE-04/05: Browserrückkehr, unterbrochene Sessionerstellung und Neustart mit derselben UUID
prüfen. Erwartet: ursprüngliche Session, unveränderte Providerparameter, genau eine Bestellung
und Reservierung. Eine Rückkehrseite ist niemals der Zahlungsbeleg.

STRIPE-06/07: Duplikate, Ablauf gegen Zahlung, falsche Beträge und inkonsistente private
Finanzdaten kontrolliert nur im Testbestand erzeugen. Nach Bestandsfreigabe eintreffende Zahlung
muss zur Prüfung führen, nicht unbemerkt in Herstellung. Fehlende Ledger nicht auf Verdacht anlegen.

### Web-Abos und operative Grenzen

STRIPE-08: Unpaid-Checkout bleibt ausstehend, paid wird konsistent bestätigt. Derselbe Callback
setzt keine individuellen Quoten zurück. Native mobile KI-Abos bleiben Storekäufe; kein
ungeprüfter Web-Checkout als Ersatz für Apple/Google-In-App-Abrechnung.

STRIPE-09 bleibt ein echtes Anbietergate: Der [neue lokale Adapter](stripe-period-adapter-2026-11-06.md)
behandelt alte und neue Periodenformen mit 77 gezielten lokalen Stripefällen. Tatsächliche Version,
Extraktion, SKU, Kardinalität und Konfliktbehandlung am freigegebenen Testziel noch abnehmen,
bevor dieser Pfad freigegeben wird. Kein erfundener Monatszeitraum bei fehlenden Daten.
[Stripe Periodenänderung](https://docs.stripe.com/changelog/basil/2025-03-31/deprecate-subscription-current-period-start-and-end).

STRIPE-10/11: Anbieter-/Kundenkonflikte sowie Erstattung/Dispute durch den genehmigten
Betreiberprozess behandeln. Der aktuelle Merchhandler ist keine vollautomatische Refundmaschine.
Providerfinanzzustand, Kundennachricht und interne Folgeaktion getrennt dokumentieren.

## 6. Welche Daten vergleichen?

| Ablauf | Zu prüfende Quellen / Abgrenzung |
| --- | --- |
| Native/Web-Abo | `users/{A}`, `users/{A}/entitlements/ai`, `aiSubscriptionPurchaseGates/{A}`, zugehöriges `entitlementEvents`-Dokument, bereinigte Providerreferenz |
| Merch | `orders/{orderID}`, `orderFinancials/{orderID}`, `merchCheckoutRequests/{hash}` bzw. direktes Journal und betroffene Bestandsvarianten |
| Löschung/Rechte | `accountCommerceLifecycle/{A}` und aktuelle Rolle; kein Wiederanlegen nach Tombstone |
| Review | `aiSubscriptionReview/{hash}` oder konkreter Auftrag mit Reviewstatus; keine automatische Freigabe aus Existenz eines Prüffalls |
| Versand/Bestätigung | Private Abwicklung, gespeicherte Versandangaben, `orderCustomerNotifications`, `orderAdminNotifications` und Test-Sinks; keine Verwechslung mit Rechnung |

Keine vollständigen Datenbestände lesen/exportieren. Nur freigegebene Testreferenzen, notwendige
Felder und bereinigte Vorher-/Nachherwerte sichern. UID-/Beleghashes sind pseudonyme Daten,
nicht automatisch anonym. Roh-JWS, Kauftoken, Secrets, Signaturheader und volle Adressen weglassen.

## 7. Ergebnis abzeichnen

Ein Nachweis umfasst Fall-ID, UTC-Zeiten, Operator/Reviewer, Source-Fingerprint, Serverrevision,
Clientbuild, Providerumgebung, konkrete Schritte, erwartetes/tatsächliches Ergebnis und bereinigte
Referenz zum internen Beleg. Nur `passed` eintragen, wenn alle erwarteten Invarianten beobachtet sind.

Bei `failed` oder `blocked`: betroffenen Verkauf geschlossen lassen, Referenz erhalten,
verantwortliche Person, nächste sichere Aktion und Frist notieren. Keine Massenbereinigung,
kein manuelles „bezahlt“ zur Umgehung eines fehlgeschlagenen Providerabgleichs.

Der Owner entscheidet anschließend anhand aller relevanten Gates. Eine ausgefüllte JSONstruktur
oder ein lokaler Prüflauf ersetzt weder fachliche Abnahme noch die getrennte Live-/Storefreigabe.
