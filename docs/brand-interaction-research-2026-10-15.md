# 22kydwn: Marken-UI und Interaktionssystem

Stand: 15. Oktober 2026. Recherche und erste native Umsetzung, keine abgeschlossene visuelle oder
funktionale Abnahme. „2027“ ist ein Qualitätsziel, keine Behauptung über noch nicht veröffentlichte
Frameworks. Die bestehende Marke wird modernisiert, nicht durch einen fremden UI-Kit-Look ersetzt.

## 1. Befund im vorhandenen Produkt

Home führt derzeit Hero, Leistungen, Utility-Kacheln, Musik/Video, Künstlerlinks und persönliche
Produktivität hintereinander. Viele Bereiche sind gleich stark umrandet und mehrfach beschriftet.
Dadurch konkurrieren Markenbotschaft, Medien und Werkzeuge. Die vorherigen Leistungs-DisclosureGroups
erklärten bei geschlossenem Zustand kaum, warum ein Bereich interessant ist. Ein anderer Radius
oder mehr Animation allein löst diese Informationsarchitektur nicht.

Die Marke besitzt bereits eigene Fonts (Awergy, Syne), Farbrollen, Motion-/Layout-Helfer und native
Komponenten. Diese sind die Ausgangsbasis. Ein Wechsel zu React Native, Flutter oder einem fertigen
Web-Template ist zur Lösung dieses visuellen Problems weder erforderlich noch hier umgesetzt.

## 2. Primärquellen und belastbare Schlussfolgerungen

- [Apple: Disclosure controls](https://developer.apple.com/design/human-interface-guidelines/disclosure-controls)
  behandelt das schrittweise Einblenden verwandter Details. Wichtige Inhalte bleiben erreichbar.
  Ableitung: Leistungsname, Nutzen und Vorschau sichtbar lassen; Umfang/Details aufklappen.
- [Apple: Pickers](https://developer.apple.com/design/human-interface-guidelines/pickers)
  beschreibt Picker als Werteauswahl und unterscheidet kurze, mittlere und sehr große Mengen.
  Ableitung: Rad für logisch geordnete Werte, nicht als ungewöhnliche Seitennavigation.
- [Apple: Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
  trennt Liquid Glass für funktionale Navigation/Controls von Inhaltsflächen und empfiehlt sparsamen
  Einsatz. Ableitung: keine Glaswand aus Karten; Medien und Text auf ruhigen, lesbaren Flächen.
- [Apple: Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility)
  verlangt anpassbare, wahrnehmbare und vertraute Bedienung. Ableitung: große Schrift, alternative
  direkte Aktionen, erkennbare Zustände, keine reine Farb- oder Gestencodierung.
- [SwiftUI: scrollTargetBehavior](https://developer.apple.com/documentation/swiftui/view/scrolltargetbehavior(_:))
  unterstützt das Ausrichten auf einzelne Ansichten. Ableitung: natives Einrasten statt eigener
  Drag-Gestenphysik, die mit Scrollen/VoiceOver kollidiert.
- [Android: Compose Carousel](https://developer.android.com/develop/ui/compose/components/carousel)
  ordnet Multi-browse, Uncontained, Hero und Full-screen unterschiedlichen visuellen Sammlungen zu.
  Ableitung: Muster pro Inhalt wählen, nicht jeden Bereich in dieselbe Diashow umwandeln.
- [Material: Motion](https://m3.material.io/styles/motion/overview/how-it-works)
  beschreibt das Expressive-Motion-System. Die vollständige interaktive Seite war im Recherchetool
  nicht auslesbar; konkrete neue Tokenwerte werden deshalb nicht als geprüft ausgegeben.
- [Figma: Prototyping](https://www.figma.com/prototyping/) und
  [mobile Vorschau](https://help.figma.com/hc/en-us/articles/360040321093-View-prototypes-on-a-mobile-device)
  unterstützen Entwurf und Interaktionsabnahme, ersetzen aber keine native Implementierung.

Apple-HIG-Inhalte wurden zusätzlich über die offiziellen Markdown-Endpunkte gelesen, weil die
HTML-Seiten JavaScript voraussetzen. Empfehlungen hier sind eigene Produktentscheidungen auf Basis
dieser Quellen, keine Vorgabe, dass jede Premium-App dieselben Komponenten nutzen muss.

## 3. Eigene Richtung: Editorial Creative Studio

22kydwn verbindet Bild, Sound, digitale Produkte und eigene Pieces. Home soll in kurzer Zeit drei
Fragen beantworten: Was ist das? Was gibt es hier zu entdecken? Was kann ich jetzt sinnvoll tun?
Keine Superlative ohne Beleg, keine künstlichen Verkaufszahlen, keine behauptete Zertifizierung
als dekoratives Siegel ohne freigegebenes Material. Marke und echte Werke liefern den Charakter.

Visuelle Hierarchie:

1. Ein dominanter Markeneinstieg, nicht mehrere gleichgewichtige Begrüßungskarten.
2. Klar voneinander unterscheidbare Leistungsbereiche mit kurzen, konkreten Vorschauen.
3. Reale Releases/Clips als Medieninhalt, nicht als austauschbare Dashboard-Kachel.
4. Einfache Weiterwege in Shop/Projektvorbereitung. Produktivitätswerkzeuge dürfen den öffentlichen
   Markeneinstieg nicht optisch übernehmen; deren endgültige Position bleibt im nächsten Paket offen.

Typografie nutzt vorhandene Markenrollen. Abstände und Akzente signalisieren Wichtigkeit; nicht jede
Karte bekommt eine neue Form, Animation oder Farbe. Copy spricht über Leistungen und nächste Schritte,
nicht über interne Architekturen. Fehler erklären Ursache soweit bekannt, Auswirkungen und Handlung.

## 4. Komponentenentscheidung für die gesamte App

| Bereich | Bevorzugtes Muster | Bewusst nicht |
| --- | --- | --- |
| Home-Leistungen | sichtbare Vorschau + einzelne aufklappbare Kapitel | vier bloße Textzeilen oder verstecktes Rad |
| Releases/Clips | einrastende Medienkarten, direkte Bereichstasten | Autoplay-Diashow oder nur versteckte Wischgeste |
| Videogalerie | bildbetonte Grid-/Feedansicht; Vollbild erst nach Wahl | jedes Video gleichzeitig als eingebetteter Player |
| Merch entdecken | Kollektionen/Bilder, erkennbare Filter, Produktdetails | Kauf ausschließlich aus einem Karussell heraus |
| Größe/Farbe | Chips/kurze Werteauswahl mit Verfügbarkeit | rotierendes Auswahlrad für wenige Größen |
| Lange Länder-/Kategorieliste | Suche + native Liste/Sheet | riesiges Rad ohne Suchmöglichkeit |
| KI | ruhige Konversation, klarer Composer, nachvollziehbare Zustände | Animation als Ersatz für Antwort-/Fehlerstatus |
| Einstellungen/Admin | gruppierte Aufgaben und gezielte Details | Karussell für Berechtigungen, Kosten oder Rechnungen |
| Checkout | überprüfbare Schritte, stabile Summen und bewusste Bestätigung | experimentelle Gesten oder automatische Kaufaktionen |

Karussells nur für zusammengehörige visuelle Inhalte. Alle wichtigen Ziele bleiben direkt bedienbar.
Kein automatischer Seitenwechsel, kein Scroll-Hijacking, keine im Hintergrund weiterlaufenden
verdeckten Webplayer. Für Accessibility kann eine lineare Darstellung die bessere Variante sein.

## 5. Erste Quelltextumsetzung

`HomeServicesOverview.swift`: eigener, fokussierter Leistungsbereich. Nummerierte Kapitel, Icon,
kurze Vorschau, detailreicher aufgeklappter Zustand und klare Aktion. Ein Kapitel ist gleichzeitig
offen. Merch öffnet die vorhandene Shopnavigation; übrige Aktionen öffnen die bestehende
Projektvorbereitung. Es werden keine Anfragen automatisch gesendet. Bestehende Markenfonts/-farben,
DE-/EN-Texte, große Schrift und reduzierte Bewegung werden berücksichtigt.

`HomeMediaCluster.swift`: Music/Video mit direkten Auswahltasten, Positionsanzeige und nativ
einrastendem horizontalem Scrollen. Bei Accessibility-Schriftgrößen stattdessen vertikale Karten.
Wechsel stoppt den jeweils anderen nativen Player; der eingebettete Videoplayer wird nur auf der
aktiven Videokarte bzw. in der linearen Accessibilitydarstellung eingebunden. Keine neue Medienquelle,
kein automatisches Abspielen und keine erfundenen Portfolioinhalte.

Das ist ein erster Schritt, kein Nachweis, dass Hero, Navigation, Profil und alle Medienkarten
bereits dem neuen Gesamtziel entsprechen. Android erhält nicht stillschweigend dieselben Änderungen;
die plattformspezifische Übertragung ist offen. Kein neues kostenpflichtiges Framework eingeführt.

## 6. Figma-Stand und Workflow

Figma wurde zunächst angeboten, inzwischen als installiert erkannt und der Accountzugriff geprüft.
Der gemeldete Team-Sitz ist View, Code Layers sind nicht freigeschaltet. Kein Upgrade, keine Datei-
oder Teamänderung und kein angeblich fertiger Figma-Prototyp. Schreibrechte auf eine konkrete
Design-Datei müssen bei Nutzung separat geklärt werden; aus dem Sitz allein wird keine pauschale
Aussage über jede Figma-Funktion abgeleitet.

Sinnvoller nächster Entwurfsablauf: eigene Markenassets/Fonts und existierende Farbrollen übernehmen;
Home, Music, Video, Shop, KI und Settings als zusammenhängende Screens entwerfen; Öffnen/Schließen,
Auswahl, Fehler/Leerzustände und große Schrift mitzeichnen. Erst nach visueller Entscheidung Muster
in gemeinsame native Komponenten übertragen. Keine umfangreiche Neuerstellung bloß deshalb,
weil ein Tool einen spektakulären Einzelbildschirm generieren kann.

## 7. Nächste Umsetzung und Akzeptanz

1. Home-Hero, Dienstleistungskapitel, Medien und Utilitygewicht zusammen abstimmen, insbesondere
   weniger doppelte Navigation und klarer sichtbarer nächster Schritt.
2. Music/Video auf dieselbe Typografie, Abstands- und Statuslogik bringen; native Player-/Provider-
   Grenzen und sichtbare externe Alternativen erhalten.
3. Shop-Produktauswahl, Varianten, Warenkorb und Checkout kommunikativer gestalten, ohne Preis- oder
   Zahlungswahrheit zu ändern. UI-Design ist keine Zahlungsfreigabe.
4. KI/Profil/Settings mit denselben Zustands- und Disclosuremustern konsolidieren, wichtige Aktionen
   nicht verbergen. Admin-Daten bleiben privat.
5. Android nach denselben semantischen Regeln, aber mit passenden Compose-Komponenten übertragen.
6. Betreiber nimmt auf dem Gerät visuell/funktional ab: kleine Displays, Light/Dark, große Schrift,
   VoiceOver, Reduce Motion, Touchziele, Offline-/Leer-/Fehlerzustände und zurückkehrende Medien.

Automatisierte Tests bleiben gemäß Betreiberwunsch aus. Kompilierung und statische Prüfungen sind
erlaubt, beweisen aber weder visuelle Güte noch barrierefreie Bedienung oder einen sicheren Kauf.
Keine Storeveröffentlichung, kein neuer Backend-Rollout und keine Abonnementbuchung gehören zu diesem
Designpaket. Nachweise zur Kompilierung stehen im Hygieneprotokoll.
