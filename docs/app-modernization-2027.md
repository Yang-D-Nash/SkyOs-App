# 22kydwn – Modernisierung

## Richtung

Bestehende Marke modernisieren, vom Betreiber bestätigt. Obsidian/Porcelain, präzise Typografie, ruhige Bewegung und vertraute native Bedienung bleiben. „2027“ bezeichnet die Zielrichtung, nicht einen bereits feststehenden Plattformstandard. Keine Veröffentlichung ohne geprüften Release.

## Ausgangspunkt

SwiftUI auf iOS, Compose auf Android und Kotlin Multiplatform für gemeinsame Logik sind vorhanden. Die Android-Konfiguration nennt Kotlin 2.3.20, AGP 9.1.1 und SDK 36; dies ist der lokale Iststand, keine Bestätigung der neuesten stabilen Versionen. Ein bestehendes Designsystem ist dokumentiert in BRAND_SYSTEM.md. Offene Shop-/Zahlungsarbeiten bleiben erhalten und müssen vor Veröffentlichung abgeschlossen werden.

## Reihenfolge und Abnahmekriterien

1. Build-Basis: reproduzierbare iOS-/Android-Builds, Tests, Abhängigkeiten und unterstützte Geräte erfassen. Updates einzeln und mit Migrationsprüfung, keine pauschale Framework-Ersetzung.
2. Designsystem: gemeinsame Farb-, Typografie-, Abstands- und Zustandsregeln. Große Schrift, Screenreader, ausreichende Berührungsflächen, Kontrast und reduzierte Bewegung berücksichtigen.
3. Navigation und Home: Aufgaben klar priorisieren; Nutzerfunktionen und Owner-Werkzeuge unterscheiden. Bestehende Inhalte und Funktionen nicht stillschweigend entfernen.
4. Music/Video, KI/Tools und Profile: jeweils Lade-, Leer-, Fehler-, Offline- und Erfolgszustände prüfen; Mediensteuerung und Navigation konsistent gestalten.
5. Shop: Kollektionen, Kategorien und Variantenpflege zuerst; Produktdetail und Warenkorb danach. Zahlung und Fulfillment nur nach End-to-End-Test freischalten.
6. Admin: progressive Offenlegung, Entwürfe, Vorschau und explizite Veröffentlichung; gefährliche Aktionen mit Schutz und nachvollziehbaren Statusanzeigen.
7. Release-QM: Geräte-/Sprach-/Light-Dark-Matrix, Accessibility, Performance, Security und visuelle Vergleiche; anschließend kontrollierter Store-Release.

## Erste lokale Änderung

Der gemeinsame iOS-Aktionsbutton hat eine zentrale Mindestberührungsfläche von 44 Punkten. Text kann vertikal wachsen, statt auf zwei Zeilen begrenzt und verkleinert zu werden. Beschriftete Symbole sind für Screenreader dekorativ; der Ladezustand ist zugänglich. Vollständiger Build und visuelle Prüfung stehen noch aus. Keine Aussage, dass die gesamte App bereits überarbeitet ist.

## Technischer Start der KI-Erneuerung

Die Recherche mit Primärquellen und konkreten Architekturentscheidungen steht in `docs/modernization-technical-research.md`. Echtes Textstreaming und Antwortabbruch sind in beiden Clients lokal ergänzt. Der iOS-Build dieser Iteration war erfolgreich; Android-Kompilierung, neue Unit-Tests und echter Provider-Streamingtest werden separat verifiziert. Dies ist ein erster vertikaler Schritt, noch kein vollständiger KI-Neubau und keine Live-Veröffentlichung.

## Aktuelle Etappe: Navigation und Home

Die ersten KI- und Layoutänderungen haben erfolgreiche iOS-/Android-Builds und gezielte Tests; der visuelle Stand ist in `docs/modernization-visual-qa.md` dokumentiert. Echte Modelltests und die vollständige Gerätematrix sind weiterhin offen.

Home-Merch ist nun separat zum Shop geroutet, statt den Warenkorb zu öffnen; der Warenkorb bleibt eine eigene Aktion. Medienpriorisierung richtet sich zuerst nach vorhandenen Tracks/Videos und nur bei mehreren verfügbaren Inhalten nach der Tageszeit. Beide Plattformen verwenden dieselben Regeln. Androids fünf gezielte Kontext-/Home-Tests sind erfolgreich; auf iOS sind zwei Priorisierungs-Unit-Tests und der Home-Shop-Navigationstest erfolgreich. Der Navigationstest prüft die Shop-Destination unabhängig vom Lade-/Pausezustand des Katalogs.

Das ist noch kein kompletter Home-Redesign-Abschluss. Als Nächstes: Home-Screenshot und Informationshierarchie prüfen, Navigation auf kleinen/großen Geräten testen und anschließend die Medienoberflächen überarbeiten. Bestehende Inhalte, Adminpflege und offene Shop-Sicherheitsarbeiten bleiben erhalten.

## Home-Hierarchie: erste visuelle Iteration

Die iOS-Hauptsektionen nutzen nun den zentralen größeren Sektionsabstand statt des dichten Kartenabstands. Artist-/Social-Links bleiben auf beiden Plattformen erreichbar, sind aber standardmäßig einklappbar. Keine Inhalte gelöscht, keine Adminpflege geändert. Android-Kompilierung erfolgreich; iOS-Build separat prüfen. Screenshots und ein UI-Test für Auf-/Zuklappen fehlen noch. Dies ist eine kleine erste Hierarchieverbesserung, kein vollständiger Home-Redesign-Abschluss.

## Musik: erster Discovery-Schritt

Lokale Künstler-Suche auf iOS und Android ergänzt, mit DE/EN-Beschriftungen und leerem Suchergebniszustand. Kanonische Künstlerreihenfolge und vorhandene Künstlerseiten bleiben erhalten; keine externen API-Aufrufe durch Suche. Android-Kompilierung erfolgreich, iOS-Buildprüfung läuft separat. Visuelle Abnahme und UI-Suchtests fehlen noch. Noch keine neue Bibliothek, eigener Streamingdienst oder vollständiger Spotify-artiger Player implementiert. Alle Änderungen bleiben lokal; kein Deployment oder Store-Upload.

Die Suchlogik ist jetzt separat testbar und berücksichtigt Akzente, Groß-/Kleinschreibung und zusätzliche Leerzeichen. Android-Suchtest erfolgreich; iOS-Suchtestlauf separat prüfen. Vorheriger iOS-Suchbuild erfolgreich. Auf iOS können Künstlernamen umbrechen, Aktionsflächen sind mindestens 44 Punkte hoch und fehlende Spotify-Ziele sind deaktiviert. Ein iOS-UI-Test für leeres Ergebnis und Katalogwiederherstellung ist ergänzt, noch nicht ausgeführt. Künstlerkarten und Wiedergabe sind damit noch nicht vollständig visuell modernisiert.

Aktualisierter Verifikationsstand: iOS-Such-Unit-Test und iOS-UI-Test für leeres Ergebnis und Wiederherstellung des Künstlerkatalogs erfolgreich. Auch die zweite iOS-Katalogvariante hat einen Leerzustand. Lange Künstlernamen sind auf Android nicht mehr auf eine Zeile begrenzt. Android-Instrumentierungstests einschließlich Such-UI-Test kompilieren; tatsächlicher Gerätelauf noch offen. Kein neuer externer Daten-/Modellaufruf und kein Live-Deployment.

## Referenzen

- Apple: https://developer.apple.com/documentation/TechnologyOverviews/adopting-liquid-glass
- Android: https://developer.android.com/develop/ui/compose/accessibility/api-defaults

Native Materialien gezielt für Navigation verwenden; Lesbarkeit und Plattform-Einstellungen haben Vorrang vor dekorativen Effekten. Androids dokumentierte Mindestberührungsfläche beträgt 48 dp.
# Ergänzung: Designreferenz und technische Zielsetzung

Die iOS-Startseite priorisiert jetzt den Mediencluster vor Produktivitätsfunktionen. Die Bereichsauswahl nutzt ein zweispaltiges Kachelraster, bei Accessibility-Schriftgrößen eine Spalte; bestehende Aktionen und Accessibility-IDs bleiben erhalten. Keine neuen Bildassets, SDK-Wechsel oder Veröffentlichung. Auf ausdrücklichen Nutzerwunsch kein Build/Test durchgeführt; visuelle Prüfung und Android-Parität stehen aus. Das ist eine erste Designiteration, kein Nachweis eines fertigen Premium-Designs.

Der Betreiber wünscht zusätzlich technischen Stand mit Zielhorizont 2027. Maßstab sind tatsächlich verfügbare stabile Releases, nicht zukünftige Versionsversprechen. Offene Arbeitspakete: Dependency-/Support-Matrix für SwiftUI, Compose, Kotlin, Firebase und Node; modulare Trennung von UI/Domain/Transport; Performance und Medien-Lifecycle; Security/Auth/App Check; Kostenkontrolle und Zahlungsidempotenz; Accessibility; Build-/Release-Reproduzierbarkeit. Versionswechsel erst nach Prüfung der offiziellen Kompatibilität und Migrationsfolgen. Ohne Builds oder Tests können technische Änderungen nicht als releasebereit bestätigt werden.

## iOS-Shop: eigener Katalog ohne Shopify-Fallback

MerchandiseViewModel beobachtet ausschließlich den vorhandenen MerchandiseService/Firebase-Katalog. Shopify-Sync- und Public-Catalog-Abhängigkeiten samt leerem-Katalog-/Fehler-Fallback sind aus diesem ViewModel entfernt. Ein leerer Katalog bleibt leer, Firebase-Ladefehler werden angezeigt statt durch externe Produkte verdeckt. Die Sortierung bevorzugt nicht mehr Shopify-Quellen; bestehende importierte Dokumente und deren Aktivfilter bleiben erhalten.

Die Admin-Aktualisieren-Aktion startet erneut die Firebase-Beobachtung. Neue DE/EN-Texte benennen dies ausdrücklich; die beiden Status-/Aktualisierungsaktionen stehen untereinander. Der bisherige UI-Parameter `isSyncingCatalog` bildet im ViewModel nun den bestehenden Ladezustand ab, ohne Shopify-Aufruf. Alte Service-Dateien, Konfiguration und sonstige Settings-/Checkout-Verbraucher bleiben separat zu migrieren. Kein vollständiger appweiter Shopify-Ausbau, keine fertige direkte PODpartner-Automatik.

Nur lokale Quelltextänderungen und lesende Inspektion. Auf Nutzerwunsch keine Tests/Builds, keine Cloud-Aufrufe oder Veröffentlichung. Leerer Katalog, Fehler, erneutes Laden und Beobachter-Lifecycle sind vor Freigabe zu prüfen.

## Android-Shop: Firebase-Katalog statt Shopify-Nachladeweg

ShopViewModel lädt jetzt ausschließlich über den bestehenden MerchandiseService aus Firestore. Der öffentliche Shopify-Fallback, manuelle Sync und automatische Sync bei leerem Katalog sind aus diesem ViewModel entfernt. Ein absichtlich leerer Firebase-Katalog wird nicht durch externe Produkte ersetzt. Der Admin-Aktualisieren-Button lädt denselben Firebase-Katalog; Sortierung priorisiert nicht mehr Shopify-Produkte. Variantenauflösung beim Hinzufügen zum Warenkorb hängt nun von vorhandenen Varianten ab, nicht von einer Shopify-Produkt-ID.

Bestehende importierte Produktdaten, Shopify-Metadaten, deren Aktivfilter und andere Legacy-Dienste/Einstellungen bleiben erhalten, bis ihre übrigen Verbraucher gezielt migriert sind. Dies ist keine appweite Shopify-Entfernung. iOS, Checkout und Backend müssen separat auf verbleibende Abhängigkeiten geprüft werden; direkte PODpartner-Automatik ist weiterhin offen.

Die Android-Shopstatus-Aktion erhält eine DE/EN-Bestätigung mit Hinweis, dass Öffnen keine Zahlungs-/Versandprüfung ersetzt und Pausieren keine Bestellung storniert. Statusänderungen während des Dialogs schließen diesen; dies ersetzt keine serverseitige Konfliktprüfung. Die Admin-Aktionen stehen mit mindestens 48 dp Höhe untereinander. Android besitzt hier noch keinen Produkt-/Kategorieeditor wie iOS; entsprechende Such-/Löschparität bleibt offen.

Nur Quelltextbearbeitung und lesende Inspektion. Auf Nutzerwunsch keine Tests, Builds oder Provideraufrufe. Keine Katalogdaten gelöscht, kein Deployment, keine reale Statusänderung, Bestellung oder Zahlung.

## iOS-Adminpflege: Suche und Löschbestätigung

Die Katalogverwaltung filtert Pieces lokal nach Name/Kategorie/SKU, Kategorien nach Name/Slug/Untertitel und Finanzzeilen nach Bestell-ID. Beim Bereichswechsel wird die Suche geleert; leere Suchergebnisse erhalten Hinweise. Die Finanz-Gesamtübersicht bleibt ungefiltert und ist entsprechend beschriftet.

Wischen zum Löschen merkt jetzt die Einträge aus der gefilterten Liste vor und fragt mit deren Namen nach einer Bestätigung. Erst die bestätigte Aktion ruft die bestehenden Löschmethoden auf. Mehrfachlöschungen bleiben sequenziell und können bei einem Fehler teilweise erfolgt sein; kein atomarer Batch, kein Undo und keine neue Bereinigung privater Kostendokumente. Bestehende Berechtigungen, Bestell- und Zahlungslogik bleiben unverändert. Android-Parität dieser Adminänderung steht aus.

Nur lokale Quelltextbearbeitung, auf Nutzerwunsch keine Tests oder Builds. Keine Katalogdaten gelöscht, kein Deployment. Such-/Löschablauf und Dialogverhalten sind vor Freigabe praktisch zu prüfen.

## Produktdetailseite: Variantenpreis-Anzeige angeglichen

Die Detailansicht nutzt auf beiden Plattformen den bestehenden Variantenresolver für die gewählte Größe/Farbe und zeigt nun Variantenpreis/-währung statt stets Basispreis an. Ohne Varianten bleibt der Produktpreis erhalten. iOS-Hero, Auswahlfooter und Review nutzen dieselbe gewählte Preisdarstellung. Androids Hero aktualisiert sich mit der Auswahl. Negative/nicht-endliche Preise und abweichende Variantenwährung gegenüber Produktwährung sperren die Kauf-/Warenkorbaktionen auf der Detailseite; Android sperrt zusätzlich fehlende/eindeutig nicht auflösbare Varianten.

Wichtig: Die bestehende Warenkorbstruktur führt Produktwährung, auch wenn ein Variantenpreis übernommen wird. Deshalb werden abweichende Variantenwährungen auf der Detailseite derzeit nicht automatisch konvertiert oder gemischt akzeptiert. Dies ist eine lokale Darstellungs-/Auswahlsperre, keine serverseitige Sicherheitsgarantie und kein vollständiger Gebühren-/Steuer-/Bestandsabgleich. Bestehende Warenkörbe und andere Warenkorb-Einstiege wurden nicht verändert. Ein endgültiger, bestätigter Betrag kommt weiterhin erst aus dem serverseitig validierten Checkout.

Auf Nutzerwunsch keine Tests/Builds/Provideraufrufe. Variantenwechsel, fehlende/mehrdeutige Varianten, Währungsunterschiede, Warenkorb und Serverquote müssen vor Freigabe zusammen geprüft werden. Kein Deployment, keine reale Bestellung oder Zahlung. Die Basispreis-Lücke aus der vorherigen Etappe ist damit im Quelltext bearbeitet, noch nicht verifiziert.

## Produktdetailseite: Kaufhierarchie und Darstellung

Zusätzliche Kaufhinweise sind auf beiden Plattformen aufklappbar, damit Variantenauswahl weniger weit nach unten rückt. iOS entfernt die doppelte Produkt-Katalogkarte innerhalb der Detailseite (Hero, Story und Bildgalerie bleiben). Die iOS-Footer-Zusammenfassung stapelt Auswahl/Betrag bei Accessibility-Schrift; Android-Schließen-/Warenkorbaktionen stehen vollbreit untereinander. iOS-CTA DE/EN benennt den tatsächlich folgenden Auswahl-Review; Android benennt die vorhandene Warenkorb-Aktion statt „Secure now“.

Preisdarstellung in Hero, iOS-Auswahlfooter und Review verwendet nun Produktwährung statt festem EUR; Androids Hero ebenfalls. Nur Formatierung geändert, nicht Produktpreis-/Mengenberechnung oder Checkout. **Offen:** Die Detailansicht verwendet weiterhin den bisherigen Basispreis des Produkts; unterschiedliche Variantenpreise und -währungen sind vor Freigabe mit Warenkorb/Serverquote abzugleichen. Das ist keine Garantie eines finalen Checkoutbetrags, keiner vollständigen Steuer-/Gebührenrechnung oder bestellfertigen Shop-Automatik.

Auf Nutzerwunsch keine Tests/Builds/Vorschau. Review-/Warenkorb-Routing, große Schrift, Währungsdarstellung, Varianten und Bestandsprüfung müssen später verifiziert werden. Keine Veröffentlichung oder produktive Checkout-Aktion.

## Shop-Kategorieauswahl: Designfortsetzung

Kategorie-/Collection-Auswahlkacheln auf beiden Plattformen erhalten Mindesthöhen statt fester Höhen; längere Titel und Untertitel können zweizeilig, bei Accessibility-Schrift vollständig wachsen. iOS entfernt die automatische Schriftverkleinerung und stapelt die Meta-Pills bei großer Schrift. Die aktive Auswahl wird für Screenreader als ausgewählt markiert; neue `shop.category.select.<id>`-IDs unterstützen spätere QA. Auswahl-Callbacks, Gruppierung, Produktanzahlen und Datenquellen bleiben unverändert.

Der tatsächlich verwendete `ShopWelcomeQuickEntryCard` nutzt auf beiden Plattformen jetzt diese Auswahlkacheln statt der bisherigen generischen Aktionsbuttons. Titel, Beschreibung und Produktanzahl sind dadurch direkt sichtbar; die Auswahl öffnet weiterhin dieselbe Collection-Seite. Androids lokale Scale-/Alpha-Abstufungen für einzelne Category-Buttons entfallen. Der Einstieg für den kompletten Katalog bleibt bestehen. Die unten beschriebenen Sidebar-/Carousel-Helfer sind teilweise vorbereitete/derzeit ungenutzte Komponenten; ihre Änderung allein wäre kein Nachweis einer sichtbaren Änderung im aktiven Shop.

Bei Accessibility-Schrift zeigt iOS die aktuelle Kategorieübersicht ohne fest 224 pt hohes Seitenkarussell. Normale Schrift behält den bestehenden Pager. Androids Übersichtskarte hat nun eine Mindesthöhe, ihr übergeordnetes Karussell bleibt noch fest dimensioniert und benötigt einen eigenen adaptiven Folgeschritt. Detailmetriken der Kategorieübersicht und echte große Schrift müssen auf beiden Plattformen geprüft werden. Auf Nutzerwunsch keine Tests/Builds/Vorschau; keine Veröffentlichung oder Backendänderung.

## Shop-Produktkarten: Designfortsetzung

Produktkarten auf iOS und Android verwenden Fit statt Crop für vorhandene Produktbilder; der dunkle Bildverlauf ist abgeschwächt. Preisangaben nutzen lokale Währungs-/Zahlenformatierung statt US-Dezimalstrings. Dies verändert nur die Darstellung, nicht gespeicherte Preise, Centbeträge, Steuern oder Zahlungsberechnung. Android besitzt für unbekannte Währungscodes eine Darstellung mit Währungstext und lokal formatiertem Betrag.

Bei großer Schrift stapeln beide Plattformen Bild und Metadaten; Android ebenfalls bei weniger als 300 dp verfügbarer Breite. Titel und Beschreibungen dürfen bei großer Schrift wachsen; Bildflächen dann 180 × 200 pt/dp. iOS-Vollbildaktion besitzt mindestens 44 pt Touch-Fläche. Bestehende Produkt-/Bildrouting-IDs, Warenkorblogik und Bestandsprüfung bleiben unverändert.

Auf Nutzerwunsch keine Tests/Builds/Vorschau. Währungsdarstellung, Bild-Pager, Vollbild-/Details-Tap-Konflikte, Dynamic Type und echte Produktbilder müssen später geprüft werden. Kategorieauswahl, Detailseite und Admin-Design bleiben offen. Keine Veröffentlichung, keine Checkout-/Produktionsaktion.

## KI-Chat: Lesefläche und Nachrichtendarstellung

Antworten auf iOS und Android nutzen jetzt mehr verfügbare Breite mit einem maximalen Textbereich von 680 pt/dp; Nutzernachrichten bleiben separat ausgerichtet und ruhiger hinterlegt. iOS entfernt den dekorativen Antwort-Kartenrahmen/Verlauf und nutzt Markenschrift; Android verwendet größere Body-Typografie. Textauswahl ist auf beiden Plattformen aktiv. iOS-Kopieren/Teilen erscheint wie auf Android erst nach beendetem Streaming; bei Accessibility-Schrift werden diese iOS-Aktionen gestapelt. Generierte Bildvorschauen verwenden Fit statt Crop, ohne den Bildinhalt zu beschneiden. iOS-Folgeeingabe nutzt Marken-Typografie und gemeinsame Radien.

Keine Änderung an aktivem KI-Service, Prompt-/Kontextlogik, Versand, Provider-Abbruch oder Budgetaktivierung. Das 15-EUR-Limit schützt den direkten Chat weiterhin nicht. Auf Nutzerwunsch keine Tests/Builds/Vorschau; Textauswahl gegen Keyboard-Dismiss-Gesten, Streaming-/Share-Regression, große Schrift und Bildlayout bleiben zu prüfen. Kein Deployment oder KI-Modellaufruf durch diese Quelltextarbeit.

## Profilübersicht: Informationshierarchie

iOS und Android zeigen Profilkopf und Profilaktionen zuerst. Der Editor steht bei aktiviertem Bearbeitungsmodus direkt unter den Aktionen, statt erst hinter Galerie und Support. Anschließend folgen Uploadstatus und Galerie. Persönliche Kennzahlen und Verlauf sind unter „Aktivität“ aufklappbar; die Inhalte wurden nicht gelöscht. iOS nutzt einen nativen DisclosureGroup, Android einen expliziten Show-/Hide-Schalter mit erhaltenem Zustand. DE/EN-Texte und `profile.activity.expand`-ID ergänzt. Die iOS-Galerieüberschrift verwendet die Marken-Typografie.

Keine Änderungen an Speichern, Uploads, Berechtigungen oder Backend. Auf Nutzerwunsch keine Tests/Builds/Vorschau: Quelltext noch ungeprüft. Insbesondere Editor-Fokus/Tastatur, Aktivitäts-Aufklappen, Galeriezugriff und vorhandene Profil-UI-Tests müssen später regressionsgeprüft werden. Kein Deployment oder produktiver Schreibaufruf.

## Galerie-Raster: Designfortsetzung

Galeriekarten auf iOS und Android zeigen Bilder jetzt ohne dunklen Textverlauf; Titel und Beschreibung stehen darunter auf einer ruhigen Surface. Normale Kacheln verwenden quadratische Bildausschnitte, Accessibility-Kacheln behalten die bestehende 200-pt/dp-Bildhöhe und einspaltige Galerie. Texte können bei großer Schrift vollständig wachsen, sonst maximal zwei Zeilen. Fehlende Bilder erhalten neutrale Symbole. Löschaktionen sind mindestens 44 pt / 48 dp groß, behalten ihre Bestätigungs-Callbacks und iOS-IDs; Android erhält zusätzlich IDs für Bild-/Löschaktionen. Kein Backend-/Upload-/Berechtigungswechsel.

Auf Nutzerwunsch weiterhin keine Tests, Builds oder Vorschau. Noch offen: reale Grid-Geometrie und Bildladefehler, Light/Dark, große Schrift und Lösch-/Viewer-Regression auf Geräten. Keine Veröffentlichung oder produktiven Schreibaufrufe. Profilübersicht, Zoom und Wischwechsel bleiben eigene Arbeitspakete.

## Galerie-Bildbetrachter: erste Designfortsetzung

Der iOS-Bildbetrachter reserviert die Kopfzeile jetzt per Safe-Area-Inset statt durch eine feste obere Bildpadding-Schätzung. Android nutzt Kopfzeile und verbleibenden Bildbereich in einem vertikalen Layout mit Safe-Drawing-Abständen. Titel/Beschreibung liegen nicht mehr über dem Bild; maximal zwei Zeilen bleiben bewusst erhalten. iOS verwendet Marken-Typografie, die Schließen-Fläche beträgt 44 pt; Android 48 dp. Bestehende Fehler-/Retry-Zustände, Schließen-IDs und Löschbestätigung bleiben erhalten. Accessibility-Galeriekarten auf iOS nutzen ebenfalls die Markenschrift.

Weiterhin keine Tests/Builds/Vorschau auf Nutzerwunsch, keine Veröffentlichung oder produktiven Schreibaktionen. Zoom, Wischwechsel, vollständige Profil-/Grid-Überarbeitung sowie Gerätematrix bleiben offen. Kein Nachweis einer bereits vollständigen Apple-Photos-artigen Galerie.

## Video-Bibliothek: erste Designfortsetzung

Die Video-Listen auf iOS erhalten Markenschrift für Titel und Metadaten, zentralen Abstand und mehr Textkontrast. Bei Accessibility-Schrift werden Thumbnail/Metadaten sowie die primären Admin-Auswahl-/Wiedergabeaktionen vertikal angeordnet; Titel, Metadaten und Routing-Hinweise dürfen wachsen. Android-Titel und Bibliotheksmetadaten sind bei FontScale ab 1,5 nicht mehr auf wenige Zeilen begrenzt; Metadaten nutzen die semantische Surface-Variant-Farbe. Keine Änderungen an Playback-Routing, Admin-Schreibaktionen oder Video-Inhalten.

Auf Nutzerwunsch keine Builds, Tests oder Vorschau gestartet. Noch offen: Android-Layout-Parität bei großen Schriften, vollständige Admin-/Featured-Karten, Player-Feinschliff und Geräte-/Light-Dark-/Screenreader-Prüfung. Diese Etappe ist kein vollständiger Video-Redesign-Abschluss. Keine Veröffentlichung.

Android-Fortsetzung: Die Bibliothekskarten stapeln bei FontScale ab 1,5 Thumbnail und Metadaten; „Home-Video“/„Bearbeiten“ stehen dann vertikal mit mindestens 48 dp Aktionshöhe. Dateinamen, Notizen und Routing-Hinweise der sekundären Karten können wachsen und nutzen semantische Textfarben. Auf iOS sind nun auch sekundäre Dateinamen/Notizen an große Schrift und die Marken-Typografie angepasst. Callback-Verhalten, Inhalt und Admin-Berechtigungen wurden nicht geändert. Weiterhin keine Builds/Tests; Featured-Karten, komplette Playerdarstellung und reale Layoutprüfung bleiben offen.

## Musik-Discovery und Mini-Player: Quelltextiteration

14. Oktober 2026. iOS-Künstlerkarten sind als `MusicArtistDiscoveryCard` modularisiert: vorhandenes Profilbild (alternativ gespeichertes Hero-Bild), echter Tagline-Text, Marken-Typografie und klare Künstlerseiten-/Spotify-Aktionen. `MusicArtworkThumbnail` zeigt bei fehlendem oder nicht geladenem Bild einen neutralen Platzhalter, keine erfundenen Assets. Große Accessibility-Schrift stapelt die Aktionen; Namen dürfen umbrechen. Die Karte selbst ist kein zusätzlicher unsichtbarer Button. Die vorhandene Suchlogik und Routing-IDs bleiben bestehen, externe Spotify-Aktion erhält zusätzlich eine eigene ID. Sektionsabstände sind großzügiger, Künstler werden in einem LazyVStack aufgebaut und lokale Feder-/Sweep-Effekte sind für die neuen Karten durch zentrale Reveal-Bewegung ersetzt.

Der iOS-Mini-Player zeigt Cover, Track, Künstler und tatsächlichen Playing-/Waiting-/Failed-Status. Bei großer Schrift stehen Metadaten und Controls untereinander. Bedienelemente sind mindestens 44 pt groß und DE/EN lokalisiert. Die bestehende `playPreview`-Methode stoppt einen laufenden Preview-Request, statt wirklich zu pausieren; die UI bezeichnet sie deshalb als Stop, bei Fehler als Retry. Keine Änderung der Playback-Engine, keine neue Laufzeit-/Fortschrittssimulation oder Spotify-Vollwiedergabe. Der Equalizer berücksichtigt Reduce Motion und reale Aktivität. Eine zusätzliche Schließen-Aktion erscheint nur im Fehlerzustand, statt bei normaler Wiedergabe zwei identische Stop-Aktionen zu zeigen.

iOS-Trackzeilen verwenden denselben Artwork-Baustein und markieren nicht mehr bloß den zuletzt ausgewählten Track als angeblich aktiv. Stop-/Retry-/Play-Symbol und Screenreader-Hinweis richten sich nach tatsächlichem Preview-Request und Fehlerstatus; Tracks ohne Preview-URL sind deaktiviert. Tracktitel dürfen bei großer Schrift umbrechen. Playback-Engine bleibt unverändert.

Android nutzt ebenfalls vorhandene gespeicherte Künstlerbilder, einen einheitlichen Markenakzent und neutrale Platzhalter. Die primäre Künstlerseiten-Aktion und sekundäre Spotify-Aktion werden bei FontScale ab 1,5 oder verfügbarem Platz unter 300 dp gestapelt. Bestehende Tags/Routing bleiben erhalten, Spotify erhält eine eigene Aktions-ID. Der Preview-Player zeigt echtes Artwork, Track, optionalen Künstler und tatsächlichen Playing-/Waiting-/Failed-Status; Spotify/Stop sind verfügbar, Retry nur bei Fehler. Kein falsches Pause-Versprechen. Controls mindestens 48 dp. Die gemessene Playerhöhe reserviert Scroll-Abstand und Toast-Freiraum, statt große Schrift mit festem Overlay-Abstand abzudecken. Nur Darstellung und Abstände wurden verändert, nicht Engine/Backend. Geräte- und Compile-Verifikation steht aus.

Auf Nutzerwunsch keine Tests, Builds oder Simulatorstarts dieser Etappe. Die neuen Quellen sind noch nicht als funktionsfähig oder visuell abgeschlossen bestätigt. Reale Provider-/Bildladefehler, kleine Geräte, große Schrift, Dark/Light und Screenreader müssen später geprüft werden. Kein Deployment und keine produktiven Schreib-/KI-Aufrufe.

## Fortsetzung: Startseiten-Parität und technischer Unterbau

14. Oktober 2026, weiterhin ohne Builds/Tests auf Nutzerwunsch. Android zeigt jetzt ebenfalls das Medienmodul vor Artist-Links/Produktivität; die Sprungaktion zum Medienmodul bleibt bei LazyColumn-Index 1. Die Utility-Leiste wurde durch ein sichtbares Zwei-Spalten-Raster ersetzt, ab FontScale 1,5 einspaltig. Die Aktionen/Test-Tags bleiben bestehen. Native Touch-Flächen mindestens 64 pt/dp hoch; Kacheltexte dürfen wachsen. iOS nutzt den gemeinsamen `SkydownDestinationCard` mit Marken-Typografie und zentralen Maßen. Auf beiden Plattformen unterdrückt Reduce Motion die Skalierung der neuen Kacheln. Interne Ziele zeigen einen Chevron, keinen externen Linkpfeil. DE/EN-Bereichsüberschrift: „Entdecken“/„Explore“; weitere Sprachen behalten ihre bisherigen Übersetzungen und brauchen später Copy-Abgleich.

Das ist Quelltext-Parität, keine visuell bestätigte Gleichheit oder weltweite Designabnahme. Screenshots, echte Geräte, TV-/Tablet-/Desktop-Layout und vollständige Accessibility stehen aus. Haupt-Tab-Navigation wurde in dieser Etappe nicht umgebaut. Technische Änderungen und geplante Migrationen sind in [modernization-foundation-2027.md](modernization-foundation-2027.md) dokumentiert. Kein Deployment, keine Modellaufrufe oder produktiven Datenänderungen.

