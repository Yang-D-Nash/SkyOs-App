# Shop-Admin: Designsystem im echten Bearbeitungsflow

## Umsetzung

- Produkt-Basisdaten, Beschreibung, Bild-URLs, Kosten-/Bestandsfelder und Kategorie-Basisdaten verwenden die gemeinsamen TextInput-/Field-Tokens. Währungsfelder behalten Großschreibung, SKU/Slug/URL keine Satzkorrektur. Numerische Position bleibt ein natives typisiertes Feld.
- Produkt-/Kategorie-Sichtbarkeit sowie Verkaufs-/Bestandsoptionen verwenden die gemeinsame Toggle-Zeile. Bestehende Bindings und Save-Verträge bleiben erhalten.
- Varianten-Draftdarstellung liegt in MerchVariantEditor mit expliziten Bindings für Variante und die drei numerischen Entwurfstexte. Adaptive Gruppen stapeln Größen/Farben und Preise/Kosten bei Accessibility-Schriftgrößen. Keine Persistenz-/Preisberechnung im Varianten-UI.
- Nichtleere ungültige Zahlen erhalten direkte Feldhinweise. Die Foundation-Helfer spiegeln die vorhandenen Save-Guards für endliche nichtnegative Geldbeträge bzw. nichtnegative ganze Bestände. Leere optionale Werte bleiben unbekannt; 0 bleibt ein expliziter Wert. Das ersetzt weder die vollständige fachliche noch serverseitige Validierung.
- Lokale Veröffentlichungshinweise verwenden die gemeinsame Statuskarte mit unverändertem Hinweis, dass Lieferfähigkeit, Zahlung, Steuern und POD dadurch nicht bestätigt sind. Fehlende/ausgeblendete Kategorien bleiben separat sichtbar.
- Beide Save-Aktionen prüfen zusätzlich laufendes Speichern/Upload am Einstieg, nicht nur über den deaktivierten Toolbarbutton. Das ist eine lokale Mehrfachaufrufsperre, keine serverseitige Idempotenz.
- Die bestehende globale Tastatur-Done-Leiste der Editoren bleibt zuständig; gemeinsame Felder können ihre eigene Leiste explizit auslassen. So wird nicht zusätzlich pro Feld eine Done-Aktion eingeblendet.

## Unverändert und offen

Verifikation: finaler generischer iOS-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/shop-input-integration-final-ios.log`), alle fünf statischen Boundaryguards, Shop-Guard-JS-Syntax, Git-Whitespaceprüfung und Deutsch-/Englisch-Stringdateiprüfung erfolgreich. Kein Nachweis funktionaler oder visueller Fehlerfreiheit.

Keine Änderung an Preis-/Steuerberechnung, Katalogwriter, Rollen, Checkout oder Fulfillment. Keine Live-Datenmutation und kein Cloud-Rollout. Uploads starten weiterhin sofort; verworfene Upload-Orphans bleiben ein offenes Thema. Endgültige Konflikt-/Serverdaten-/Berechtigungsprüfung bleibt in den bestehenden Stores/Adaptern.

Geräteabnahme offen: neue/bestehende Pieces/Kategorien, Varianten hinzufügen/entfernen, Komma/Punkt, negative/ungültige/leere Werte, explizite Null, Tastatur, große Schrift, Abbrechen mit Entwurf, Upload- und Savefehler. Neue Inlinehinweise sind Deutsch/Englisch lokalisiert; weitere bestehende Admintexte sind weiterhin Deutsch. Nicht als abgeschlossene Lokalisierung deklarieren.

Änderungen lokal auf main, kein Commit/Push, keine Test-Suite oder Installation. Android unverändert. Der neue Variantenbaustein ist im bestehenden Shop-Guard auf Größe/Layergrenzen aufgenommen.
