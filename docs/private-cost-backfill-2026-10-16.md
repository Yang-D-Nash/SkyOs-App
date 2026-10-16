# Private Basiskosten-Nachpflege

Ursache der Betreiber-Meldung „Basis-Stückkosten fehlen“: Preisvorschläge änderten
nur Kundenpreise, nicht die privaten merchandiseCosts.unitCost-Felder. Die zuvor
erfolgten Entwurfsspeicherungen hatten Währung und leere variantCosts angelegt.

Über normale angemeldete Firebase-Console-Oberfläche fehlende unitCost-Felder
gezielt ergänzt, ohne bestehende Werte zu überschreiben; keine öffentlichen
Produktkosten, kein Preis-/Verkaufsflag geändert. costReference beschreibt je
Piece Bestellbeleg bzw. vorläufige Angebotsreferenz und unvollständige Landed Costs.
Keine angenommene Steuerabziehbarkeit, keine erfundenen Null-Zusatzkosten.

Erster Eintrag HENTAI Hoodie 33,50 EUR ausdrücklich zurückgelesen. Danach vom
UI-Lauf bestätigt: MAIN Hoodie/Sweatshirt/Snapback/Pants/Shorts/T-Shirt/Crop-Top
sowie HORIZON Balloon Zip/Bomber (jeweils unitCost und Quellenhinweis).
Verbindungsfehler beim nächsten Eintrag HORIZON Pants: Lauf durch Navigation
beendet; nach Neuladen unitCost dort noch fehlend. Vier verbleibende vorhandene
Dokumente separat erneut gestartet: HORIZON Pants/Hoodie/T-Shirt und HENTAI
T-Shirt anschließend jeweils erfolgreich bestätigt (unitCost und costReference,
Lauf ohne Fehler abgeschlossen). Damit 14 von 17 Basiskosten ergänzt.

Nach Fortsetzung MAIN Full-Zip (34,12 EUR), HORIZON Tank (15,55 EUR) und
HORIZON Sweatshirt (32,81 EUR) als fehlende private Dokumente mit costCurrency EUR,
unitCost und datiertem costReference angelegt; UI-Lauf bestätigt alle drei ohne
Fehler. Damit 17/17 Basis-Stückkosten hinterlegt. Individuelle Größen-/Farbkosten
nicht erfunden; leere Variantenkosten nutzen den bestehenden Basis-Kostenfallback.
Bekannte Kosten
sind nur Ausgangsbasis, kein Nachweis vollständiger Gebühren-/Abgaben-/Variantenkosten.
Kein Mindestbeitrag oder vollständig bestätigter Preisplan erfunden.

Lokaler iOS-Code zeigt nun den privaten costReference-Hinweis im Editor, SDK-freier
Kostenevent -> Reader -> kontogebundener Store -> private Produktanreicherung.
Nicht in CodingKeys, nicht im öffentlichen Writer; Kopieren löscht die Herkunft.
Private Writer-merge-Speicherung erhält den bestehenden Quellenhinweis.
iOS-Build ohne Signierung erfolgreich: /tmp/skyos-private-cost-reference-20261016.log.
Shopguard und diff --check bestanden. Keine Funktionstests, Installation, Cloudcode-
Veröffentlichung oder Gitcommit/Push. **Private Firebase-Daten wurden geändert**,
nicht mit einem Cloud-Functions-Deployment verwechseln.
