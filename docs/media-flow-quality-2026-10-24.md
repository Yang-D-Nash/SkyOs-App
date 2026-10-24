# Medienfluss: Qualitätsstand 24.10.2026

## Umfang und Ergebnis

Dieses Paket verbessert Musik-/Videokatalog und eingebettete Player auf iOS und Android. Es ist keine Abnahme der gesamten App und kein Nachweis vollständiger Plattformparität.

- YouTube-Links werden vor der ID-Auflösung auf zulässige Hosts, HTTP(S), fehlende Zugangsdaten, zulässigen Port und eine elfstellige ASCII-Video-ID geprüft. Android öffnet aus dem Dialog nur die kanonische externe YouTube-Adresse, keinen ungeprüften Rohlink.
- Android übermittelt beim eingebetteten YouTube-Aufruf die tatsächliche App-ID als HTTPS-Referer statt einer vorgetäuschten YouTube-Herkunft. Grundlage: [YouTube Required Minimum Functionality](https://developers.google.com/youtube/terms/required-minimum-functionality). Playerflächen erhalten mindestens 200 dp Höhe; Rückmeldungen liegen außerhalb der Playersteuerung.
- Beide Player zeigen Ladezustände, erkannte Ladefehler und manuelles Neuladen. Nach 20 Sekunden erscheint ein Hinweis auf langsames Laden. Das ist eine lokale UX-Schwelle, keine Anbieterzusage und kein automatischer Wiederholungsauftrag.
- iOS behandelt zusätzlich erkannte HTTP-Hauptdokumentfehler und das Ende des Web-Inhaltsprozesses. Android unterscheidet Hauptdokumentfehler von unkritischeren Unterressourcenfehlern und trennt Rückrufe vor dem Freigeben der WebView.
- Android-Katalogtexte, Kategorien, Treffer- und Videozahlen sind deutsch/englisch lokalisiert. Formatfilter umbrechen statt außerhalb der sichtbaren Breite zu verschwinden. Die horizontale Künstlerleiste bleibt bestehen.
- Eine Android-Hörprobe beendet nach 15 Sekunden weiterhin ungeklärtem Buffering den Wartezustand mit Wiederholungsmöglichkeit. Auch dies ist eine UX-Schwelle, kein Nachweis einer bestimmten Netzqualität.

## Prüfung

- Android `:androidApp:compileReleaseKotlin`: erfolgreich, interner Build-Arbeitsordner; keine Installation.
- Vollständiger iOS-Debug-Build für generisches iOS-Ziel, ohne Codesignatur: erfolgreich. Protokoll: `/tmp/skyos-media-comprehensive-ios-final-20261024.log`.
- `node scripts/check_device_free_quality.mjs`: erfolgreich; darin gezielter Medien-Grenzen-Guard, Ressourcen-/Syntax-/Designverträge.
- `git diff --check`: erfolgreich.
- Keine funktionalen Tests, Gerätemessungen, Firebase-Änderungen, Store-Uploads oder Installationen durchgeführt.

## Bewusst offene Grenzen

Ein geladenes Webdokument ist kein Nachweis, dass ein Video abspielbar ist oder läuft. Alters-, Regions-, Rechte- und Einbettungssperren werden nicht durch eine neue YouTube-JavaScript-Fehlerauswertung erkannt oder umgangen. Externes Öffnen bleibt ein Ausweg, keine Wiedergabegarantie.

Android erstellt eingebettete WebViews nach Hintergrundfreigabe neu; Wiedergabeposition und Verlauf werden dabei nicht zuverlässig wiederhergestellt. Eine neue Android-Renderer-Prozessfehlerbehandlung ist nicht Teil dieses Pakets. Verknüpfungen über Titel-Fallbacks sind weiterhin gesondert zu prüfen.

Offen bleiben reale Prüfung mit Netzverlust/-wechsel, Hintergrund/Rückkehr, langen Texten, großer Schrift, kleinen Fenstern, Anbieterbeschränkungen und reduzierter Bewegung. Keine Aussage zu gemessener Bildrate, Energieverbrauch oder Fehlerfreiheit. Neue explizite Texte decken Deutsch/Englisch ab; vollständige Übersetzung aller übrigen App-Sprachen ist nicht zugesagt.
