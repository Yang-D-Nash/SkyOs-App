# Video: Equipment und Kollaborationen

VideoEquipmentDetailSheet ist aus der großen VideoHubView in eine eigene SDK-freie Datei ausgelagert und im Screen-Komponentenguard erfasst. Die Detailansicht zeigt das vorhandene Bild zuerst vollständig mit scaledToFit statt zugeschnitten mit scaledToFill, danach die gemeinsame Markenüberschrift und selektierbaren, mehrzeiligen Beschreibungstext. Video-Lichtwelt und gemeinsame Abstände ersetzen lokale Werte. Fehlende/fehlerhafte Bilder behalten den vorhandenen neutralen Fallback; keine neuen Uploads oder externen Inhalte.

Equipmentzeilen erhalten Markentitel und wechseln bei Accessibility-Schrift auf eine vertikale Anordnung; Beschreibungen sind dann nicht auf drei Zeilen begrenzt. Kollaborationszeilen ordnen Artwork und Text bei Accessibility-Schrift ebenfalls untereinander an. Namen und Highlights werden mehrzeilig statt einzeilig auf 84 Prozent geschrumpft; Rolleninformation wird nicht mehr pauschal abgeschnitten. Bestehende Linkaktionen, Ziele und YouTube-Routen bleiben unverändert. Socialaktionen bleiben horizontal erreichbar; keine vollständige Neugestaltung dieser Controls in diesem Paket.

Keine funktionalen Tests, Installation, Cloudänderung oder Gitübertragung. Reale Bilder, sehr lange Namen, Linknavigation, VoiceOver und Hell/Dunkel sind auf Gerät abzunehmen. Android unverändert.

Verifikation: generischer iOS-Geräte-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/video-context-details-ios.log`, BUILD SUCCEEDED); sechs statische Boundaryguards und Git-Whitespaceprüfung erfolgreich. Lokal auf main, ohne Commit/Push.
