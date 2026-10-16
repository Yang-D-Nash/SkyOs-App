# Freigegebener Startumfang: Deutschland / Stripe / 16 Pieces

## Rollout-Fortsetzung (neuester Abschnitt)

CLI-Zugang tatsächlich verifiziert: npx firebase-tools@15.15.0 login war bereits
angemeldet, projects:list bestätigt Zugriff auf skydown-a6add. Frühere Aussage
„kein Deploymentzugang“ war falsch; fehlendes Binary im PATH ist kein Authnachweis.

Live Storekonfiguration über normale angemeldete Console geändert und maskiert
zurückgelesen: isOpen=false unverändert, launchScope="de-stripe-16-v1",
launchCostsReviewed=false. Keine Freigabeprüfung fingiert, Varianten bleiben gesperrt.

Erster gezielter Deploy vor Funktionsupdate wegen fehlender lokaler Abhängigkeiten
abgebrochen. npm ci auf externem Laufwerk nach ausbleibendem Fortschritt unterbrochen;
temporäre Kopie /tmp/skyos-merch-deploy-20261016.gj04G3 mit identischem Source und
Lockfile (SHA256 abgeglichen), dort npm ci --ignore-scripts erfolgreich (1076 Pakete).
Original-package.json und Lockdatei unverändert. Lokales Node 24 meldet Enginewarnung,
Zielruntime bleibt Node 22. Keine ungefragten Framework-/Paket-Upgrades durchgeführt.
Temporäre Kopie bewusst erhalten, keine Abhängigkeitstests ausgeführt.

Gezielter Rollout nur submitMerchOrder und startMerchCheckout in us-central1 gestartet.
Upload und beide Updates abschließend bestätigt: Successful update operation für
startMerchCheckout(us-central1) und submitMerchOrder(us-central1), Deploy complete,
CLI Exitcode 0. Neue Startpolicy, explizite Gebühren-/Lieferkostenbereitschaft und
Entfernung der falschen Shopify-Sync-Abhängigkeit sind in diesen zwei Routen deployt.
Das ist kein Nachweis einer funktionalen Zahlung/Webhook-/Erstattungsabnahme.
Keine Rules, Storage, Hosting, KI-/Media-/Briefingfunktionen oder Webhooks gezielt deployt.
Vorherige Funktionsinventarliste: /tmp/skyos-functions-before-merch-rollout-20261016.json.
Deploylog: /tmp/skyos-merch-targeted-deploy-20261016.log.
Kein Kauf, Zahlung, funktionaler Test, Gitcommit/Push oder App-Store-Release.

Betreiber hat den vorgeschlagenen Umfang bestätigt: Deutschland, Stripe,
MAIN Full-Zip zurückgestellt, übrige 16 Pieces weiter abschließen. Das ist kein
Nachweis fertiger wirtschaftlicher Kosten, Payment-Vertragsgebühren oder Lieferung.

## Backendquelltext

Die folgenden früheren „nicht deployt“-Angaben beschreiben die Vorbereitung;
der neueste Rolloutabschnitt oben ist für diese beiden Funktionen maßgeblich.

Neues fokussiertes SDK-freies Modul `functions/src/payments/merch-launch-policy.js`.
Die Bestellnormalisierung liest bereits serverseitig appConfig/merchandiseStore;
nach Prüfung des Lieferland-/Adressabgleichs greift die neue Policy dort ein.

Konfiguration in diesem Store-Dokument:
- launchScope = "de-stripe-16-v1": DE, Stripe und exakt die 16 eigenen Produkt-IDs.
- launchCostsReviewed muss ausdrücklich true sein; sonst fail-closed vor Bestellung.
- Unbekannte nichtleere Scope-Werte blockieren, keine Aufweichung bei Tippfehler.
- Fehlender/leerer Scope erhält bisheriges Verhalten für Abwärtskompatibilität.

Wichtig: **nicht deployt und noch nicht live konfiguriert**. Lokale Regel allein
begrenzt keinen produktiven Checkout. Kein Firebase-/gcloud-CLI in PATH oder lokales
firebase-tools-Paket gefunden; der angemeldete Browserzugang ist kein CLI-Login.
Keine Browser-Session/Token extrahiert. Kein ungezieltes Deployment des umfangreich
veränderten gesamten Backends. Bis zum getrennt durchgeführten Backendrollout die
Varianten-/Produktverkaufsflags nicht blind aktivieren.

## Tatsächliche Konfigurationsdiagnose

Live ergänzt über normale Firebase-Console-Feldeditoren: HORIZON Sweatshirt
79,90 EUR (Basis und fünf Varianten), HORIZON Tank 44,90 EUR (Basis und vier
Varianten). UI-Lauf bestätigt beide ohne Fehler; Produktverkauf/Sichtbarkeit bleiben
false, Varianten nicht aktiviert. MAIN Full-Zip-0-EUR-Entwurf bewusst unverändert.

Gezielt maskierte lesende Firestore-Abfrage: commerceSettings enthält weiterhin
keinen profitProtection-Block. Kundenversand DE 4,90 EUR, EU/international 11,90 EUR,
kostenlos ab 199 EUR; 19 % Ausgangssteuersatz. Nur Stripe enabled, übrige separate
Zahlmethoden deaktiviert. Keine Secrets oder privaten Schlüssel gelesen.

Bekannte Grenzen: bisherige Lieferantenversandfunktion berechnet nur einen globalen
Zonenbetrag pro Warenkorb, nicht verifizierte gemischte POD-Stückversandkosten.
Basis-Stückkosten sind keine vollständigen Landed Costs; manche nur datierte Angebote.
3 % + 0,35 EUR war Planung, kein bestätigter universeller Stripe-Tarif. Diese Werte
nicht zur kosmetischen Freigabe als verifiziert eintragen. MAIN Full-Zip hat null
Varianten/Farbwahl offen und bleibt zurückgestellt. Keine Funktions-/Zahlungstests
auf Betreiberwunsch, deshalb keine Ende-zu-Ende-Garantie.

Syntaxprüfung von Modul und Functions-Einstieg sowie statischer Shopguard bestanden.
Keine Installation, kein Commit/Push oder Cloudcode-Deployment dieser Regel.
