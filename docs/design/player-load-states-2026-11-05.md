# Video-Player: verständliche Lade- und Rückkehrzustände

05.11.2026, lokal auf SSD/main. Fortsetzung von
[Künstler → Video → zurück](artist-video-return-scene-2026-11-05.md) und der
[kompakten Versionsauswahl](related-video-window-2026-11-05.md).
Keine Installation, kein Push, keine Cloud-/Storeänderung.

## Sichtbare Zustände auf beiden Plattformen

| Tatsächlicher Zustand | Lokale Darstellung |
| --- | --- |
| Lädt | Vorhandener kleiner Skydown-Lottie-Pendingakzent, klarer Ladetext; keine Prozentzahl |
| Dauert länger | Statisches Uhrsymbol, Hinweis und explizites Neuladen; kein dauerhaft weiterlaufender Spinner |
| Fehler/Hinweis vom nativen Adapter | Lesbarer Hinweis und Wiederholung; Herkunft, Rückweg und gültiger YouTubeweg bleiben verfügbar |
| Bereit | Keine Ladefläche, kein Erfolgsbanner und keine Behauptung, dass das Video bereits spielt |
| Ungültige Katalogadresse | Unverdeckte native Platzhalterfläche mit gleicher DE/EN-Kundenhilfe; zurückgehen und anderes Video wählen, nicht selbst einen Link eingeben |

Die Statusfläche liegt unter dem tatsächlichen Player und der Werkidentität. Keine neuen
Overlays, Bildfilter oder Zooms auf Providerkontrollen. Rückweg/Reload/externe Übergabe nutzen
weiterhin die bestehenden begrenzten Capture-/Pause-Aktionen. Pending-Wiederholung bleibt
blockiert; es gibt keinen neuen automatischen Reload oder Wiedergabestart.

Der bestehende Lottiebaustein unterdrückt bzw. stoppt seine Bewegung bei reduzierter Bewegung,
Energiesparen, Hintergrund oder fehlender Sichtbarkeit. Langsam-/Fehlerzustände montieren
diesen Akzent gar nicht. Die iOS-Statussymbole werden ohne überlappende Ersatzanimation ersetzt.

## Technischer Umfang

- Neue SDK-freie `YouTubePlayerLoadPresentation.swift/.kt`: Fehler hat Priorität, ein altes
  Slowflag überschreibt Ready nicht. Die Policy entscheidet ausschließlich Darstellung.
- Eigene native Status-/Ungültig-Bausteine statt iOS-Inlineblock gegen Android-Dauerspinner.
  Vorhandene Ressourcen/Tokens, keine neue Bibliothek oder Animationsdatei.
- Vorhandene menschenlesbare iOS-Adapterhinweise bleiben erhalten, insbesondere wenn sichere
  Wiederaufnahme eingeschränkt ist. Daraus wird keine behauptete Löschung/Regionsdiagnose.
  Native Resume-Fallbacks können weiterhin unterschiedliche Fähigkeiten haben; keine vollständige
  Plattformgleichheit dieser WebViewgrenzen behauptet.
- Androids Dialogidentität enthält nun auch die Kontogeneration. Lade-/Menü-/Capturezustand
  und WebView-Key können damit nicht den alten sichtbaren Zustand einer anderen Kontositzung
  weiterverwenden. Aktionen und Laderückmeldungen prüfen zusätzlich die synchrone Generation,
  nicht erst die nächste Recomposition.
- Beide langsamen Ladefristen prüfen den zugehörigen Kontokontext. Android prüft zusätzlich
  die aktuelle Playeridentität und den noch ladenden Zustand. Das bestehende20-Sekunden-
  Hinweisschwellenverhalten bleibt, ohne neue Wartezeit oder zusätzliche Serverabfrage.
- Bestehende Quellen-/Lease-/Positionssicherung bleibt zuständig. Keine neue dauerhafte
  Historie, Firebaseoperation, Modellnutzung oder Zusage einer Cloudkostenersparnis.

## Ausgeführte Prüfungen

Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-05/player-load-states/`.

- Swift-Statuspolicy:8 Flagkombinationen/18 Assertions erfolgreich.
- Vorhandene Swift-Positions-/Session-/Decoderprüfung:8 Szenarien/110 Übergänge, insgesamt231
  Assertions erfolgreich, inklusive Wiederöffnung, Ready bei0, verspätetem Close und A→B→A.
- Android:8 gezielte JVM-Tests in3 Klassen erfolgreich – Statuspriorität, echte reine
  Session- und Activitypolicies. Keine Compose-/WebView-Lifecycleausführung daraus ableiten.
- Gemeinsamer YouTube-Wrapper:339 Assertions mit simuliertem YT/DOM/Bridge erfolgreich.
- 77 Quellguards sowie Strings-/Plistsyntax erfolgreich; vier neue Komponentenbudgets,
  keine bestehenden Limits erhöht. Diff-Whitespaceprüfung erfolgreich.
- Android Debug-/Release-Kotlin und vollständiger unsigned iOS-Debugbuild erfolgreich.
  iOS nur im Prüfbefehl1.0.9/10061. Kein neues signiertes Releaseartefakt.
- Gesicherte10060-IPA/AAB per SHA256 unverändert. Main weiterhin lokal geändert, letzter
  Commit `78b2a292`; kein Commit/Push, Actions-Lauf oder Eingriff in Livekonten.

Diese Prüfungen enthalten keine echten Streams, Konten, Käufe oder Serverzugriffe. Die neuen
UI-Kontogrenzen und native Timeout-/Rückrufverdrahtung sind quellgeprüft und kompiliert;
Speichertests der Session sind kein vollständiger Dialog-/WebView-Integrationstest.

## Offen für native Abnahme

Echte Providerfehler und Einbettungsrestriktionen, langsame Netzwerkantworten während
Kontowechsel/Background, Swipe-/Hardware-Rückweg, VoiceOver/TalkBack-Ansagen und Fokus,
Hell/Dunkel, große Schrift, kleine/querformatige Flächen und Frametiming. Keine pauschale
Fehlerfreiheits-, pixelidentische Gesamtapp- oder framegenaue Positionsgarantie.
