# Merch: Auswahl sichtbar machen

## Umgesetzt

Die vorhandenen Farben und Größen sind in beiden nativen Produktauswahlen direkt
sichtbare Optionen statt Dropdown-Einträge. Namen bleiben erhalten, keine erfundenen
RGB-Farbkreise oder ungeprüfte Colorway-Bilder aus Farbnamen ableiten.

- Auswahlhäkchen zusätzlich zu Farbe/Rahmen und nativen Selected-Semantics.
- Umbrechbare Beschriftung, mindestens bestehendes Touch-Target; bei großer Schrift
  einspaltig, sonst adaptives Raster (iOS) beziehungsweise FlowRow (Android).
- Explizite Größenwahl bleibt erforderlich. Option setzt nur den bestehenden
  Binding-/Callback-Wert; keine zusätzliche Varianten- oder Preisautorität im UI.
- Farbe/Größe mit aktuellem Wert als Überschrift; separate lokalisierte Leerauswahl-Prompts.
- Bestehende Mengensteuerung, Produkt-Bildauswahl und Blocker unberührt.

## Grenzen

Komponenten bekommen Optionslisten aus der vorhandenen Produktlogik. Sie validieren
weder SKU, Preise, Lager-/Lieferfähigkeit, Steuern noch Kaufbereitschaft. Eine sichtbare
Größe ist nicht automatisch lieferbar. Keine variantenspezifischen Verfügbarkeits-Badges
erfunden, keine Cloud-Daten oder Bestelllogik verändert.

Bei sehr großen Optionslisten entsteht mehr Scrollweg als im Menü. Reale Kollektionen
auf dem Gerät prüfen, bevor diese Darstellung pauschal für beliebig viele Optionen
freigegeben wird. Native Detail-Layouts sind noch nicht pixelidentisch.

Keine Installation, kein Öffnen des Shops, kein Checkout-Test. Geräteabnahme für
Colorway-Bildwechsel, Größenreset nach Farbwechsel, echte Variantenpreise, Menge und
gesperrte Warenkorb-Aktion bleibt erforderlich. Keine Funktionstests ausgeführt.

## Nachweis

Gerätefreier Gesamtcheck bestanden (`/tmp/skyos-buyer-options-final-quality.log`).
iOS unsignierter Debug-Build `BUILD SUCCEEDED` (`/tmp/skyos-buyer-options-final-ios.log`),
Android Release-Kotlin `BUILD SUCCESSFUL` (`/tmp/skyos-buyer-options-android.log`).
Diff-Whitespace-Prüfung bestanden; keine Kauf-/Lieferfähigkeitsfreigabe daraus ableiten.
