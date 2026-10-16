# Käuferauswahl: erreichbarer Einstieg statt reiner Galerie

## Anlass und belegte Ursachen

Betreiber meldet nach Installation weiterhin nur eine Farbe und keine Größen-/Mengenauswahl. Quellbefund: Produktlisten-Bildbutton öffnete eine reine Fullscreengalerie. Farb-/Größen-/Mengencontrols existierten nur im separaten Detail und dort erst nach Readiness, Kaufhinweisen, Größentabelle und Story. Die feste Fußleiste enthielt zusätzlich einen mehrzeiligen Vertrauensblock. Diese Struktur erklärt einen schwer auffindbaren Auswahlweg; das konkrete Geräteverhalten wurde nicht selbst gesehen.

## Korrektur

- Produktzeile hat einen ausdrücklich benannten Button „Farbe, Größe & Anzahl wählen“; nicht nur einen impliziten Tap auf die Zeile.
- Produktlisten-Bildaktion öffnet bei vorhandenem Auswahlcallback ebenfalls das Produktdetail, nicht die reine Galerie. Große Bildansicht bleibt im Produktdetail erreichbar. Standalone-ItemView ohne Callback behält Galerieverhalten.
- SDK-freier MerchBuyerSelection direkt nach dem Hero: native Menüpicker für Größe/Farbe und Stepper 1–10. Nicht vom Login oder Store-open-Status deaktiviert. Echt vorhandene Werte; keine erfundenen Größen/Farben.
- Einfarbige Pieces werden als solche erklärt. Farben bleiben abhängig von gewählter Größe; exakte Variantenauflösung und Bildwechsel bleiben bestehen.
- Späteren alten Auswahlblock entfernt; doppelte Bindings/Controls vermieden. Mehrzeiligen Confidenceblock aus fester Fußleiste entfernt; Kaufhinweise bleiben im Inhaltsbereich. Keine Kauf-/Ownergates gelockert.

## Storeöffnung

Auswahl ist nicht gleich Bestellfreigabe. Zuletzt geprüfter Storestatus false, Ownerreview false; Kosten-/Liefer-/Zahlungsprüfung muss tatsächlich durch Betreiber erfolgen. Keine Bestätigung erfunden, kein Shop geöffnet, keine Zahlung/Produktion ausgelöst. Bei weiter scheiterndem Öffnen konkrete Fehlermeldung erforderlich.

## Verifikation

Shop-/Screen-Komponentengrenzen und diff-Prüfung erfolgreich. Signierter iOS-Debug-Build erfolgreich (`/tmp/skyos-buyer-picker-fix-20261016.log`). Auf iPhone von Yang D. Nash (`00008140-000A05163E98801C`) erfolgreich installiert, Bundle `com.skydown.ios`, Sequenz 3900. Keine Deinstallation/Datenlöschung. Keine Testsuiten oder funktionale Geräteabnahme. Neue deutsche Labels benötigen weitere Übersetzungen. Arbeit auf main ohne Commit/Push.
