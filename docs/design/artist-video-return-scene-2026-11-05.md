# Künstler → Video → zurück: Szene und Wiederfinden

05.11.2026, lokal auf SSD/main. Paket C2 des
[Erlebnis-Masterplans](skydown-experience-masterplan-2026-11-05.md).
Quellumsetzung und lokale Speicherprüfungen sind nicht native Sicht-/Providerabnahme.

## Was Konsumenten im neuen lokalen Stand erhalten

- Der tatsächliche Film steht zuerst. Werktitel und nichtdoppelte Unterzeile folgen auf
  einer eigenen Lesefläche mit der gemeinsamen Video-Lichtkante, statt vor dem Player
  eine weitere Textwand aufzubauen. Kein neuer Filter, Zoom oder Overlay über YouTube.
- Ein aus dem Künstlerkontext geöffnetes Video nennt oben den Herkunftskünstler. Links
  führt der Rückpfeil in die bestehende Ansicht zurück; seine zugängliche Beschriftung
  heißt DE/EN „Zurück zu …“/„Back to …“. Allgemeine Videoaufrufe behalten Schließen.
- Der Rückweg verwendet den vorhandenen begrenzten Capture-/Pause-Abschluss, nicht einen
  neuen Künstleraufruf. Externer YouTubeweg und Reload verwenden weiterhin dieselbe
  vorhandene Sicherung. Während des Abschlusses sind die Android-Toolbaraktionen jetzt
  auch sichtbar deaktiviert, entsprechend dem bisherigen iOS-Verhalten.
- Das zuletzt gewählte, weiterhin gültige Video bleibt als **Ausgewählt** erkennbar,
  auch bei alternativen Clips. Eine geschlossene Versionsauswahl zeigt einen Auswahlhinweis.
  Diese Markierung bedeutet nicht „spielt“ oder „bereits angesehen“.
- Der zusätzliche Künstler-/Videotitel im inneren Artist-Katalog entfällt, wenn die
  umgebende Künstlerwelt und Werkauswahl den Kontext bereits nennen. Such-, Kategorie-,
  Format- und Erweiterungszustände bleiben erhalten.
- iOS verwendet jetzt auch bei einem einzigen konkreten verknüpften Clip die vorhandene
  Thumbnail-/Werkauswahl, statt dafür einen abweichenden Textbutton zu zeigen.
- Die externe Aktion ist auf beiden Plattformen eine sekundäre vollbreite Zeile mit
  Text und externem Richtungssymbol, nicht iOS-Panel gegen Android-Textlink.

## Zustandsbesitz und Grenzen

`ArtistVideoSelection.swift/.kt` enthält nur eine exakte öffentliche Katalog-ID/URL.
Der SDK-freie Wert kennt keinen Player, Login, Server oder automatischen Wiederanlauf.
Ein vorhandener Fokus wird erst durch einen **abgeschlossenen vollständigen** Katalog
widerrufen, wenn die Quelle fehlt, ersetzt oder mehrdeutig geworden ist. Eine gefilterte
Teilliste, noch ladender Stand oder Fehler ist kein Löschbeleg. Filterreset ändert die
Videoauswahl nicht; eine neue Künstler-/Kontositzung beginnt ohne die alte Auswahl.

iOS hält `ArtistVideoCatalogPresentation` jetzt beim bestehenden Künstlerseiten-Owner,
oberhalb von Songs und Videos. Der Workspace bekommt die Bindung. So verwenden auch
Songs → verknüpftes Video und der Videobereich dieselbe Auswahl. Die bestehende
Artist-/Login-Identität räumt die Darstellung beim Kontextwechsel auf. Bestehende
Aktions-/Source-Fences und das geladene Video-ViewModel bleiben unverändert zuständig.

Android hält denselben Auswahlwert mit einem kontextgebundenen Saver oberhalb der
bedingten Pane. Der Saver enthält zwei öffentliche Strings, keine Playerinstanz und
keine neue private Cloudhistorie. Bestehender Pane-/Filter-Saver bleibt erhalten.

Die tatsächliche Wiedergabeposition bleibt im **vorhandenen**, kontogebundenen und auf
zwölf Provider-IDs begrenzten RAM-Checkpoint. Sie ist von der sichtbaren Katalogauswahl
getrennt. Beim Wiederöffnen wird der bekannte Zeitpunkt vorbereitet, nicht automatisch
abgespielt. Ein Ready-Ereignis bei0 überschreibt keine bestätigte Position. Alte Lease-,
Sequenz- und Kontorückmeldungen bleiben ausgeschlossen. Kein neuer dauerhafter Bookmark,
kein geräteübergreifender Verlauf; nach Prozessende ist diese RAM-Position nicht zugesagt.
Unbeantworteter finaler Capture/Swipe/OS-Abbruch kann nur den letzten akzeptierten Sample
belassen; keine framegenaue native Positionsgarantie aus den Speichertests ableiten.

## Ausgeführte Prüfungen

Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-05/artist-video-c2/`.

| Prüfung | Tatsächliches Ergebnis |
| --- | --- |
| Swift Präsentation/Auswahl/Focus-Source |48 Assertions erfolgreich; reale reine Produktionswerte, simulierte Quellen/Positionen |
| Swift Workspace |7 Szenarien,41 Übergänge,295 Assertions erfolgreich |
| Swift YouTube-Checkpoint/Session/Decoder |8 Fixture-Szenarien/110 Übergänge; insgesamt231 Assertions erfolgreich |
| Swift Activity/Medienkoordinator |6 Szenarien/36 Übergänge; insgesamt135 Assertions erfolgreich, ohne native Callbackausführung |
| Android gezielte JVM-Prüfung |22 Tests in7 ausgewählten Klassen,0 Fehler/Fehlschläge; neue Auswahl-, Workspace-, Checkpoint-, Session-, Activity-, Message-/Observationfälle |
| Gemeinsamer YouTube-Wrapper |339 Assertions mit künstlichem YT/DOM/Bridge und manuellem Intervalltakt, keine Browser-/Providerverbindung |
| Quell-/Ressourcenguards |75 registrierte Prüfungen samt Apple-Strings-/Plistprüfung erfolgreich; neuer C2-Guard und vier Komponentenbudgets ergänzt |
| Native Kompilierung |Android Debug/Release-Kotlin erfolgreich; vollständiger unsigned iOS-Debugbuild erfolgreich, Prüfbefehl1.0.9/10061 |
| Hygiene/Releasegrenze |Diff-Whitespaceprüfung erfolgreich; gesicherte10060-IPA/AAB per SHA256 unverändert |

Die zusätzlich autorisierten Tests verwenden ausschließlich simulierte Eingaben. Keine
echten Konten, Firebase-/Provideraufrufe, Streams, Installation oder Liveänderungen.
Der nichtblockierende Xcode-Hinweis zur fehlenden AppIntents-Metadatenextraktion bleibt.
Main bleibt lokal geändert, ohne neuen Commit/Push, Actions-Lauf oder Releaseartefakt.

## Native Abnahme bleibt offen

- Tatsächliche Schließen-/Swipe-/Hardware-Zurück-Gesten und langsamer/fehlschlagender
  Capture auf WKWebView und Android-WebView; lokale Browser-/Providerrestriktionen.
- Kleine Displays, große Schrift, Hell/Dunkel, Screenreaderfokus nach Rückkehr, reale
  Scrollposition bei längeren Titeln und sichtbare Variantenmarkierung vergleichen.
- Sichtbare Positionsfortsetzung, Wiedergabe-/Audiofokus, verschwundene Quelle während
  des geöffneten Dialogs und schnelles A→B→A auf echten Geräten prüfen.
- Frametiming/Leistung und endgültige Art Direction. Keine pixelidentische Gesamtheit
  oder vollständige App-/Medienfunktionsabnahme aus diesen Belegen ableiten.

## Quellen für die Umsetzung

Die vorhandene positionsgebundene Vorbereitung orientiert sich an offiziellen
[YouTube-IFrame-APIs](https://developers.google.com/youtube/iframe_api_reference)
für Cue/Position; interaktive Providerkontrollen bleiben außerhalb eigener Dekoration.
Der Katalog-Saver hält kleine UI-Werte statt komplexer Player-/Katalogobjekte, entsprechend
der [Compose-Zustandssicherung](https://developer.android.com/develop/ui/compose/state-saving).
Die filmische Komposition ist unsere Produktentscheidung, keine Richtliniengarantie.
