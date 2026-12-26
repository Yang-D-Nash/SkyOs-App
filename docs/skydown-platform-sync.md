# SKYDOWN · Website und native App

Für Angebot, Kalkulationsgrenzen und Qualitätsabnahme gilt der
[SKYDOWN-Angebotsbetrieb und Produktionsstandard](skydown-angebotsbetrieb.md).

Ausgangspunkt: [Website-Übergabe](website-app-abgleich.md). App-Store, App-Quellcode und Live-Konfiguration sind getrennte Nachweise. Der [deutsche App Store](https://apps.apple.com/de/app/skydown/id6761268946) zeigte beim Direktabruf „Skydown“, Version 1.1.1; die ältere Lookup-API meldete abweichend 1.1.0. `VERSION`, Xcode und Gradle bleiben bei der lokalen Basis 1.1.0 bzw. Build 10062. Der dokumentierte iOS-Build 10063 ist ein separates Artefakt. Vor der nächsten Einreichung die größte Buildnummer je Store prüfen und bewusst hochsetzen.

| Bereich | Redaktionelle Quelle | Einstieg in der App |
| --- | --- | --- |
| Filme, Yang Movies, Backstage und Grading | Website: vier Filmseiten, `/#einblicke`, `/#color`, `/standard` | „Filmproduktion“ auf Home; Filmstreifen mit Projektfoto, Titel und direktem Film-/Credits-Link. Grading bleibt ein Web-Feature. |
| Yang D. Nash, Qualifikationen und Socials | Website: `/profil`, `/links`; dort auch Yang Movies, ZweiZwei und BLANK | „Apps & AI“ auf Home: Profil, Qualifikationen und offizielle Kanäle. Keine Vermutung zu Identitäten oder Künstlerzuordnungen. |
| ZweiZwei, Artists, Songs und Videokatalog | Live-Künstler- und Videoquellen `artistPages`, `videographyHub`; Website kuratiert eigene Ausschnitte | Bestehende native Artist- und Medienwege unverändert. Website-Highlights sind bewusst keine zweite Katalogdatenbank. |
| Merch und Kollektionen | `merchandise` und `merchCategories` für Katalog, Varianten und Preise; Website für redaktionelle Präsentation | Bestehender nativer Shop bleibt zuständig; keine Übernahme von Websitepreisen oder Kaufstatus. |
| Godai und App-Entwicklung | Website `/standard#app` für Erläuterungen; authentifizierte native Funktionen für KI | Verlinkte technische Erläuterung, keine Änderungen an Prompts, Kontingenten oder personenbezogenen Daten. |
| Leistungen und Anfragen | Serverkatalog bestimmt gespeicherte Paketdaten; App-Kopien und Website-Projektion werden statisch abgeglichen | 15 Pakete; vorhandene IDs, unverbindlicher Anfrageweg und Preise unverändert. |
| Datenschutz, Impressum und Support | `appConfig/legalContent` für native Texte, Website für öffentliche Fassungen | Native Texte und Kontaktpfade bleiben nutzbar; ergänzende offizielle Weblinks. Kein Ersatz der In-App-Einwilligung. |

Der native Filmstreifen hält nur die aktive Auswahl lokal, lädt keine Videos vor und beansprucht keine neuen Firestore-Listener. Gleiches Fotomaterial auf beiden Plattformen, für App-Auslieferung verkleinert. Die originale SKYDOWN Brush aus dem Website-Assetbestand bleibt auf kurze Brand- und Projekttitel beschränkt. Technische und lokalisierte Texte nutzen weiter die vorhandene native Schrift. Android und iOS verwenden native Auswahl, Haptik und einen kurzen, abschaltbaren Bildwechsel; große Schrift stellt Titel und Aktion vor das Foto. Die zusätzlichen Linktexte sind in den zehn vorhandenen Sprachdateien hinterlegt.

Der [redaktionelle Vertrag](../shared/contracts/skydown-editorial.json) legt Reihenfolge, Routen und Asset-IDs fest. `node scripts/check_skydown_platform_sync.mjs` vergleicht beide typisierten nativen Kopien, die Website-Ziele, Schrift und Bilder byteweise sowie die Markennamen und neuen Linktexte. Die App greift zur Laufzeit nicht auf den Website-Quellcode zu.

## Verbleibende Unterschiede und Freigabe

- **Inbound:** Beide nativen Parser akzeptieren den bisherigen Hosting-Host und `www.skydown.de` nur für kanonische HTTPS-Paketpfade. Android deklariert für die Hauptdomain einen separaten verifizierbaren Filter, begrenzt auf `/paket/`. Das öffentliche Android-Statement nennt `com.nash.skyos` und den dokumentierten Play-Fingerabdruck; die OS-Verifizierung eines signierten Builds bleibt offen. Auf iOS bleibt das Entitlement bewusst aus: Die Live-AASA ist aktuell nicht auf den Paketpfad begrenzt. Das Web bleibt der Rückweg; keine breite Übernahme der öffentlichen Website in die App.
- **UX:** Die App übernimmt Bildführung und Auswahlmuster nativ. Website-Look-Lab, Showreel und redaktionelle Langseiten bleiben Web-Erlebnisse. Keine vollständige Neuinszenierung aller Fach- und Owner-Screens in diesem Abgleich.
- **Daten:** Keine Live-Lesung von Konten, Katalogvollständigkeit oder produktiven Rollen. Für Video- und Artist-Katalog keine zweite redaktionelle Autorität anlegen. Beim Aktualisieren von Filmstreifen und Vorschaubildern beide Plattformkopien gemeinsam prüfen.
- **Release:** Storetexte bleiben Entwürfe. Screenshots, funktionale Geräteabnahme, Deep Links und Konsolenfreigaben gehören zum nächsten signierten Kandidaten. Kein Deployment, keine Datenmigration oder Storeaktion.

## Lokaler Prüfnachweis

- iOS: unsignierter Debug-Simulator-Build erfolgreich. Die Originalschrift liegt im gebauten App-Bundle. Xcode meldete für das generische Simulatorziel keine konkrete OS-Version; es wurde kein Simulator gestartet.
- Android: `:androidApp:compileDebugKotlin --offline` erfolgreich, inklusive Ressourcenverarbeitung. Kein APK-/AAB-Releasebuild und keine Installation.
- Statisch: Marken-/Medienvertrag, Website-Referenzen, Paketkopien und 15 Paketlinks, Shop-Grenzen, plist/Sprachdateien, Backend-Syntax und Diff-Whitespace geprüft. Der Store-Entwurf besteht die Textfeldprüfung, die Nachweise für den nächsten Releasekandidaten fehlen weiterhin.
- Keine funktionalen Suites, keine produktiven Firebase-Änderungen. Arbeiten lokal auf `main`, ohne Commit oder Push.

## Detailrunde: Auswahl und Rückweg

Der Filmstreifen speichert jetzt die Projekt-ID statt des Listenindex. iOS hält sie am Kapitel über szenengebundenen Zustand, Android über den wiederherstellbaren Zustand des Kapitelcontainers. Wird der Filmstreifen wieder eingeblendet, wird die aktive Auswahl sichtbar positioniert. Ist das gespeicherte Projekt aus der kuratierten Liste entfernt, erscheint das erste verfügbare Projekt. Bild, Titel und Ziel werden aus demselben Eintrag gerendert. Das Häkchen zeigt die Auswahl unabhängig von Farbe; die Webaktion ist auch ohne Foto und ohne Kenntnis der Pfeil-Symbole lesbar.

Der nächste Gerätecheck geht die Strecke einmal mit einem anderen Projekt als dem ersten durch: Film wählen → anderes Kapitel öffnen → Filmkapitel erneut öffnen → Website öffnen → zurück. Außerdem größte Schrift, Screenreader, reduzierte Bewegung und schnelle Filmwahl prüfen. Browser-Rückkehr und Fokus sind noch nicht auf Geräten abgenommen.

Für die weiteren Runden gilt derselbe Maßstab: **Einstieg, eindeutige Aktion, verständlicher Zustand, verlässlicher Rückweg.** Als Nächstes Musik/Artist/Video (Track, Credits und exakte Auswahl erhalten), dann Leistungen und Merch (Paket/Variante und Preis verständlich halten), danach Godai und Chat (Entwurf, Laden, Fehler und Wiederholung) sowie Einstellungen und Ownerflows (Änderungen bestätigen und private Daten abgrenzen). Pro Runde beide Plattformen und die betroffenen Website-Verweise getrennt belegen.

## Detailrunde: Musik → Artist → Video → zurück

- Ein Künstlerprofil ist ein temporäres Ziel und keine neue Musikauswahl. iOS bindet es nach Möglichkeit an die konkrete Seiten-ID; Android bewahrt den bisherigen Artist im Musikbereich. Suchtext und Suchseite bleiben beim Besuch erhalten. Änderungen am Artist-Katalog klemmen die sichtbare Seite auf den gültigen Bereich, setzen die Suche aber nicht ungefragt zurück.
- Die Artist-Videofilter und der gewählte Clip bleiben beim Wechsel in den Player erhalten. Android prüft zusätzlich bei geladenen Änderungen den ursprünglichen Track und den exakten Clip, bevor eine alte Verknüpfung weiter angezeigt wird. Eine entfernte Quelle zeigt einen Hinweis statt auf einen anderen Track oder Clip auszuweichen.
- Eine pausierte Songvorschau bleibt in ihrer bestehenden Sitzung; Rückkehr startet sie nicht selbst. Der iOS-Player sichert die Position über Schließen/Zurück beziehungsweise Screenreader-Escape statt über unkontrolliertes Wegwischen. Android verwendet dieselbe bereits vorhandene Sicherung für die sichtbare Aktion und den System-Zurückweg. Bei Timeout bleibt die letzte verlässliche Position der Sitzung, nicht zwingend das letzte angezeigte Bild.
- Geräteabnahme offen: Suche auf späterer Seite, anderen Artist besuchen, dort Videos filtern, einen Clip öffnen, zur selben Auswahl zurück, denselben Clip erneut öffnen, zur pausierten Songvorschau zurück. Langsamen Player, entfernte Verknüpfung, Screenreader und Kontowechsel separat prüfen. Keine echten Streams oder Installationen für diesen lokalen Durchgang.
- Lokal grün: iOS-Simulator-Debug-Build, Android-Debug-Kompilierung offline sowie statische Musik-/Artist-/Video- und Übergabe-Guards. Der übergreifende Zeilencheck meldet weiterhin den bereits im Basiscommit vorhandenen KI-Screen über seinem Limit; keine Änderung an diesem Screen in der Medienrunde.

## Detailrunde: Leistungen und Merch

- **Leistungen:** Zurück zur Übersicht behält Angaben und Vorgangs-ID für dasselbe Paket. Beim Paketwechsel mit Angaben oder unbestätigtem Sendeversuch wird vor dem Verwerfen nachgefragt. Zurück aus „Angaben prüfen“ lässt die Eingaben bestehen. Die 15 Preise und Leistungsdaten sind unverändert; Anfragepakete ohne Betrag zeigen weder Nullpreis noch „ab“ oder eine Steuerangabe.
- **Merch:** Einzelpreis × Menge ist eine **Zwischensumme**; Versand wird separat im Checkout angezeigt. Nach bestätigter Warenkorbaufnahme öffnet die App den Warenkorb erst nach dem Schließen des Produktdetails und nur für dieselbe Sitzung. Zurück im Shop führt „Zurück zu deinem Piece“ zur letzten Farbe, Größe und Menge, soweit die Optionen noch existieren. Es wird kein Preis, Rabatt oder Kaufstatus als Teil dieses Rückwegs gespeichert. Ist die Farbe nicht mehr im Katalog, wird keine neue Variante stillschweigend gewählt. Warenkorb- und Servervalidierung bleiben unverändert.
- **Abnahme:** Preis auf Anfrage, Netto und Brutto, Zurück aus der Vorschau, Paketwechsel mit Entwurf, unterbrochener Sendeversuch, großer Text und System-Zurück auf Geräten prüfen. Im Shop nach Warenkorb-Rückkehr dasselbe Piece öffnen, eine entfernte Farbe simulieren und prüfen, dass nichts automatisch erneut hinzugefügt wird. Keine Käufe, Anfragen, Installationen oder Liveänderungen für diesen Durchgang.

## Detailrunde: Godai und Nutzerchat

- **Godai:** Entwürfe bleiben im laufenden App-Prozess dem jeweiligen Gespräch zugeordnet. Beim Stopp kommt der gesendete Text wieder ins Eingabefeld, sofern dort kein neuerer Text steht. Fehler und gestoppte Teilantworten bleiben als vorläufige UI-Zeilen sichtbar, landen aber nicht als abgeschlossene Nachrichten im synchronisierten Verlauf. Eine Wiederholung desselben Textes und Modus im offenen Gespräch ersetzt diese beiden Zeilen. Eine bewusste Wiederholung ist ein neuer Modellaufruf und kann Kontingent verbrauchen; kein serverseitiges Exactly-once-Versprechen.
- **Nutzerchat:** Eine offene Nachricht je Gespräch behält ihre eigene ID, auch beim Wechsel zwischen Chats. Erneut senden verwendet diese ID; der Server prüft im bestehenden atomaren Versandpfad, ob sie schon bestätigt wurde. Nicht gecachte Live-Nachrichten und explizite Serverabfragen können die offene Zustellung in der App bestätigen. Ein zwischenzeitlich geänderter Entwurf wird nicht mitgelöscht. Das ist keine Lese- oder Empfangsbestätigung des Empfängers. Bei Kontowechsel wird der RAM-Zustand gelöscht; nach Prozessende ist kein dauerhafter Outbox-Wiederanlauf implementiert.
- **Wartezeit:** Beim Senden entfällt ein doppelter lokaler Sitzungs-Lookup. Sofortige Rückmeldung und Streaming bleiben aktiv. Kommt beim Text nach 8 Sekunden noch kein erstes Fragment (beim Bild nach 15 Sekunden kein Ergebnis), erscheint ein kurzer Hinweis mit dem bestehenden Stoppweg; kein automatischer Neuversand. Das ändert keine Modellgeschwindigkeit. Die [Godai-Timing-Diagnose](release/godai-parity-acceptance.md) trennt Eingabefeedback, erstes Textfragment und Serverphasen für eine spätere Messung.
- **Offene Abnahme:** Zwei Chats mit unbestätigten Nachrichten, Live-Bestätigung vor Callable-Antwort, Doppeltippen, anderer Entwurf während des Sendens und Kontowechsel. Für Godai Stoppen, Wechsel zwischen Entwürfen, Wiederholen eines unterbrochenen Streams und erster Text auf beiden Plattformen. Keine Live-Nachrichten und Modellaufrufe in dieser Runde.
- **Lokal geprüft:** Unsignierter iOS-Simulator-Debug-Build, Android-Debug-Kompilierung offline, statische Chat-/KI-Grenzen, Retry-Vertrag, Lottie, Zustandsquellen und Diff-Whitespace. Keine Geräte-, Provider- oder Ladezeitabnahme.

## Android an iOS angleichen: Leistungspakete

Die native Paketanfrage nutzt denselben [Sprachvertrag](../shared/contracts/production-package-copy.json)
in DE, EN, ES, FR, IT, JA, NL, PL, PT und TR. Er umfasst Einstieg, Katalog, Bedingungen,
Felder, Prüfung, Abbruch, Versandzustände und Speicherbestätigung. Preise und Steuerbasis
werden weiterhin aus den unveränderten Paketdaten gelesen, nicht aus der Übersetzung.
Die jeweils eingestellte Appsprache bestimmt die Anzeige; es wurde kein globaler Sprachwahldialog eingeführt.
Die [Sprachenprüfung](localization-audit.md) unterscheidet diesen Ablauf von der übrigen App und der Website.

- Der Android-Paketdialog hat wie iOS eine feste Navigation: Schließen in der Übersicht und nach der Bestätigung, „Pakete“ im Formular und „Angaben ändern“ in der Prüfung. System-Zurück und Schließen behalten den bestehenden Schutz vor versehentlich verworfenen Entwürfen und unbestätigten Sendeversuchen.
- Beim Zurückgehen positioniert Android die Übersicht wieder beim konkreten Paket. Das gilt auch, wenn der Einstieg über einen Paketlink erfolgte und die Übersicht vorher nicht angezeigt wurde. Der Entwurf bleibt an dieselbe Paket-ID gebunden. Der Schritt „Angaben prüfen“ beginnt direkt an der Zusammenfassung.
- Der Einstieg verwendet den vorhandenen filmischen Schriftstil. Paketkarten übernehmen die ruhige iOS-Lesefläche, ein umbrechbares Preislabel und einen eindeutigen Paketnamen für TalkBack bei „Anfragen“. Preise, Paket-IDs, Servervalidierung und Anfrageversand wurden nicht geändert.
- **Geprüft:** Android `:androidApp:compileDebugKotlin --offline` mit dem separaten Gradle-Cache auf Yotta erfolgreich. Statische Design-, Medien-, Chat-, Paket-, Shop- und Website-Guards grün. Compilerhinweise betreffen unveränderte Dateien. Kein neuer iOS-Build nötig, da kein iOS-Code geändert wurde; keine Funktionstests.
- **Noch offen:** Visuelle und funktionale Abnahme der neuen Darstellung auf echten Geräten, einschließlich großer Schrift, TalkBack, System-Zurück und Direktlink mit installiertem Release. Das ist keine 1:1-Freigabe der gesamten App. Im Store sichtbare Builds sind nicht mit dem Quellcode auf `main` gleichzusetzen.

## Android an iOS angleichen: Bestellungen aus dem Benachrichtigungsverlauf

- Ein Bestellhinweis öffnet dieselbe native Bestellansicht mit der aufgelösten Bestell-ID, jetzt innerhalb des kontogebundenen Benachrichtigungsfensters. Schließen und System-Zurück führen in den erhaltenen Verlauf mit Filter und Kategorien; Warenkorb und Hauptnavigation rufen die Bestellübersicht weiterhin separat auf.
- Öffnen und „Als gelesen markieren“ sind auf Android wie auf iOS getrennte Aktionen. TalkBack erhält einen eigenen Ungelesen-Zustand. Auswahl, Lesebestätigung und Rollen bleiben an den vorhandenen Store gebunden. Keine Änderung an Push, Backend oder Berechtigungen.
- **Lokal geprüft:** Android-Debug-Kompilierung offline sowie statische Benachrichtigungs-, Checkout-, Design- und Shop-Guards erfolgreich. Keine Funktionstests.
- **Geräteabnahme offen:** Bestellhinweis mit aktivem Filter öffnen, zur selben Position zurückkehren, nur als gelesen markieren und Kontowechsel bei geöffnetem Ziel prüfen. Keine echten Benachrichtigungen oder Bestellungen angelegt.
