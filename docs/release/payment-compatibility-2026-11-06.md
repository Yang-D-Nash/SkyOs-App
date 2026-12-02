# Serverkompatibilität und Zahlungsflows - 06.11.2026

Status: lokale Codekorrekturen und gezielte Tests abgeschlossen, **keine Livefreigabe**.
Auftrag: zuerst die offenen Server-/Zahlungspunkte der Unternehmens-Releaseakte bearbeiten,
ohne Installation, Push oder Liveänderungen. Keine echten Käufe, Belege, Modellanfragen,
Anbieteraufrufe oder Konten verwendet. Build 10060 bleibt unverändert.

## 1. Konkrete Befunde und Korrekturen

| Befund | Lokale Änderung |
| --- | --- |
| iOS schrieb Profil, kanonische Berechtigung und Admission nacheinander | Neuer injizierter `apple-native-store` übernimmt alle betreffenden Änderungen und das Ereignis in einer Firestoretransaktion |
| Leerer iOS-Clientbelegsatz konnte bestehenden Applezugang entziehen | Leere Sammlung ist kein autoritativer Widerruf; bestehender Applebestand bleibt prüfpflichtig, nicht blind gelöscht/zurückgesetzt |
| Alte Applekopie konnte neuere Belegrevision überdecken | Pro Transaktions-ID/Umgebung zuerst neueste signierte Revision wählen; Widerruf/Upgrade berücksichtigen; ältere Signatur-/Periodenstände nicht über aktuelle Berechtigung schreiben |
| Belegverifikation war eingabeseitig unbeschränkt | Vor Zertifikatsarbeit höchstens 64 Belege, 16 KiB je Beleg, 512.000 Bytes gesamt; keine stille Trunkierung |
| Google-Duplikatpfad ließ passende Admission offen | Gleicher verifizierter Finanzstand darf seine passende reservierte Admission atomar bestätigen, ohne individuelle Kontingente zurückzusetzen |
| Abgelaufener Fremdanbieter konnte legitimen neuen nativen Kauf weiterhin blockieren | Nur ausdrücklich passende neue Admission plus beidseitig geklärter geschlossener Vorzustand erlaubt Übergabe; aktive/unklare Fremdanbieter bleiben gesperrt |
| Merch-Webhook prüfte Session/Betrag vor dem Commit | Neuer injizierter Reconciler liest aktuelle Bestellung und privaten Finanzsnapshot und prüft/verändert sie innerhalb derselben Transaktion |
| Zahlungsfehler/Ablauf konnten privaten und öffentlichen Stand auseinanderlaufen lassen | Passende Statusänderung atomar; reservierten Bestand bei bestätigtem asynchronem Fehlschlag/Ablauf einmal freigeben; verspätete Zahlung nach Freigabe in Review, nicht sofort Produktion |
| Generisches späteres Checkoutereignis konnte Metadaten überschreiben | Nur unterstützte Ereignisse verarbeiten; bestätigte/Review-/geschlossene Fälle nicht zurücksetzen; fehlende/misgebundene/inkonsistente Finanzbelege nicht neu erfinden |
| Stripe-Abocheckout wurde auch ohne `payment_status=paid` aktiv | Unbezahlter Abschluss bleibt `checkout_pending`; keine Freischaltung allein aus dem Ereignisnamen |
| Stripe-Abowebhook schrieb nur das Profil | Injizierte Reconciliation schreibt Profil, Canonical, Ereignis und passende Admission zusammen; frische Rolle, Konto-/Kunden-/Kaufbindung, konfigurierte Preiszuordnung und Ereignisfolge prüfen |
| Alte Stripeereignisse konnten inzwischen aktive Native-Abos überschreiben | Anbieter-/Admissionkonflikte und veraltete/uneindeutige Ereignisse werden privat zur Prüfung abgelegt statt Berechtigung zu überschreiben |

Der HTTP-Webhookadapter prüft die Signatur vor Parsing und Dispatch, behandelt ungültiges JSON
ohne Finanzzugriff und gibt bei unklarem Ausführungsfehler einen retryfähigen Status zurück.
Es wurde keine zweite Providerabfrage, kein neuer Scheduler oder neues öffentliches Endpoint eingeführt.

Die beiden nativen Sync-Callables erhalten lokal explizites `enforceAppCheck: true` und
`maxInstances: 3`. Vor späterem Rollout echte Attestierung beider Plattformen prüfen; ein
Quellcheck oder simuliertes App-Check-Objekt beweist sie nicht.

## 2. Fachliche Grenzen

- Profil und Canonical bleiben zusammengehörig; Zahlungs-/Planentscheidung stammt nicht aus UI.
- Quoten bei unverändertem bestätigtem Finanzstand nicht durch Wiederholung/neueren Kostenbeleg zurücksetzen.
- Alle frischen Rechte-/Lösch-/Produkt-/Anbieterprüfungen erfolgen vor dem Commit.
- Privater Finanzstatus bleibt zugeordnet; widersprüchliche Legacydaten führen zu Reparaturprüfung,
  nicht automatisch zu einem neuen Teilbeleg. Ein 503-Retry ersetzt keinen verantwortlichen Reparaturprozess.
- Refunded/canceled/review-required werden nicht durch alte Erfolgsereignisse wieder produktionsbereit.
- Nettoimport, bezahlte KI-Poolfinanzierung, Produktpreise und Betreiberbudget bleiben unverändert bzw. ausgeschaltet.
- Reihenfolgegleichheit ist nicht überall beweisbar: gleichzeitige widersprüchliche Stripe-Aboereignisse
  mit gleicher Anbieterzeit können Review erfordern. Keine frei erfundene Ordnung und kein verdeckter Liveabruf.

## 3. Tatsächliche lokale Nachweise

Evidenz: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/payment-compatibility/`.

- `local-final.log`: 162 Nodefälle, null Fehler/Skips. Tatsächlicher iOS-Callable bis zur atomaren
  Persistenz mit simulierter Verifikation; Rolle während Verifikation geändert; Beleggrößen,
  Widerrufsrevisionen, veraltete Antworten, echte Exportverdrahtung, Checkout-Recovery und
  vorhandene Zahlungs-/Kontoverträge. Echter Stripe-HMAC-Prüfer gegen nur lokal erzeugte Fakebytes:
  gültig, manipuliert und abgelaufen.
- `emulator-final.log`: 34 Fälle, null Fehler/Skips. Neue Plattform-/Finanztests plus vorhandene
  Checkout-/Admission-/Googlefälle. Apple gegen Google am selben Konto, Löschung gegen Annahme,
  identische parallele Belege, erzwungener Canonical-Schreibfehler, unbezahltes gegen bezahltes
  Ereignis, Zahlung gegen Ablauf und genau einmalige Bestandsfreigabe.
- `static-final.log`: 100 gezielte Quellguards sowie Apple-Ressourcensyntax erfolgreich.
  `check_payment_reconciliation.mjs` prüft die neuen Grenzen; bestehende Guards folgen den
  extrahierten Speicheradaptern, statt frühere Finanz-/Zeitprüfungen zu entfernen.
- `syntax-final.log`: 132 Produktions-Backendmodule geparst, kein vollständiger SDK-/Functionsstart.
- `git diff --check` erfolgreich; Hauptbranch/main und Basiscommit 78b2a292 unverändert.

Erste Zwischenläufe bleiben als Evidenz erhalten: eine Testannahme verlangte „complete“, obwohl
der Fake-Session der echte Status fehlte; vervollständigte Fake-Session. Ein tatsächlicher Rückgabe-
Referenzfehler nach der iOS-Extraktion wurde durch den neuen Compositiontest gefunden und behoben.
Keine echte Testzahlung oder Modell-/Provideranfrage.

Reproduzierbar aus `functions/` mit vorhandenen Abhängigkeiten:

```sh
npm run test:payment-compatibility:local
JAVA_HOME='/Applications/Android Studio.app/Contents/jbr/Contents/Home' \
  npm run test:payment-compatibility:emulator
```

Firestore ausschließlich Demo/localhost:8187; keine Functions-Emulatorinitialisierung, die
unbeabsichtigt Telemetrie oder externe SDKs starten könnte. Appcode/Storepakete in diesem Pass
nicht neu gebaut. Frühere native Nachweise bleiben datierte, separate Nachweise.

## 4. Korrektur früherer statischer Aussagen

Die Logs `server-endpoint-preparation/static.log` und `handbook-static.log` enthielten einen
fehlgeschlagenen Admission-Quellguard: seine enge Textsuche akzeptierte die neue mehrzeilige
Callableoption mit explizitem Timeout nicht. Die spätere Zusammenfassung hatte dennoch pauschal
„alle 99 Guards erfolgreich“ angegeben. **Diese Aussage wird zurückgenommen.**

Der Guard prüft jetzt die betreffenden Optionswerte formatunabhängig; der tatsächliche
Compositiontest prüft sie zusätzlich zur Laufzeit mit Speicherports. Aktueller begrenzter
Gesamtnachweis ist der neue erfolgreiche 100-Guard-Lauf, nicht ein nachträglich grün erklärtes
altes Log. Keine früheren Logs gelöscht oder Tests zur Umgehung abgeschaltet.

## 5. Noch nicht geschlossen: Cloud, Anbieter und Release

1. Die letzte Liveinventur wird hier nicht erneuert: drei fehlende Callables sind weiterhin
   nicht bereitgestellt. Gekoppelte Sync-/Webhook-/Löschhandler und private Regeln müssen mit
   gesonderter Freigabe kompatibel ausgerollt werden; kein blindes Komplettdeployment.
2. Vorher aktuelle Projekt-/Secret-/App-Check-/Produktkonfiguration und alte Datenqualität prüfen.
   Fehlende Jahres-/Androidkennungen nicht mit Testwerten ergänzen. Web-Stripe-Aboprodukte
   brauchen reale Preis-/Kunden-/Ereignisabnahme; Reviewfälle müssen betreibbar sein.
3. Keine echten Apple-JWS, Play-API-ACKs, Store-Restore-Sandboxtests oder echten Stripewebhooks
   durchgeführt. Offline signierte Appletransaktionen beweisen nicht sämtliche späteren Widerrufe.
   Aktuelle Serverstatus-/Notification-, Ablauf-/Grace- und Sandbox/Production-Betriebspolitik
   vor Freigabe abnehmen; diese Tests ersetzen sie nicht und aktivieren keine neue Provideranbindung.
4. Reale Store-/Cloudfunktioninitialisierung, Deploymentversionen und native App-Check-Token bleiben
   separate Nachweise. Der neue Handler verarbeitet keine tatsächlichen Erstattungen/Disputes automatisch.
5. Neuer versionierter Quellencheckpoint, signierte Kandidaten, aktuelle Rechts-/Rechnungs-/
   Supportfreigabe und tatsächlicher Storezustand bleiben offen. Keine Veröffentlichungserlaubnis.

Originalartefakte unverändert: IPA `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`,
AAB `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`.
Keine Kostenlimits erhöht; zusätzliche Transaktions-/Reviewarbeit kann im späteren Cloudbetrieb
selbst Verbrauch verursachen. Ein Eurodeckel für den Gesamtbetrieb wird nicht behauptet.

## 6. Primärquellen und bewusste Entscheidung

Apple beschreibt `currentEntitlements` als Menge derzeitiger Berechtigungen; entfernte/refundierte
Transaktionen erscheinen darin nicht. Ein vom Client gelieferter leerer Satz ist aber kein
unabhängig belegter Serverstatus. Deshalb kein blinder Widerruf und kein zweiter Kauf daraus.
[Apple currentEntitlements](https://developer.apple.com/documentation/storekit/transaction/currententitlements).

Stripe beschreibt doppelte und nicht garantiert geordnete Webhookzustellung. Daher transaktionale
Zustands-/Bindungsprüfung und konservative Konfliktprüfung statt Ankunftsreihenfolge als Wahrheit.
[Stripe Webhooks](https://docs.stripe.com/webhooks),
[Checkout fulfillment](https://docs.stripe.com/checkout/fulfillment).
