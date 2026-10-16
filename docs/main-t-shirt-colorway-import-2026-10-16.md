# MAIN-T-Shirt: echte Farbvorschauen übernommen

## Browserbefund und Erfassung

Der bestehende Chrome-Tab wechselte beim Edit-Klick zwar zur Designer-URL, ließ aber den Vorlageninhalt stehen. Nach Neuladen erschien nur der Seitenkopf. Ein neuer normaler Chrome-Tab mit derselben zuvor beobachteten Designer-Adresse (`tid=790863`) lud Farbauswahl und gerendertes Kleidungsmodell erfolgreich. Die Ursache des alten Tabs ist damit nicht abschließend diagnostiziert.

Im neuen Designer ausschließlich Farben und Vorder-/Rückansicht gewählt. Keine Vorlage gespeichert, kein Design geändert und keine Bestellung ausgelöst. Die sechs sichtbaren Renderings für Black, Off White und Heather Gray über den normalen Modell-Canvas erfasst und einzeln visuell geprüft. Keine unbedruckten Grundproduktbilder und keine KI-Umfärbung verwendet.

## Tatsächlich gespeichert und nachgelesen

- Sechs JPEG-Dateien, zusammen 270.424 Bytes, in Firebase Storage ergänzt.
- Inhaltsadressierte Dateinamen, unveränderlicher Cache, SHA-256-Metadaten und Create-only-Vorbedingung; vorhandene Dateien nicht überschrieben.
- Alle sechs Dateien über ihre vorgesehenen App-Downloadadressen erneut geladen und Inhalts-Hashes verglichen.
- `catalog-main-t-shirt`: 18 vorhandenen Größen-/Farbvarianten jeweils die zwei Bilder der entsprechenden Farbe zugeordnet. Firestore-Commit mit ursprünglicher updateTime-Vorbedingung; Zuordnungen anschließend vollständig zurückgelesen.
- Änderungsmaske nur `variants` plus Serverzeit `updatedAt`; bestehende Preise, SKU, Größen, Verfügbarkeit und übrige Variantenfelder erhalten. Keine globalen Store-/Kostenfreigaben geschrieben.

Operatorwerkzeug: `scripts/import_main_tee_colorway_images.mjs`, standardmäßig Vorschau, Schreiben nur mit `--apply`. Verwendet die normale bereits angemeldete Firebase-CLI-Authentifizierung, keine Zugangsdatenextraktion. Review-Datei: `docs/assets/main-t-shirt-colorway-previews-20261016.json`, nicht im App-Bundle. Upload nach [Cloud Storage objects.insert](https://docs.cloud.google.com/storage/docs/json_api/v1/objects/insert) mit Generation-0-Vorbedingung.

## Grenzen und Abnahme

Nur MAIN-T-Shirt vollständig fotografisch für die drei vereinbarten Farben ergänzt; weitere Pieces nicht als erledigt zählen. Vorschauen belegen weder aktuelle Lieferfähigkeit noch fertige Stickdigitalisierung. Zusätzliche Speicherung/Downloads unterliegen Firebase-Abrechnung, keine Zusage absoluter Kostenfreiheit. Die bereits erfolgreich kompilierte neue iOS-Variantenbildgalerie ist noch nicht neu installiert; eine ältere App-Version kann die Zuordnungen ignorieren. Keine Test-Suite ausgeführt, keine funktionale Geräteabnahme. Shop bleibt geschlossen; keine Produktion oder Zahlung.
