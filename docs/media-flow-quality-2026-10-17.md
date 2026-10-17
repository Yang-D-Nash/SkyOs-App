# Musik-/Medien-Qualitätsblock

## Konkret umgesetzt

- Artist-Songliste: Nach Ladefehlern gibt es eine beschriftete Wiederholen-Aktion.
- Titel ohne unterstützte Hörprobe sind nicht mehr ausschließlich deaktivierte Zeilen:
  Der bestehende Spotify-Zielresolver ermöglicht eine deutlich beschriftete Alternative.
  Ohne bekannte Spotify-Track-ID wird wie bisher die Spotify-Suche verwendet; kein erfundener
  direkter Track-Link. Externe Wiedergabe ist keine Vollsong-Wiedergabe innerhalb der App.
- `Track.audioPreviewURL` bündelt URL-Prüfung für Anzeige und Player: HTTPS mit Host.
- Audio-Vorschau: Ein erfolgloser Start wird nach 15 Sekunden pausiert und als fehlgeschlagen
  dargestellt. Die vorhandene Retry-Aktion startet einen neuen Versuch. Nach dem ersten
  erfolgreichen Start gilt dieser Timer nicht für späteres Rebuffering.
- Timer/KVO/Ende-Beobachter werden aufgeräumt. Alte Player-/Ende-Callbacks dürfen eine neuere
  Wiedergabe nicht stoppen. Die bestehende Stop-/Retry-Bedienung bleibt erhalten.
- Öffnen eines verknüpften Artist-Katalogvideos beendet die Artist-Hörprobe und pausiert das
  Artist-Herovideo. Es erfolgt kein automatischer Neustart nach Schließen des Videos.
- YouTube: Fehler werden lesbar hervorgehoben; Einschränkungshinweise und Reload-Aktion
  sind DE/EN lokalisiert; Reload hat eine native Mindestbedienhöhe und Accessibility-ID.

## Grenzen

Kein neuer Medienprovider, keine Audioextraktion, keine neuen Downloads/Cloudkosten,
keine Rollenänderung oder Firestore-Datenmutation. YouTube-Embeddingrestriktionen werden
nicht umgangen. Eine geladene Embed-Seite ist kein Nachweis erfolgreicher Videowiedergabe.

Dies ist ein gezielter iOS-Fehler-/Recovery-Durchgang, keine vollständige Überarbeitung des
Musikeinstiegs oder ein zentraler appweiter Wiedergabekoordinator. Unterbrechungen durch
Telefonate, Audio-Routenwechsel, längeres Rebuffering, Video-Providerfehler und die
plattformübergreifende Player-Synchronisierung bleiben eigenständige Abnahmepunkte.

## Nachweis

- Screen-/Shop-Komponentengrenzen, DE/EN-Strings und Whitespace statisch geprüft.
- Abschließender signierter iOS-Debugbuild erfolgreich: `/tmp/skyos-media-flow-final-build-20261017.log`
  (`BUILD SUCCEEDED`).
- Keine automatischen Funktionstests, Geräteinstallation, Cloud-/Store-Veröffentlichung.

## Betreiberabnahme

1. Songlisten-Ladefehler → Wiederholen → Titel erscheinen oder nachvollziehbarer Fehler bleibt.
2. Ohne Hörprobe → beschriftete Spotify-Alternative → richtiger Track oder erkennbare Suche.
3. Langsamer/fehlgeschlagener Preview-Start → spätestens nach 15 Sekunden Retry statt Dauerspinner.
4. Schneller Titelwechsel → kein alter Timer/Ende-Callback stoppt den neuen Titel.
5. Hörprobe läuft → verknüpftes Katalogvideo öffnen → keine parallel weiterlaufende Artist-Hörprobe.
6. YouTube offline/eingeschränkt → Hinweis, Reload und externer Link bleiben lesbar/bedienbar.
7. Große Schrift, VoiceOver und Hell/Dunkel für alle oben genannten Zustände prüfen.
