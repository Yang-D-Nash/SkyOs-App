# Echte Variantenbilder statt falscher Farbversprechen

## Umsetzung

`MerchandiseVariant.imageURLs` ist optional und rückwärtskompatibel. Der Firebase-Reader liest das Feld, der vorhandene transaktionale Produktwriter speichert es gemeinsam mit dem restlichen Katalogentwurf. Private Kosten bleiben getrennt. Der Varianteneditor bietet mehrzeilige Bildadressen mit erklärtem Fallback. Der Store erlaubt maximal acht nichtleere HTTPS-Adressen ohne URL-Zugangsdaten; der Writer entfernt Leerzeilen und äußere Leerzeichen.

Die Produktdetailgalerie bevorzugt Bilder der exakt ausgewählten Größen-/Farbvariante vor allgemeinen Produktbildern und Titelbild-Overrides. Bei geänderter Bildliste springt der Galerieindex auf null. Ohne eigenes Variantenbild wird die allgemeine Ansicht als solche gekennzeichnet, statt eine farbgetreue Vorschau zu suggerieren. Bestehende Dokumente ohne Feld bleiben lesbar.

## Grenzen

Keine zusätzlichen Farbbilder erzeugt, hochgeladen oder live zugeordnet. Die vorhandenen 34 Vorschauen decken nicht alle Farben ab. Bildadressen müssen echte Produktvorschauen sein; HTTPS-Validierung prüft weder Bildinhalt noch Erreichbarkeit oder Lieferfähigkeit. Pflege derzeit pro Größen-/Farbvariante, noch keine gebündelte Farb-Medienverwaltung. Android-Parität offen. Keine Firebase-Regeln geändert oder veröffentlicht, keine Shopöffnung, keine automatische POD-Bestellung. Das neue optionale Feld braucht Geräte-/Speicherabnahme; keine Test-Suite ausgeführt.

## Nachweise

Statische Shop-Modulgrenzen und `git diff --check` erfolgreich. Signierter iOS-Debug-Build erfolgreich (`/tmp/skyos-variant-images-20261016.log`, `BUILD SUCCEEDED`). Arbeit auf `main`, keine Commits oder Pushes dieses Arbeitsschritts. Keine funktionalen Tests und keine neue Installation.
