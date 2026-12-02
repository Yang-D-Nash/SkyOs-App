# Nächstes Update: filmischer Referenzablauf

Lokaler erster Gestaltungspass, 05.11.2026. Einstieg → Home → Musik → Künstler → Video.
Keine Installation, Storeänderung, Veröffentlichung, Push oder Serveränderung.
Bestehende Releasearbeiten im main-WIP beibehalten, keine neue Branch oder Commit.

## Gestaltungsentscheidung

Eigene Fotos bleiben Hauptmotiv. Statt weiterer Neonflächen, Kästen oder Animationsebenen
werden vorhandene Bilder klarer sichtbar und Text-/Handlungsbereiche bewusst getrennt.
Die bereits vorhandene Skydown-Lichtwelt bleibt der echte Hintergrund. Keine neue 3Dengine,
kein generiertes Bild, kein Austausch der Logos oder der Medien-/Markeninhalte.

## Konkret umgesetzt: SwiftUI und Compose

- **Home:** DE/EN-Headline auf zwei redaktionelle Zeilen statt vier/drei fest gesetzter
  Zeilen umgestellt. Kein lineLimit oder Textabschneiden; schmale Geräte/große Schrift
  dürfen weiter umbrechen. Gleicher Text und Lokalisierungsschlüssel auf beiden Plattformen.
- **Homebelichtung:** warm/kühl zurückgenommen (0.18/0.14 statt0.32/0.22), weiter
  an echten nativen Presszustand gebunden, keine neue Geste. Dunkler Verlauf setzt später
  ein: Leseknick0.48/Deckung0.46 statt0.38/0.62; schützender unterer Abschluss bleibt.
  Bild soll als Motiv erkennbar bleiben, statt von Farb- und Dunkelschichten verdeckt zu sein.
- **Gemeinsame Fotografien:** obere Vollsicht bereits ab6% statt14%; weniger schwarze
  Tönung (10% statt18%) und Worldfarblicht (6% statt10%). Drei rollenbezogene Kurven für
  Release/Künstler/Film neu abgestimmt, nicht überall derselbe Bildausschnitt/Fade.
  Bestehender Guard prüft weiterhin das Ende des Bildes vor dem generischen Lesebereich
  und maximalen Bildrest an den speziellen Leseachsen. Keine Leseschutzprüfung entfernt.
- **Lichtkante:** gemeinsame rein dekorative `SkydownCinemaHorizon` in beiden bestehenden
  Cinema-Modulen,64pt/dp Hauptlinie in12pt/dp Raum. Vordergrundfarbe und tatsächliches
  Worldlicht, auf Home explizit für dunkles Fotofeld. Keine Tapfläche oder Fortschrittsanzeige.
  Screenreader ignorieren sie; keine neue Endlosschleife, Timer, Medieninstanz oder Cloud-IO.
- **Verdrahtung:** Einstieg/Arrival, Homeposter, MusicListeningStage, ArtistPageWorldHero
  sowie WorldHeroStage (Videos) nutzen dieselbe Lichtkante. Keine zweite Navigation,
  keine zusätzlichen Picker oder veränderten Player-/Auswahl-/Entwurfszustände.

Die gemeinsamen Fototokens werden auch von vorhandenen Studio-/Shop-/Profilbausteinen
konsumiert. Das ist eine geerbte Fundamentänderung, keine Behauptung einer vollständigen
Neugestaltung oder visuellen Abnahme dieser weiteren Screens. OS-Launchscreen und optionales
Introvideo sind in diesem Pass unverändert; „Einstieg“ meint die native Arrivaloberfläche.
Bestehende finite Navigations-/Press-/Auswahlübergänge werden weiterverwendet, keine neue
vollständige Motioninszenierung behauptet. Keine zusätzliche Rive-/Lottie-Datei.

## Lokale Prüfung

Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-05/cinema-next-update/`.

- Registrierter statischer Gesamtlauf erfolgreich, einschließlich neuer gemeinsamer
  Verdrahtung/Decorative-Semantik, Cinema-Tokens/Fade-Geometrie und Kopplung der Home-
  Belichtungstokens. Alte feste Scrimassertion durch explizite gemeinsame Leseknicktokens
  ersetzt, obere/untere Schutzwerte und Plattformgleichheit weiter geprüft.
- Android Debug- und Release-Kotlin kompiliert: BUILD SUCCESSFUL. Kein APK/AAB gebaut.
- Vollständiger unsigned iOS-Debugbuild: BUILD SUCCEEDED. Nur für diesen lokalen
  Prüfbefehl Version1.0.9/10061 überschrieben; keine Release-Metadatenänderung im Projekt
  und kein neuer Release-/Storebuild. Native Installation oder Start nicht ausgeführt.
- `git diff --check` erfolgreich. Keine neuen funktionalen Tests ausgeführt oder echte
  Streams, Modellaufrufe, Konten und Bestellungen berührt.

Build10060 bleibt unangetastet: vorhandene Distributions-IPA weiterhin SHA-256
`73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`,
gesicherte AAB weiterhin `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`.
Keine Storeconsole in diesem Gestaltungspass geöffnet oder Einreichung verändert.

## Noch nicht abgenommen

Erster lokaler Präsentationspass, nicht finale „Premium“- oder 1:1-Zertifizierung.
Keine nativen Screenshots oder visuelle Vorher-/Nachherabnahme, kein gemessener
Textkontrast, Frametiming, GPU-/Batterieprofil oder langsames Netzwerk geprüft.
Weitere Sprachen außerhalb der DE/EN-Headline bleiben in ihrer bisherigen Typografie.
Die nächsten sinnvollen Prüfungen sind echte Bild-/Textkomposition bei schmalen/großen
Schriften, beide Erscheinungsbilder und Medienzustände sowie die wahrgenommene Bewegung
des vollständigen Referenzablaufs. Keine zusätzliche Installation ohne Autorisierung.

## Nachfolgend autorisierte Geräteinstallation

Owner hat anschließend die Installation des aktuellen lokalen Standes auf Nash autorisiert,
weiterhin ohne Push oder Änderung des Storebuilds10060. Physisches „iPhone von Yang D. Nash“
eindeutig ausgewählt; signierter Debugbuild mit ausschließlich auf der Kommandozeile gesetzter
Version1.0.9/build10061 erfolgreich, Identität com.skydown.ios und deep/strict Signatur geprüft.
`devicectl` bestätigt erfolgreiche Installation auf genau diesem iPhone. Keine Deinstallation
oder absichtliche Datenbereinigung ausgeführt; bestehende lokale App ersetzt.

Automatischer Start scheitert ausdrücklich an gesperrtem Gerät: CoreDevice10002,
FBSOpenApplicationErrorDomain7/Locked. Kein Appcrash oder fehlgeschlagene Installation daraus
abgeleitet; Nutzer muss entsperren und die App öffnen. Noch keine funktionale/visuelle Abnahme.
Belege: `cinema-next-update/install-nash/{build.log,install.log,install.json,launch.log}`
im oben genannten SSD-Belegverzeichnis. Keine Push-, Store-, Backend- oder Actionsaktion.
