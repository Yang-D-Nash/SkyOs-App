# Screenabhängige Lichtwelten

Vorhandene Basis: sechs Atmosphärenwelten mit Farben/Horizonthöhen, aber identisch
angeordnete vier Lichtellipsen. Dieser Durchgang ergänzt eine eigene gerichtete
Hauptlichtquelle je Welt. Keine neue Rendering-Engine, Medien oder Timer.

| Welt | Quelle x/y (relativ) | Radius / Breite |
| --- | --- | --- |
| Home | .18 / .26 | 1.10 |
| Musik | .88 / .18 | .72 |
| Film | .12 / .12 | .90 |
| Shop | .50 / .18 | 1.20 |
| KI | .70 / .42 | .62 |
| Verwaltung | .50 / .08 | 1.30 |

Hellmodus Alpha .22, Dunkelmodus .24; die vorhandenen unterschiedlichen Weltfarben
bleiben erhalten. Farbige Hintergrundfelder liegen nicht über Produktbildern oder Text.
Das garantiert keine farbmetrische Produktdarstellung oder gemessene WCAG-Kontraste.

iOS: RadialGradient innerhalb bestehender Accessibility-Schranken (reduzierte
Transparenz/erhöhter Kontrast blenden dekorative Lichtfelder aus); kurze Welttransition,
bei Reduce Motion ohne Animation. Android: gecachter Gradient, Quelle/Streuung/Farbe
mit endlicher 350-ms-Animation bei Kontextänderung, bei reduzierter Bewegung snap.
Keine Bewegung, wenn eine separat neu erstellte Screeninstanz direkt mit Zielwert startet.
Keine behauptete exakt gleiche Übergangskurve oder vollständige Accessibility-Parität.

Bestehende Zuordnung für Home, Musik, Video, Shop und KI bleibt; zusätzliche Sheets
und Settings besitzen teils bereits spezifische Hintergründe. Nicht alle Screens
verwenden diesen Hintergrund. Android-Verwaltung und Nutzerchat-Zuordnung separat offen.
iOS hatte bereits idle/loading/success/failure/offline-Farben; keine neuen Statusbindungen
oder universelle Status-Parität in diesem Durchgang. Insbesondere keine neue
Chat-Welt ohne Android-Chat-Unterbau behaupten.

Keine Live-Daten-, Rules-, Kostenlimit- oder Provideränderung. Performance/Framezeiten,
nativer Hell-/Dunkel-Vergleich aller Welten und physisches Gerät noch nicht abgenommen.

Statischer Gesamtcheck bestanden (`/tmp/skyos-lightworld-quality.log`), iOS-Simulator-
Build erfolgreich (`/tmp/skyos-lightworld-ios.log`), Android-Release-Kotlin erfolgreich
(`/tmp/skyos-lightworld-android.log`). Noch nicht installiert, keine Screenshot-Abnahme
des neuen Lichtfelds; vorausgehende Dark-Home-Sichtung zeigte den Stand vor dieser Änderung.
