# Hörproben: verständliche Trackzustände

MusicPreviewTrackRow ist eine SDK-freie Präsentationskomponente mit Werten und Aktivierungscallback. ArtistPageView bindet weiterhin AudioPlayerManager; keine neue Wiedergabe- oder Transportlogik. Tracktitel, Sammlung, Artwork und vorhandene IDs bleiben dem realen Katalog zugeordnet.

Die Zeile zeigt fehlende Hörprobe ausdrücklich statt lediglich reduzierter Deckkraft. Aktive Requests unterscheiden wartende Wiedergabe, laufendes Audio und Fehler mit Wiederholungsmöglichkeit. Ein ProgressView entspricht dem vorhandenen Request-/Playing-Zustand, nicht neu gemessenem Downloadfortschritt. Stop statt Pause bleibt beabsichtigt: playPreview beendet einen aktiven Request und besitzt keine Pause-/Resume-API. Titel und Status bleiben lesbar, große Schrift darf mehrzeilig sein, der native Button hat ein zusammengefasstes Accessibility-Label und Handlungshinweis. Kein automatischer Retry oder Audioautostart.

Der bestehende Mini-Player nutzt nun die gemeinsame ruhige Paneloberfläche mit Kontrast-/Reduce-Transparency-Unterstützung statt einer eigenen Hintergrund-/Stroke-Kopie. Audio-Session-, Streaming- und Hintergrundwiedergabeverhalten unverändert.

Komponentenguard ergänzt. Keine funktionalen Tests, Geräteinstallation, Cloudänderung oder Gitübertragung. Visuelle Abnahme, reale Audio-/Netzwerkfehler und langer wartender Request bleiben offen. Android unverändert.

Verifikation: finaler generischer iOS-Geräte-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/music-preview-row-final-ios.log`, BUILD SUCCEEDED); sechs statische Boundaryguards und Git-Whitespaceprüfung erfolgreich. Xcode meldet weiterhin einen veralteten CoreSimulator-Dienst; kein Simulatornachweis. Arbeitsstand lokal auf main.
