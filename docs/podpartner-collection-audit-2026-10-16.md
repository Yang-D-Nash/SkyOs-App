# Kollektionen: Vollständigkeits- und Namensabgleich

Nutzerauftrag: vorhandene PODpartner-Kollektionen prüfen, versehentlich fehlende Standardpieces bei belegtem Designbezug ergänzen, identifizierbare Namen verwenden und später in den App-Shop übernehmen. Nutzer korrigiert „Pentagramm“ zu Hentai; zwei Hentai-Pieces sind gewollte Produkte, keine Testvorlagen.

## Gefundener Iststand

27 Vorlagen über drei Seiten. Davon 16 nicht als DELETE/Duplicate benannte Pieces, eine ausdrücklich benannte HORIZON-Hoodie-Dublette und zehn DELETE-Vorlagen mit tatsächlich vorhandenen Designs. Kein Nachweis einer früheren Löschung aus dieser aktuellen Bestandsliste ableitbar. „Pending digitization“ ist kein Löschstatus.

| Zuordnung | Vorhandene benannte Pieces |
| --- | --- |
| MAIN / Standard | Hoodie (bisher SKYDOWN HOODIE), Full-Zip Hoodie, Sweatshirt, Snapback, Pants, Shorts |
| HORIZON | Balloon Zip, Bomber, Pants, Tank, Sweatshirt, Hoodie, T-Shirt |
| HENTAI | hentai shirt, hentai hoodie |
| TANGAJOE | 22 Skydown Hoodie Tangajoe |

Frontvorschau HORIZON-T-Shirt: blauer Bilddruck mit japanischer Schrift. MAIN-Vorschauen: blau/violettes Skydown-Zeichen. Hentai-Frontvorschauen: kleine helle Brustschrift; Rückseiten nicht aus dieser Ansicht bewertbar. Deshalb keine Behauptung, dass ein bestimmtes vollständiges Motiv oder alle Druckpositionen geprüft sind.

## Weder löschen noch blind ergänzen

Die DELETE-Einträge umfassen unterschiedliche Kreismotive, Wortmarken, Shorts und weitere Oberteile. Einige gleichartige Grundprodukte liegen bei stark unterschiedlichen angezeigten Preisen, etwa Shirts um 28,29–29,25 EUR, 56,59–57,54 EUR oder 67,53–68,49 EUR. Nicht nach Namen oder Grundprodukt allein zusammenführen. Unterschiede können Druckumfang, Stick-/Digitisierung, Gestaltung oder andere Konfigurationen betreffen; Ursache noch nicht einzeln belegt.

Ein Standard-/MAIN-T-Shirt mit dem exakt passenden Druckumfang ist bisher nicht eindeutig zugeordnet. Ebenso kann die Sollkollektion nicht aus der bloßen Existenz eines Produktgrundtyps abgeleitet werden. Keine zusätzlichen Kleidungsarten nur zur rechnerischen Vollständigkeit erzeugen. Erst Vorlagenrückseite, Designpositionen und Optionen mit dem gewünschten Standardmotiv vergleichen; dann gegebenenfalls neue Vorlage, nicht bestehende DELETE-Daten überschreiben.

## Eindeutige Namenskonvention für Übernahme

`SKYDOWN 22 — <KOLLEKTION> <PIECE>`; im App-Shop getrennte Kollektion und kürzerer Produkttitel. Quellenname/ID intern erhalten, nicht über den Namen als einzigem Bestellschlüssel abwickeln.

- SKYDOWN HOODIE → SKYDOWN 22 — MAIN HOODIE
- hentai shirt → SKYDOWN 22 — HENTAI T-SHIRT
- hentai hoodie → SKYDOWN 22 — HENTAI HOODIE
- 22 Skydown Hoodie Tangajoe → SKYDOWN 22 × TANGAJOE — HOODIE
- Vorhandene MAIN-/HORIZON-Namen ansonsten konsistent beibehalten; Dublette separat markieren und nicht ungeprüft publizieren.

Diese Umbenennungen sind Zuordnungsvorschläge, noch keine bestätigten Provideränderungen. Die normalen sichtbaren Inline-Namenskontrollen wurden versucht; Chrome-DOM zeigt weiterhin readonly-Textfelder, kein editierbares Formular und keine bestätigte Speicherung. Readonly nicht entfernt, keine versteckte API oder Zugangsdaten verwendet. Keine Namen durch einen vermeintlichen Erfolg ersetzt.

## Aktueller Lieferstand / Grenzen

Bildprüfung der vorhandenen Frontvorschauen und Namensinventar abgeschlossen. Vollständigkeitsbeweis, Rückseiten-/Variantenabgleich, neue Standardvorlagen, Umbenennungen, finale Verkaufspreise und Firebaseimport stehen aus. Keine Vorlage gelöscht, kein Add-to-store/Order ausgeführt, kein Shopprodukt veröffentlicht, keine Zahlung. Die App wird aus diesem Audit nicht automatisch mit Katalogdaten befüllt. Bereits angezeigte EUR-Beträge schwanken geringfügig; keine garantierte Abrechnungswährung oder Preisbindung daraus ableiten.

## Nachtrag: fehlende MAIN-Pieces ergänzt

Der Nutzer bestätigte ausdrücklich: HORIZON und HENTAI vollständig; MAIN fehlt T-Shirt und Crop-Top. Daraufhin wurden über die normale angemeldete PODpartner-Oberfläche zwei neue Vorlagen gespeichert. Beide Namen wurden anschließend in der Vorlagenliste nach Neuladen dauerhaft bestätigt:

| Vorlage | Grundprodukt | Angezeigter Providerpreis, keine Verkaufspreise |
| --- | --- | --- |
| SKYDOWN 22 — MAIN T-SHIRT | 425GSM Unisex Oversized Crew Neck T-shirt, 110U018; 12 Farben, XS–2XL | 23,85–24,81 EUR |
| SKYDOWN 22 — MAIN CROP-TOP | 200GSM Women's Crop Top T-shirt, 210U001; 5 Farben, S–L | 14,55 EUR |

Quelle des Designs: bestehendes MAIN SWEATSHIRT, Designer `tid=769816`. Original nicht gespeichert oder überschrieben. Übernommen wurden der blau/violette Bruststick `skydown-symbol-stick-bereinigt.png`, der Rücken-Kreis `Skydown x 22 Logo.png` und der rechte Ärmelschriftzug `skydown-schriftzug-original.png`. Front und Rücken wurden in den Designer-Vorschauen visuell geprüft. Beim T-Shirt musste der Ärmelschriftzug erneut eingefügt werden; beim Crop-Top das beim Produktwechsel verlorene Rückenmotiv. Crop-Rücken: Scale 75 %, Rotate 0, Right 20,54 %, Down 12 %. Ärmelschriftzug: Scale 75 %, Right 12,5 %, Down 47,9 %.

Die gespeicherte Crop-Top-Zeile bestätigt Back (DTG), Right Sleeve (DTG) und Front (Embroidery, 3″×4″). Beide Vorlagen zeigen weiterhin **Pending digitization**; im Designer separat 5,33 EUR Digitalisierungsgebühr. Laut sichtbarem Providerhinweis beginnt die Digitalisierung erst nach Bezahlung dieser einmaligen Gebühr bei der ersten Bestellung der Vorlage. Kein Produktionsfreigabe- oder Qualitätsnachweis durch die Bildschirmvorschau.

Technischer Zwischenstand: Die anfängliche normale Duplicate-Aktion erzeugte zusätzlich `SKYDOWN 22 — MAIN SWEATSHIRT Duplicate` (`tid=790861`). Diese Arbeitskopie bleibt vorerst erhalten, nicht als weiteres Sortimentsteil übernehmen. Die neuen Vorlagen hießen zunächst Template56 und Template57; die Namen wurden über die sichtbaren Inline-Editoren geändert, ohne readonly-Attribute zu entfernen oder interne APIs aufzurufen.

Keine DELETE-Vorlagen oder fertigen Kollektionen verändert. Keine Bestellung, Zahlung, Add-to-store, App-Veröffentlichung oder Firebase-Schreiboperation. Finale kundenbezogene Preise und App-Katalogimport bleiben offen; Providerpreise nicht ungeprüft als Vollkosten oder garantierte Marge behandeln.
