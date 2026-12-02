# Jahresangebote und gemeinsame Kaufzulassung — 06.11.2026

Nachfolgender lokaler Stand: [Pending und Wiederaufnahme](pending-membership-recovery-2026-11-06.md) ergänzt die readonly Aktion `inspect`, sichtbare Recoveryzustände und den appweiten nativen Folgeabgleich. Die Zahlen und der Aktionsumfang dieses Dokuments sind der vorherige Prüfcheckpoint, keine neu ausgerollte Version.

## Status und Auftrag

Lokale Quellcodeänderung auf `main` auf der externen SSD. Keine Installation, kein Commit/Push, keine Actions, kein Deployment und keine Store-/Preis-/Kontenänderung. Store-Build 10060 wird nicht neu gebaut, exportiert oder ersetzt. Die Prüfbauten verwenden ausschließlich Kommandozeilen-Overrides 1.0.9/10061 und keine Signatur.

Dieser Durchgang erweitert den [vorherigen Katalog-/Membership-Stand](catalog-membership-flows-2026-11-06.md). Die dort als offen geführte iOS-Jahresauswahl ist damit **im lokalen Code**, nicht im veröffentlichten Build, ergänzt. Ein providerübergreifender Schutz für die angebundenen Kaufstarts ist implementiert; eine globale Garantie gegen jedes Doppelabo ist ausdrücklich nicht gegeben.

## Für Nutzer

- iOS bietet in KI-/Agent-Membership und Einstellungen eine ausdrückliche Monats-/Jahresauswahl. Android bleibt bei derselben Auswahlsemantik. Standardwerte überschreiben keine ausdrücklich gewählte Laufzeit bei Konfigurationsaktualisierung.
- Der Preis stammt vom jeweiligen Store. Jahrespreis ist der Preis für das gesamte Jahr, kein errechneter Monatsvergleich. Keine erfundenen Preis-, Rabatt- oder Aktivierungszusagen. Der Android-Standardtext verspricht keine unbelegte Ersparnis; bereits vom Owner konfigurierte Texte werden nicht live geändert.
- Fehlende Jahresprodukte bedeuten „nicht verfügbar“, nicht Kauf des Monatsprodukts. iOS prüft die echte StoreKit-Laufzeit und verlangt eine gemeinsame nichtleere Apple-Abo-Gruppe für die geladenen Angebote. Android wählt nur einen eindeutigen regulären Basisplan für die gewählte Laufzeit, nicht ersatzweise ein anderes Angebot.
- Bereits vorhandene native Käufe, aktive/ungeklärte Serverzustände und offene Kaufstarts führen zu Wiederherstellung/Storeverwaltung/Support statt einem weiteren Bezahldialog. Ein aktives Abo wird nicht automatisch zu einem anderen Anbieter übertragen oder gekündigt.
- Abbruch ist von ausstehendem Kauf, Netzfehler und bestätigter Freigabe getrennt. Nach Timeout/App-Abbruch bleibt die serverseitige Reservierung erhalten. Nicht einfach erneut bezahlen. Ein unklarer Vorgang kann eine manuelle Supportprüfung erfordern.

## Für Owner / Katalogpflege

Der bestehende Owner-Editor besitzt nun zusätzlich vier optionale Jahreskennungen: iOS Creator/Studio sowie Android Creator/Studio. Monatskennungen und Apple App ID bleiben getrennt. Die CAS-Speicherung erhält unbekannte Konfigurationsfelder und fremde Payment-Einstellungen.

iOS benötigt je Laufzeit eine eigene Produktkennung. Unterschiedliche Pläne dürfen auf keiner Plattform dieselbe Kennung besitzen, auch nicht über Kreuz zwischen Monat und Jahr. Play darf für denselben Plan eine Produktkennung mit unterschiedlichen Basisplänen verwenden; deren genaue Periode bleibt entscheidend. Das ist lediglich Konfigurationsprüfung, kein Nachweis korrekt angelegter Storeprodukte.

Bestehende Neuverkaufsschalter werden nicht umgelegt. Neuverkauf pausieren ist keine Kündigung und darf bestätigte Belege nicht von Wiederherstellung ausschließen. Der tatsächliche native Server-Katalog wurde deshalb von diesem Schalter entkoppelt; mehrdeutige Plan-Zuordnungen bleiben gesperrt.

## Für Entwickler: Grenzen und Datenvertrag

`MembershipBillingPeriod` und die beiden SDK-freien `MembershipPurchaseIntent`-Modelle besitzen Auswahl-/Antwortprüfung, keine Entitlement-Autorität. Native Firebaseadapter übernehmen nur Reserve/Cancel. Die vorhandenen Store-Orchestratoren halten Kontext-Tickets vor/nach Wartepunkten und starten den Store erst nach frischer exakter Serverantwort.

Neue Callable `aiSubscriptionPurchaseGate`: App Check plus bestehende Security-Prüfung, Auth-UID als Ziel, explizite Übereinstimmung mit der im Client eingefrorenen `accountID`, maximal drei Instanzen. Öffentliche Aktionen ausschließlich `reserve` und `cancel`; Clientdaten können weder eine fremde UID auswählen noch einen Kauf als bezahlt bestätigen.

`subscription-purchase-policy.js` bewertet Profile **und rohe kanonische** Entitlements konservativ. `active`, `trialing`, `past_due`, `unpaid`, `pending`, `paused`, `incomplete`, unbekannte/malformed Werte und `checkout_pending` sperren. Eine abgelaufene Checkout-Uhr ist kein Beweis einer abgebrochenen Zahlung. Ein als beendet markierter Status mit zukünftiger/kaputter Periodengrenze bleibt unklar.

`subscription-purchase-gate.js` liest in einer Firestoretransaktion Kontolöschbarriere, Profil, kanonisches Entitlement, Paymentkonfiguration und `aiSubscriptionPurchaseGates/{uid}`. Alle App-Provider konkurrieren um dasselbe Dokument. Eine Reservierung bindet UUIDv4, Anbieter, Plan, Laufzeit und Produkt; Wiederholung derselben unbekannten Anfrage bekommt keine neue Startfreigabe. Es gibt keine zeitgesteuerte Freigabe unklarer Vorgänge.

Native Clients fragen zusätzlich vorhandene Storebelege vor dem Kauf ab. Erst eindeutigem nativem SDK-Abbruch folgt die kontogebundene, idempotente Cancel-Aktion. Sie darf einen inzwischen bestätigten/aktiven Serverzustand nicht freigeben. Pending, Timeout, Ausnahme, Taskabbruch und Kontowechsel senden **keine** automatische Stornierung.

Die Reservierung ist **kein Kaufbeleg**. Erst die vorhandene signierte Apple-/verifizierte Play-Prüfung darf Entitlements schreiben. Der nachgelagerte Abgleich markiert eine passende Reservierung als bestätigt; diese Markierung selbst gewährt keinen Zugang. Bei Serverfehler nach erfolgtem Kauf bleibt Wiederherstellung nötig, nicht erneuter Kauf.

Der vorhandene Stripe-Aboadapter benutzt dieselbe Reservierung, eine UUID-gebundene Idempotency-ID und serverseitige Metadaten. Wiederholung mit bekanntem offenen Checkout liefert nur dessen vorhandene Session zurück. Session-Anhang und `checkout_pending`-Profilprojektion sind gemeinsam transaktional; ein zuvor bestätigender Webhook darf nicht wieder auf pending herabgestuft werden. Verifiziertes bezahltes Checkout-Ereignis bzw. verifizierte Session-Expiration schließen nur den passenden Vorgang. Kein Redirect allein bestätigt Zahlung oder Storno. Die bestehende mobile Stripe-Einstiegssperre bleibt unverändert; hier wird kein neuer Web-/Mobile-Zahlungsweg aktiviert.

Das neue private Dokument enthält keine Beleg-/Purchase-Tokens und ist auch für Owner nicht direkt über Client-Rules les-/schreibbar. Kontolöschung und Kaufstart berühren dieselbe Barriere. Ein ungelöster Kaufstart sperrt automatische Löschung; eine geprüfte Löschoperation entfernt abgeschlossene Admissiondaten über einen internen, operationsgebundenen Pfad. Kontolöschung kündigt kein Storeabo.

## Wichtige Grenzen / Release-Gates

1. **Nicht live:** Ohne späteren gezielten Server-/Rules-Rollout schlägt der neue Pflicht-Preflight geschlossen fehl. Neuer Client und neue Callable gehören in einen abgestimmten Releaseplan. Kein Notfall-Fallback, der bei `not-found` trotzdem kauft.
2. **10060 / Legacy:** Alte Clients besitzen den Preflight nicht. Externe Storeverwaltung, alte App-Versionen, getrennte App-Konten und nicht synchronisierte externe Käufe können diese Kaufzulassung umgehen. Kein serverseitiges App-Gate kann das Apple-/Google-Billing weltweit atomar sperren. Bestehende Referenzen/Provider müssen vor Rollout abgeglichen werden; keine automatischen Erstattungen/Kündigungen.
3. **Cancel ist SDK-Rückmeldung, kein signierter Nichtkaufbeweis:** Der offizielle Client ruft Cancel nur nach eindeutigem Store-Abbruch auf. Ein manipuliertes, authentifiziertes App-Check-Clientgerät ist damit nicht kryptografisch daran gehindert, einen Abbruch zu behaupten. Aktive/kanonische Zustände bleiben gesperrt, aber kein absoluter Betrugs-/Doppelzahlungsnachweis wird behauptet. Unklare tatsächliche Abrechnung muss beim Provider geprüft werden.
4. **Unklare Reservierungen:** Kein automatischer Ablauf. Wiederherstellen bzw. Support muss tatsächliche Providerlage ermitteln; kein „Sperre löschen“-Button ohne diese Prüfung. Ein vollständiges Support-Reconciliation-Werkzeug ist noch nicht Bestandteil dieses Durchgangs.
5. **Play-Migration:** Die bereits lokal ergänzte Kontohash-Prüfung verlangt neue Belege mit `obfuscatedAccountId`. Alte 10060-Käufe ohne Bindung brauchen einen ausdrücklich geprüften Migrationsweg. Dafür kein Backend-Rollout in diesem Auftrag.
6. **Storeabnahme:** Tatsächliche IDs, Jahrespreise, Apple-Abogruppe, Verfügbarkeit, Abbruch/Pending/Restore und Verlängerung müssen vor Freigabe in Store-Sandboxen geprüft werden. Lokale Fakes und erfolgreiche Kompilierung ersetzen keine Kaufabnahme. Bestehender Android-Pending-Folgeabgleich und komplette Abo-Verwaltungs-/Migrationserfahrung bleiben gesonderte Punkte.

## Kosten und Betrieb

Keine neuen SDKs, Abos, Scheduler oder Modellaufrufe. Die zusätzlichen Firestoreoperationen entstehen erst nach späterem Rollout: Reserve normalerweise fünf Dokumentlesevorgänge und zwei Schreibvorgänge (Barriere/Reservierung); native Cancel vier Reads und zwei Writes; Stripe-Anhang drei Reads und bis zu drei Writes; bestätigender Abgleich zwei Reads/zwei Writes. Transaktionswiederholungen können diese Zahlen erhöhen, auch abgewiesene Anfragen lesen Dokumente. Drei Instanzen sind **kein Eurodeckel**. Kein garantierter Gesamtbetriebspreis und keine neue Budgetfreigabe.

## Lokale Nachweise

Belege unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/annual-cross-provider/`. Nur erfundene Daten/localhost-Demoemulator; keine Provideranfragen, echten Konten, Käufe, Nachrichten oder Liveänderungen.

Ergebnis: **94 Membership- und 47 Konfigurations-Assertions in Swift**, **17 Android-JVM-Tests**, **61 lokale Node-Testfälle** und **15 Firestoreemulatorfälle** bestanden. Android Debug-/Release-Kotlin und der unsignierte iOS-Debugbuild erfolgreich. **91 Quellguards** und Backend-Syntaxprüfung für **88 Produktionsmodule** erfolgreich. Diese Zahlen sind auf die genannten Runner beschränkt, keine vollständige App-/Kaufabnahme.

- Swift: exakte Monat/Jahr-Perioden, gemeinsame/fehlende Gruppen, Produktmehrdeutigkeit, alle Felder der Admissionantwort, Wiederholung, vorhandenes Sync-Window und A→B→A; separater Konfigurations-/CAS-/Entwurfsrunner.
- Android JVM: gleiche Admissionantwort, exakte reguläre Laufzeit, fehlende/mehrdeutige Angebote, Katalogkennungen, Entwürfe und CAS. Native SDKs werden dabei nicht gestartet.
- Node: Profil/Canonical-Zustände, unklare Käufe/Neustart, Auth-Zielbindung, Wiederholung, Abbruch, bestätigte/ungeklärte Reservierungen, Stripe-Sessionwiederaufnahme, Anhang-/Webhook-Rennen, echte Adapterparameter mit **ersetztem Fetch**, keine Netzverbindung zum Provider.
- Firestoreemulator: konkurrierende Apple-/Play-/Stripe-/identische Starts, Löschung gegen Kaufstart, verspäteter alter Abbruch, private Rules, kanonischer Konflikt und Löschbereinigung; plus bestehende Kategorie-/Konfigurationsfälle.
- Native Kompilierung und Quellguards separat; keine behauptete Screenshot-/Geräte- oder Storeabnahme. Apple meldet weiterhin übersprungene AppIntents-Metadaten, weil keine entsprechende Framework-Abhängigkeit vorliegt.

10060-Exportintegrität nach der Arbeit per SHA-256 geprüft:

```text
IPA 73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9
AAB 9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5
```

## Primärreferenzen

- [Apple: subscription period](https://developer.apple.com/documentation/storekit/product/subscriptionperiod)
- [Apple: Handling subscriptions billing](https://developer.apple.com/documentation/storekit/handling-subscriptions-billing)
- [Google: Billing backend integration](https://developer.android.com/google/play/billing/backend)
- [Google: Subscription lifecycle](https://developer.android.com/google/play/billing/lifecycle/subscriptions)
- [Google: Subscriptions and base plans](https://developer.android.com/google/play/billing/subscriptions)
