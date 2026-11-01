# Skydown: filmische Welt, greifbare Bedienung, klare Wege

Stand: 1. November 2026. Recherche und Umsetzungsplan, keine Releasefreigabe.
Gilt für die gesamte 22kydwn-App auf iOS und Android. SkyOS bleibt die interne Projektbezeichnung.

## 1. Ergebnis und Geltungsbereich

Die nächste Qualitätsstufe entsteht durch zusammenhängende Inhalte, Medienkontinuität und eigene Bildregie. Zusätzliche Farben, Schatten oder Animationen allein schließen die vorhandenen Brüche nicht. Die bereits vorhandenen Lichtwelten, Markenzeichen, nativen Interaktionen und abgesicherten Fachprozesse werden weiterverwendet.

Leitidee: **Ein begehbares kreatives Universum, dessen Bedienung man nicht erst lernen muss.**

Das ist eine gestalterische Zielsetzung, keine wissenschaftliche Wirkungs- oder monetäre Wertzusage. „2027“ bezeichnet den gewünschten Entwicklungshorizont, keinen bereits verifizierbaren Designstandard.

Dieser Plan führt die nächste Experience-Arbeit. Ältere Erlebnispläne sind Hintergrund/Historie; technische Betriebsverträge bleiben in AGENTS.md, den Fachmodulen und der aktuellen Umsetzungsliste. Insbesondere gelten ältere Aussagen zu unbeschlossenem Nutzerchat, KI-Budgets, Shopify/POD-Automatik oder Testverboten nicht automatisch als heutiger Stand.

In dieser Recherche wurden Quellcode und öffentliche Primärquellen gelesen. Keine neuen Laufzeitänderungen, Tests, Builds, Installationen, Pushs, echten Käufe, Modellaufrufe, Cloud-Konfigurationen oder Katalogabfragen. Native Konkurrenzapps wurden nicht auf Geräten vergleichend vermessen. Daher ist dies keine vollständige visuelle Geräteabnahme und kein Ranking der objektiv „besten Apps“.

### Nachfolgender Umsetzungsstand — 01.11.2026, lokal

E1 hat drei native Szenenfamilien im Code: Werk-/Bildführung auf Home, songzentrierte Hörbühne und produktzentrierter Kollektionsbeginn. E2 ist weiter umgesetzt: Eine gemeinsame Musiksession über Home, Musik und Artistseiten erhält ausgewähltes Werk/Position, Video-/External-/Hintergrund-/Rootübergaben pausieren statt zu löschen; Zurück startet nichts automatisch. Video-ID/Serverbestätigung ersetzen den stillen Wechsel zum ersten anderen Clip. E4: unverfälschte Detailgalerie mit Hinweis auf fehlendes Farbbild, exakte lokale Variantenfreigabe und gemeinsamer direkter Add-Weg mit Nachher-Erfolg/Fehler statt zusätzlichem iOS-Vorabdialog. Die lokale Speicherbestätigung ist noch keine Bestellung/Zahlung. Beide nativen Kompilierungen, gezielte lokale Zustandstests und Quellenguards bestehen; keine Installation oder Liveänderung. Belege, letzte Retry-Nachprüfung und Grenzen: [aktuelle Umsetzungsliste](../modernization-execution-checklist.md).

Das ist keine vollständige E1-Sichtabnahme oder Gesamtfreigabe von E2/E4. Livekatalog-/Farbbildvollständigkeit, externe Anbieter-Verfügbarkeit, echte AVPlayer-/Media3-/WebView-Ereignisse und Leistung sind nicht neu am Gerät verifiziert. Der aktuell gemeinsame Home-Werk-/Musik-Navigationstap ersetzt eine vorhandene Hörprobe bewusst nicht; eine getrennte exakte Werk-Navigationsabsicht bleibt als mögliche UX-Vertiefung. Die Diagnose darunter dokumentiert Befunde **vor** diesen Paketen, nicht erneut offene Vorabdialog-/Player-Lebensdauerfehler. Keine pauschale Fertigmeldung für E3–E7 oder alle acht Reisen.

## 2. Nüchterne Diagnose vor dem ersten Umsetzungspaket

### Erhaltenswerte Grundlage

- Acht Lichtwelten mit eigenständigen Hell-/Dunkelpaletten und Raumgeometrien existieren bereits: `Utilities/Design/SkydownAtmospherePalette.swift`, Android `ui/component/SkydownAtmospherePalette.kt`.
- `SkydownWorldPhoto` komponiert echte Bilder mit Licht, Ink und Masken. `SkydownArrivalLight` enthält bereits endliche, energiespar-/zugänglichkeitsbewusste Bewegung. Keine neue globale Schimmerschicht als Ersatz für Regie.
- Syne/Awergy und native skalierbare Leseschrift sind vorhanden. CTA-Phasen, 48er-Ziele, native Druckzustände und die jüngste Gestenbereinigung bleiben bestehen.
- Varianten, Warenkorb, Checkout-Wiederaufnahme, Bestellstatus, Chat, KI/Agent/Workflows, freiwillige Übung und getrennte Ownerpflege sind keine leeren Ideen. Vorhandene Arbeit nicht durch eine komplette Neuschreibung verlieren.

### Konkrete Brüche und Prioritäten

| Befund | Quellbeleg, relativ zum Repository | Konsequenz |
| --- | --- | --- |
| Die Hauptbereiche wiederholen weitgehend dieselbe Hero-Grammatik und denselben horizontalen Szeneneintritt. Keine gemeinsame Artwork-zu-Detail-Transition in den geprüften Quellen gefunden. | `Skydown App/Utilities/Design/SkydownWorldHeroStage.swift:19`; `Views/MainTabView.swift:232` und weitere Tabs | Eigene Szenentypen und objektbezogene Übergänge statt überall desselben Titels vor anderer Farbe. |
| Musikhören ist an die Ansicht gebunden; Artistwechsel, Suche, Sheets und Verlassen stoppen die Vorschau. Android besitzt ebenfalls einen lokalen Player-Lebenszyklus. | `Views/Music/MusicView.swift:251,256,303,337`; Android `ui/component/ArtistMusicVideoCatalog.kt:53` | Medienzuständigkeit und Fortsetzungsregeln vor weiterer Playerkosmetik festlegen. |
| Der allgemeine VideoHub ersetzt eine verschwundene Auswahl durch den ersten Clip. Der Artistkatalog behandelt die Entfernung dagegen ausdrücklich. | `Views/Music/VideoHubView.swift:59,536`; Android `ui/screen/VideoHubScreen.kt:248`; `ArtistVideoCatalogSection.swift:99` | P0: erste Vorauswahl von expliziter Nutzerwahl trennen; kein stiller Werktausch. |
| Im Shop stehen Betriebsinformationen/Zähler vor dem Produkt; die kuratierte Auswahl beginnt geschlossen. | `Views/Shop/ShopView.swift:28,203,505` | Der Einstieg soll Kollektion und Kleidung präsentieren; Status dort, wo er eine Handlung beeinflusst. |
| iOS öffnet vor dem Hinzufügen einen weiteren Bestätigungsdialog, Android fügt direkt hinzu. Auch Owner-Vorschau und Shopfreigabe sind unterschiedlich verdrahtet. | `Views/Cart/SubView/MerchandiseDetailView.swift:429`; Android `ShopScreen.kt:466,2059` | P0: gemeinsamer Kauf-/Vorschauvertrag; kein Beleg für einen Server-Bypass, aber echte UX-Inkonsistenz. |
| Produktbilder werden beschnitten; iOS verdunkelt sie zusätzlich. Android fällt bei fehlenden Farbbildern auf allgemeine Bilder zurück, ohne den gefundenen iOS-Hinweis. | `MerchandiseDetailView.swift:166,284,794`; Android `ShopScreen.kt:1766`, `MerchProductHero.kt:46` | P0: sachliche Produktdarstellung von cinematischer Kampagne trennen; fehlende Farbansicht ehrlich markieren. |
| Chat ist von Home aus modal erreichbar; Haupttabs sind Merch/Musik/Home/Videos/KI. Sprache/Hilfe enthält noch technische und teils widersprüchliche Texte. | `Views/MainTabView.swift:219,260,432`; `de.lproj/Localizable.strings:788,1012`; `Views/Chat/DirectChatView.swift:109` | Auffindbarkeit und verständliche Sprache prüfen. Hinweis „Push nicht verfügbar“ mit tatsächlicher Fähigkeit abgleichen, nicht blind umtexten. |

Diese Befunde belegen Code-/Vertragsunterschiede. Sie beweisen weder aktuelle Firebase-Inhaltsvollständigkeit noch tatsächliche Livezustellung, Sicherheit oder Geräteperformance.

## 3. Recherche: übernehmen, übersetzen, begrenzen

### Geeignete Referenzen, keine Kopiervorlage

| Referenz | Belegbarer Ansatz | Eigene Ableitung für Skydown |
| --- | --- | --- |
| [Apple Design Awards 2026](https://developer.apple.com/design/awards/) | Tide Guide verbindet thematische Darstellung und Daten; Moonlitt einfache Orientierung; (Not Boring) Camera taktile, charaktervolle Bedienung. | Eine erkennbare Welt darf stark inszeniert sein und trotzdem als Werkzeug funktionieren. Keine Übernahme fremder Farben, Logos oder Kinder-/Spielästhetik. |
| [Spotify Design, April 2026](https://newsroom.spotify.com/2026-04-23/spotify-design-history/) und [Wiedergabesteuerung 2025](https://newsroom.spotify.com/2025-05-07/experience-a-new-dimension-of-music-discovery-with-more-controls-and-enhanced-tools/) | Inhalt, kulturelle Identität und kontrollierbare Medienabläufe werden als zusammenhängendes Produkt beschrieben. | Werk-/Artistidentität und laufendes Hören verbinden. Nicht sämtliche Spotify-Funktionen oder Streamingrechte versprechen. |
| [PlayStation: ursprüngliche PS5-UX-Vorstellung](https://blog.playstation.com/2020/10/15/first-look-playstation-5s-next-generation-user-experience/) | Direkter Zugang zu wichtigen Aktivitäten und Funktionen ohne vollständigen Kontextwechsel. Historische Designreferenz, keine aktuelle Featuregarantie. | Schnell zurück zum laufenden Inhalt; Interaktion antwortet unmittelbar. Kein Konsolen-HUD, Lootsystem oder Effektfeuerwerk über Shop/Chat. |
| [MUBI: redaktionelle Filmauswahl](https://help.mubi.com/article/22-what-makes-mubi-special) | Handverlesene Werke und redaktioneller Kontext statt bloßer Vollständigkeitsliste. | Wenige bewusst gewählte Einstiege; vollständige Bibliothek bleibt über Suche/Kategorien zugänglich. |
| [ARRI: Lichtgestaltung von Blade Runner 2049](https://www.arri.com/news-en/lighting-blade-runner-2049-/45572-45572) | Produktionsinterview über motivierte Lichtquellen. Kein Experiment zur App-Usability. | Raumwirkung aus nachvollziehbarer Lichtrichtung, Motiv und Kontrast komponieren; nicht aus beliebig gestapeltem Glow. Eigene kreative Übertragung. |
| [Baymard: Farbauswahl mobil](https://baymard.com/research-articles/mobile-interactive-color-swatches), [Tragebilder](https://baymard.com/research-articles/human-model), [Größeninformation](https://baymard.com/research-articles/apparel-size-information) | Nutzertests zeigen Probleme, wenn Varianten, Größen oder physischer Kontext schlecht erkennbar sind. | Farbe, tatsächliches Bild, Schnitt und Größe müssen zusammenpassen. Shopästhetik unterstützt die Kaufentscheidung statt entscheidende Informationen zu verstecken. |

### Was die Forschung trägt — und was nicht

[Google Material 3 Expressive](https://design.google/library/expressive-material-design-google-research) beschreibt 46 Studien mit mehr als 18.000 Teilnehmenden. Die wichtige Ableitung ist nicht „alles bunt“, sondern zielgerichtete Aufmerksamkeit durch Form, Größenhierarchie, Farbe und Bewegung. Die Quelle ist Googles eigener Forschungsbericht, kein unabhängiger Wirksamkeitsnachweis für Skydown; bevorzugte Gestaltungen sind keine garantierten Käufe oder Bindung.

Die [Google-/HCI-Studie von Tuch et al. 2012](https://research.google/pubs/the-role-of-visual-complexity-and-prototypicality-regarding-first-impression-of-websites-working-towards-understanding-aesthetic-judgments/) betrifft frühe ästhetische Urteile über Websites. Sie liefert eine begrenzte Grundlage für die Kombination aus Vertrautheit und kontrollierter Komplexität, keine direkte Vorhersage über native Chat-/Shopnutzung. Skydown soll deshalb in Atmosphäre eigen sein, in der Bedienung verständlich bleiben.

[Apples Motion-Leitlinie](https://developer.apple.com/design/human-interface-guidelines/motion) verlangt sinnvolle, kurze, kontrollierbare Bewegung und berücksichtigt Unbehagen. Daraus folgt kein Verzicht auf Ausdruck: Dramaturgie darf stark sein, aber weder Eingaben verzögern noch Bedeutung nur durch Animation transportieren.

### Aktueller Technik-/Gestaltungsradar 2026

- [WWDC26: Markenidentität auf iOS](https://developer.apple.com/videos/play/wwdc2026/251/) behandelt ausdrücklich das Zusammenspiel von eigenständigem Inhalt und vertrauter Bedienung. Das unterstützt den vorgesehenen Unterschied zwischen Skydown-Szenenregie und stabilen Navigations-/Kontrollflächen.
- [WWDC26: Touch für Spiele](https://developer.apple.com/videos/play/wwdc2026/358/) verbindet flüssige Eingaben, kontextuelle Bedienelemente und reichhaltige Rückmeldung. Für Skydown relevant sind unmittelbare Reaktion und gut erreichbare Aktionen, nicht die Übernahme von Controller-/Power-Wheels in gewöhnliche Formulare.
- [WWDC26: fortgeschrittene SwiftUI-Grafikeffekte](https://developer.apple.com/videos/play/wwdc2026/322/) zeigt Komposition aus Layout, Shadern und Zeitsteuerung. Geeigneter Prototyp: ein begrenzter Licht-/Artworkübergang mit ruhendem Endzustand. Keine Zusage dauernder Visualizer, vorhandener Lyricsdaten oder günstiger GPU-Leistung ohne Profiling. API-/Mindestversion und Android-Fallback vor Umsetzung klären.
- [WWDC26: Now Playing](https://developer.apple.com/videos/play/wwdc2026/312/) und [Android Media3-Sessions](https://developer.android.com/media/media3/session/background-playback) sind Kandidaten für spätere Systemintegration. Erste Stufe ist die verlässliche In-App-Medienzuständigkeit. Lockscreen/Background/CarPlay/Remote-Playback gehören nicht automatisch dazu; sie brauchen passende Quellen, Berechtigungen, Lebenszyklen und eine eigene Freigabe.

## 4. Eigene Art Direction: drei Szenengrammatiken

Die folgenden Festlegungen sind kreative Produktvorschläge, keine aus Studien berechneten Wahrheiten. Nach einer repräsentativen nativen Ansicht wird die Richtung festgehalten, bevor alle Screens umgebaut werden.

### A. Eintritt und Editorial

Aktualisierte Richtungsentscheidung, 01.11.2026: Der Owner hat den gezeigten „Filmischen Eintritt“ gewählt. Home verwendet jetzt eine native randfüllende Originalfotobühne, große Syne-ExtraBold-Brandtypografie und eine klare Musik-Hauptaktion mit getrennten Film-/Pieceswegen. Standard ist nicht mehr das aktuelle Mini-Songartwork als Hintergrund; reale Releaseinformationen bleiben darunter erhalten. Explizite Owner-CMS-Inhalte haben weiterhin Vorrang. Der Quellstand ist auf beiden Plattformen kompiliert, aber noch nicht installiert oder am Gerät visuell abgenommen. Andere Screens und Launchscreen sind dadurch noch nicht umgebaut. Belege: [aktuelle Umsetzungsliste](../modernization-execution-checklist.md).

Home, aktuelle Veröffentlichung, Artistauftakt und Kollektionseinstieg dürfen groß und bildgeführt sein. Eine dominante Szene, klare Blickrichtung, prägnanter Titel, ein führender nächster Schritt. Raum entsteht durch Vordergrund/Motiv/Hintergrund, Maßstab, Überdeckung und gerichtetes Licht. Keine Sammlung gleich lauter Karten.

Marke: urban, cinematic, eigensinnig, mystisch; Straße/Drill und Filmhandwerk statt Cartoon-/Casino-Assoziation. Farbe bleibt ausdrücklich erlaubt. Dunkle Tiefe, kräftiges begründetes Licht und hochwertige Originalbilder statt mehrerer gleicher Pastellnebel. Hellmodus ist eine eigenständige helle Lichtszene, nicht nur invertiertes Schwarz.

### B. Entdecken und Objektfokus

Musik, Videothek, Künstler und Pieces brauchen eigene Layouts: Musik ist hör- und werkorientiert; Film verwendet Standbild/Poster und klare Formate; Kleidung nutzt Kollektion, Material und Silhouette. Unterschiedliche Seiten müssen nicht denselben Logo-/Titel-/Untertitelblock wiederholen.

Ein ausgewähltes Objekt begleitet den Weg in seine Details und beim Zurückgehen an seinen Ausgangsort. Die Lichtwelt darf auf Inhalt reagieren, bleibt aber innerhalb der Bereichsidentität. Keine zufällige Regenbogenfarbe bei jeder Aktion.

### C. Handeln und Arbeitsraum

Chat, KI-Eingabe, Warenkorb, Checkout, Einstellungen und Ownereditoren benötigen Ruhe, stabile Leseräume und gut auffindbare Kontrollen. Sie bleiben sichtbar Teil derselben Marke, werden aber nicht mit einem halben Bildschirm dekorativem Hero belastet. Fehler und Fortschritt erscheinen lokal an der betreffenden Aufgabe; ein Formularfehler färbt nicht das gesamte Universum rot.

### Schrift, Logos und Sprache

- Vorhandene Syne für Display-/Editorialrollen, Awergy gezielt als Signatur, native skalierbare Leseschrift für UI und längere Texte. Kein pauschaler Fontwechsel.
- Logos als echte freistehende Markenobjekte, nicht auf jedem Screen als großes Abzeichen. Transparenz und klare Schutzräume bleiben.
- Ein konsequentes Du; konkrete Verben wie „Anhören“, „Video ansehen“, „Größe wählen“, „Entwurf prüfen“. Externe Ziele benennen.
- Poetische Sprache an bewusst gewählten Eintrittsmomenten; Preis, Datenschutz, Status und Fehler sachlich. Brandmythos/Numerologie nicht als wissenschaftliche Tatsache ausgeben. Reale Fakten brauchen nachvollziehbare Quellen.
- Künstlerrollen, Credits und Partnerleistungen bleiben wahr: insbesondere Mix/Master bei NICMA MUSIC korrekt zuordnen. Anonyme Artistidentitäten nicht automatisch mit privaten/bürgerlichen Profilen zusammenführen.

## 5. Die gesamte App in acht überprüfbaren Nutzerreisen

### J1 — Ankommen und wiederfinden

Systemstart schnell und visuell an den ersten nutzbaren Screen anschließen. Filmische Markenenthüllung in der interaktiven ersten Ansicht, nicht als erzwungener Film vor jedem Start. Das folgt der Trennung zwischen Launchscreen und gestaltbarem Einstieg in [Apples Launching-Leitlinie](https://developer.apple.com/design/human-interface-guidelines/launching).

Home zeigt ein tatsächlich kuratiertes aktuelles Werk mit eindeutigem Ziel; danach weitere begrenzte Einstiege in Musik, Film, Pieces und Services. „Weiterhören/Weitersehen“ nur mit echtem Zustand. Ownerkontrollen bleiben erreichbar, führen aber nicht die öffentliche Markenerzählung an.

Abnahme: kein Pflichtintro, keine tote Hauptaktion; Gast und Owner finden ihre nächste Aufgabe. Rückkehr restauriert den passenden Zustand, ohne neue Home-Anfragen mit gewöhnlichem Zurück zu verwechseln.

### J2 — Musik → Werk → Artist → verknüpftes Video

Aktuelles Werk und Höraktion vor allgemeiner Artistliste. Einheitliche Werkreferenz verbindet Song, Video, Versionen und Credits; Artistnamen allein dürfen keine fremden Personen zuordnen. Die vollständige Bibliothek bleibt durchsuchbar; begrenzte erste Auswahl verhindert einen endlosen Einstieg, nicht den Zugriff auf ältere Arbeiten.

Eine explizite Medienzuständigkeit soll Hören beim Suchen/Lesen nicht beiläufig beenden. Kompakter Player bekommt einen vorgesehenen Layoutplatz oberhalb der Navigation und verdeckt weder Tour noch Composer. Pause/Stop, Zeit, Dauer und Seek nur soweit die konkrete Quelle es unterstützt. Video übernimmt Audiofokus bewusst; kein paralleles Audio und kein unerwartetes Wiederanlaufen nach Unterbrechungen.

Providervertrag zuerst: Aktueller Katalog verwendet mehrere Quellpfade, darunter Spotify und iTunes-Fallbacks (`Services/Music/MusicServicing.swift:87,747`). Ein schönes UI erzeugt keine Vollstreamingrechte. [Spotifys Policy](https://developer.spotify.com/policy) begrenzt Streaming, Vorschau und kommerzielle Nutzung; iTunes-/eigene Dateien separat prüfen. Startumfang bleibt ausdrücklich bei zulässigen Hörproben und ehrlichem Anbieterwechsel, sofern keine weitere Quelle freigegeben wird.

Abnahme: Künstler-/Werk-/Filterkontext bleibt beim Rückweg erhalten; Suche allein beendet nicht ohne festgelegten Grund den Inhalt. Entfernte/gesperrte Inhalte werden nicht ersetzt. Keine neue Cloud-Radio-/Empfehlungsschleife.

### J3 — Film entdecken → ansehen → zurück

Wenige starke redaktionelle Standbilder, kurze Beschreibung der eigenen Arbeit und klare Kategorien. Wiedergabe, Artist und Produktionscredits sind zusammen auffindbar, ohne den Film zwischen Equipment und Kalkulator suchen zu müssen. Letztere bleiben als erreichbare zweite Ebene erhalten.

Fullscreen und geeigneter Querformatmodus haben einen klaren Rückweg. Quellenabhängige Bedienelemente, Untertitel, Kapitel und Externöffnung nur dort anbieten, wo tatsächlich unterstützt. Native/YouTube-Kontrollen nicht mit eigenen Layern unbedienbar machen oder Einschränkungen umgehen.

Abnahme: ausdrücklich gewählter Film bleibt derselbe; bei Entfernung ehrlicher Hinweis statt erster anderer Clip. Formate, Suche und Position bleiben beim Zurück erhalten. Laden, offline, entfernt und vom Anbieter nicht abspielbar sind unterschiedliche Zustände.

### J4 — Kollektion → Piece → Farbe/Größe → Warenkorb → Bestellung

Kollektion zuerst als eigenständiger Drop mit passendem Kampagnenmotiv und echter Kleidung zeigen. Produktzahlen und Loginstatus sind keine Markenstory. Farboptionen sollen früh sichtbar sein; nicht nur „weitere Farben“ behaupten.

Kampagnenbild und sachliche Galerie erhalten getrennte Regeln. Galerie: Ganzansicht, Rückseite, Druck-/Materialdetail und geeignetes echtes Tragebild, soweit vorhanden. Keine Verdunkelung/Colorgrades über verbindlichen Produktfarben; keine irreführend abgeschnittene Silhouette. Farbauswahl aktualisiert die passende Bildansicht. Der exakte Variantenpreis gilt erst für die eindeutig aufgelöste Farbe-/Größenkombination; davor gegebenenfalls einen tatsächlich belegten Ab-/Preisbereich klar kennzeichnen. Fehlen passende Medien, wird dies markiert, nicht durch eine andere Farbe kaschiert. Größenhilfe direkt bei der Wahl, Menge und Gesamtpreis nachvollziehbar.

Vorschlag für beide Plattformen: Auswählen → zum Warenkorb → lokale Hinzufüge-Bestätigung → Bestellung prüfen → serverbestätigter Zahlungsweg. Ein Warenkorbzugang ist noch kein Kauf und benötigt nicht automatisch eine weitere kaufähnliche Zwischenbestätigung. Vertrag und Fehlerfälle vor der Verkürzung gemeinsam prüfen. Owner-Vorschau bei geschlossenem Shop bleibt von echtem Checkout getrennt.

Nach Kauf: verständlicher Verlauf mit den wirklich bestätigten Schritten und Tracking; direkter Support. Vertrauliche Istkosten und private Lieferantenreferenzen bleiben privat; die eigene Bestellnummer gehört weiterhin zum Kunden. Historische Bestellreferenzen nicht löschen; verbliebene Shopify-/Stripe-Technik nicht als primäre Kundeninformation inszenieren.

Abnahme: jede tatsächlich angebotene Variante ist eindeutig; bei Farbwechsel passende, farbgetreue Bilder der gewählten Variante, keine fremde Colorway als Farbvorschau. Stückzahl und zugehöriger Preis bleiben beim Zurück erhalten. Checkout-Abbruch/Timeout/unklarer Zahlungsstand behalten bestehende sichere Wiederaufnahme. Keine Produktfreigabe oder neue POD-Automatik durch dieses Designprojekt.

### J5 — Kontakt, Chat, Support und Benachrichtigung

Unterhaltungen statt Startbanner priorisieren. Versandstatus, Fehler/Wiederholung, Composer, Tastatur und letzte gelesene Position verständlich gestalten. Push oder Lesebestätigung nur behaupten, wenn die Fähigkeit tatsächlich besteht; keine erfundene Onlinepräsenz.

Vorläufige Navigation: bestehende Haupttabs erhalten, Chat als konsistent beschriftete Aktion mit wahrheitsgemäßem Ungelesenhinweis aus allen Hauptbereichen zugänglich machen. Ein neuer Tab oder Zusammenlegung von Musik/Video wird erst nach dem Szenenprototyp entschieden; keine sechste gleichrangige Hauptwelt nebenbei hinzufügen.

Abnahme: vom Hauptbereich verlässlich zum Chat, aus Push zur richtigen Unterhaltung/Bestellung, auch bei Anmeldung/Kontowechsel. Reconnect erhält Entwurf und Gespräch. Listenfenster/Listener bleiben begrenzt; kein kostenlos klingendes Versprechen über unbegrenzte Nachrichten, Medien oder Ende-zu-Ende-Verschlüsselung.

### J6 — KI → Vorschlag → bestätigte Aktion → Ergebnis

Einstieg nach Absicht: eine Idee entwickeln, etwas formulieren oder eine Aufgabe vorbereiten. Bot/Agent/Workflow sind Fähigkeiten mit klaren Unterschieden, nicht drei technische Hürden vor dem Nutzen. Tatsächliche Eingaben und vorhandene freiwillige Übung wiederverwenden.

Entwürfe bleiben Entwürfe. Vorschau → explizite Bestätigung → bestätigtes Ergebnis; Abbruch, Kosten-/Kontingentgrenze und unklarer Zustand bleiben erkennbar. Keine fiktiven Fortschrittsprozente, Erfolgsanimationen oder autonomen Zahlungs-/Produktzusagen. Streaming und Dekoration dürfen Textauswahl, Lesen oder Tippen nicht stören.

Abnahme: ein neuer Nutzer kann eine Testidee bis zu einem verständlichen Vorschlag führen und erkennt, ob wirklich etwas angelegt wurde. Keine neuen Modell-/Agentaufrufe für Hintergrundeffekte. Aktuelle Serverbudgets bleiben maßgeblich; diese Recherche ändert sie nicht.

### J7 — Studio, Leistungen und kreatives Netzwerk

Arbeiten, tatsächliche Mitwirkung und Leistungsangebot aufeinander beziehen. Recording, Partner-Mix/Master, Film, Apps und KI-Projekte nicht in einem generischen Technikmenü verstecken. Künstler-/DJ-/Tanzrollen und Socialziele mit bestätigten Identitäten verknüpfen.

Klarer Weg vom passenden Werk zur unverbindlichen Anfrage, mit erhaltenem Entwurf und ehrlicher Eingangsbestätigung. Keine „Buchung“, solange nur ein Interesse übermittelt wird; keine erfundenen verfügbaren Termine. NICMA als Artist und Partnerleistung unterscheidbar erhalten.

Abnahme: Nutzer versteht Angebot, Verantwortlichkeit und nächsten Schritt. Fehlende Informationen/Bilder werden als Inhaltsarbeit geführt, nicht mit zufälligem Material verdeckt.

### J8 — Profil, Einstellungen, Owner und Hilfe

Konto, Datenschutz, Benachrichtigungen, Käufe und Hilfe nach Nutzeraufgaben ordnen. Ownereditoren eigener Arbeitsraum: Entwurf, Änderung, Vorschau, Speichern, Konflikt. Gleichwertige Kategorien-/Preispflege und Rollen-/Aboaktionen auf beiden Plattformen; private Kosten nicht in Kundenvorschauen.

Das Ownerbriefing trennt gemessen, geschätzt, veraltet und nicht angebunden. Fehlende Kosten sind nicht null Euro. Billinganbindung bleibt ein eigener freizugebender Fachprozess, keine heimliche Voraussetzung für schönes UI.

Optionale Tour am jeweiligen Ziel aufrufbar und überspringbar; keine globale Leiste über bestehenden Kontrollen. Kontextuelle Hilfe ersetzt keine sichtbare Hauptaktion und darf normaler Nutzung nicht im Weg stehen.

Abnahme: Konto-/Rechtewechsel verwirft fremde oder veraltete Ergebnisse. Abbruch erhält zulässige Entwürfe, Speichern zeigt erst bestätigten Erfolg. Keine realen Änderungen durch eine Vorschau oder Übung.

## 6. Motion-Regie und technische Entscheidung

Animation bekommt einen Zweck: Berührung antwortet; Auswahl markiert; dasselbe Objekt führt in seine Details; ein echter Zustand bestätigt die Handlung. Signaturbewegung gehört in wenige markante Momente, nicht in jede Zeile.

Vorgeschlagene Startwerte für Prototypen, ausdrücklich keine gemessenen Idealwerte: Druck etwa 80–140 ms, lokale Auswahl/Aufklappen 150–220 ms, Objekt-/Szenenöffnung 250–380 ms. Fortlaufende Gesten folgen dem Finger; Zustandswechsel warten nie künstlich auf eine Mindestanimationszeit. Bestehende Tokens erst bewusst prüfen/zusammenführen, nicht parallel einen zweiten Motion-Katalog anlegen.

- iOS bleibt SwiftUI/UIKit: geeignete native Zoom-/Matched-Transition-Verbindungen prüfen. [Apples WWDC24-Vorstellung](https://developer.apple.com/videos/play/wwdc2024/10145/) beschreibt durchgehend interaktive Übergänge. Hintergrund-/Navigation-/Wiedergabe-Lifecycle muss jederzeit abbrechbare Übergänge vertragen.
- Android bleibt Compose: [Shared Elements/Bounds](https://developer.android.com/develop/ui/compose/animation/shared-elements) können dasselbe Objekt verbinden; Quelle/Ziel, Clipping und Overlayebenen explizit bestimmen. Installierte BOM/API-Reife vor Einsatz prüfen; einfacher richtungsbewusster Fallback, wenn die konkrete Route nicht robust unterstützt wird.
- Aktuelle [Material-3-Compose-Mechanismen](https://developer.android.com/develop/ui/compose/designsystems/material3) dienen als anpassbare Grundlage, nicht als Standardoptik, die unsere Marke ersetzt. Manche APIs verlangen gesondertes Opt-in.
- [Liquid Glass in SwiftUI](https://developer.apple.com/videos/play/wwdc2025/323/) ist eine Option für passende Steuerungsebenen auf unterstützten Systemen, nicht das Material für alle Produktbilder/Texte. Die bestehende Mindest-iOS-Version bleibt berücksichtigt; ältere Systeme und Android benötigen eine bewusst gleichwertige Hausdarstellung.
- Jetzt kein Unity-/Unreal-/Crossplatform-Neubau, keine neue kostenpflichtige Effektbibliothek, keine verpflichtende 3D-Engine. Bei einem späteren wirklich interaktiven 3D-Piece separate Nutzen-, Rechte-, Paketgrößen-, Energie- und Kostenentscheidung.

Barrierefreie Variante: weniger Bewegung/Transparenz, weiterhin klare Zustände; große Schrift, Screenreader und Tastatur bleiben vollständig bedienbar. Keine wesentlichen Informationen ausschließlich in Farbwechseln, Haptik oder Animation.

## 7. Bilder, Leistung und Betriebskosten

Der größte visuelle Hebel ist kuratiertes eigenes Material: Motivwahl, Fokuspunkte, Bildfolge und Textfreiraum. Für jeden Hero/Poster/Avatar/Produktblick ein geeignetes Format statt ein großes Bild überall zu beschneiden. Medienrollen, zugehörige Entity-/Varianten-ID, Fokus, Revision und Freigabe sind Inhaltsverträge; vorhandene Felder zuerst nutzen und nur gezielt ergänzen.

Image-Pipeline pro Plattform vereinheitlichen: Zielgröße, Downsampling, begrenzte Caches, Abbruch alter Requests und stabiler Platzhalter. iOS verwendet im WorldPhoto AsyncImage, Android verwendet Coil. Die tatsächlich wirksamen Größen-, Cache- und Abbruchregeln sind auf beiden Plattformen zu prüfen und verbindlich festzuhalten. Der Quellenvergleich allein ist kein Nachweis dauernder Downloads oder eines abgeschlossenen Android-Cachevertrags. Tatsächliches Verhalten messen, nicht schätzen.

Keine automatisch startenden Hintergrundvideos oder neuen periodischen Cloudaufrufe für Stimmung. Dekoration bei Inaktivität/Energiesparen reduzieren; bestehende endliche Arrival-Effekte bewahren. Native Animation braucht keine zusätzlichen KI-/Firebase-Aufrufe, kann aber GPU-/Akkukosten haben. Neue oder größere Medien haben weiterhin Speicher-/Transferkosten; kein garantierter Eurodeckel allein durch UI-Code.

Performanceabnahme an benannten Geräten: Start, erste nutzbare Fläche, Auswahlreaktion, Playerstart, Bildwechsel, Chatöffnung, Speicher und Energie. [Androids Rendering-Leitlinie](https://developer.android.com/topic/performance/issues/render) benennt rund 16 ms für 60 fps und 8 ms für 120 fps; das sind Renderingbudgets, keine heute gemessenen SkyOS-Werte. Unterbrochene Übergänge und Scrollen bei sichtbarer Tastatur ebenfalls prüfen. Lokale Messungen benötigen ihren passenden Arbeitsauftrag; kein neuer Analyticsdienst wird hier aktiviert.

## 8. Umsetzungsreihenfolge mit eindeutigen Liefergegenständen

Alle nachstehenden Umsetzungspakete sind **geplant**, nicht durch die Recherche bereits erledigt. Umfang gilt jeweils für beide Plattformen. Bestehende Sicherheits-/Konten-/Checkoutverträge bleiben vor jeder Freigabe erhalten.

| Paket | Priorität und Abhängigkeit | Konkretes Ergebnis | Fertig, wenn … |
| --- | --- | --- | --- |
| E0: Bestands-/Paritätsvertrag | P0, zuerst | Quellenbefunde, referenzierte Bildschirmzustände, Inhaltslücken und festgehaltene Featuregrenzen | vorhanden / nur im Code / tatsächlich beobachtet / unbekannt unterscheidbar sind; kein pauschaler Premium-Prozentsatz. |
| E1: Szenenregie | P1, parallel E0 | Drei native Referenzkompositionen: Home/Werk, Film/Entdecken und Piece/Handeln, jeweils Hell/Dunkel mit echtem geeignetem Motiv | sie erkennbar verschieden und trotzdem verwandt sind; Logo, Lesbarkeit, Bildausschnitt und Hauptaktion tragen. Danach visuelle Richtung festhalten. |
| E2: Medien- und Navigationstruth | P0, vor E3 | Entfernte Auswahl ohne Ersatz, gemeinsame Medienzuständigkeit, definierter Audiofokus, Rückwege und reservierter Playerplatz | Suche/Detailwechsel nicht unbeabsichtigt abbrechen; kein Doppelplayer, falscher Clip oder verdeckter Inhalt. Providerumfang ausdrücklich festgelegt. |
| E3: Home/Musik/Artist/Film durchziehen | P1, E1+E2 | Ein vollständiger Erlebnisabschnitt vom aktuellen Werk bis Wiedergabe und zurück, mit objektbezogenen Übergängen | Eingang, Auswahl, Laden, Abbruch, Fehler, Resultat und Rückkehr auf beiden Plattformen zusammenpassen. Nicht nur der Einstieg hübsch ist. |
| E4: Merch/Kauf/Bestellbegleitung | P0-Vertrag, P1-Bildregie; E1 | Sichtbare Kollektion, unverfälschte Galerie, verlässliche Farben/Größen, gemeinsamer Warenkorbweg und Status | jede angebotene Variante klar ist und korrekter Kontext/Preis/Rückweg bestehen; geschlossen bleibt geschlossen, unklare Zahlung bleibt geschützt. |
| E5: Chat/KI/Workflows | P1, gemeinsame Shell | Direkter Gesprächseinstieg, ruhiger Composer, Entwürfe, ehrliche Reconnect-/Ausführungszustände und Kontexttour | Kontakt und eine bestätigte produktive Aktion ohne technische Begriffssuche gelingen; keine neuen unbeschränkten Kostenpfade. |
| E6: Studio/Netzwerk/Konto/Owner | P1, Szenenfamilie | Übrige Screens, Anfragewege und Editoren samt Rollen-/Abo-/Kostenoberflächen | keine verwaisten Bereiche, falschen Rollen/Credits, privaten Kosten oder anderen Plattform-Sonderwege bleiben. |
| E7: Abnahme und Konsolidierung | fortlaufend, Abschluss nach E3–E6 | Referenzzustände, paarweise Sichtprüfung, zulässige lokale Tests/Messungen, aktuelle Doku, gezielte Modulbereinigung | nachgewiesene Qualität von Plan, Compilation, Funktion, Gerätebild und Livebetrieb getrennt dokumentiert ist. Commit/Push/Installation/Release jeweils separat beauftragen. |

Keine belastbare Kalenderzusage ohne Motiv-/Inhaltsprüfung und E1/E2-Prototyp. Keine neue globale Feature- oder Budgetentscheidung durch ein „Premium“-Label.

## 9. Parität und Qualitätsnachweis

Gleiche Marke, Inhalte, Seitenhierarchie, Auswahl, Fortschritt und Ergebnis auf iOS/Android. Derselbe Kauf darf nicht auf einer Plattform einen zusätzlichen unmotivierten Dialog benötigen. Native Zurückgesten, Tastatur, Systemberechtigungen und unterstützte Systemmaterialien dürfen technisch unterschiedlich umgesetzt werden; solche Ausnahmen sind bewusst und dokumentiert, nicht ein Freibrief für abweichende Produktwege.

Pro Reise Referenzzustände: normal, lädt, leer, offline, Fehler, Wiederholung, Erfolg/unklar, gesperrt, zurück, Konto-/Rechtewechsel. Dazu Hell/Dunkel, kleine Breite, große Schrift, reduzierte Bewegung und Screenreader. Lange deutsche Texte und weitere vorhandene Sprachen berücksichtigen. Video-Querformat nur in passenden Medienansichten, ohne ungesicherte gesamte Approtation.

Ein Paket ist nicht fertig, weil eine Komponente einen „Premium“-Namen trägt, weniger Zeilen existieren oder ein Textguard grün ist. Benötigt werden je nach Risiko tatsächliche native Ansichten, nachvollziehbare Aufgaben und zulässige Funktions-/Leistungsnachweise. Geräteprüfung bleibt beim Owner, sofern nichts anderes vereinbart wird; Simulator-/Emulator-/Backendtests werden nicht aus der Recherche implizit autorisiert.

Jedes Paket protokolliert: Nutzerverbesserung, Entwicklergrenzen, Owner-/Kostenfolgen, betroffene Plattformen, reale Nachweise, offene Lücken und Rückweg. Finanz-/Live-/Datenfreigaben nicht mit UI-Freigabe verwechseln.

## 10. Nächster konkreter Schritt

Szenen, gemeinsame Warenkorbaktion und durchgehende Preview-Lebensdauer stehen lokal bereit (Status oben). Die nächsten Schnitte vertiefen E3-Filmregie und E4-Bestellbegleitung mit ihren tatsächlichen Rückkehr-/Fehlerzuständen; ein laufender Clip in unabhängigen nativen/Web-Viewern ist damit noch keine ansichtsübergreifende Video-Wiedergabesession. Vor breiter Übertragung auf die übrigen Reisen bleiben Sicht-/Leistungsprüfung und SDK-Abnahme notwendig. Noch nicht kuratierte Motive nicht durch beliebige Bilder oder generische Verläufe ersetzen; Tests/Installation/Livefreigaben jeweils im beauftragten Rahmen lassen.

Ziel ist nicht „weniger App“. Ziel ist: alle vorhandenen Fähigkeiten erreichen, die Welt wiedererkennen, sich auf gewählte Inhalte verlassen und gern weitergehen können.
