# Hosted Checkout: persistente Anfrage-ID und serverseitige Wiederaufnahme

17.10.2026. Lokaler Quelltext, kein Cloud-/Rules-Deploy, keine Installation, keine Käufe oder
Provideraufrufe durch diese Arbeit. Funktionale Tests nach Betreiberentscheidung nicht ausgeführt.

## Umgesetzter Vertrag

1. iOS erzeugt eine UUID v4 pro **neuem** Hosted Checkout. Sie wird vor dem Netzwerkaufruf
   zusammen mit der Auswahl im bestehenden kontoindividuellen Keychain-Eintrag gespeichert.
2. `checkoutRequestID` geht mit Protokollversion 2 an `startMerchCheckoutV2`. Kein Fallback auf
   den alten Endpunkt: Ein älterer Backendstand könnte die ID ignorieren. Der Server bindet sie per SHA-256 an die
   authentifizierte UID. Gleiche Zeichenfolge in zwei Konten ergibt keine gemeinsame Zuordnung.
3. Eine private Zuordnung unter `merchCheckoutRequests` und die deterministische Bestell-ID
   `checkout_<hash>` verbinden Anfrage und Bestellung. Payload-Fingerprint erkennt veränderte
   Auswahl/Adresse/Beträge/Zahlart bei Wiederverwendung derselben ID.
4. Zuordnung, Bestellung, Finanzsnapshot und Bestandsreservierung entstehen in **einer**
   Firestore-Transaktion. Existiert die passende Zuordnung bereits, wird kein zweites Mal
   reserviert und kein bestehender Bestell-/Finanzstand überschrieben. Provider-IO ist außerhalb
   der Transaktion; Firestore-Transaktionswiederholungen erzeugen damit keine Stripe-Aufrufe.
5. Stripe erhält einen stabilen `Idempotency-Key`. Der private Request speichert unveränderliche
   Provider-Eingaben, statt bei Wiederaufnahme heutige Preise/Katalogdaten neu einzusetzen.
6. Session-ID am Auftrag und erfolgreiche Antwort im privaten Request werden gemeinsam
   transaktional gespeichert. Der bestehende Webhook wartet bei fehlender Session-Zuordnung
   weiter auf Wiederholung; Zahlungsbestätigung bleibt server-/webhookeigen.
7. Fehlt dem iOS-Pending-Snapshot nach einem Verbindungsabbruch die Order-ID, fragt der separate
   Callable `recoverMerchCheckoutRequest` ausschließlich die eigene Anfrage ab. Eine vorhandene
   Zuordnung liefert die ursprüngliche Antwort oder setzt nur deren Session-Vorbereitung fort.
   Recovery ohne Zuordnung erstellt **keine** Bestellung. `found: false` gibt deshalb den
   Warenkorb nicht automatisch für einen zweiten Kauf frei: Die erste Anfrage könnte noch laufen.
8. Danach nutzt iOS unverändert die Server-Order-/Owner-/Session-Prüfung aus dem vorigen Block.
   Eine gefundene Checkout-URL ist weiterhin weder Zahlungs- noch Nichtzahlungsnachweis.

## Grenzen der Wiederholung

[Stripe dokumentiert](https://docs.stripe.com/api/idempotent_requests), dass API-v1-Antworten nach
begonnener Ausführung einschließlich Fehlern gespeichert werden und Schlüssel nach mindestens
24 Stunden entfernt werden können. Identische Schlüssel verlangen identische Parameter.

Deshalb lässt dieser Quelltext eine noch unzugeordnete Session-Vorbereitung nur innerhalb von
**20 Stunden** seit dem atomaren Request-Anlegen erneut an Stripe gehen. Ein Fingerprint des
verwendeten Secret Keys und `PROVIDER_VERSION` müssen unverändert sein. Secret-Wechsel oder
Provider-Parameter-Versionswechsel stoppen unklare Versuche zur Supportprüfung. Änderungen am
Stripe-Parameteraufbau müssen die Version erhöhen, statt alte unklare Requests umzudeuten.
Bereits gespeicherte Antworten werden auch danach wiedergefunden; es wird daraus keine neue
Session erzeugt. Merch-POSTs mit Wiederholungsschlüssel haben einen 20-Sekunden-Abbruchtimer.
Der bestehende Abo-POST-Pfad ohne diesen Schlüssel erhält dadurch keinen neuen Timeout.

**Keine universelle Exactly-once-/Fehlerfreiheitszusage:** gecachte Stripe-Fehler, nicht vorhandene
Zuordnungen, zu alte Requests, geänderte Schlüssel, korrupte Daten oder Serverausfälle können
weiterhin Support verlangen. Kein unbegrenztes automatisches Retry, kein sofortiges Provider-
Storno, keine neue Bestellung aus heuristischer Zuordnung nach Namen, Zeit oder Betrag.

## Sicherer Abschluss einer noch nicht angenommenen V2-Anfrage

Auch eine Ablehnung **vor** dem atomaren Order-Anlegen kann einen lokalen Intent ohne Zuordnung
zurücklassen, etwa bei inzwischen geschlossenem Shop oder geänderten Preisen. `found: false`
bleibt deshalb ausdrücklich **kein** Nachweis einer endgültigen Ablehnung.

Neue iOS-Intents speichern die Protokollversion 2. Solange der Startaufruf noch läuft, sind
Abschluss und Statusabruf gesperrt. Danach bietet die Recoverykarte einen ausdrücklich bestätigten
Anfrageabschluss an. Der Recovery-Callable liest in einer Transaktion dieselbe Request-ID sowie
die deterministische Bestellung, private Finanzdaten und die Kontolösch-Barriere:

- Existiert eine Bestellung, gibt es nur `order_exists`. Keine Stornierung, keine Rückzahlung,
  keine Bestandsfreigabe und keine Freigabe für einen zweiten Kauf.
- Gibt es Bestellung/Finanzdaten ohne konsistente Zuordnung, bleibt die Anfrage zur Supportprüfung
  gesperrt. Auch eine vorbereitete Zuordnung ohne Bestellung gilt nicht als Entwarnung.
- Fehlen Zuordnung, Bestellung und Finanzdaten, wird ein terminaler `closed_without_order`-Marker
  unter **demselben** Request-Dokument atomar angelegt. Eine konkurrierende Bestelltransaktion
  muss danach neu lesen und lehnt diesen Marker vor Bestands-/Bestellschreibvorgängen ab.
- Antwortet der Server mit zu UID/Request-ID/Protokoll-/Abschlussversion passendem Nachweis,
  bietet iOS die ausdrückliche Auswahlwiederherstellung an. Ein alter Server ohne Abschlussvertrag
  kann das durch `found: false` oder eine Sessionantwort nicht auslösen.
- Bei Antwortverlust lässt sich der Nachweis erneut lesen; Bestellung und Finanzdaten werden
  nochmals transaktional auf Abwesenheit geprüft. Bei Offline-/Versionsfehlern bleibt die Auswahl
  gesichert und die Sperre bestehen. Während eines laufenden Abgleichs ist auch Wiederherstellen gesperrt.

Die Marker haben **keine TTL**: Frühes Entfernen würde die Sperre gegen verspätete Starts aufheben.
Sie enthalten nur Konto-/Anfragereferenz, Protokoll-/Abschlussversion und Zeit, keine Kontakt-,
Katalog- oder Zahlungsdaten. Bereinigung nur im bereits operationsgebundenen Kontolöschpfad;
dessen persistente Lifecycle-Sperre verhindert danach neue Bestellungen. Das ist ein
Quelltextvertrag, noch kein Nachweis eines erfolgreich geprüften Transaktionsrennens.

## Architektur und Daten

- `merch-checkout-request-policy.js`: SDK-freie ID-/Fingerprint-/Provider-Snapshot-Policy.
- `merch-order-persistence.js`: extrahierte Bestell-/Finanz-/Bestandstransaktion, weiterhin auch
  für den bestehenden nicht-gehosteten Submitweg; dort keine umfassende neue Idempotenz.
- `merch-checkout-handlers.js`: Start und Recovery, bestehende kanonische Checkout-/Preis- und
  Store-Prüfungen über injizierte Funktionen; keine neue Featurelogik im Functions-Einstieg.
- `merch-checkout-request-closure.js`: injizierte Transaktion zum terminalen Abschluss ohne
  Bestellung; keinerlei Provider-IO oder Stornierung einer angenommenen Bestellung.
- iOS: ID im `CheckoutResumeRecord`, Transport im Hosted-Checkout-Adapter, separater
  `CheckoutRequestRecovery`-Adapter, Wiederaufnahme durch den bestehenden Resume-Store.
  `HostedCheckoutSession` liegt jetzt bei den SDK-freien Checkout-Verträgen.

Private Zuordnung enthält Owner-UID, Hash der ursprünglichen Anfrage, Order-ID, Zeit, unveränderliche
Stripe-Eingaben einschließlich Kunden-E-Mail und öffentlichen Bestellpositionen, Schlüssel-Fingerprint
und später Session-Link/Antwort. Keine Rohschlüssel, privaten Lieferantenkosten oder zusätzliche
Adress-/WhatsApp-Kopie. Keine Client-Firestore-Freigabe; der Quelltext-Rules-Deny bleibt zuständig.
Keine Aussage über tatsächlich deployte Rules oder Zugriffstests.

Normale Accountlöschung wird weiterhin bei Bestell-/Finanzdaten zur Supportprüfung gestoppt.
Für zulässige Löschoperationen ist zusätzlich eine operationsgebundene, begrenzte Bereinigung
privater Request-Zuordnungen verdrahtet (etwa bei verwaisten Zuordnungen nach externer Löschung).
Sie erneuert nur die bestehende Deleting-Lease und löscht keine Bestellungen/Finanzdaten.
Aufbewahrung und Zugriff auf Checkout-Links müssen vor Rollout bewertet werden; kein neuer
pauschaler TTL-Mechanismus entfernt offene Zuordnungen im Hintergrund.

## Kompatibilität und Rollout

- Alte Clients ohne Anfrage-ID erhalten serverseitig eine frische UUID pro Aufruf. Das hält den
  bisherigen Payloadvertrag verwendbar, bedeutet aber **keine** Crash-/Retry-Sicherheit dieser
  Clients. Android sendet noch keine persistente Anfrage-ID; diese Parität bleibt offen.
- Bereits gespeicherte iOS-Snapshots ohne ID bleiben lesbar. Keine ID wird nachträglich geraten;
  unbekannte ältere Vorgänge bleiben beim Bestell-/Supportweg.
- Alte Snapshots ohne nachgewiesene V2-Startversion sind nicht selbst schließbar. Der alte
  `startMerchCheckout` bleibt für Bestandsclients vorhanden; neue iOS-Starts verwenden ausschließlich V2.
- Alle drei neuen/angepassten Merch-Callables erzwingen App Check. Erfolgreiche echte iOS-/Android-
  Tokens sind deshalb vor Rollout nachzuweisen; Auth alleine reicht nicht.
- Recovery darf eine **bestehende** Sessionantwort auch bei pausierter Neuerstellung liefern.
  Ohne gespeicherte Antwort wird bei Lockdown/Schreibstopp keine Provider-Vorbereitung fortgesetzt.
  Ein geschlossener Shop storniert nicht rückwirkend bereits akzeptierte Bestellungen.
- Gezielter gemeinsamer Rollout von `startMerchCheckout`, `recoverMerchCheckoutRequest` und
  `startMerchCheckoutV2` sowie dem aktualisierten `deleteCurrentUserAccount` erst nach entsprechender
  Freigabe und Abnahme. V2 muss vor einer Clientfreigabe verfügbar sein; fehlender V2-Endpunkt
  führt bewusst nicht zu einem ungeschützten Legacy-Start.
  Keine pauschale Veröffentlichung anderer Functions/Rules oder Öffnung des Shops.

## Nachweis und noch erforderliche Abnahme

Signierter iOS-Debugbuild generic/platform=iOS erfolgreich:
`/tmp/skyos-checkout-idempotency-build-20261017.log`, `BUILD SUCCEEDED`.
Acht statische Modulguards einschließlich erweitertem Reliability-Guard, Syntax aller 46 produktiven
Backendmodule und Strings-/Privacy-Prüfung lokal bestanden. Testdouble-Signatur an den neuen
Servicevertrag angepasst; keine Tests ausgeführt oder separat kompiliert. Kein CI-Lauferfolg,
Sandboxkauf oder Provider-Laufzeiterfolg daraus ableiten.

Anschlussblock V2-Abschluss: acht statische Guards, Syntax aller nun 47 Backendmodule, zehn
Strings-Dateien und Privacy-Manifest bestanden. Signierter iOS-Debugbuild für generic/platform=iOS
ebenfalls erfolgreich: `/tmp/skyos-checkout-closure-build-20261017.log`, `BUILD SUCCEEDED`.
Keine Funktionstests, Markeranlage oder Provideraufrufe durch diese Prüfung. Androidquellen in
diesem Anschlussblock nicht geändert oder neu kompiliert.

Vor Livebetrieb: gleiche ID parallel, gleiche ID mit anderem Payload, fremde UID, Absturz vor/nach
Order-Commit, Stripe-Antwortverlust, Antwortverlust nach finaler Zuordnung, Webhook-Rennen,
Bestandsreservierung nur einmal, >20 Stunden, Schlüsselwechsel, App Check, Logout und Keychain-
Fehler funktional prüfen. Neue Daten sind kein Beweis für unveränderte Gebühren, Steuern oder Gewinn.
Zusätzlich: Abschluss gegen verzögerten Start in beiden Commit-Reihenfolgen, doppelte Abschlüsse,
verlorene Abschlussantwort, vorhandene Bestellung/Finanzdaten, fremdes Konto, Altversion/Backend-
Rollback, Neustart nach Abschluss und gleichzeitiger Statusabruf/Wiederherstellung abnehmen.
Authentifizierte neue IDs sind außerdem kein Gesamt-Kostenlimit oder Schutz gegen alle Formen
von Missbrauch. Auch die Abschlussroute braucht vor öffentlichem Rollout eine abgenommene
Aufruf-/Dokumentquote; App Check und maxInstances ersetzen diese nicht. Kanonische Preisprüfung gegenüber gleichzeitiger Katalogbearbeitung und appweite
Kosten-/Quotenstrategie bleiben eigenständige Aufgaben.

Technische Grundlage zur Transaktionsgrenze: [Firebase-Transaktionen](https://firebase.google.com/docs/firestore/manage-data/transactions).
