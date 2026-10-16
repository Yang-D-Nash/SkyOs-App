# PODpartner-Bestellkosten – lesende Prüfung 16.10.2026

Interne Betreiber-Kostenreferenz, kein öffentlicher Kataloginhalt. Nur bestehende
Bestelldetails über normale Browsernavigation gelesen. Keine Bestellung angelegt,
bezahlt, geändert oder erneut ausgelöst. Keine Kundennamen/Adressen übernommen.
Anzeige für den Vergleich vorübergehend auf USD gestellt, anschließend EUR wiederhergestellt.

## Aktuelle HORIZON-Musterbestellung, erstellt 13.10.2026

| Piece / vorhandene Variante | EUR-Anzeige | USD-Anzeige | Anzahl |
| --- | ---: | ---: | ---: |
| Balloon Zip, Black S | 33,83 | 37,87 | 1 |
| Pants, Black M | 27,60 | 30,90 | 1 |
| Pants, Black S | 27,60 | 30,90 | 1 |
| Hoodie, Black M | 32,89 | 36,82 | 1 |
| T-Shirt, Black M | 27,52 | 30,80 | 1 |

| Bestellposition | EUR-Anzeige | USD-Anzeige |
| --- | ---: | ---: |
| Production (5 pieces), Bestellaggregat | 149,45 | 167,29 |
| Zeile „0% off“, tatsächlich dargestellter Betrag | −−42,81 | −−47,92 |
| Shipping | 20,06 | 22,46 |
| Tax | 29,92 | 33,49 |
| Total | 242,24 | 271,16 |

Der Betreiber bestätigt: **0 % Rabatt**. Die problematische Zeile ist auch im
sichtbaren DOM der Rabattkomponente zugeordnet, nicht als Branding o. Ä. beschriftet.
Die Differenz besteht in beiden Anzeige-Währungen; bloßes Umschalten löst sie nicht.
149,45 + 20,06 + 29,92 = 199,43 EUR, also 42,81 EUR weniger als der angezeigte Total.
167,29 + 22,46 + 33,49 = 223,24 USD, also 47,92 USD weniger als der angezeigte Total.
Einzelne EUR-Zeilen summieren sich zu 149,44 statt 149,45 EUR; separat behandeln
(ein Cent Anzeigerundung), nicht mit der erheblichen Gesamtdifferenz verwechseln.

Der Steuerhinweis unterscheidet VAT (19 %) 28,40 EUR und Customs duty (Fixed)
1,52 EUR. Nur beobachtete Anbieteranzeige; kein Nachweis für Abziehbarkeit oder
steuerliche Einordnung beim Betreiber. Keine pauschale Division aller Kosten durch 1,19.

Der reine Bestell-Cashflow-Durchschnitt aus dem dargestellten Total ist 48,448 EUR
je Piece. Das ist **kein** bestätigter wirtschaftlicher Stückkostenwert: unterschiedliche
Produkte, Sammelversand, ungeklärte Differenz, möglicher Vorsteuer-/FX-Effekt.
Nicht gleichmäßig als private Kosten auf alle Pieces schreiben.

## Zwei abgeschlossene Vergleichsbestellungen, USD-Anzeige

| Position | April 2026, 5 Pieces | Dezember 2025, 4 Pieces |
| --- | ---: | ---: |
| Production | 360,80 | 183,91 |
| Hang tag | 9,90 | 7,92 |
| Package bag | 12,40 | 4,47 |
| „0% off“ / widersprüchliche Zeile | −−35,94 | −−53,91 |
| Shipping | 25,15 | 20,78 |
| Tax | 72,79 | 37,30 |
| Total | 516,98 | 308,29 |

In beiden Fällen erklärt die ungeklärte Zeile rechnerisch als positiver Betrag
die Differenz zum Total. Daraus folgt nicht die wirtschaftliche Ursache. Die
UI reicht zur Erklärung nicht aus; keine erfundene Zuschlagsbezeichnung vergeben.

April: vier TANGAJOE-Hoodies zu je 83,72 USD und eine ältere Pants zu 25,92 USD.
Hangtags je 1,98 USD und Beutel je 2,48 USD separat. TANGAJOE bleibt ausdrücklich
ausgeschlossen, keine Kostenübertragung auf den aktuellen HORIZON-/MAIN-Hoodie.
Dezember: drei ältere Hoodies und eine Pants; ältere Designs/Preise nicht als
aktuelle Neukalkulation verwenden. Branding ist nachweislich bei manchen
Bestellungen ein separater Posten, aber nicht deshalb automatisch bei allen identisch.

## Konsequenz für die Preisplanung

1. Vorliegende Preise als datierte Referenz für genau die Variante verwenden,
   nicht als bestätigte Höchstkosten aller Größen/Farben oder aktuelle Einkaufsgarantie.
2. Ungeklärte Differenzen mit Originalrechnung/Zahlungsbeleg oder Anbieterklärung
   abstimmen. Weder als Rabatt abziehen noch als fest bestätigte Produktionskosten verteilen.
3. Branding nur zusätzlich kalkulieren, wenn es im konkreten Angebot nicht bereits
   enthalten ist; digitale Einrichtung separat einmalig bzw. anteilig behandeln.
4. Einzelstückversand und gemischte Warenkörbe separat kalkulieren. 20,06 EUR
   Sammelversand für fünf Pieces ist kein Einzelbestellungstarif.
5. Erst anschließend private Kostenpläne, Paymentgebühren, Reserven und
   Zieldeckungsbeitrag bestätigen und Preise bewusst übernehmen.

Keine Preis-/Kosten-/Verkaufsflags auf Firebase geändert. Kein Cloudrollout,
keine Geräteinstallation, kein Funktions- oder Zahlungstest in dieser Prüfung.
