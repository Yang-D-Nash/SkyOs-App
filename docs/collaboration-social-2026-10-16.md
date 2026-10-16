# Kollaborationen: klare Socialaktionen

ProducedWithArtistRow und CollaborationSocialActions sind eigenständige SDK-freie Präsentationsdateien mit expliziten Werten/Callbacks. Die horizontale Social-Scrollleiste mit 28pt-Kapseln wurde durch vertikal erreichbare, benannte Aktionen mit mindestens 44pt ersetzt. Spotify und Instagram bleiben native externe Links mit Hinweis; YouTube bleibt am bestehenden In-App-Callback. Fehlende Ziele erzeugen keine aktiven Buttons. Bestehende URL-Auflösung unverändert; kein neuer URL-Sicherheitsnachweis.

Lange Texte bleiben mehrzeilig, auch der Platzhalter für noch fehlende Profilhighlights. Bild-/Namensdarstellung und adaptive Hauptanordnung bleiben erhalten. Der nun ungenutzte private SocialLinkButton wurde entfernt, statt zwei parallele Actionstile zu behalten. Neue Dateien im Screen-Komponentenguard.

Keine funktionalen Tests, Installation, Cloudänderungen oder Gitübertragung. Linkübergänge, große Schrift und echte Inhaltslängen sind noch auf Gerät abzunehmen. Android unverändert. Die vertikale Anordnung braucht mehr Höhe; die Kollaborationen sind auf der Hauptseite weiterhin standardmäßig eingeklappt.

Verifikation: finaler generischer iOS-Geräte-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/collaboration-social-final-ios.log`, BUILD SUCCEEDED). Sechs statische Boundaryguards, DE-/EN-Stringprüfung und Git-Whitespaceprüfung erfolgreich. Lokal auf main, ohne Commit/Push.
