# Mehrstück-POD-Versand im Margenschutz

## Geschlossene Quelltextlücke

Bisher zog der Finanzsnapshot einen globalen Versandbetrag pro Bestellung ab,
unabhängig von der Zahl bestellter Pieces. Das kann den Beitrag im Mischkorb
überschätzen. SDK-freier Helper fulfillment-shipping-estimate.js zählt nun echte
Stückzahlen über alle Positionen und rechnet einen ausdrücklich konfigurierten
Zusatzansatz je weiterem Piece, nicht nur je Warenkorbzeile.

profitProtection-Felder je Lieferzone:
- domesticFulfillmentAdditionalShippingCost
- euFulfillmentAdditionalShippingCost
- internationalFulfillmentAdditionalShippingCost

Keine Default-Nullwerte. Bei aktivem Margenschutz und mehr als einem Piece sperrt
ein fehlender/ungültiger Zusatzansatz mit additional_supplier_shipping_missing.
Ein Stück verwendet weiterhin die vorher geprüften Erstversandkosten.
Explizit deaktivierter Margenschutz erhält das bisherige Betreiberverhalten;
die neue Prüfung ist deshalb kein unabänderlicher Verlustschutz.

Geldwerte mit maximal zwei Nachkommastellen in ganze Cent umgewandelt; Multiplikation
mit ganzzahliger Stückzahl, Safe-Integer-Prüfung. Negative Mengen, Bruchteile,
ungültige Geldwerte und Überläufe nicht still tolerieren. Zusatzansatz kann bewusst
0 sein, aber dessen Richtigkeit ist nicht durch den Code bewiesen.

Globale Erst-/Zusatzansätze müssen den teuersten freigegebenen Artikel-/Mischkorbfall
einschließlich tatsächlicher Zusatzkosten abdecken. Keine Provider-Livequote und
keine Behauptung, ein historischer 3,89-EUR-Wert decke automatisch alle Modelle.
Keine Kundentarife, kostenlosen Versandgrenzen oder vorhandenen privaten Kosten geändert.
Shop weiterhin geschlossen, Kostenfreigabe false. Keine Varianten aktiviert.

## Verifikation / Rollout

node --check Helper/Functions und statischer Shopguard bestanden. Keine Funktionstests
auf Betreiberwunsch. Erneuter gezielter Rollout nur submitMerchOrder/startMerchCheckout
aus aktualisierter temporärer Kopie abgeschlossen. Firebase bestätigt beide Updates
Successful update operation und Deploy complete, CLI Exitcode 0. Die Schutzprüfung
ist in diesen zwei Bestellrouten veröffentlicht, keine funktionale Abnahme behauptet.
Log: /tmp/skyos-merch-multi-shipping-deploy-20261016.log.
Keine Rules-/Webhook-/KI-Veröffentlichung, keine Zahlung oder Bestellung.
