# Konkrete DE-/Stripe-Planung für 16 Pieces

## Neu belegte Grundlagen

Am 16.10.2026 erneut im angemeldeten PODpartner-Browser gelesen, Deutschland Standard:
T-Shirts/Tanks 4,44 EUR erstes / 1,49 EUR weiteres Piece;
Hoodies/Sweatshirts/Pants 6,83 EUR erstes / 3,89 EUR weiteres Piece.
Transportanzeige 6–10 Werktage, nicht inklusive Produktionsdauer.
Quelle: https://www.podpartner.com/shipping . Höchster Ersttarif plus jeweilige
Zusatzraten ist laut Anbieter das Mischkorbmodell. Konkrete Klassifizierung für
Shorts/Bomber und Sondergebiete nicht dadurch abschließend belegt.

Stripe DE am selben Tag: Standard-EWR 1,5 % + 0,25 EUR, Premium-EWR 2,8 % +
0,25 EUR, internationale Karten 3,15 % + 0,25 EUR, ggf. 2 % für Umrechnung.
Quelle: https://stripe.com/de/pricing . Im bestehenden Stripe-Quelltext wird bei
Stripe-Zahlart card gesetzt; Deutschland-Lieferadresse begrenzt nicht die Herkunft
der Karte. Bisheriges 3%-Planbudget ist daher kein pauschaler Maximalansatz.
Standardtarife sind keine Verifikation des konkreten Vertrags/aller Zusatzdienste.

## Vorgeschlagener Kostenrahmen – nicht als Anbieterfakt speichern

Einzelstück DE/EUR/19 %, keine Rabatte; Kundenversand unverändert 4,90 EUR brutto.
- Payment-Planbudget 5,5 % + 0,35 EUR vom Gesamtbrutto, auf Cent aufgerundet.
- POD-Versand-Planbudget 7,50 EUR erstes / 4,50 EUR weiteres Piece, konservative
  Rundung der beobachteten höchsten Kategorie, keine Livequote/Versandgarantie.
- Ausgangskosten wie in collection-price-proposals-2026-10-16.md, zusätzlich
  5 % FX-Planbudget je Piece und 5 EUR Beschaffungs-/Branding-/Einrichtungsbudget.
- Weitere 5 EUR Retouren-/Handling-/Betriebskostenreserve je Piece.

Beschaffungsbudget und Reserve bewusst getrennt. Belege/Angebote müssen zeigen,
ob Abgaben/Branding/Einrichtung darin gedeckt sind; enthaltene Kosten nicht doppelt
addieren. Die pauschalen Budgets sind **nicht bestätigt**, nicht universell ausreichend
und garantieren keine schwarzen Zahlen. Sondergebiete, separate Pakete, Reklamationen,
höhere tatsächliche Zusatzkosten und individuelle Verträge können Ergebnis verschlechtern.
Kein Vorsteuerabzug auf die Ausgangs-Stückkosten unterstellt, keine Lieferantensteuer
als pauschal abziehbar behandelt. Keine Verrechnung des unbekannten Rabatt-UI-Unterschieds.

## Einzelstück-Szenario nach diesen Budgets

| Piece | Bestehender Artikelpreis brutto EUR | Beitrag nach Planbudgets EUR | Anteil Nettoerlös |
| --- | ---: | ---: | ---: |
| MAIN Hoodie | 84,90 | 16,36 | 21,7 % |
| MAIN Sweatshirt | 74,90 | 13,14 | 19,6 % |
| MAIN Snapback | 39,90 | 5,31 | 14,1 % |
| MAIN Pants | 64,90 | 11,49 | 19,6 % |
| MAIN Shorts | 59,90 | 11,21 | 20,6 % |
| MAIN T-Shirt | 59,90 | 6,97 | 12,8 % |
| MAIN Crop-Top | 44,90 | 5,98 | 14,3 % |
| HORIZON Balloon Zip | 89,90 | 21,06 | 26,4 % |
| HORIZON Bomber | 89,90 | 21,20 | 26,6 % |
| HORIZON Pants | 69,90 | 11,91 | 18,9 % |
| HORIZON Tank | 44,90 | 4,93 | 11,8 % |
| HORIZON Sweatshirt | 79,90 | 14,28 | 20 % |
| HORIZON Hoodie | 84,90 | 18,13 | 24 % |
| HORIZON T-Shirt | 64,90 | 8,07 | 13,8 % |
| HENTAI T-Shirt | 64,90 | 6,25 | 10,7 % |
| HENTAI Hoodie | 84,90 | 17,49 | 23,2 % |

Insbesondere HORIZON Tank erreicht unter dem einheitlich hohen Versandansatz nur
4,93 EUR Restbeitrag. Ein zusätzliches Ziel von mindestens 5 EUR nach Reserven
wäre damit knapp verfehlt; nicht als erfüllte Mindestmarge darstellen. Kein
automatischer Preisaufschlag oder Senkung des Mindestziels. Die übrigen kleineren
Pieces haben ebenfalls keine pauschale 30%-Marge. Kein endgültiger Gewinn.

Rechnung in Cent: Netto = runden((Artikel + Kundenversand) * 100 / 119);
Payment = aufrunden(Gesamtbrutto * 550 / 10000) + 35;
Beitrag = Netto - Ausgangskosten - aufrunden(Ausgangskosten * 5 / 100)
- 500 Beschaffung - 500 Reserve - 750 POD-Versand - Payment.
Keine Funktions-/Sicherheitstests, sondern nachvollziehbare Planung.

## Status / nächste Entscheidung

Dieser Rahmen ist eine konkrete neue Planung zur Betreiberentscheidung, nicht
live als verifiziert eingetragen. Keine produktive profitProtection-Konfiguration,
keine Kostenplan-Bestätigungen, Preisänderungen oder Variantenaktivierungen.
Shop bleibt geschlossen und launchCostsReviewed=false. Zur späteren Übernahme
müssen private unitCost-Ansätze, Mindestbeitrag (inklusive Reserven), Servergebühren
und Zusatzversand zusammenpassen; nur den globalen Configblock zu setzen reicht nicht.
Historische Originalkosten als Quelle erhalten, Aufschläge als Annahmen dokumentieren.
Vor Freigabe die zwei offenen Modellversandklassen und Zusatzkosten abgleichen oder
deren Ausschluss bewusst entscheiden. Keine garantierte Fehlkauf-/Verlustfreiheit.
