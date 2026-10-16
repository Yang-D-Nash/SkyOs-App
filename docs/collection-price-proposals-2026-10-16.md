# Gesamte Kollektion – Preisvorschläge 16.10.2026

Alle 17 eigenen Katalog-IDs abgedeckt: MAIN 8, HORIZON 7, HENTAI 2.
TANGAJOE, DELETE und Dubletten ausgeschlossen. Kein Shopify, keine automatische Produktion.

Die vier bereits bestätigten HORIZON-Kundenpreise bleiben unverändert. Die weiteren
13 Preise sind neue Planungsvorschläge, nicht pauschal vom Betreiber bestätigte Preise.
Der Admin-Editor unterscheidet diese Zustände ausdrücklich.

## Interne Rechenbasis, nicht App-Bundle oder öffentliche Firebasekosten

Original-Stückkosten für HORIZON Balloon Zip/Pants/Hoodie/T-Shirt aus der vorhandenen
Bestellung gemäß Betreiberbestätigung. Alle anderen Kosten aus vorheriger datierter
PODpartner-Angebotsanzeige, überwiegend oberes Ende des beobachteten Preisbereichs.
Kein Nachweis finaler aktueller Einkaufskosten, Einfuhrbehandlung oder aller Varianten.
MAIN-Werte aus podpartner-browser-inventory-2026-10-16.md und
podpartner-collection-audit-2026-10-16.md; übrige HORIZON-/HENTAI-Angebote aus dem
bereits gelesenen Vorlageninventar. Anbieteranzeige schwankt mit Wechselkursen.

| Piece-ID ohne catalog-Präfix | Ausgangs-Stückkosten EUR | Vorschlag brutto EUR | Szenario-Beitrag EUR | Beitrag / Nettoerlös |
| --- | ---: | ---: | ---: | ---: |
| main-hoodie | 34,58 | 84,90 | 19,27 | 25,5 % |
| main-full-zip | 34,12 | 89,90 | 23,80 | 29,9 % |
| main-sweatshirt | 30,17 | 74,90 | 15,80 | 23,6 % |
| main-snapback | 11,44 | 39,90 | 9,99 | 26,5 % |
| main-pants | 24,26 | 64,90 | 13,90 | 23,7 % |
| main-shorts | 20,78 | 59,90 | 13,50 | 24,8 % |
| main-t-shirt | 24,81 | 59,90 | 11,65 | 21,4 % |
| main-crop-top | 14,55 | 44,90 | 10,28 | 24,6 % |
| horizon-balloon-zip | 33,83 | 89,90 | 24,10 | 30,3 % |
| horizon-bomber | 33,70 | 89,90 | 24,24 | 30,4 % |
| horizon-pants | 27,60 | 69,90 | 14,45 | 23 % |
| horizon-tank | 15,55 | 44,90 | 9,23 | 22,1 % |
| horizon-sweatshirt | 32,81 | 79,90 | 17,07 | 24 % |
| horizon-hoodie | 32,89 | 84,90 | 21,04 | 27,9 % |
| horizon-t-shirt | 27,52 | 64,90 | 12,87 | 21,9 % |
| hentai-t-shirt | 29,25 | 64,90 | 11,05 | 18,8 % |
| hentai-hoodie | 33,50 | 84,90 | 20,40 | 27 % |

## Szenarioannahmen und Grenzen

Identischer Rechenweg wie horizon-price-proposal-2026-10-16.md: ein Piece,
Deutschland, 19 % Ausgangs-USt, Kundenversand 4,90 EUR brutto; Paymentbudget
3 % + 0,35 EUR auf Gesamtbrutto, FX-Budget 5 % der Ausgangs-Stückkosten,
zusammen 5 EUR zusätzliches Beschaffungs-/Brandingbudget und weitere 5 EUR
Retouren-/Handling-/Betriebsreserve. Alle Budgets sind veränderbare Annahmen,
keine bestätigten Tarife oder Garantie, dass sämtliche Zusatzkosten gedeckt sind.
In Originalkosten bereits enthaltene Positionen nicht nochmals zusätzlich rechnen.

POD-Versand: Tops 4,44 EUR, Snapback 3,94 EUR, übrige 6,83 EUR. Für Shorts und
Bomber ist 6,83 EUR ausdrücklich nur eine vorläufige Modellannahme, weil deren
konkrete Versandklassifizierung nicht separat verifiziert ist. Vor Freigabe ersetzen.
HENTAI-Shirt hat in dieser Staffel bewusst nur 18,8 % Szenario-Beitrag; keine
pauschale 30%-Marge behaupten. Rabatte/Mehrstück-/Auslandskörbe separat kalkulieren.
Größen-/Farbkosten können von den hier betrachteten Varianten abweichen.
Keine pauschale Vorsteuerabziehbarkeit unterstellt; Lieferantensteuerbehandlung offen.
Deckungsbeitrag ist kein finaler Gewinn oder Verlustfreiheitsversprechen.

## Umsetzung und Status

SDK-freies MerchRetailPriceProposal enthält nur öffentliche Kundenpreisvorschläge,
keine Lieferantenkosten/Budgets. Exakte IDs/EUR; UI nur für vollständig gesperrte,
ausgeblendete, nicht archivierte eigene Entwürfe. Bestätigte Übernahme ersetzt Basis-
und alle Variantenpreise im lokalen Editor, Kosten/Verkaufsflags bleiben unverändert.
Normales Speichern mit bestehendem Konto-/Versionsschutz erforderlich. Kein
automatischer Import in Firebase. Keine Änderung am Kundenversand oder anderen Tarifen.
Ein bestehender privater Kostenplan wird nach Preisübernahme zur erneuten Prüfung markiert.

Statischer Shopguard prüft 17/17-Abdeckung ohne zusätzliche oder doppelte Katalog-ID.
Keine Funktionstests auf Betreiberwunsch. Signierter iOS-Debugbuild erfolgreich
(`/tmp/skyos-collection-retail-device-20261016.log`), Installation auf iPhone von
Yang D. Nash durch devicectl bestätigt. Statischer Shopguard und diff --check bestanden.
Keine Appdatenrücksetzung oder Prozessstart; keine funktionale Abnahme behauptet.
Lokaler main, kein Commit/Push, Cloudrollout oder App-Store-Release.
