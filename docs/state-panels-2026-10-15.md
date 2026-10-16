# Gemeinsame Zustandsanzeigen: erste Integration

Fortsetzung: iOS-Agentfehler nutzt nun denselben StatePanel-Baustein. Wiederholen und optionales
Upgrade behalten ihre ursprünglichen Callbacks. Der Baustein unterstützt dafür eine zweite Aktion;
beide sind vertikal angeordnet und im Loading-Zustand gesperrt. Die bisherige Drei-Zeilen-Kappung
der Fehlermeldung ist entfernt. ShopInfoCard bleibt vorerst separat, erhält Body-Leseschrift,
vertikal wachsenden Text und Mindesthöhe der Aktion; keine Navigations-/Zahlungslogik verändert.
Build der Fortsetzung: `/tmp/skyos-iphone-20261015.QGZGEM/agent-state-panel-ios.log`.

iOS: neuer fokussierter SkydownStatePanel mit lesbarer Body-Schrift, semantischer Überschrift,
optionalem Ladeindikator und explizit injizierter Aktion. Bei Accessibility-Schriftgrößen vertikales
Layout statt enger Icon-/Textzeile. Aktion während Laden deaktiviert. Keine eigene Datenlogik.
Erste Verwendung: Shopladen und leere Profilgalerie. Galerie-Ownerhinweis erhält vorhandene
Uploadnavigation; kein neuer Uploadhandler oder pauschaler Retry hinzugefügt. DE/EN lokalisiert.

Android: bestehender SkydownPremiumStatePanel statt Parallelbaustein verbessert. BodyLarge und
volle semantische Sekundärtextfarbe statt kleiner abgeschwächter Caption; Überschrift als Heading;
Aktion während Laden nicht erneut ausführbar. Wirkt an vorhandenen Aufrufstellen, unter anderem
in Video/Profile. Keine neue laufende Animation.

Nicht abgeschlossen: alle featurelokalen Fehlerkarten konsolidieren, Android-Layout bei sehr
großer Schrift, tatsächliche Offline-/Cachezustände der Repositories und vollständige KI-/Shop-
State-Matrix. Leere Daten bedeuten nicht automatisch Offline. Keine Backendänderungen.

Prüfungen: statische Modulgrenzen, Diff, Android-Kotlin-Kompilierung und iOS-Debugbuild.
Protokolle: `/tmp/skyos-iphone-20261015.QGZGEM/state-panels-android.log` und
`/tmp/skyos-iphone-20261015.QGZGEM/state-panels-ios.log`.
Keine Testsuiten, Screenshot-/Geräteabnahme, Installation oder Veröffentlichung.
