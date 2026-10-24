# 22kydwn — Art Direction V2

Status: erste native Lichtarchitektur umgesetzt; gesamtes Screen-Redesign nicht abgeschlossen.
Die bisherigen Gradientänderungen erreichen die gewünschte räumliche Unterscheidung nicht.
Figma am 24.10.2026 erreichbar; V2-Board 14:91 in Datei I457rXNmFUUIT33cs2pXwP
angelegt. Vollständigkeit der Frames wegen anschließend erreichtem Starter-MCP-Limit
nicht abschließend geprüft. Bestehende Studien erhalten. Lokale interaktive Raumstudie
zeigt Home/Musik/Film mit eigenen Archivfotos; kein Nachweis der nativen Darstellung.

## Native Lichtarchitektur — 24.10.2026

SwiftUI-Canvas und Compose-Zeichenebene unterscheiden nun die Geometrie:
Home erhält einen geschwungenen warmen Horizont, Musik ein seitliches violett-blaues
Lichtfeld, Film einen diagonalen Projektionskegel. Shop und Administration bleiben
bewusst schwächer beleuchtet. Gemeinsame kühle Grundpalette verbindet die Räume.
Das globale iOS-Logo ist standardmäßig aus; Android legt kein wiederholtes
Skyline-Raster über alle Räume. Keine neuen Downloads, Timer oder Partikelschleifen.
iOS berücksichtigt weiterhin Reduce Motion, Reduce Transparency und erhöhten Kontrast;
Android weiterhin Reduce Motion. Android-Kontrast-/Transparenzparität bleibt offen.
Farben und Lichtgeometrie sind Quellstand, keine gemessene Performance-/Kontrastfreigabe.
Noch kein Release oder Installation auf einem physischen Gerät.

Verifikation dieses Schritts: iOS-Debug-Simulatorbuild und Android-Debug-Kotlin-
Kompilierung erfolgreich; Swift-Parse, Diff-Whitespace, Shop-Grenzen und Cinema-
Quellvertrag bestanden. Keine Funktionstests. Lokale HTML-Raumstudie in Chrome
gerendert, Raumwechsel ausgeführt und drei Dunkel-Screenshots angesehen. Dies ist
kein nativer visueller Abgleich; Hellmodus, große Schrift und verdeckende native
Oberflächen müssen noch visuell geprüft werden.

## Identität

Eine Welt zwischen realer Straße und einem unmöglichen Himmel. Filmische Härte,
menschliche Arbeit, musikalische Energie; keine generische Weltraum-/Gamingästhetik.
Das Ungewöhnliche liegt im Raum und im Rhythmus, nicht in kryptischen Bedienelementen.
22kydwn verbindet Zweizwei und Skydown; kein erfundener numerologischer Tatsachenanspruch.
Blank bleibt maskiert; keine Verknüpfung mit bürgerlicher Identität in öffentlichen Designs.

## Was sich gegenüber dem aktuellen Stand ändern muss

1. Keine riesige abgerundete Fotokarte als wiederholte Grundform jedes Screens.
2. Keine permanente Wand gleichartiger Pillen, Glow-Flächen und Textkarten.
3. Kein global sichtbares Hintergrundlogo hinter sämtlichen Texten. Ein Logo im Raum
   ist eine bewusste Komposition, kein Wasserzeichen auf jedem Formular.
4. Funktionale Navigation bleibt stabil; ihre Position darf nicht von Uhrzeit/Laune wandern.
5. Eigenes Material trägt die Welt. Schwache Fotos nicht durch mehr Farbe kaschieren.

## Drei erste Räume, sechs Entwurfsframes

### Home — Der Horizont

Erster Bildschirm als offene vertikale Komposition, nicht als Dashboard.
Oben kleine Wortmarke, eine Chataktion und eine klar beschriftete Mehr-Aktion.
Keine zusätzliche große Vier-Icon-Kapsel neben einem wiederholten Appnamen.

Oberes Drittel: eigener Film-/Straßenmoment bis an die seitlichen Ränder, fotografischer
Horizont versetzt, keine rundum abgerundete Card. Dunkler, unregelmäßig wirkender
Lichtsaum trennt Szene und nachfolgenden Raum, ohne Texte zu überlagern.
Eine bewusst platzierte Markenüberschrift; keine drei aufeinanderfolgenden Begrüßungen.
Primäraktion öffnet das konkret dargestellte Werk, nicht pauschal das eigene Profil.
Ist kein aktuelles Werk kuratiert, klar „Arbeiten entdecken“, keine fingierte Neuigkeit.

Danach eine kürzere, frei gesetzte Horizont-Aussage. Musik/Film/People erscheinen als
redaktionelle Kapitel mit Inhalt, nicht als nochmals wiederholte Navigationskacheln.
Merch und kreative Leistungen werden durch echte Inhalte eingeführt, nicht durch
Funktionsbeschreibungen. Settings bleibt in Profil/Mehr erreichbar.

Hell: perlgrauer Himmel, deutliche blaue Schattenkante, warmes Licht am Horizont.
Dunkel: tiefes Blau-Schwarz, helle Wolkenränder, ein warmer Lichtbruch. Nicht bloß
invertierte Flächen; wichtige Bild-/Textpositionen bleiben identisch.

### Musik — Die Session

Kein weiterer Home-Hero. Kompakter Titel „Musik“, darunter horizontaler Artist-Streifen
mit eindeutig ausgewähltem Portrait und Namen. Suche als kleine klar benannte Aktion.
Bei großer Schrift/Screenreader verständliche Liste statt winziger Portraitkreise.

Aktiver Artist als großflächiger angeschnittener fotografischer Raum auf einer Seite;
Name und Hauptaktion sind separat auf ruhigem dunklem/hellem Grund verankert.
Anschließend Songs als Rhythmus aus Artwork, Titel, Release und klarer Höraktion.
Kein fiktiver Equalizer bei gestopptem Player. Laufender Status nur aus echtem Playerstate.
Zugehörige Videos öffnen sich direkt beim Song als zweite Ebene, ohne neue Hub-Zwischenseite.

Hell: kühler heller Studio-Raum, dunkle Typografie, violette Lichtkante nur am Rand.
Dunkel: nachtblauer Studioraum, enges seitliches Licht rechts, warme Akzente in Fotos.
Ein kleiner persistenter Player erst bei tatsächlicher Wiedergabe; keine Attrappe.

### Film — Der Projektionsraum

Breite 16:9-Leinwand als visuelles Zentrum, keine Hintergrundvideo-Dauerschleife.
Titel, Produktionskontext und Credits außerhalb der Playerfläche. Der Raum ist
horizontal komponiert, der Screen bleibt auch vertikal bedienbar.

Darunter vier erkennbare Kapitel Musik, Live, Backstage, Projekte mit Anzahl.
Detailfilter erst bei Bedarf. Filmstreifen mit Posterframes und Titel, nicht reine
Textliste. Auswahlzustand bewahrt Filter und Seite beim Zurückkehren aus dem Player.
Hochformat-Shorts werden als solche gezeigt, nicht verzerrt in eine Leinwand gezwungen.

Hell: lichtes Kinof foyer-artiges Feld, neutraler Playerbereich, gerichteter Lichtkeil.
Dunkel: beinahe schwarzer Kinoraum, begrenzter kühler Projektionskegel links oben.
Kein dekorativer Nebel über Video, Untertiteln oder Playercontrols.

## Weitere Räume nach Freigabe der ersten drei

Shop: neutraler Ausstellungsraum, große echte Produktbilder, Varianten direkt erreichbar;
Atmosphäre am äußeren Rand, niemals farbig über Textildarstellung gelegt.
KI: ruhiger Schreibraum, Lichtinsel am aktiven Inhalt; klare Werkzeug-/Verlaufsgrenzen.
Chat: Menschen und Gespräche im Vordergrund, keine dramatischen Hintergründe hinter
Nachrichten. Anfragen, Senden, Fehler und Sperren deutlich lesbar.
Studio: eigene Produktion und Nicma-Mix/Master korrekt getrennt, konkrete Arbeiten
und klare Anfrage statt unklarer Leistungsliste.
Owner: eigener Arbeitsmodus mit neutralen Flächen, Entwurf/öffentlich/Revisionskonflikt
sichtbar. Nicht jede Kundenansicht mit Owner-Buttons versehen.

## Bewegung als Grammatik

- Raumwechsel: kurzer 280–350-ms-Wechsel von Lichtrichtung und Tiefenstaffelung,
  keine lange Animation vor dem ersten bedienbaren Inhalt.
- Werk öffnen: Bildkontext bleibt erkennbar; Text/Controls folgen geordnet.
- Zurück: Auswahl, Filter und Scrollposition wiederherstellen, nicht erneut Intro abspielen.
- Auswahl: 160–220 ms eindeutige Rückmeldung, kein elastisches Wackeln.
- Idle: vollständig ruhig. Keine Partikel-/Wolkenloops, kein Gyroskopzwang.
- Reduce Motion: sofortige Umschaltung oder kurzer Fade ohne Raumverschiebung;
  Erfolg/Fehler zusätzlich durch Text und Symbol, nie allein durch Lichtfarbe.

## Figma-Aufbau sobald Bearbeitung verfügbar ist

Bestehende Studie bewahren. Eigene V2-Seite, keine stillen Überschreibungen.
Zuerst sechs editierbare 393×852-Frames: Home/Musik/Film jeweils hell/dunkel.
Keine kompletten Screens als flache Rasterbilder importieren. Eigene Fotografien nur
als einzelne Content-Assets, Text/Controls/Layouts semantisch editierbar.

Foundations: semantische Tokens für Hintergrund, Text, Lichtquelle, Lichtintensität,
Oberflächenebenen und Motion; gemeinsame Spacing-/Typografieskala aus dem Code prüfen.
Komponenten für Navigation, Aktionsbutton, Artist-Auswahl, Werkzeile, Status und Filter
mit echten Zuständen statt sechs voneinander unabhängiger Screens.

Vor Bild-/Schriftimport tatsächliche Verfügbarkeit/Lizenz und Fontnamen prüfen.
Wenn die native Awergy-Schrift nicht richtig registriert ist, Ursache beheben, nicht
in Figma heimlich eine Ersatzschrift als übereinstimmendes Produktdesign ausgeben.

## Entscheidende Abnahmekriterien

Ohne sichtbare Titel sollen Home/Musik/Film anhand ihrer Komposition unterscheidbar
sein. Zugleich bleiben Navigation, Schriften und Bedienkonventionen zusammengehörig.
Ein statischer gemeinsamer Screenshot der sechs Frames muss das belegen, nicht nur Text.

Je Raum: Normal, Leer, Laden, Offline, Fehler, Erfolg; außerdem große Schrift,
Reduce Motion, Hell/Dunkel, kleine Geräte und Querformat im nächsten Pass.
Kein „100 Prozent“, keine pauschale Kosten-/Performancegarantie aus einem Entwurf.

Nächster tatsächlicher Meilenstein ist der sechsseitige visuelle Vergleich. Die
App wird bis dahin nicht weiter mit isolierten dekorativen Effekten verändert.
