# Skydown Experience — verbindlicher Masterplan

Stand: 05.11.2026. Plan für das nächste Update, keine Fertigmeldung oder Releasefreigabe.
Ziel: eine unverwechselbare, filmische und angenehm bedienbare Welt statt einer Sammlung
dekorierter Screens. Erst einen durchgängigen Referenzablauf überzeugend machen, dann skalieren.

## 1. Auftrag und Schutzgrenzen

- Einstieg → Home → Musik → Künstler → Video zuerst. Danach Shop, Chat/KI, Alltag,
  Konto/Support und Ownerflows in derselben Designsprache.
- Android und iOS: gleiche Inhalte, Hierarchie, Zustandsbedeutung und Wege. Plattformübliche
  Tastatur, Berechtigungen und Systemgesten dürfen sich unterscheiden. Keine Pixelgleichheit
  behaupten, ohne native Darstellungen verglichen zu haben.
- Nur lokal auf der SSD/main. Keine Installation, Push, Store-/Serveränderung oder bezahlte
  Aktivierung ohne separaten Auftrag. Vorhandenes Release-WIP erhalten.
- Gesicherte Store-/Releaseartefakte10060 nicht überschreiben oder neu hochladen. Neue
  Prüfbinaries eindeutig als Entwicklungsstand kennzeichnen. Storestatus im Releaserunbook,
  nicht aus diesem Gestaltungsplan ableiten.
- Keine KI-/Provideraufrufe, Autoplaystreams oder zusätzlichen Cloudlistener als Dekoration.
  Kein neues Framework/Abo nur für einen Effekt. Vorhandene Rive-/Lottieintegration prüfen
  und gezielt einsetzen, native Darstellung/Animation bleibt die Basis.

## 2. Nüchterner Ausgangspunkt

Bereits vorhanden: eigenes Bildmaterial und Logos, native Lichtwelten, Design-/Motiontokens,
Buttonmaterialien, Navigationsbewegung, Lottie-/Rivebausteine sowie ausgewählte geprüfte
Zustandspolicies. Der aktuelle lokale Cinema-Pass ist kompiliert und auf Wunsch als10061
auf Nash installiert worden; eine vollständige visuelle Abnahme liegt nicht vor.

Die neue Gestaltung ist **nicht** abgeschlossen. Die letzte Umsetzung verkürzt Home-DE/EN-
Headlines, verändert Belichtung/Fades und ergänzt eine Lichtkante. Das ist ein Fundament,
kein Nachweis für Woweffekt, erinnerbare Dramaturgie oder eine gesamte Premiumapp.

Die gemeinsame Actionphase besitzt heute ready/busy/unavailable. Erfolg, Fehler und Auswahl
werden featurebezogen dargestellt. Nicht so tun, als hätte bereits jede Aktion einen
vollständig vereinheitlichten Zustandsvertrag. Compiler-/Quellguarderfolg ist keine UXabnahme.

## 3. Gestaltungsregeln: „Urban Cinema, Clear Control“

**Wiedererkennbarkeit:** Skydown-Logo, eigene Arbeiten, starkes Licht/Schatten und eine
bewusste Typografie. Kein Neonregen, generischer Sternenhimmel oder HUD als Standardmotiv.
Mystik entsteht aus Bildführung und Entdeckung, nicht aus erschwerter Bedienung.

**Dramaturgie:** Ankommen → Orientierung → Entdecken → Vertiefen → Handeln → Rückkehr.
Jede Szene hat ein Hauptmotiv, einen klaren Fokus und einen verständlichen nächsten Schritt.
Rückwege sind echte Navigation, kein Zurücksetzen der Szene oder Verlust der Auswahl.

**Tiefe:** Hintergrundraum → Motiv → lesbarer Inhalt → Aktion. Schatten nur bei tatsächlicher
Schichtung; Glas nur bei begründetem Durchblick und mit deckender Alternative. Keine
unscharfen Textflächen und keine kontrastarme Schrift auf wechselnden Fotos.

**Lebendigkeit:** Ereignisgetrieben, nicht ständig. Berührung lässt den betroffenen Gegenstand
reagieren; Auswahl verschiebt Fokus; Fortschritt zeigt tatsächliche Arbeit. Wichtige Inhalte
bleiben auch während Übergängen lesbar und bedienbar. Keine künstlichen Wartezeiten.

**Bedienung:** Vertraute Navigation und Medienkontrollen, beschriftete Hauptaktionen.
Icons bei verständlichen Standardaktionen; wichtige Bedeutung nicht nur durch Farbe,
Animation oder ein unbekanntes Symbol vermitteln. Seltene Optionen nachgeordnet, nicht versteckt.

## 4. Arbeitsregel: ein Paket, ein sichtbares Ergebnis, eine Abnahme

Jedes Paket bekommt vor der Umsetzung:

1. konkret benannte Screens/Aktionen und den bisherigen Zustand;
2. eine kleine Sollkomposition einschließlich Hell/Dunkel, schmalem Layout und großer Schrift;
3. Zustands-/Rückwegvertrag und betroffene Komponenten;
4. nachvollziehbaren Vorher-/Nachherbeleg und erlaubten Prüfrahmen;
5. Ergebnisliste: umgesetzt, lokal geprüft, visuell offen, bewusst ausgenommen.

Ein Planbild ist kein Appscreenshot. Ein Video zeigt echte Appdarstellung oder wird klar als
Motionstudie bezeichnet. Nicht erneut „massiv verbessert“ behaupten, wenn nur Werte geändert
wurden. Keine weitere appweite Dekorationsrunde, bevor der erste Referenzablauf visuell trägt.

## 5. Umsetzungspakete und klare Reihenfolge

| Paket | Konkretes Ergebnis | Fertig erst, wenn … |
| --- | --- | --- |
| A — Bestandsaufnahme | Szenen-/Aktionsmatrix für die fünf Einstiegsscreens, Vergleich Android/iOS, vorhandene Assets und tatsächliche Engstellen | Hauptaktionen, Auswege und relevante Zustände jeder Szene erfasst; Vermutungen als solche markiert |
| B — Unverwechselbarer Auftakt | Verbindliche Komposition für Arrival und Home, Logo-/Fotoführung, Typografie und eine kurze Bewegungsstudie | Der Übergang wirkt als eine Szene; User versteht ohne Erklärung, wo er starten kann; sichtbare Richtung vom Owner bestätigt |
| C — Durchgängiger Medienablauf | Home → ausgewählter Artist/Song → Künstlerwerke → Video → zurück | Herkunft, aktuelle Auswahl und Rückweg bleiben verständlich; Wiedergabe nicht ungewollt neu gestartet; Kernaktionen erreichbar |
| D — Interaktionssystem | Wiederverwendete Aktions-, Auswahl-, Eingabe- und Rückmeldungsbausteine mit dokumentierten Zuständen | Reale Featurezustände steuern die Darstellung; keine falschen Erfolge oder scheinbar klickbaren Sperren |
| E — Übertragung auf die App | Shop, Chat/KI, Alltag, Konto/Support und Ownerflows in priorisierten Teilpaketen | Je Bereich ein vollständiger Hauptflow auf beiden Plattformen abgenommen, nicht nur der erste Screen |
| F — Qualitäts-/Releaseabschluss | Paritätsmatrix, Mess-/Prüfbelege, Hygiene und verständliche Dokumentation | Kritische Lücken geschlossen oder Releaseumfang bewusst begrenzt; Installation/Storefreigabe separat autorisiert |

Abhängigkeiten: A → B → C. D wird an B/C entwickelt, nicht vorher als riesiges abstraktes
Framework. E übernimmt bewährte Bausteine. F begleitet jedes Paket und schließt den Umfang ab.
Keine belastbare Stunden-/Tageszusage vor A; Fortschritt nach abgenommenen Paketen messen.

## 6. Erster Referenzablauf im Detail

### Arrival / Einstieg

- Ein eigenes, starkes Motiv. Logo und Bild sollen räumlich zusammengehören, nicht wie ein
  Logo auf einer dekorierten Karte aussehen. Fallback ist gestaltet und lokal verfügbar.
- Kurzer Licht-/Fokusmoment, dann klare Orientierung. „Home öffnen“ und direkte Medienwege
  sofort nutzbar; Intro bleibt optional und wieder aufrufbar. Kein Verzögern der Aktionen.
- OS-Launchscreen und interaktive Arrival sind unterschiedliche technische Flächen: keine
  Animation versprechen, die der statische OS-Launchscreen nicht leisten kann.

### Home

- Eine redaktionelle Leitidee und ein Hauptweg. Foto, Headline und Aktion als zusammenhängende
  Szene gestalten. Keine langen, gleichgewichteten Kartenlisten über dem eigentlichen Inhalt.
- Pressfeedback am tatsächlich berührten Element; Lichtreaktion gezielt, nicht die gesamte
  Seite mitskalieren. Konkrete Inhalte tragen die Welt stärker als zusätzliche Effektschichten.
- Gast-/Kontozustand und fehlendes Medienmaterial dürfen die Orientierung nicht zerstören.

### Musik

- Klarer Hörfokus: wer ist ausgewählt, welcher Song, was spielt gerade? Künstlerwechsel,
  Songauswahl und Playerstatus unterscheiden; kein zusätzlicher unnötiger Einstiegsscreen.
- Hörprobe, Fortsetzen, Pause, Warten, Fehler und „Original extern öffnen“ korrekt benennen.
  Keine gleich aussehenden Aktionen mit verschiedener Wirkung; externer Provider nachgeordnet.
- Suche und begrenzte Listen statt unendlicher Inhaltswand. Rückkehr hält Künstler, Suchtext,
  sinnvollen Listenabschnitt und gültige Wiedergabeidentität, soweit technisch unterstützt.

### Künstler

- Identität und eigenes Foto als Porträt, darunter klare Werke-/Kontaktstruktur.
  Keine redundanten Kategorien vor dem Inhalt. Studio bleibt bei Bedarf früh erreichbar.
- Songs/Videoauswahl zeigt den aktuellen Bereich, verfügbare Inhalte und leere/fehlerhafte
  Zustände. Auswahlwechsel darf keine unzugehörigen Medien starten oder Inhalte verschlucken.
- Name/Profilbild nicht zum Ersatz für stabile Künstleridentität in Verknüpfungen machen.

### Video und Rückkehr

- Thumbnail/Motiv führt zum echten Player, aktive Auswahl ist erkennbar. Kategorien und
  Suche dienen dem Finden, nicht bloß dem Zusammenklappen einer großen Liste.
- Playerbereit, lädt, pausiert, beendet, entfernt, nicht verfügbar und externes Öffnen
  sauber unterscheiden. Offline nicht als „Video gelöscht“ ausgeben.
- Nur ein Medienfokus; Musik/Video dürfen nicht unbeabsichtigt gleichzeitig spielen.
  Rückweg führt zum richtigen Künstler/Song, nicht einfach zum Kataloganfang.

## 7. Zustandsvertrag: jede Aktion verständlich, nicht jede Aktion gleich

| Situation | Erforderliche Rückmeldung | Verbotene Abkürzung |
| --- | --- | --- |
| Bereit | klarer Zweck, erkennbare Aktivierbarkeit und ausreichende Touchfläche | unbekanntes Icon als einzige Erklärung einer Hauptaktion |
| Gedrückt / abgebrochen | unmittelbar lokales Feedback; beim Wegziehen zurück in Ruhe | Aktion bereits beim Berühren auslösen |
| Ausgewählt | sichtbare Auswahl plus zugängliche Semantik; Fokus sinnvoll behalten | nur minimale Farbabweichung oder erneute unnötige Datenabfrage |
| Lädt / verbindet | tatsächliche Busy-/Verbindungsanzeige, erkennbare weiterhin erlaubte Wege | erfundene Prozentzahl, künstliche Pause oder doppelte Schreibaktion |
| Erfolg | tatsächliches Ergebnis, nächster sinnvoller Schritt und ggf. Rückgängig | Zahlung/Cloudspeicherung aus lokalem Klick ableiten |
| Fehler / Wiederholung | verständlicher Grund soweit bekannt, erhaltener Entwurf, sichere Wiederholung | allgemeiner Toast als einziger Hinweis, Eingaben verwerfen |
| Gesperrt / nicht verfügbar | warum und welcher Weg möglich ist | optisch aktiv, reagiert aber nicht |
| Offline / alte Daten | letzte bekannte Daten als solche, klarer Retry-/Reconnectzustand | Cache als bestätigte Serverantwort ausgeben |
| Leer / kein Treffer | Kontext und Weg zur Suche/Erstellung, wenn erlaubt | leere Welt ohne Orientierung |

Erfolgs-/Fehler-/Offlinezustände kommen vom Featureowner, nicht von einer Buttonanimation.
Ein Navigationsbutton benötigt keinen erfundenen Erfolgsschritt. Ein Medienplayer braucht
andere Zustände als eine Bestellung. Keine universelle Bool-Sammlung als Geschäftslogik.

## 8. Motion-, Performance- und Zugänglichkeitsziele

Arbeitswerte für die erste Gestaltung, keine bereits gemessenen Eigenschaften:

- Press-/Auswahlantwort meist120–180ms; Fokus-/Szenenübergänge ungefähr220–380ms.
- Ein besonderer Auftakt darf etwa500–900ms inszenieren, blockiert aber niemals die Bedienung.
- Reduzierte Bewegung: sofortiger Zustand oder ruhige Überblendung statt Zoom/Parallaxe;
  reduzierte Transparenz erhält deckende Leseflächen. Keine essenzielle Information in Bewegung.
- Nur sichtbare, relevante Animationen; bei Hintergrund/Verlassen stoppen. Keine zusätzliche
  Daueranimation für jede Karte. Animationsassets nach Komplexität und tatsächlichem Nutzen prüfen.
- Ziel flüssige60Hz auf unterstützten Referenzgeräten, höhere Bildraten nur wenn stabil.
  Frametiming, Speicher und Energie messen; Zielwerte erst nach Messbasis verschärfen.
- Dynamische Schrift, VoiceOver/TalkBack, kleine Displays, Querformat-/Tastaturflächen und
  Hell/Dunkel prüfen. Kontrast grundsätzlich4.5:1 bei normalem Text,3:1 bei großem Text und
  relevanten nichttextuellen Kontrollen als Arbeitsanforderung, nicht als bisheriger Messbeleg.
- Beschriftungen umbrechen statt abschneiden; Touchziele mindestens48pt/dp im gemeinsamen
  System, Ausnahmen bewusst prüfen. Haptik optional, niemals einzige Rückmeldung.
- Medien-/Animationsbudgets nach A dokumentieren; keine neue Firebasekostengarantie aus
  GPUeffekten ableiten. Lokale Effekte dürfen keine wiederkehrenden Cloudkosten erzeugen.

## 9. Übertragung: sechs vollständige Produktabläufe

1. **Medien:** oben beschriebener Referenzablauf mit Wiederfinden/Rückkehr.
2. **Shop:** Kollektion → Produkt → Farbe/Größe/Menge → Warenkorb → Checkout → Status,
   einschließlich fehlendem Bild/Variante, Abbruch, Timeout und gesicherter Wiederaufnahme.
3. **Nutzerchat/Support:** Liste → Gespräch → Nachricht → Rückkehr, Reconnect/Kontowechsel,
   klare Sendestatus und zulässige Supportwege. Keine WhatsApp-Funktionsgleichheit behaupten.
4. **KI/Workflow:** Frage → Antwort → gezielte Aktion/Entwurf → Bestätigung → Ergebnis;
   Berechtigungen, Kontingente, Kosten-/Modellfehler und echte Cloudbestätigung sichtbar.
5. **Alltag/Konto:** Erinnerung/Notiz/Aufgabe erstellen → Tastatur/Validierung → speichern →
   wiederfinden; außerdem klare Kontostruktur, Benachrichtigungen, Datenschutz und Löschung.
6. **Owner:** Inhalte/Kategorien/Varianten/Preise pflegen → Vorschau → veröffentlichte Daten
   kontrollieren; Bestellung/Versand aktualisieren, Kosten und private Finanzdaten getrennt.

## 10. Architektur und Prüfung

- Vorhandene Tokens/Komponenten inventarisieren, doppelte Varianten erst nach Referenzsuche
  zusammenführen. Keine neuen Catch-all-Dateien oder erhöhten Legacy-Zeilenlimits.
- Views komponieren. Featureowner halten Zustand/Entwurf und Kontokontext. Adapter besitzen
  IO. Bewegungs- und Materialbausteine erhalten Zustand, besitzen keine Player/Firestorelistener.
- Jede neue Variante hat Zweck und Verbraucher. Nach erfolgreicher Ablösung alte Pfade gezielt
  entfernen; keine pauschale Bereinigung fremder Arbeit. Tests und Dokumentation migrieren.
- Lokale Quell-/Ressourcen-/Buildprüfungen nutzen. Neue funktionale Zustands-/Emulatortests
  gemäß vereinbartem Prüfrahmen; bei Bedarf gezielt autorisieren lassen. Keine echten Käufe,
  Nachrichten oder Modellaufrufe als Designprüfung. Kein bezahlter CIbedarf für diesen Plan.
- Kritische Fälle: A→B→A, verspätete Antworten, Doppeltippen, Abbruch/Retry, Offline/Online,
  neue Katalogdaten und ungültige Auswahl. Nicht durch dekorative Erfolgssignale kaschieren.

## 11. Fortschrittsanzeige ohne Fantasieprozente

Aktuell: **Plan definiert**, vorhandener lokaler Cinema-Fundamentpass belegt. A noch nicht
als vollständige Screens-/Aktionsinventur abgeschlossen; B–F nicht freigegeben.

Für jedes Paket getrennt erfassen:

- Gestaltungsstand: offen / spezifiziert / umgesetzt / visuell bestätigt.
- Funktionsstand: nicht geprüft / lokal geprüft / nativ bestätigt / reale Integration bestätigt.
- Plattformstand: iOS / Android / nachvollziehbar verglichen.
- Offene Punkte: konkrete Fehler und Abnahmen, keine pauschale „fast fertig“-Formulierung.

**Nächster verbindlicher Arbeitsschritt:** Paket A als kompakte Matrix für die fünf Screens
erstellen. Danach Paket B als eine zusammenhängende Arrival-/Homekomposition inklusive
Bewegungsstudie, nicht erneut den ganzen Screenkatalog gleichzeitig dekorieren.
