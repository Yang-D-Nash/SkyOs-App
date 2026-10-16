# HORIZON – unveröffentlichter Preisvorschlag

Stand 16.10.2026. Original-Stückpreise aus der vorhandenen Bestellung werden gemäß
Betreiberbestätigung als Ausgangsbasis akzeptiert. Keine erneute Rechnungsvorlage
als Voraussetzung für diese Planung. Die widersprüchliche Rabattanzeige ist kein
Grund, die bestätigten Original-Stückpreise zu verwerfen. Die Abstimmung des
Bestellgesamtbetrags bleibt eine getrennte buchhalterische Aufgabe.

## Vorschlag: Premium, ohne durchgehend 30 % erzwingen zu müssen

| Piece | Original-Stückpreis EUR | Vorgeschlagener Artikelpreis brutto EUR | Szenario-Deckungsbeitrag EUR | Anteil am Nettoerlös |
| --- | ---: | ---: | ---: | ---: |
| T-Shirt | 27,52 | 64,90 | 12,87 | 21,9 % |
| Pants | 27,60 | 69,90 | 14,45 | 23,0 % |
| Hoodie | 32,89 | 84,90 | 21,04 | 27,9 % |
| Balloon Zip | 33,83 | 89,90 | 24,10 | 30,3 % |

Nur die vier durch diese Bestellung belegten Modelle; keine erfundenen
Originalkosten für Bomber, Tank oder Sweatshirt. Keine Aussage zur Zahlungsbereitschaft
oder zum marktoptimalen Preis. Eine alternative durchgehende 30%-Zielstaffel unter
denselben Annahmen wäre 74,90 / 79,90 / 89,90 / 89,90 EUR.

## Explizite Annahmen, nicht bestätigte Anbietergebühren

- Ein Piece je Bestellung, Lieferung Deutschland, EUR, 19 % Ausgangs-USt.
- Kundenversand 4,90 EUR brutto: bestehender Konfigurationswert, kein neu freigegebener Tarif.
- POD-Versand Shirt 4,44 EUR; übrige drei Modelle 6,83 EUR aus früherer
  Deutschland-Standardversandanzeige. Datierte Planwerte, keine aktuelle Versandgarantie.
- Payment-Budget 3 % vom gesamten Kundenbrutto + 0,35 EUR je Bestellung.
  **Frei gewählte Szenarioannahme**, kein Vertragstarif, kein universeller Maximalbetrag
  für PayPal/Klarna/Karten. Tatsächliche Methoden-/Ländergebühren vor Freigabe abgleichen.
- FX-Budget 5 % des Original-Stückpreises, auf Cent aufgerundet. Keine Kursgarantie.
- Zusätzlich 5 EUR Beschaffungs-/Brandingbudget je Piece, als vorläufige gemeinsame
  Kostenposition: nicht nochmals dieselben enthaltenen Kosten einzeln addieren.
  Tatsächliche zusätzliche Branding-/Zoll-/nicht abziehbare Steuer-/Einrichtungsanteile
  sind noch nicht vollständig bestätigt. Übersteigen sie das Budget, Ergebnis neu rechnen.
- Weitere 5 EUR je Piece als gemeinsame Retouren-/Handling-/Betriebskostenreserve.
  Keine empirisch bestätigte Retourenquote und keine Schadensversicherung.
- Kein Vorsteuerabzug von den bestätigten Original-Stückpreisen unterstellt.
  Keine zusätzliche pauschale Einkaufs-USt aufgeschlagen. Tatsächliche Steuerbelege
  und Abziehbarkeit separat abstimmen; USt-ID allein reicht dafür nicht.
- Kein Rabatt, kein kostenloser Versand, kein Mehrstück-/Auslandsszenario.

Rechenweg in Eurocent:
Gesamtbrutto = Artikelpreis + 490;
Nettoerlös = kaufmännisch runden(Gesamtbrutto × 100 / 119);
Paymentbudget = aufrunden(Gesamtbrutto × 3 / 100) + 35;
Deckungsbeitrag = Nettoerlös − Original-Stückkosten − POD-Versand − FX-Budget
− 500 Beschaffungsbudget − 500 Reserve − Paymentbudget.

Kein endgültiger Gewinn: weitere nicht berücksichtigte Fixkosten, Abgaben,
Einkommen-/Gewerbesteuern und Abweichungen können das Ergebnis reduzieren.
Die Vorschläge garantieren keine Verlustfreiheit. Der ungeklärte Bestellunterschied
wird nicht als bestätigter Stückzuschlag verteilt oder rechnerisch zum Rabatt erklärt.

## Übernahmeweg

Keine privaten Lieferantenkosten in App-Ressourcen, öffentliche Produktdokumente oder
Kundenhinweise einbetten. Diese Datei ist nur interner Arbeitsstand im Repository.
Keine automatische Preis-/Kostenübernahme auf Firebase und keine Veröffentlichung.
Der bestehende private Admin-Preisplaner kann Originalkosten, tatsächliche Kostenanteile
und bestätigte Annahmen speichern; unbekannte Werte nicht als bestätigte Null markieren.
Danach teuerste Größen-/Farbvariante, serverseitige Gebühren-/Versandkonfiguration,
Mehrstückkörbe und bewusst gewählte Verkaufspreise gemeinsam abgleichen.

Quelle für Methodenabhängigkeit, am 16.10.2026 erneut gelesen:
https://stripe.com/de/pricing (Standard-EWR-Karten 1,5 % + 0,25 EUR; nicht universell).
Versand hängt von Ziel/Produkttyp/Menge ab: https://www.podpartner.com/shipping .

## Lokale Admin-Integration nach Betreiberfreigabe

Die vier freigegebenen Kunden-Bruttopreise sind jetzt als gezielte Preisvorschläge im
iOS-Piece-Editor implementiert: nur für die vier exakten eigenen Katalog-IDs und EUR,
nur bei ausgeblendeten, nicht verfügbaren, nicht verkäuflichen, nicht archivierten
Entwürfen ohne verkäufliche Varianten. Keine namensbasierte Zuordnung zu ähnlichen
Pieces oder Altimporten. Keine privaten Einkaufskosten oder Gebühren im App-Bundle.

Übernahme erfordert eine Bestätigung mit Hinweis auf das Ersetzen aller Variantenpreise,
anschließend normales Speichern. Die Übernahme ändert nur Preis-Eingaben im lokalen
Editor; Kosten, Mindestbeitrag, Sichtbarkeit/Verfügbarkeit und Versandkonfiguration
bleiben unverändert. Ein zuvor bestätigter privater Kostenplan wird zur erneuten
Prüfung markiert. Ungespeicherte Änderungen bleiben im bestehenden Verwerf-Schutz.
Persistenz verwendet unverändert den konto-/versionsgebundenen Katalog-Speicherweg.

Lokaler main, kein Commit/Push, keine Funktionstests, keine Installation,
Cloudänderung, Bestellung oder Zahlung. iOS-Debugbuild für generic/platform=iOS
ohne Signierung erfolgreich (`/tmp/skyos-horizon-retail-prices-20261016.log`);
`node scripts/check_shop_boundaries.mjs` und `git diff --check` bestanden.
Kein Nachweis funktionaler Abnahme oder Android-Admin-Parität.
