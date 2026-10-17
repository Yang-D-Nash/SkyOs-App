# Gesamtapp: erster Verlässlichkeitsblock

17.10.2026. Umsetzung lokal auf main, keine Installation, Cloudmutation oder Storeveröffentlichung.
Funktionale Tests sind nach bestehender Betreiberentscheidung nicht ausgeführt.

## 1. KI-Verlauf: Lebensdauer des gemeinsamen Listenerzustands

`FirestoreAIConversationSyncService.observeSnapshot` erstellt einen gemeinsamen Accumulator für
Session- und Nachrichtenlistener. Beide Closures hatten ihn nur schwach referenziert; nach Rückkehr
der Methode bestand dort keine dauerhafte starke Referenz. Die Listener halten ihn jetzt explizit
stark fest, während der Service weiterhin schwach referenziert wird. Die bestehenden
Listener-Remove-Closures bleiben erhalten. Das adressiert den statischen Lebensdauerfehler für
Bot und Agent, ersetzt aber keinen Nachweis von Live-Sync, Thread-Sicherheit oder Kontowechseln.

**Anschluss umgesetzt:** Ein separater seitenweiser Präsentationsvertrag ersetzt die unbegrenzten
Anzeige-Listener für Bot und Agent. Source-Filter vor Limit, konto-/auswahlgebundene Cursor,
explizites Nachladen und eigene Source-/Zeit-/Session-Indexes im Quelltext. Vollständige Wartung
bleibt getrennt; keine Löschentscheidung aus Teilseiten. Details, Kostengrenzen und verbleibende
Lücken: [ai-history-window-2026-10-17.md](ai-history-window-2026-10-17.md).

## 2. Warenkorb und Hosted Checkout: getrennte Module

- `Models/CartItem/CheckoutResumeRecord.swift`: versionierter Auswahl-Datensatz und Verträge.
  Produkt-ID explizit, minimale öffentliche Produktinfos, höchstens zwei Vorschauen je Ebene,
  nur die ausgewählte Variante; keine Adresse, E-Mail, Kontaktdaten oder privaten Einkaufskosten.
- `Services/Payments/CheckoutResumePersistence.swift`: kontoindividueller Keychain-Eintrag,
  `WhenUnlockedThisDeviceOnly`, keine Keychain-Synchronisierung, maximal 512 KiB.
- `Services/Payments/CheckoutResumeVerification.swift`: ausschließlich lesender Serverabruf einer
  konkreten Bestellung mit Auth-UID-, Order-Owner- und, falls vorhanden, Stripe-Session-Abgleich.
  Lokaler Cache und ausstehende lokale Writes gelten nicht als Zahlungsnachweis.
- `ViewModels/Cart/CheckoutResumeStore.swift`: persistierte Auswahl, persistierte Checkout-Absicht,
  Abgleich, Sperr-/Fehlerzustände, Generation gegen verspätete kontofremde Antworten.
- `CartViewModel`: delegiert Wiederaufnahme; Cart-Persistenz bei Änderungen, accountgebundenes
  Laden und Leeren der sichtbaren Auswahl beim Kontowechsel. Keine Daten eines anderen Kontos
  in den aktiven Warenkorb übernehmen.
- `CartCheckoutRecoveryCard`: Status prüfen, dieselbe bestehende Stripe-Checkout-URL öffnen,
  Bestellungen ansehen und bei bestätigtem terminal-unbezahltem Status Auswahl zurückholen.

Die ursprüngliche Checkout-URL wird ausschließlich im geschützten Konto-Eintrag mitgesichert,
nicht in UserDefaults oder Logs. Wiederöffnen erlaubt nur HTTPS/checkout.stripe.com ohne
Userinfo und ohne abweichenden Port. Nach Neustart wird der Link erst nach erfolgreichem
Serverabgleich wieder angeboten. Andere Provider-/Custom-Domains werden hier nicht freigegeben.

Technische Grundlage: [Apple Keychain-Zugriffsklasse](https://developer.apple.com/documentation/security/ksecattraccessiblewhenunlockedthisdeviceonly)
und [Firebase Server-/Cache-Quellen](https://firebase.google.com/docs/reference/swift/firebasefirestore/api/reference/Enums/FirestoreSource).
Die Zugriffsklasse und Serverquelle sind Plattformfunktionen; die projektspezifische Kombination
ist nicht automatisch sicherheitszertifiziert oder funktional abgenommen.

## 3. Zustands- und Abbruchvertrag

| Ereignis | Verhalten im Quelltext |
| --- | --- |
| Warenkorb ändern | Auswahl für das angemeldete Konto lokal sichern; Gastwarenkorb unverändert nicht persistent |
| Hosted Checkout starten | Absicht mit Auswahl **vor** dem Netzwerkaufruf sichern; keine stille Wiederholung eines unklaren Vorgangs |
| Server liefert Session | Order-/Session-ID und URL sichern, Auswahl in Pending-Snapshot halten |
| App-Neustart | Konto-Warenkorb laden; frühere Checkout-Absicht anzeigen und beim Warenkorböffnen Serverstatus lesen |
| Browser meldet Erfolg/Abbruch | Nur mit gespeicherter Referenz korrelieren, dann Serverabgleich; URL bestätigt weder Zahlung noch Nichtzahlung |
| Server bestätigt Zahlung | Pending-Auswahl und Checkout-Link entfernen, neuen Warenkorb erhalten; auf Bestellungen verweisen |
| Server meldet expired/failed | Wiederherstellung als ausdrückliche Aktion anbieten; Mengen-/Variantenkonflikte verändern keine der beiden Auswahlen |
| Server meldet pending/unklar | Keine zweite Bestellung; bestehende Session statt neuer Session anbieten, soweit zugeordnet |
| Neue V2-Anfrage ist noch keiner Bestellung zugeordnet | Explizit bestätigter serverseitiger Abschluss mit terminalem Marker, erst danach Auswahl zurückholen; niemals nur aufgrund `found: false` |
| Konto wechselt | Sichtbaren Zustand zurücksetzen, anderes Konto separat laden; alte Antworten verwerfen |
| Kontolöschung serverbestätigt | Generische UID-Mitteilung aus dem Auth-Adapter; lokale Checkout-Daten für genau diese UID best-effort entfernen |

Die Auswahl ist **keine** Preis-/Bestands-/Zahlungsautorität. Preise/Verfügbarkeit können seit der
Speicherung veraltet sein; die vorhandene serverseitige Checkout-Validierung bleibt erforderlich.
Keine Änderung an Livepreisen, Gewinnberechnung, Zahlartenfreigaben oder Storestatus.

## 4. Wichtige Grenzen – nicht als abgeschlossen darstellen

1. Der Anschlussblock ergänzt persistente Request-ID, atomare serverseitige Zuordnung,
   Provider-Idempotenz und Wiederaufnahme derselben Session. Neue V2-Intents können ohne
   angenommene Bestellung ausdrücklich terminal geschlossen werden; spätere Starts derselben
   ID werden transaktional abgelehnt. Alte/inkonsistente Vorgänge, Providerfehler und zu alte
   Versuche können weiterhin Support brauchen. Noch nicht deployt oder funktional abgenommen;
   Vertrag und Grenzen siehe checkout-request-recovery-2026-10-17.md.
2. Ein Browserabbruch beendet die Stripe-Session nicht. Sofortiges Neubestellen bleibt daher
   gesperrt, bis der Server terminal-unbezahlt meldet; der gleiche Checkout kann erneut geöffnet
   werden. Kein Provider-Cancel/Expire-Aufruf wurde implementiert oder ausgeführt.
3. Keychain-Fehler, ungültige Datensätze und unbekannte Zahlungszustände blockieren neue
   Checkouts. Keine automatische Löschung/Verwerfung zur Umgehung dieser Sperre. Supportweg
   und bessere Self-Service-Recovery sind noch abzunehmen.
4. Keychain-Einträge bleiben beim gewöhnlichen Logout getrennt erhalten, damit dasselbe Konto
   auf demselben Gerät wiederaufnehmen kann. Keine Cloud-/Zweitgerätesynchronisierung. Die
   Löschmitteilung gilt für den normalen App-Löschpfad; externe Auth-Löschungen/Abstürze und
   Fehler bei lokaler Bereinigung brauchen einen Recoveryprozess.
5. Der ältere nicht-gehostete `submitCartAsOrder`-Weg erhält keine umfassende neue
   Idempotenz-/Crash-Wiederaufnahme durch diesen Block.
6. Neue Wiederaufnahmetexte sind deutsche Erstfassung, vorhandene Pflichtaufforderung DE/EN
   angepasst. Vollständige Übersetzungen, reale Keychain-/Rücklink-/Offline-/Kontowechsel-/
   Zahlungsprüfung und Android-Parität bleiben offen.

## 5. Prüfungen und nächste Gesamtapp-Schritte

Acht statische Modulguards, Syntaxparsing aller 43 Backendmodule, zehn Strings-Dateien und
Privacy-Manifest bestanden. Signierter iOS-Debugbuild für generic/platform=iOS erfolgreich:
`/tmp/skyos-core-reliability-build-20261017.log`, `BUILD SUCCEEDED`. Bei der Implementierung
gefundene Actor-Isolationsfehler in Defaultargumenten wurden durch optionale Injektion mit
Adaptererzeugung innerhalb des MainActor-Initializers korrigiert. Keine Tests, Käufe,
Providerstornos, Backend-/Rules-Deploys oder Installation daraus ableiten. Der neue
Reliability-Guard ist Quelltextinspektion, kein Laufzeitbeweis.

Weiter in Reihenfolge: implementierte Checkout-Idempotenz/Abschluss sowie KI-Leseverträge
funktional abnehmen; appweite Mediensteuerung und Zustandswiederherstellung; dann screenweise UI-Abnahme für Home,
Musik/Video, Shop, Studio/Angebote, KI, Chat und Einstellungen mit derselben Zustandsmatrix.
Keine pauschale Frameworkmigration und keine Prozentbehauptung zur Gesamtfertigstellung.
