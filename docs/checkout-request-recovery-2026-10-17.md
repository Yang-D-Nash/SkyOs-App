# Hosted Checkout: persistente Anfrage-ID und serverseitige Wiederaufnahme

17.10.2026. Lokaler Quelltext, kein Cloud-/Rules-Deploy, keine Installation, keine Käufe oder
Provideraufrufe durch diese Arbeit. Funktionale Tests nach Betreiberentscheidung nicht ausgeführt.

## Umgesetzter Vertrag

1. iOS erzeugt eine UUID v4 pro **neuem** Hosted Checkout. Sie wird vor dem Netzwerkaufruf
   zusammen mit der Auswahl im bestehenden kontoindividuellen Keychain-Eintrag gespeichert.
2. `checkoutRequestID` geht an `startMerchCheckout`. Der Server bindet sie per SHA-256 an die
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

Insbesondere kann auch eine Ablehnung **vor** dem atomaren Order-Anlegen einen lokalen Intent
ohne Zuordnung zurücklassen, etwa bei inzwischen geschlossenem Shop oder geänderten Preisen.
`found: false` darf nicht blind als endgültige Ablehnung interpretiert werden, weil eine andere
Ausführung derselben Anfrage noch validieren könnte. Ein belastbarer Self-Service-Abschluss
dieser Fälle benötigt noch einen serverseitigen Registrierungs-/Ablehnungs- bzw. Tombstone-
Vertrag mit Versionsnachweis, der verspätetes Anlegen ausschließt. Bis dahin bleibt dieser
Komfort-/Recoveryfall gesperrt; er ist ein Release-Abnahmepunkt, keine fertige Supportautomatik.

## Architektur und Daten

- `merch-checkout-request-policy.js`: SDK-freie ID-/Fingerprint-/Provider-Snapshot-Policy.
- `merch-order-persistence.js`: extrahierte Bestell-/Finanz-/Bestandstransaktion, weiterhin auch
  für den bestehenden nicht-gehosteten Submitweg; dort keine umfassende neue Idempotenz.
- `merch-checkout-handlers.js`: Start und Recovery, bestehende kanonische Checkout-/Preis- und
  Store-Prüfungen über injizierte Funktionen; keine neue Featurelogik im Functions-Einstieg.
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
- Beide neuen/angepassten Merch-Callables erzwingen App Check. Erfolgreiche echte iOS-/Android-
  Tokens sind deshalb vor Rollout nachzuweisen; Auth alleine reicht nicht.
- Recovery darf eine **bestehende** Sessionantwort auch bei pausierter Neuerstellung liefern.
  Ohne gespeicherte Antwort wird bei Lockdown/Schreibstopp keine Provider-Vorbereitung fortgesetzt.
  Ein geschlossener Shop storniert nicht rückwirkend bereits akzeptierte Bestellungen.
- Gezielter gemeinsamer Rollout von `startMerchCheckout`, `recoverMerchCheckoutRequest` und
  dem aktualisierten `deleteCurrentUserAccount` erst nach entsprechender Freigabe und Abnahme.
  Keine pauschale Veröffentlichung anderer Functions/Rules oder Öffnung des Shops.

## Nachweis und noch erforderliche Abnahme

Signierter iOS-Debugbuild generic/platform=iOS erfolgreich:
`/tmp/skyos-checkout-idempotency-build-20261017.log`, `BUILD SUCCEEDED`.
Acht statische Modulguards einschließlich erweitertem Reliability-Guard, Syntax aller 46 produktiven
Backendmodule und Strings-/Privacy-Prüfung lokal bestanden. Testdouble-Signatur an den neuen
Servicevertrag angepasst; keine Tests ausgeführt oder separat kompiliert. Kein CI-Lauferfolg,
Sandboxkauf oder Provider-Laufzeiterfolg daraus ableiten.

Vor Livebetrieb: gleiche ID parallel, gleiche ID mit anderem Payload, fremde UID, Absturz vor/nach
Order-Commit, Stripe-Antwortverlust, Antwortverlust nach finaler Zuordnung, Webhook-Rennen,
Bestandsreservierung nur einmal, >20 Stunden, Schlüsselwechsel, App Check, Logout und Keychain-
Fehler funktional prüfen. Neue Daten sind kein Beweis für unveränderte Gebühren, Steuern oder Gewinn.
Authentifizierte neue IDs sind außerdem kein Gesamt-Kostenlimit oder Schutz gegen alle Formen
von Missbrauch. Kanonische Preisprüfung gegenüber gleichzeitiger Katalogbearbeitung und appweite
Kosten-/Quotenstrategie bleiben eigenständige Aufgaben.

Technische Grundlage zur Transaktionsgrenze: [Firebase-Transaktionen](https://firebase.google.com/docs/firestore/manage-data/transactions).
