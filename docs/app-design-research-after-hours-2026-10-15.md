# Skydown: gesamte App, vertraute Bedienung und filmische Identität

Stand: 15. Oktober 2026. Quellenrecherche und gezielte Quelltextsichtung, keine vollständige
Laufzeitauditierung. Empfehlungen sind Produktentscheidungen, keine belegte Nutzerpräferenz.
Keine funktionalen Tests, Installation, Backendänderung oder neue Abhängigkeit in diesem Paket.

## Ergebnis

Eigenständige Marke, vertraute Bedienung: filmisch in Einstiegen und Medien, ruhig und eindeutig
bei Lesen, Kaufen und Verwalten. Eine durchgehend plakative Schrift und dunkle Karten machen
noch keine filmische App. Reale Werke, Bildausschnitte, Rhythmus und nachvollziehbare Übergänge
sind wichtiger als eine zusätzliche Framework-Schicht.

## Quellen und Ableitungen

1. [Apple Typography](https://developer.apple.com/design/human-interface-guidelines/typography):
   Rollen, Hierarchie, Systemschrift und skalierbare Custom Fonts. Empfiehlt für iOS 17 pt als
   Standard, nicht als starre Pflicht für jede Beschriftung. Ableitung: Systemschrift für Lesen
   und Bedienung, Markenfont gezielt. Apple schreibt keine bestimmte Markenschrift vor.
2. [Apple Tab bars](https://developer.apple.com/design/human-interface-guidelines/tab-bars):
   stabile Ziele mit Labels, Navigation statt Aktionen, Zustand pro Bereich erhalten.
   Ableitung: kein Navigationsrad; Marke in Bereichstiteln erklären, nicht versteckte Ziele schaffen.
3. [Apple Motion](https://developer.apple.com/design/human-interface-guidelines/motion):
   zweckgerichtet, optional, kurz, unterbrechbar. Ableitung: weder Intro-Wartepflicht noch Dauerglitch.
4. [Apple Materials](https://developer.apple.com/design/human-interface-guidelines/materials):
   Material gezielt nach Rolle einsetzen. Ableitung: Navigation darf systemnah sein; Produkte,
   Formulare und Text brauchen keine flächendeckende Glasästhetik.
5. [NN/g: Usability Heuristics](https://www.nngroup.com/articles/ten-usability-heuristics/):
   Konventionen, erkennbare Aktionen und klare Zustände reduzieren unnötige Lernarbeit.
   Ableitung: Bekanntheit entsteht vor allem aus Interaktion, nicht aus dem Kopieren eines Looks.
   Heuristiken sind keine Usability-Abnahme unserer App und keine garantierte Conversionsteigerung.
6. [Material 3 in Compose](https://developer.android.com/develop/ui/compose/designsystems/material3):
   getrennte Rollen für Display, Headline, Title, Body und Label; Theme für konsistente Komponenten.
   Ableitung: native Android-Rollen behalten und markenspezifisch abstimmen statt iOS pixelgleich kopieren.
7. [Compose accessibility defaults](https://developer.android.com/develop/ui/compose/accessibility/api-defaults):
   Semantik und mindestens 48 dp Touchziele. Ableitung: kleine sichtbare Icons dürfen keine kleinen
   oder überlappenden Bedienflächen erzeugen; Standardkomponenten bleiben trotzdem zu prüfen.
8. [Compose shared elements](https://developer.android.com/develop/ui/compose/animation/shared-elements):
   visuelle Verbindung zwischen Übersicht und Detail; Grenzen bei AndroidView-Interop und Clipping.
   Ableitung: zuerst Cover/Produktbilder, nicht Webplayer oder Checkoutcontainer animieren.
9. [WCAG: Contrast Minimum](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html):
   4,5:1 für normalen und 3:1 für großen Text. Als überprüfbares Designziel verwenden, nicht als
   pauschale rechtliche Konformitätsbescheinigung für die native App.

Apple-HIG-Texte zu Typografie, Motion und Tabs zusätzlich über die offiziellen .md-Endpunkte
gelesen, da die HTML-Ansicht JavaScript voraussetzt. Aktuelle Dokumentation beweist keine
Verfügbarkeit einer API im installierten Projekt; OS-Ziel und Dependencies vor Einsatz prüfen.

## Befunde am eigenen Stand

- iOS `AppTypography.swift`: `interfaceFont` und `interfaceUIFont` verwenden Syne bereits bei
  regulärem Fließtext, Buttons, Listen und Navigation; Systemschrift ist nur Fallback.
- Android `ui/theme/Type.kt`: ebenfalls sehr breite Syne-Nutzung, Awergy für Hero-Rollen.
- Die echte Marke enthält das Skydown-Skyline-/Wolkenzeichen; keine Neuzeichnung nötig.
- Beide Figma-Studien betreffen bisher nur Home. Direction 02 hat die passendere Atmosphäre,
  bleibt aber textlastig. Keine komplette App-Neugestaltung oder fertige Animation behaupten.
- Die breite Syne ExtraBold musste im mobilen Figma-Entwurf wegen Umbrüchen deutlich verkleinert
  werden. Das ist ein konkretes Layoutsignal, kein wissenschaftlicher Beleg gegen die Schrift.
- `MainTabView.swift` besitzt fünf Hauptbereiche und einen eigenen KI-/Tools-Kontext. Die Studie
  mit „Mehr“ ist kein freigegebener Ersatz dieser Informationsarchitektur.

## Typografieentscheidung für die nächste Umsetzung

| Rolle | Vorschlag | Grenze |
| --- | --- | --- |
| Logo / Signatur | Originalasset; Awergy als kurzer Markenakzent | nicht für Erklärtexte oder Preise |
| Hero / Kampagne | Syne Bold; ExtraBold nur kurze Zeilen | kein pauschales Versalsystem |
| Bereichsüberschrift | Syne Semibold/Bold, gemischte Schreibweise | kein Schrumpfen bis Text unlesbar wird |
| Fließtext / KI / Eingaben | native Systemschrift pro Plattform | Dynamic Type/fontScale und Bold Text berücksichtigen |
| Navigation / Buttons / Status | native Systemschrift, bekannte Labels | keine kryptischen Editorialnamen |
| Preise / Mengen / Adminzahlen | native Schrift, ausgerichtete Ziffern wo sinnvoll | Währung und Rundung nicht nur visuell lösen |

Maximal zwei aktive Schriftwelten je Screen; das Logo zählt als Artwork. Awergy als dritte
Familie nur punktuell, nicht in jedem Titel. Keine neue Schrift lizenzieren/installieren, solange
dieses vorhandene System den Bedarf deckt. Neue Condensed-Schrift wäre ein späterer Vergleich,
nicht automatisch professioneller. Größen sind Rollen und skalieren; Figma-Fixhöhen nicht in
native Views übernehmen. Body auf iOS zunächst am 17-pt-Systemstil orientieren, Android an
Material-Body-Rollen. Metadaten deutlich nachgeordnet, wichtige Hinweise nicht als Mikrotext.

## Appweite Gestaltungsregeln

| Bereich | Eigenständiger Charakter | Vertraute Funktion |
| --- | --- | --- |
| Home | Skyline im Hintergrund, ein echtes Werk im Fokus, wenige kurze Statements | klare Einstiege, sichtbarer nächster Schritt |
| Musik | Cover, Künstleridentität, ruhiger Übergang zum Player | Titelliste, Play/Pause, Position, wartende/fehlende Medien |
| Film / Video | starke Standbilder, Formate und Projektkontext | Übersicht vor Wiedergabe, Vollbild/Zurück, verständlicher Providerfehler |
| Studio / Apps | konkrete Projekte und Leistungen statt Werbephrasen | Umfang, Vorgehen, unverbindliche Projektvorbereitung |
| Shop | echte Pieces und Bildserien, Kollektion als visuelle Geschichte | Suche/Filter, Varianten, Bestand, Preis und Warenkorb |
| Checkout | reduzierte Markenfarbe, ruhige Fläche | Gesamtsumme, Versand, Zahlstatus, Abbruch und Wiederaufnahme |
| KI | dezente Markenstimme statt blinkender Sci-Fi-Fläche | Composer, Stopp, Verlauf, Fehler und Kosten-/Zugangszustände |
| Profil / Settings | gleiche Farben und Abstände | gruppierte Aufgaben, Konto und Datenschutz leicht auffindbar |
| Admin | Marke zurücknehmen, Datenarbeit priorisieren | CRUD, Entwurf/Live, Uploadfortschritt, Konflikte, Kosten privat |

Keine erfundenen Filmstills, Releases, Kundenstimmen oder Zertifizierungssiegel. Fehlende echte
Werke als leeren Zustand behandeln. Kundensprache von Betriebs-/Lieferantenbegriffen trennen.
Filmische Dark-Ästhetik ist keine Begründung, vorhandenes Light/System-Theme still zu entfernen.

## Motion und Technik

Native SwiftUI-/Compose-Basis weiterverwenden. Kein Flutter-/React-Native-Neubau als Designmaßnahme.
Ein optionales Logo-Einblenden und begrenzte Scrolltiefe nur im Markeneinstieg. Cover/Thumbnail darf
sich visuell in die Detailansicht fortsetzen, sofern Navigation, Abbruch und Performance stabil bleiben.
Interaktionsfeedback darf keine Bedienung verzögern. Kein automatisch gestarteter Ton.

Vorläufige eigene Entwurfswerte, nicht durch Quellen vorgeschriebene Universalwerte: Feedback
120–180 ms; Kontextwechsel 200–350 ms; einmaliger Markeneinstieg höchstens etwa 600 ms. Native
Standardbewegung bevorzugen. Reduce Motion entfernt Parallaxe und große Skalierung; Inhalte und
Zustände bleiben vollständig. Im Hintergrund keine dekorativen Dauerschleifen.

Metal/Shader, Rive oder Lottie erst bei einem konkreten Effekt prüfen, der mit nativen Mitteln
nicht wirtschaftlich gelingt. Dann Lizenz, Bundlegröße, Wartung, Renderingkosten und statischen
Fallback bewerten. Jetzt keine zusätzliche Abhängigkeit erforderlich oder eingeführt.

## Umsetzungsreihenfolge und Abschlusskriterien

1. **Grundlagen:** semantische Schriftrollen beider Plattformen; kleine Vergleichsscreens für
   Medien, Formular und lange KI-Antwort. Keine pauschale Ersetzung aller `.font`-Aufrufe.
2. **Navigation:** tatsächliche fünf Bereiche verständlich benennen, Profil/Admin separat erreichbar;
   vorhandene Ziele und Deep Links erhalten. Header-/Home-Dopplungen abbauen.
3. **Home + Medien:** Direction 02 weiterentwickeln, weniger Claims, echte Inhalte; danach Musik-
   und Videoübersicht samt Player-, Offline-, Leer- und Fehlerzuständen zusammen gestalten.
4. **Shop + Admin:** Produktdetail, Varianten, Warenkorb, Checkout, Katalogpflege und Bestellstatus
   als zusammenhängenden Ablauf bearbeiten. Finanz-/Zahlungslogik nicht durch Designänderung freigeben.
5. **KI + Konto:** lange Texte, Composer/Tastatur, Stoppen, Rollen, Einstellungen und Wiederaufnahme.
6. **Geräteabnahme:** kleine/große Displays, DE/EN, Light/Dark, große Schrift, VoiceOver/TalkBack,
   Reduced Motion, Offline und Rücknavigation. Betreiber übernimmt funktionale Checks; automatisierte
   Tests bleiben aus. Statische Prüfung und Kompilierung sind kein Ersatz für diese Abnahme.

Für jedes Paket: Source-Änderung, Build, visuelle Kontrolle, Geräteinstallation und Live-Rollout
getrennt protokollieren. „Gesamte App modernisiert“ erst nach Bearbeitung und Abnahme aller Bereiche.

## Status dieses Recherchepakets

Recherche und Reihenfolge dokumentiert. Keine appweite Schriftumstellung umgesetzt, keine Figma-
Studie erweitert, kein Framework installiert. Nächster Umsetzungsschritt ist das Typografie-
Fundament plus repräsentative Vergleichsansichten, nicht sofort der Umbau sämtlicher Screens.
