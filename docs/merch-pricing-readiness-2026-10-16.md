# Preisstruktur / kaufbereiter Shop – 16.10.2026

## Neuester Backendstand

Gezielt submitMerchOrder und startMerchCheckout erfolgreich deployt; Startpolicy,
explizite Gebühren-/Lieferkostenprüfung und manuelle Shopify-Sync-Unabhängigkeit
in diesen beiden Routen jetzt veröffentlicht. Frühere „nicht deployt“-Angaben unten
sind historischer Vorbereitungsstand. Shop geschlossen, Kostenfreigabe false,
launchScope de-stripe-16-v1 live. Keine Gebührenwerte als bestätigt erfunden;
vollständige Landed Costs/Mehrstückversand und funktionale Abnahme bleiben offen.
Details: merch-germany-launch-2026-10-16.md.

## Tatsächlicher Stand

17 neue Pieces, Bilder, Größentabellen und 131 gesperrte Varianten sind in Firebase.
Keine vollständige Preiskalkulation wurde aus einem 0-EUR-Entwurfsplatzhalter abgeleitet.
Kein Produktpreis oder Verkaufsflag wurde in dieser Runde auf Firebase verändert.

Gezielt maskierte, lesende Firestore-Abfragen bestätigen:
- appConfig/commerceSettings: 19 % Steueransatz; Kundenversand DE 4,90 EUR,
  EU/international jeweils 11,90 EUR; kostenlose Lieferung ab 199 EUR.
- profitProtection ist im gelesenen Commerce-Dokument nicht ausdrücklich hinterlegt.
  Der bisherige Quelltext fällt bei fehlenden Payment-Gebühren auf 0 zurück.
  Das ist keine verifizierte Kostenbasis und muss vor Verkaufsfreigabe konfiguriert werden.
- appConfig/paymentMethods: stripe.enabled=true; separate paypal/klarna/bankTransfer-Schalter false.
  Nur diese Flags gelesen, keine Schlüssel oder Tokens. Aktiviert ist kein Nachweis einer
  erfolgreichen Zahlung, eines Webhooks oder einer Rückerstattung.

## Versandempfehlung, noch keine neue Betreiberentscheidung

Zum Start Deutschland und separat ausgewiesener Kundenversand. Betrag noch nicht festgelegt.
Kundenversand ist Bruttoerlös, nicht automatisch kostendeckender POD-Versand. Den Unterschied
zwischen vereinnahmtem Versand netto und tatsächlichen Beschaffungskosten in der Marge berücksichtigen.
Mischkörbe/mehrere Teile und Mindestwert für kostenlosen Versand separat durchrechnen.
Keine Einschränkung der bestehenden Live-Lieferländer oder Versandtarifänderung ausgeführt.

## Neue private iOS-Planung

SDK-freie Modelle MerchPricingPlan / MerchPriceCalculation, eigenständiges Adminmodul
MerchPricingPlanner. Enthalten: Produktion inkl. Druck/Stick, zusätzliches Branding,
nicht abziehbare Beschaffungsabgaben/FX, anteilige Digitalisierung, tatsächlicher POD-Versand,
Retouren-/Ersatzreserve, Betriebskostenansatz, prozentuale und fixe Paymentgebühr,
Kundenversand brutto, Zielbeitrag in Prozent und optionaler Mindestbeitrag.

Unbekannte Eingaben bleiben leer; bestätigte Nullkosten ausdrücklich 0. 30 % ist ein veränderbarer
Planungsstartwert, keine Marktbehauptung; zusätzlicher fester Mindestbeitrag zunächst 0 EUR.
Nur bei vollständigen gültigen Eingaben: konservative Kostendeckung und runder Preisvorschlag
in 5-EUR-Schritten mit ,90-Endung. Kein mathematischer Nachweis des marktoptimalen Preises.

Einzelstückszenario Deutschland/EUR/19 %, keine Rabatte. Nettoerlös aus dem Gesamtbrutto inklusive
Kundenversand. Payment auf dieses Gesamtbrutto; konservativ auf Cent aufgerundet.
Rechnung in Decimal/Minor Units, keine Double-Arithmetik für die Planung. Zielbeitrag nach
Reserven/Betriebskostenansatz, vor verbleibenden unberücksichtigten Kosten bzw. Einkommensteuern.
Keine Gewinnermittlung oder Steuererklärung. Margenprozentsatz ist auf Nettoerlös bezogen, nicht
gleichbedeutend mit Aufschlag auf den Einkaufspreis. Drei Cent Rechenpuffer gegen Rundungseffekte
in der Preisuntergrenze; endgültiger Vorschlag gegen denselben Quote geprüft.

Nach ausdrücklicher Bestätigung der Annahmen kann der Owner Planpreis/Kalkulationskosten auf Piece
und Varianten übertragen. Es gilt der teuerste geplante Größen-/Farbkostenfall; keine Livebestandsgarantie.
Basis-Stückkosten enthalten Produktion, zusätzliches Branding, Beschaffungsanteil und Digitalisierung.
Reserven/Handling fließen stattdessen zusätzlich in den geforderten Mindestbeitrag ein. POD-Versand
bleibt ein separat abzugleichender Checkout-Parameter. Verkaufs-/Sichtbarkeitsflags bleiben unverändert.
Endgültige Speicherung erst durch den normalen Piece-Speicherweg, mit bestehendem Versionsschutz.

Planwerte, Notizen und Prüfmarker werden ausschließlich im owner-lesbaren merchandiseCosts-Dokument
gespeichert und von dort in den Adminstore eingehängt. Nicht in merchandise oder Produkt-Codable.
Kopieren eines Pieces setzt den privaten Plan zurück. Ungespeicherte Planänderungen sind Teil der
Verwerf-Warnung. Keine Anbietergebühren oder privaten Einkaufskosten in das öffentliche App-Bundle eingebaut.

## Recherche / Quellen

- PODpartner: https://www.podpartner.com/pricing-in-full — Produktion, Druck/Stick, Branding,
  Versand und Abgaben beachten; Abrechnung laut Anbieter in USD. EUR-Anzeige nicht blind als
  wirtschaftliche Nettokosten interpretieren. Digitisierung einmalig/anteilig planen, nicht doppelt zählen.
- Versand: https://www.podpartner.com/shipping — Destination, Typ, Stückzahl und Mischkörbe.
- Stripe DE: https://stripe.com/de/pricing — Standard-EWR-Karten öffentlich 1,5 % + 0,25 EUR;
  Klarna ab 2,99 % + 0,35 EUR. Nicht für alle Karten/Länder oder konkrete Sonderverträge gültig.
- PayPal DE: https://www.paypal.com/de/business/paypal-business-fees — Produkt/Vertrag und
  Festgebühr prüfen; nicht einfach Stripes Kartentarif für PayPal/Klarna verwenden.
- Steuerbasis: https://www.gesetze-im-internet.juris.de/ustg_1980/__12.html — deutscher Regelsteuersatz
  19 %. Kein Nachweis der konkreten Vorsteuer-/Einfuhr-/Lieferlandbehandlung aus der USt-ID allein.
- Marktvergleich, kein Preisversprechen: https://www.carhartt-wip.com/de-de/c/herren-essentials-chase
  nennt u. a. Tee 39 EUR, Sweatshirt 79 EUR, Hoodie 89 EUR; stärkere Grafik-/Schnittmodelle teurer
  unter https://www.carhartt-wip.com/de-de/c/herren-sweats-hoodies . Marke/Material/Motivumfang
  sind nicht identisch und begründen keinen automatischen SKYDOWN-Verkaufspreis.

## Offene Schritte bis echter Verkauf

Betreiberbestätigung: vorhandene Original-Stückpreise als Ausgangskosten verwenden.
Konkrete unveröffentlichte HORIZON-Preisstaffel und vollständig getrennte Annahmen
stehen in `horizon-price-proposal-2026-10-16.md`. Die Rabatt-UI-Unstimmigkeit nicht
erneut als Ablehnungsgrund der bestätigten Original-Stückpreise behandeln. Keine
automatische Kosten-/Preisspeicherung und kein Nachweis finaler Gewinne.

Bestehende PODpartner-Bestellungen inzwischen lesend geprüft:
`podpartner-order-cost-audit-2026-10-16.md`. Aktuelle HORIZON-Stückpreise und
separate Brandingkosten aus älteren Bestellungen dokumentiert. Drei Bestellungen
zeigen trotz bestätigter 0 % Rabatt eine widersprüchliche Differenzzeile, auch in USD.
Diese ist noch nicht wirtschaftlich erklärt und darf keine bestätigte Kostenbasis werden.
Keine privaten Firebasekosten oder Verkaufspreise automatisch daraus geschrieben.

1. Belegbare wirtschaftliche Kosten je teuerster Variante, Branding und FX/Abgaben abgleichen.
2. Versandentscheidung und tatsächlich angebotene Paymentmethoden samt Gebühren bestätigen.
3. Server-Margenschutz explizit konfigurieren; Null-Fallback ist keine sichere Schätzung.
   Neuer fokussierter Backend-Helper leitet die Konfigurationsbereitschaft aus den tatsächlich
   gespeicherten Gebühren-/Versandfeldern ab, nicht aus Defaults. Bei aktiviertem Margenschutz
   werden unvollständige Einstellungen mit profit_configuration_incomplete abgelehnt.
   Ausdrücklich gespeicherte Nullwerte bleiben zulässig; deren Richtigkeit muss der Owner prüfen.
   Diese Korrektur ist nicht deployt und ersetzt keine live verifizierte Anbietergebühr.
4. Backendkorrektur gegen alte Shopify-Sync-Abhängigkeit getrennt deployen; noch nicht erfolgt.
5. Preise/Varianten und Kategorien bewusst veröffentlichen, Warenkorb/Checkout/Zahlung/Webhooks,
   Abbrüche, manuelle POD-Abwicklung und Rückerstattung abnehmen. Keine echten Käufe ausgelöst.

Der neue Preisplaner ist lokaler Quelltext, noch nicht auf dem iPhone installiert oder live veröffentlicht.
Keine Funktionstests auf Betreiberwunsch; Compiler-/statische Evidenz separat protokollieren.

Verifikation: finaler iOS-Debugbuild generic/platform=iOS ohne Signierung erfolgreich
(`/tmp/skyos-merch-pricing-plan-final-20261016.log`); node --check für Functions-Einstieg und
profit-protection-readiness.js, statische Shop-/Privatheitsgrenzen und git diff --check bestanden.
Neue Preisplanung nur iOS-Admin; keine Android-Admin-Parität behauptet. Lokaler main,
keine Commit-/Push-/Installations-/Cloudmutation in dieser Runde. Kein Zahlungs-/Bestelltest.
