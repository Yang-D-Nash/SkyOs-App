# 22kydwn: zusammenhängendes Erlebnis

## Leitentscheidung

Urban Cinema, Clear Control. Eigene Straße-/Produktions-/Performancebilder tragen die
Marke; Navigation, Preise, Formulare, Datenschutz und Statusmeldungen bleiben ruhig.
Kein behaupteter „2027-Standard“, keine neue Rendering-Engine nur für dekorative Effekte.
SwiftUI/Compose bleiben die Basis. Zusätzliche Bibliotheken erst nach konkretem Bedarf,
Lizenz-/Paketgrößenprüfung und gemessenem Nutzen.

Die Marke ist mehr als Künstlerkarten: Film, Musik, Menschen, Merch, Studioleistungen,
Kommunikation und kreative Werkzeuge müssen über verständliche Ziele verbunden sein.
Keine unbestätigten Credits, keine erfundenen mystischen „Fakten“ oder Identitätszuordnung.

## Fachliche Grundlage

- [Apple Motion](https://developer.apple.com/design/human-interface-guidelines/motion):
  kurze, gerichtete, optionale Rückmeldung; keine warteschlangenartige Inszenierung und
  kein Dauerwackeln. Bewegung darf Informationen nicht allein vermitteln.
- [Apple Layout](https://developer.apple.com/design/human-interface-guidelines/layout):
  klare Hierarchie, Progressive Disclosure, Safe Areas, große Schrift, Ausrichtung und
  Anpassung an unterschiedliche Größen statt starrer Poster.
- [Android Mobile Design](https://developer.android.com/design/ui/mobile): native
  Navigation, adaptive Layouts, konsistente Komponenten und Accessibility zusammenführen.

Das sind Grundlagen, kein Beleg dafür, dass unser aktueller Stand bereits diese Qualität erreicht.

## Umsetzungsreihenfolge / Abnahme

| Bereich | Ziel | Noch erforderlicher Nachweis |
| --- | --- | --- |
| Einstieg | Markenankunft, direkte Ziele, kein erzwungenes Video | kleine Geräte, Querformat, große Schrift, schnelle Rückkehr |
| Home | Einstieg in aktuelle Arbeiten statt Funktionsverzeichnis | Ziele/Backstack, Owner-vs-Kunde, lange Titel, offline |
| Musik | Artist → Release → Song → zugehöriger Film, nachvollziehbarer Kontext | Auswahlwechsel, Playback, fehlendes Artwork, Links, fremde Providerfehler |
| Film | aufklappbare Kategorien, Projekte und nachvollziehbare Credits | Kategorieerhalt, Suche, entfernte Videos, Wiedereinstieg |
| Personen/Portfolio | Rollen, Arbeiten und Kontakt ohne unbestätigte Mitgliedschaft | Bildqualität, Mehrfachcredits, Filter, Rücknavigation |
| Shop | Kollektion → Farbe/Größe → Warenkorb → bestätigte Bestellung | reale Variantenbilder, nicht kaufbare Varianten, Zwischensummen, Fehler/Retry |
| Studio/Angebote | Nicma-Leistung und Anfrage klar von eigener Produktion trennen | Leistungsumfang, Kontaktziel, Bestätigung/Fehler |
| Nutzerchat | Konversationen schnell finden, schreiben, blockieren/melden | Datenschutz, Push, Ungelesen, Accountwechsel, Moderationsgrenzen |
| KI | verständliche Werkzeuge und verlässliche Verlaufszustände | Handy-Retry nach Indexrollout, Streaming/Abbruch, Budget-/Netzfehler |
| Settings/Profil | wenige verständliche Gruppen, keine abgeschnittenen Werte | Berechtigungen, Benachrichtigungen, Abmelden/Löschen, Restore |
| Owner | getrennte Arbeitsoberfläche statt Kundenfläche mit Techniktexten | Serverdaten, revisionssicheres Speichern, Konflikt/Uploadfehler |

Jeder Bereich braucht Normal-, Leer-, Lade-, Offline-, Fehler- und Erfolgszustände.
Hell/Dunkel, große Schrift, VoiceOver/TalkBack und reduzierte Bewegung gehören zur
Abnahme, nicht zu einem nachträglichen Designbonus. Farben dürfen Status nicht allein erklären.
Keine verlässliche Gesamt-Prozentzahl ohne diese Nachweise.

## In diesem Durchgang tatsächlich umgesetzt

- Eigenes `SkydownCinema`-Präsentationsmodul je Plattform; neun numerisch abgeglichene
  Tokens statt separater Farb-/Abstandsentscheidungen pro Screen.
- Home und Film optieren in eine fotografische Bühne mit 72 Punkten/dp Bildraum ein;
  bei Accessibility-Schrift nur 16. Bestehende Inhalte und Ziele bleiben erhalten.
- Gerichteter Kontrastverlauf statt pauschaler 45-Prozent-Abdunklung; obere Bildpartie
  bleibt sichtbarer, Textbereich stärker geschützt. Musik nutzt denselben Verlauf.
- Android: Titel/Untertitel/Detail dieser Bühnen nicht mehr ein-/zweizeilig abschneiden.
  Die Oberfläche darf mit übersetzten oder großen Texten wachsen.
- Musik: mehr Raum über dem Artist-Namen; Android mit lokalem Fallback in beiden
  Crossfade-Zuständen und dynamischer Inhaltshöhe. Bestehende Reduce-Motion-Helfer verwendet.
  iOS verwendet seine vorhandene Opacity-Texttransition und bevorzugte Statusanimation.
  Kein behaupteter exakt gleicher Frameverlauf beider Implementierungen.
- Ankunft: Logo von 220 auf 160, bei großer Schrift 140 auf 96; Titel-Inset von 40 auf 20.
  Zusammen 80 Punkte/dp weniger reiner Abstand bei normaler Schrift, keine Ziele entfernt.
- Neuer statischer Cinema-Vertrag im gerätefreien Gesamtcheck.

## Grenzen und nächste Arbeit

Die Änderungen sind eine erste gemeinsame Bild-/Layoutschicht, kein kompletter Relaunch.
Keine Navigation umgebaut, kein Shop-/Chat-/KI-Vertrag verändert. Kein neuer Download,
Listener, Autoplay, Timer, Parallaxsensor oder animierter Shader in diesem Durchgang.
Damit ist keine gemessene FPS-/Akkulaufzeit- oder WCAG-Kontrastgarantie verbunden.

Native Darstellung muss noch geprüft werden: besonders Fotoausschnitt, Hellmodus,
lange Texte, sichtbare Hauptaktionen und Hoch-/Querformat. Die zusätzlichen 72 Punkte
in Home/Film können mehr Scrollweg verursachen; nicht ohne Sichtprüfung auf weitere
Screens ausrollen. Danach Musik-/Film-Verknüpfungen und Portfolio vertiefen, anschließend
Shop, Chat/KI, Settings und Owner-Flows anhand der obigen Zustandsmatrix abarbeiten.

Keine Installation, Store-Einreichung, Rules- oder Datenänderung aus diesem Durchgang.

## Technischer Nachweis dieses Quellstands

- Gerätefreier Gesamtcheck einschließlich Cinema-Vertrag bestanden:
  `/tmp/skyos-cinema-final-quality.log`.
- iOS Debug, unsigniert für generisches iOS-Gerät: `BUILD SUCCEEDED`,
  `/tmp/skyos-cinema-final-ios.log`.
- Android Release-Kotlin-Kompilierung im lokalen Build-Spiegel: `BUILD SUCCESSFUL`,
  `/tmp/skyos-cinema-final-android.log`.
- Diff-Whitespace-Prüfung bestanden. Keine Test-Suites ausgeführt, keine Laufzeit-,
  Framezeit-, Kontrast- oder Screenshot-Abnahme behauptet.
