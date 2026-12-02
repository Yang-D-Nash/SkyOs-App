# Skydown: Gesamtumfang statt isolierter Detailpässe

Begonnen 01.11.2026, appweiter Umsetzungsstand ergänzt am 04.11.2026.
Verbindlicher Arbeitsumfang, keine Fertig- oder Releasefreigabe.

Aktueller Erlebnis-/Gestaltungsplan für das nächste Update:
[Skydown Experience Masterplan, 05.11.2026](skydown-experience-masterplan-2026-11-05.md).
Er ordnet die folgende technische Historie in abnehmbare Gestaltungspakete ein. Frühere
Einzelpässe sind keine visuelle Freigabe der Gesamtapp; Build10060 bleibt separat.

## Fortsetzung: Warenkorb und Checkout-Rückkehr — lokal 04.11.2026

Der [Checkoutpass](skydown-cart-checkout-return-2026-11-04.md) bindet Formulare, Reviews und
Rückkehrwirkungen an tatsächliche Kontokontexte. Status prüfen, fortsetzen und Auswahl ausdrücklich
zurückholen sind getrennt; Rückkehrstatus ist keine Zahlungsquittung. Geräte-Persistenz wird vor
Pending-Abschluss/Erfolg bestätigt; alte/cancelled Antworten und identischer Retry sind begrenzt.
Neue fokussierte Record-/Commit-/Review-/Präsentationsleaves statt angehobener Legacy-Dateigrenzen.

Swift 275/53 Assertions plus bestehende Commerce-Regressionsprüfung, 28 Android-JVMtests,
beide nativen Kompilierungen und 70 Quellguards/Ressourcensyntax erfolgreich. Ausschließlich lokal,
kein Commit/Push/Installation oder Liveeingriff. Native/Providerabnahme und gemeinsame vollständige
ViewModel-E2E-Prüfung offen. Der direkte Nicht-Hosted-Bestellpfad braucht vor Release noch einen
Request-/Backend-Idempotenzvertrag oder eine bewusste Deaktivierung; nicht als erledigt ausgegeben.

## Fortsetzung: Shop, Produkt und Varianten — lokal 04.11.2026

Der [Produktpass](skydown-shop-product-selection-2026-11-04.md) gleicht Farb-/Größenretention,
Bild-/Vorschauquellen, Mengenregeln und aktuelle geladene Produktidentität an. Entfernte oder
mehrdeutige Produkte haben denselben erklärten Rückweg. Anmeldeepoch und Kaufquelle werden vor
lokaler Addition/Erfolgsfeedback geprüft; ein geänderter bestehender Cartpreis wird nicht still
übernommen oder falsch gemerged. Unveränderte Skydown-Tokens/Bildbühne/Feedbackbausteine bleiben.

39 gemeinsame Fixturefälle mit Swift 192 Assertions, 28 Android- und 7 KMP-Hosttests, bestehende
Swift-Speicherregression, beide nativen Kompilierungen und 69 Quellguards/Ressourcensyntax grün.
Keine Installation, Commit/Push, Liveänderung oder neue Kostenaktivierung. Echte native und
Provider-/Zahlungsabnahme bleibt getrennt; keine ganze App als 1:1 oder vollständig fertig erklärt.

## Fortsetzung: Künstlerkatalog mit erhaltenem Zustand — lokal 04.11.2026

Die [Katalogfortsetzung](skydown-artist-catalog-workspace-2026-11-04.md) schließt den im
vorigen Medienpass ausdrücklich offenen Strukturunterschied: beide Künstlerseiten besitzen
Songs-/Video-Auswahl, einen tatsächlichen geladenen Fokus und begrenzte Songlisten. Suche,
Filter und Listenfenster bleiben beim Umschalten erhalten; wechselnde Künstler-/Anmeldesitzung
setzt den Bereich zurück. Lade-/Fehler-/Leerzustände und aktueller Quellen-/Kontextcheck
stehen vor Medienwirkung. Kein neuer Owner, Player, Autoplay oder Rive-Releaseumfang.

Genehmigte lokale Produktionszustandstests, beide nativen Kompilierungen und alle 68
Quellguards/Ressourcensyntax erfolgreich;
keine echte Provider-/Gesten-/Performance- oder gesamte App-1:1-Abnahme. Kein Commit/Push,
Installation, Live-/Rules-/Storeeingriff oder bezahlte Aktivierung. Die folgenden älteren
offenen Katalogkompositionspunkte beschreiben ihre jeweiligen historischen Paketstände.

## Fortsetzung: selbstsprechender Medienablauf — lokal 04.11.2026

Der [Medienpass](skydown-media-discovery-direction-2026-11-04.md) bearbeitet die nächsten
Screenplan-Gruppen Musik, Künstler, Studio und Video. Seitenidentität bleibt neben Songcredits
sichtbar; echte Aktivität erhält den vorhandenen festen Indikator. Explizite Werkaktion statt
verstecktem Hero-Tap, responsive Identität/Profilwahl, lesbare Servicetitel/Preise und endliche
Lichtakzente. Kategorien, geladenes Suchvolumen und aktuelle Filmwahl sprechen klarer; ein
fehlender aktiver Songfilter bleibt auch bei völlig leerer Optionsliste gezielt löschbar.
Keine neue Datenquelle, Playerinstanz, Autoplay oder Rive-Releaseausweitung.

Beide nativen Builds, Unit-Testquellenkompilierung und 67 Quellguards/Ressourcensyntax grün;
keine funktionalen Tests oder neue Gesamt-Detekt-Freigabe. Innere Künstlerkatalogkomposition,
native Darstellung/Gesten/Accessibility/Performance weiter offen. Keine Installation,
Commit/Push, Live-/Store-/Rulesänderung oder bezahlte Aktivierung.

## Fortsetzung: selbstsprechende Welt und Screen-Regie — lokal 04.11.2026

Der [neue Screenplan](skydown-screen-direction-2026-11-04.md) führt Recherche,
20 tatsächliche Screen-/Flowgruppen und die noch notwendigen Detailabnahmen zusammen.
Erster neuer Umsetzungspass: OS-Startfarben, kompaktere Ankunft, optionales Intro mit
Fehler-/Unterbrechungsrückweg, verständliche responsive Home-Aktionen, acht native
Orientierungssymbole, einmaliges Editorial-Lottielicht und klare Owner-/KI-Begriffe.
Rive bleibt ausdrücklich Debug-Pilot; Arbeitsflächen erhalten keinen neuen Schmuckloop.
Beide nativen Builds erfolgreich, funktionale Tests nicht ausgeführt; Gesamt-Detekt
meldet 28 bestehende Befunde. Native Darstellung und restliche Screenpässe offen.
Keine Installation, Git-Sicherung/Push, Cloud-/Store-/Rulesänderung oder bezahlte Aktivierung.
Die Chat-Erststartlatenz ist damit weder gemessen noch behoben.

## Fortsetzung: Vordergrund und Audio-Unterbrechungen — lokal 04.11.2026

Das [Hintergrund-/Fokuspaket](skydown-media-background-focus-2026-11-04.md) gleicht
aktive Vordergrundzulässigkeit an und ergänzt die zuvor separat konstruierten
hörbaren Home-/Künstler-/Agent-/Introwege. Native Audio-Unterbrechungen sichern und
pausieren; Rückkehr und Fokusgewinn erzeugen keinen eigenen Play-Auftrag. Direkte
AVKit-Steuerung, ausstehende Restores, reentrante Aktivierungen und alte Quellen/
Konten sind lokal geprüft. Android Debug/Release +111 JVMtests, vollständiger
unsigned iOS-Debugbuild, tatsächliche Swift-Adapter-/Lifecycle-Speicherprüfungen und
65 Quellguards grün. Keine Installation, Commit/Push, Cloud-/Store-/Rulesänderung.
Echte OS-/Geräte-/SavedState-/Mehrfenster-/Performanceabnahme bleibt separat.

## Fortsetzung: Android native Videos/Reels übernehmen Medien — lokal 04.11.2026

Das [native Medienpaket](skydown-native-media-takeover-2026-11-04.md) ergänzt die im
vorherigen Pass noch ausgesparten Inline-/Reel-/Originalplayer. Sie koordinieren
mit YouTube und Musik über denselben fokussierten Arbiter, sichern vor Pause und
vor neuer Checkpoint-Lease und starten nicht bei bloßer Rückkehr. Konto-/Quellen-
wechsel, alte Listener und UI-Callbacks sind begrenzt; globale Factory unverändert.
Android Debug/Release und 85 JVMtests, unveränderte Swift-Referenzprüfungen und 65
Quellguards lokal grün. Keine neue iOS-Appkompilierung, Installation, Commit/Push
oder Liveänderung. Echte native Fokus-/Gesten-/Renderingabnahme bleibt separat.

## Fortsetzung: YouTube-Medienübernahme und Rückkehr — lokal 04.11.2026

Das [Lifecycle-Folgepaket](skydown-youtube-media-lifecycle-2026-11-04.md) behebt
Fremdclip-Rückkehr, doppelte Ready-Ereignisse, verzögert bestätigte Pausen und
alte native Lade-/Navigationsantworten. Gleiche SDK-freie Activity mit sechs
gemeinsamen Szenarien/36 Übergängen, tatsächlicher JS-Wrapper und fokussierter
Android-YouTube/Musik-Arbiter. Beide Builds, 70 gezielte JVMtests und 65 Quellguards
lokal grün. Echte native WebView-/Provider-/Audiofocus-/Renderingabnahme bleibt
separat; Android native Video-Scopes nicht zusätzlich am neuen Arbiter. Keine
neue Cloudfunktion, Kostenaktivierung, Installation, Commit/Push oder App-1:1-Freigabe.

## Fortsetzung: YouTube-Position beim Wiederöffnen — lokal 04.11.2026

Das [YouTube-Folgepaket](skydown-youtube-resume-2026-11-04.md) ergänzt die zuvor
ausgesparte native Provider-Zeitabfrage: getCurrentTime plus cueVideoById ohne Play,
kontogebundener RAM-LRU12 und isolierte Wrapper für erkannte YouTube-Flächen.
Keine Firebase-Positionswrites. Ende, unbekannte Zeit, Fehler, alter Account/Lease
und fremde iframe-Clips getrennt; Endcards und echte Nutzerlinks bleiben bedienbar.

Beide Builds, 86 JVMtests, gemeinsame 110 Übergänge, Swift231/JS183/Document44
Assertions und 65 Quellguards lokal grün; gebaute Assets entsprechen den getesteten
Dateien. Reale Origin/Referer/CSP/Provider/Ads/Keyframe-/Geräteabnahme, App-Prozess-
Neustart und andere Anbieter außerhalb dieses Speicherstands. Keine Installation,
Commit/Push, Live-/Store-/Rulesänderung oder ganze App als 1:1 abgenommen. Bestehender
iOS-AppIntents-Hinweis nicht blockierend, Remote-CI ungeprüft.

## Fortsetzung: Song-/Videoübergabe mit eigener Position — lokal 04.11.2026

Das [Positions-/Quellenpaket](skydown-song-video-handoff-2026-11-04.md) ergänzt den
Rückweg ohne Auto-Play: pausierte/fehlgeschlagene Songs behalten einen unabhängigen
Checkpoint, verlorene Transporte werden nur ausdrücklich passend neu aufgebaut.
Videokatalog, Reel und kataloggebundene Originalansicht verwenden einen aktuellen
Swift-Nativetransport; Android reicht eine bounded Werk-/URL-/Epoch-Position weiter.
Jede Quelle behält ihre eigene Zeit, keine Audio→Videoschnitt-Zeitübertragung und
keine unbegrenzte Viewinghistory. Alte Seek-/Fehler-/End-/Close-Antworten sowie alte
Song-/Inline-/Reel-Quellen werden vor Zustandsänderungen begrenzt.

Beide Builds, 74 JVMtests, gemeinsame 94 Übergänge, tatsächliche Swift-Session und
Manager mit Speichertransporten sowie 64 Quellguards lokal grün. Unterbrechung pausiert
in den bearbeiteten nativen Scopes ohne Rückkehr-Autoplay. Externe/zerstörte iframe-
Positionen und native SDK-/Geräte-/visuelle Abnahme bleiben getrennt offen. Keine neue
Cloud-/Rulesänderung, Installation, Commit/Push oder Gesamt-App-Paritätsfreigabe.

## Fortsetzung: Videosuche → Künstler → Songs und zurück — lokal 04.11.2026

Das [Rückwegpaket](skydown-media-return-paths-2026-11-04.md) ergänzt eine lokale,
stabil ID-gebundene Künstleransicht über dem bestehenden Videobrowser. Tatsächliche
Credits öffnen nur eindeutige echte Seiten, keine Namensersatzprofile. Suche/Filter/
Ergebnisfenster/Quellvideo bleiben beim Artist-/Song-/Related-Video-Rückweg erhalten.
Explizite Songs funktionieren über eine eng begrenzte Präsentationsfreigabe, ohne die
Root-Allowlist allgemein zu erweitern oder bei Rückkehr automatisch zu starten.
Der neue Artist-Film-Einstieg verlangt Play und läuft einmal statt automatisch.

Beide Plattformen verwenden den vorhandenen öffentlichen Videostand wertbasiert;
kein zweiter Standard-Katalogdienst/Listener im neuen Einstieg. Native Besitzer
begrenzen alte Konto-/Close-/Retry-Ereignisse, Swift zusätzlich die ausstehende
Sheet-Schließung. Gemeinsame Produktionspolicies mit 43 Übergängen/fünf Gatefällen,
echte Swift-Previewsession mit Speicherplayer/23 Assertions, 53 Android-JVMtests,
beide Builds und 63 Quellguards sind lokal grün. Native Gesten, Dialog/Sheet,
Web-/Audiotiming und visuelle Abnahme bleiben getrennt; keine ganze App als 1:1
abgenommen. Keine Installation, Commit/Push, Live-/Schema-/Rulesänderung.

## Fortsetzung: globale Videosuche mit Aliasnamen — lokal 04.11.2026

Das [Suchfolgepaket](skydown-global-video-alias-search-2026-11-04.md) ergänzt den
Künstler-Renamevertrag für die globale Videosuche auf beiden Plattformen: eindeutige
alte/neue Namen, stabile Pickeridentität, ursprüngliche Rohcredits und sichere
Rückkehr bei geänderter/fehlender Registry. Explizite Metadaten bleiben vor Titel-
Inference maßgeblich; Aliasrefresh verändert keine Playerauswahl. Kein zusätzlicher
Cloudzugriff oder Rollout. Gemeinsame Testdaten prüfen beide tatsächlichen nativen
Policies; Geräte-/UI-/Performanceabnahme und gesamte App-Parität bleiben getrennt.

## Fortsetzung: Künstlernamen ohne verlorene Medien — lokal 04.11.2026

Das nächste begrenzte Paket trennt Anzeigenamen von stabiler Künstleradresse und
erhaltener Katalogidentität auf beiden nativen Plattformen. Songs/Videos/Provider-
und Release-IDs werden nicht aus einem neuen Anzeigenamen neu erzeugt. Eindeutige
Aliasresolver verbinden vorhandene Credits mit der jetzigen Seite; alte kanonische
Seeds erzeugen keine zusätzliche Kopie. Gemeinsame CAS-/Entwurfs-/Kontogrenzen bleiben.

Die optionale öffentliche History ist auf zwölf Namen begrenzt und wird aus dem
Rohstand erhalten. Lokale Rules schützen den bestehenden Präfix und sperren die
History für zugewiesene Editoren. Schema/Routing/Tests, Kosten-/Rolloutgrenze und
offene native/Providerabnahme stehen im [Paketnachweis](skydown-artist-rename-links-2026-11-04.md).
Keine Installation, Commit/Push oder Live-/Rulesänderung. Der vorherige Punkt
„Medienreferenzen bei Rename offen“ wird für diesen neuen nativen Pfad bearbeitet,
nicht als automatische Reparatur alter Cloudinhalte oder Gesamt-App-Abnahme erklärt.

## Fortsetzung: Künstler-Schreibwege und Bestellprotokolle — lokal 04.11.2026

Die zuvor offenen Datensatz-Schreibwege und Protokoll-Rückwege sind jetzt auf beiden
Plattformen gezielt umgesetzt. Bestehende Skydown-Arbeitsflächen, Eingaben, Aktionen,
Statuskomponenten und native Bestätigungen bleiben die gemeinsame Designsprache.
Das ist keine automatische Migration des gesamten Künstler-/Medienkatalogs.

### Für Nutzer und Owner

- **Artist-Seite entfernen:** Bestätigung nennt die tatsächlich geladene Seite und
  erklärt, dass Songs, Videos und Nutzerkonten nicht gelöscht werden; ein Standardprofil
  kann bestehen bleiben. Entfernen und Speichern schließen sich gegenseitig aus.
  Pending, unbestätigtes Ergebnis und bestätigte Entfernung sind getrennt. Alte
  Bestätigungen sperren keine inzwischen ersetzt geladene Version derselben Seite.
- **Anlegen, Speichern und Umbenennen:** Der Ausgangskontext wird vor dem Task
  eingefangen und vor IO/Feedback geprüft. Bestehende Dokument-ID bleibt bei reiner
  Profilpflege erhalten, auch bei Legacy-Aliassen. Neue Namen überschreiben keine
  belegten Zielseiten. Veraltete Quell-/Spiegeldaten ergeben einen Konflikt statt
  eines blinden Überschreibens; der Entwurf bleibt erhalten.
- **Bestellung pflegen:** Der bestätigte Hauptread/-write gibt die Arbeitsfläche
  frei, auch wenn die Protokolle noch laden. Historie und Admin-Zustellprotokoll
  lassen sich separat lesen, ohne Status, Kosten, Sendungsdaten oder Entwurf neu zu
  laden. Beide Autoprüfungen starten beidseitig unabhängig voneinander.
- **Abbruch/Rechtewechsel:** Alte Resultate, Fehler, Berechtigungsfehler und
  Busy-Abschlüsse gelangen nicht in einen neueren Anfrage-/Revisionskontext.
  Eine aktuelle Zugriffsverweigerung entzieht weiterhin private Daten. Unbestätigtes
  Speichern verlangt Neuabgleich statt automatischem Wiederholen; ein tatsächlich
  zurückgelieferter Speicherbeleg wird nicht nur wegen lokaler Cancellation verworfen.

### Für Entwickler

- Artist-Reader behalten den tatsächlichen Dokumentpfad und eine rein ephemere
  Raw-Baseline einschließlich unbekannter Felder und Timestamp-Nanosekunden.
  Typmarkierte, geordnete Fingerprints sind lokale Vergleichswerte, kein gespeichertes
  oder plattformübergreifendes Schemaformat. `mutationVersion` wird nicht persistiert.
- SDK-freie Mutationdriver lesen Quelle, Ziel und optionalen NICMA-Spiegel vollständig
  vor dem Staging. Native Firestoreadapter verwenden eine gemeinsame Transaktion
  für Rename/Source-Delete/Spiegel. Konvergentes No-write ist kein Nachweis, wer den
  Zustand ursprünglich geschrieben hat. Caller-Cancellation/Context werden vor,
  innerhalb und nach dem SDK-Aufruf geprüft; ein bereits erfolgter Commit wird damit
  nicht rückgängig gemacht.
- Separater Artist-Deletezustand und fokussierte UI-Leaves sichern Versuchstoken,
  gegenseitige Sperre und beobachtete Quellversion. Der kleine Swift-Commandrunner
  hält Kontextprüfung/Feedback außerhalb des großen Settingsroots. Neue Module
  erhalten eigene Budgets, bestehende Grenzen nicht erhöht. Settingsgrößen:
  iOS5676/5700, Android5919/5945; keine vollständige Root-Modularisierung behauptet.
- Bestellprotokolle besitzen eigene Anfrage-IDs und Busy-/Fehlerzustände, gebunden
  an Hauptoperation, Bestellrevision und Accountzugang. Androids Auth-/Ownerprüfung
  liegt in einem fokussierten Adapter hinter dem injizierten Zugang; Produktions-
  Denialklassifizierung unverändert, Tests verwenden einen reinen Speicherklassifizierer.

### Nachweise, Kosten und verbliebene Grenzen

Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/artist-orders-recovery/`.
Vollständiger unsigned iOS-Debugbuild, Android Debug-/Release-Kotlin und 38/38
gezielte JVM-Fälle in sieben Klassen bestanden, keine Fehler/Skips. Swift: echter
Bestellstore mit Speicherrepo/Auth-Shim, Artist-Draft/Delete/Command und tatsächlicher
Mutationdriver/Lease/Typed-Encoder bestanden. Neu: gezielter Artist-Mutationsguard;
alle 61 Quellguards, Apple-Ressourcensyntax und Diffprüfung bestanden. Bestehender
AppIntents-Metadatenhinweis bleibt nicht-blockierend; kein vollständiger Detekt-/
Remote-CI-/nativer SDK-Transaktions-/Rulesnachweis.

Kostenfolgen im Quellstand: zusätzliche Konsistenz-/Transaktionsreads und bewusste
Protokollprüfungen können Firebase-Nutzung verursachen; SDK-Retries ebenfalls. Keine
neuen Poller, Cloudjobs, Provider, Mindestinstanzen oder Abos. Tests verwenden nur
Speicherdaten. Es wurde nichts kostenpflichtig aktiviert; ein Eurodeckel wird nicht
aus diesen Tests abgeleitet.

Weiter offen: native Dialog-/IME-/Gesture-/Accessibility-Abnahme, tatsächliche
SDK-/Rules-/Mehrgeräte-Konflikte, Legacydatensätze ohne regelkonforme Zeitfelder,
Migration von Song-/Video-/Creditreferenzen bei echter Künstlerumbenennung und die
geerbte unterschiedliche Unicode-64-Namenseinheit. Kanonische Standardprofile werden
nicht durch Entfernen gespeicherter Seitendaten dauerhaft aus dem Universum gelöscht.
Cloudtitel-WIP und reale Kosten-/Briefingquellen bleiben außerhalb dieses Pakets.
Nur lokal auf Yotta/main: kein Commit/Push, Installation, Server-/Rules-/Store-Rollout
oder echte Künstler-/Bestell-/Zahlungsänderung.

## Fortsetzung: Arbeitsräume und Owner-Rückwege — lokal 04.11.2026

Vier weitere Flüsse auf beiden Plattformen umgesetzt, keine weitere Änderung am
akzeptierten Rive-Einstieg oder an den Weltfarben. Bestehende Workspace-/Quiet-/
Eingabe-/Fehlerkomponenten verbinden die öffentlichen Anfragen und die Verwaltung.

### Für Nutzer und Owner

| Ablauf | Konkrete Korrektur | Bewusste Grenze |
| --- | --- | --- |
| Mitteilung → Ziel → zurück | Separater Lesestatusfehler blockiert ein bereits autorisiertes Ziel nicht mehr endgültig: einmalige sichtbare Auswahl „Ziel öffnen“/„In Übersicht bleiben“. Android behält Filter/Kategorieansicht beim Gesprächsrückweg und verbraucht dieselbe Start-Event-ID nur einmal | Kein falscher Gelesenstatus, keine neue Push-/Serverfreigabe; Kontowechsel/Schließen entfernt private Zustände und ausstehende Ziele |
| Artist-Metadaten pflegen | Dirty-Felder bleiben bei Refresh erhalten; saubere Felder aktualisieren sich einzeln. Ein Save wird synchron reserviert, abgewartet und nur im Ursprungskonto bestätigt. Pending, unbestätigtes Speichern und ungespeicherte Änderungen sind sichtbar | Kein atomarer Rename-/Mehrgeräte-/Deletevertrag. Geerbte Namensgrenze: Swift-Grapheme und Kotlin-UTF-16 sind noch nicht identisch |
| Manuelle Bestellabwicklung | iOS überschreibt beim Wiedererscheinen nicht automatisch den Entwurf. Android-Schließen oben erreichbar, IME wird beendet; Verwerfen bestätigt nur den aktuellen Bestell-/Editor-Kontext und konsumiert den Dialog genau einmal | Status-, Kosten-, Zahlungs- und Produktionsautorität unverändert. Androids separate Historien-/Zustellstatusaktualisierung ohne Draftverlust bleibt offen |
| Studio → Projektanfrage | Kompakter Studio-Arbeitsauftakt, klar benannte Pflichtfelder, nächste fehlende Eingabe und Nichtbuchungs-Hinweis. Fehler an E-Mailfeld, gleiche lokale Prüfung, Tastaturabschluss/Android-IME-Abstand | Keine Buchung oder Zahlung. Fehler/Abbruch behält Entwurf und Kalkulation; unerwartete aktuelle Android-Cancellation hält den Screen nicht mehr dauerhaft gesperrt und sendet nicht automatisch erneut |

### Für Entwickler

- Mitteilungsstore/-ViewModel prüfen Konto, Login-Epoch und lokale Generation vor
  Resultat, Fehler, Busy-Abschluss und Navigation. Bestätigte Zielauflösung und
  Lesebestätigung sind getrennt. Pending-Ziele werden beim Konsum/Dispose gelöscht.
  Die Android-Rückkehrsicherung gehört nur zur aktuellen UID/Epoch, nicht zum Appglobalcache.
- Artist-Draftpolicy ist SDK-frei, mit fokussiertem Compose-Saveable-Adapter. Stabile
  UID/Epoch/Slug-Identität statt Refreshdaten als View-ID. Save-Callbacks sind awaited;
  reine Sichtbarkeit startet keinen Auftrag neu. Die Rootadapter behalten den synchron
  erfassten Ursprungskontext vor IO und vor Feedback. Erzeugung bleibt unverändert.
- Zwei kleine SDK-freie Editor-Lifecycle-/Aktionspolicies sichern Initialload und
  Verwerfen. Keine fachliche Statusentscheidung im neuen UI-Helfer.
- Studio-Readiness ist SDK-frei. Das bestehende Backend-E-Mail-Muster wird mit
  expliziter ECMAScript-Whitespace-Menge statt unterschiedlicher nativer `\s`-Klassen
  gespiegelt; das ist keine Zustell-/Eigentumsprüfung. Grundlage:
  [ECMAScript White Space und Line Terminators](https://tc39.es/ecma262/multipage/ecmascript-language-lexical-grammar.html#sec-white-space).
  Der gemeinsame Swift-Premiuminput erhält lediglich den bereits bestehenden
  Fehler-Surface-Slot als optionalen Parameter; Validierung bleibt beim Feature.
- Neue Module haben eigene Größen-/SDK-Grenzen; bestehende Limits nicht erhöht.
  Settingswurzeln: iOS5699 unter5700, Android5919 unter5945. Das sind weiterhin
  Legacywurzeln, keine abgeschlossene Gesamtmodularisierung.

### Nachweis und Betriebsstatus

Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/owner-flow-continuity/`.
Vollständiger unsigned iOS-Debugbuild, Android Debug-/Release-Kotlin sowie 30/30
ausgewählte JVM-Fälle in fünf Klassen bestanden, keine Skips/Fehler. Gezielte Swift-
Prüfungen: tatsächlicher Notificationstore mit Speicheradapter, Artist-Draftpolicy,
Produktionsanfrage-Store (12 Assertions), Fulfillment-Initialload (8 Assertions)
und Kontakt-Readiness einschließlich aller 25 Server-Whitespace-Zeichen bestanden.
Alle 60 Quellguards, Apple-Ressourcensyntax und Diffprüfung bestanden. Der bestehende
AppIntents-Metadatenhinweis bleibt nicht-blockierend; vollständiges Detekt/Remote-CI
nicht ausgeführt oder als grün ausgegeben.

Nur lokal auf Yotta/main, kein Commit/Push, keine Installation oder Liveänderung.
Keine echten Daten, Accounts, Nachrichten, Anbieteraufrufe, Käufe oder Kostenaktivierung.
Die Prüfungen belegen Zustandspolicies und injizierte Speicherpfade, keine native
Gesture-/Sheet-/Keyboard-/Accessibility-/Frame-/Providerabnahme. Acht Gesamtpakete,
Cloudtitel-WIP und echte Kosten-/Briefingquelle bleiben separat offen.

## Fortsetzung: zusammenhängende Übergänge — lokal 04.11.2026

Diese Fortsetzung verbindet Medien, Einkauf, Arbeitsräume und Navigation. Sie ist
kein Ersatz für die acht noch abzunehmenden Produktpakete unten. Rive-Asset,
akzeptierte Weltfarben, Zahlungs-/Rechte-/Serverautorität bleiben unverändert.

### Für Nutzer

- **Rückwege:** Android schließt verschachtelte Arbeitsansichten beim Zurückgehen,
  statt die darunterliegende Ansicht nochmals nach oben zu präsentieren. iOS kann
  eine veraltete Szenen-Einblendung nach schnellem Wechsel/Verlassen nicht nachholen.
  Reduzierte Bewegung zeigt im neuen Szenen-/Navigationspfad sofort den Endzustand.
- **Film:** Ein erneuter Tipp auf das gewählte Video führt beidseitig wieder zum
  Player. Android pausiert dafür nicht den bereits gewählten Film. Titel, Credits
  und optionale Notizen liegen unter dem Player statt über seinen Bedienelementen.
- **Merch:** Die bisher weit unten versteckte Android-Kaufaktion liegt jetzt in
  einer festen, separat scrollbar begrenzten Leiste. iOS erhält ebenfalls einen
  begrenzten Überlaufpfad. Auswahltexte dürfen umbrechen; Menge, Stückpreis und
  Summe sind gemeinsam sichtbar. Ohne eindeutige Auswahl wird kein Ersatzpreis
  als konkretes Angebot dargestellt. Ein bekannter Preis bleibt auch bei pausiertem
  Shop sichtbar; das ist ausdrücklich keine Kauffreigabe.
- **Support/Konto:** Pflichtfelder, Überlängen und nächste Eingabe sind direkt
  erklärt. Entwurfshinweis verspricht nur Erhalt in der vorhandenen Übersicht,
  keine Neustart-/Cloudsicherung. Android-Profilfelder nehmen während des eigenen
  Speicherns wie iOS keine neueren Eingaben an, die der alte Abschluss verdecken könnte.

### Für Entwickler

Die alten Swift-Einblendungsduplikate und Android-Routenanimationen wurden aus
den globalen Layout-/Appwurzeln in fokussierte UI-Adapter und SDK-freie Policies
ausgelagert. Swift nutzt strukturierte, nach Trigger abbrechbare Tasks plus
Revisionstickets, ohne Timer, View-Neumontage oder künstliche Navigationwartezeit.
Android trennt Richtungsentscheidung von nativer Animation und berücksichtigt
Push/Pop ausdrücklich. Die Leisten erhalten nur Darstellungswerte/Callbacks;
der iOS-Viewport misst genau einen erhaltenen Footer, keine unsichtbare Kopie.
Neue Module haben eigene 60-/100-/120-Zeilenlimits; kein bestehendes Limit erhöht.

### Für Product Owner: Nachweise und Grenzen

Erlaubt waren ausschließlich lokale Zustandsprüfungen mit simulierten Daten.
Keine Installation, Commit/Push, bezahlte Aktivierung oder Liveänderung. Keine
neuen Datenabfragen, Bilderdownloads, Modelle, Zahlungen, Pushs oder Bestellungen.

Nachweise unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/connected-transitions/`:

- Swift-Produktionspolicy: Anfang/Wechsel, A→B→A, Abbruch, Inaktivität und reduzierte
  Bewegung bestanden. Bestehende Produktions-Medien-/Katalogbesitzer samt
  Speichertransport prüfen Rückkehr, Auswahl, Fehler/Wiederholung und Listenerabbau.
  Support-Eignung prüft inklusive UTF-16-Grenzen, leere Eingabe und Busy-Zustand.
- Android: 54/54 Fälle in acht ausgewählten JVM-Klassen, keine Fehler oder Skips;
  darunter sieben neue Navigationspolicytests sowie bestehende Medienauswahl-,
  Player-, Varianten-, Warenkorb- und Supportregressionen. Kein nativer UI-Test.
- Android Debug-/Release-Kotlin erfolgreich (`android-build-tests-final.log`).
  Vollständiger unsigned iOS-Debugbuild nach der letzten Viewportkorrektur
  erfolgreich (`ios-build-final.log`); bestehender nicht-blockierender
  AppIntents-Metadatenhinweis bleibt. Alle 60 Quellguards, Apple-Ressourcensyntax
  (`quality-final.log`) und `git diff --check` bestanden. Kein vollständiger
  Detektlauf oder Remote-CI-Erfolg für fremden WIP behauptet.

Noch offen: tatsächliche Animation/Renderframes, VoiceOver/TalkBack, Tastatur,
Extremschrift/Querformat und beide echten Player-/Kauf-Rückwege auf Geräten.
Keine Pixel-1:1-, Instantchat-, Kosten- oder Gesamtfertiggarantie. Bestehende
Cloudtitel-WIP-/Detektpunkte und echte Billing-/Briefingquellen bleiben getrennt offen.

## Aktuelle appweite Runde — 04.11.2026

Auf die ausdrückliche Klarstellung „Es geht um die gesamte App“ gemeinsam an
öffentlichen Inhalten, Einkauf, Werkzeugen und Betrieb gearbeitet. Der vom Owner
akzeptierte Rive-/Home-Einstieg bleibt in dieser Runde unverändert. Die acht Pakete
unten sind der Gesamtauftrag; keine einzelne Chat- oder Motion-Komponente ersetzt ihn.

| Bereich | Tatsächlicher Stand dieser Runde | Verbleibender nächster Nachweis |
| --- | --- | --- |
| Einstieg, Home, Navigation, Tour | Akzeptierte filmische Richtung und Rive-Pilot erhalten; keine neue Intro-Wartezeit oder globale Effektlage | Zusammenhängende Gerätebilder, erste nutzbare Aktion und Rückkehr nach Unterbrechung |
| Musik, Künstler, Film | Hörbühne nennt das Werk mit erhaltenem Artistcredit; externer Spotifyweg nachrangig. Film beginnt ohne Android-Verwaltungszählkarten; CMS-Inhalte und alle drei Bereichsziele erhalten | Tatsächliche Provider-/Player-/Rückkehrfälle und paarweise native Sichtprüfung |
| Pieces und Kauf | Factual Katalogbilder beidseitig ohne zusätzliche Bildabdunklung, Android ohne Silhouettenbeschnitt; expliziter Varianten-Einstieg, ruhigere Name-/Preis-Hierarchie im Detail | Jede tatsächliche Livefarbe/-größe, Bilderzuordnung, Warenkorb-/Checkout-Rückkehr, Bestellbegleitung |
| Chat, Support, Mitteilungen | Vorangegangener Messenger-/RAM-/Ladepass integriert und nicht überschrieben; Haupt-/Benachrichtigungseinstieg bleiben verbunden | Die neue Chatansicht ist noch nicht installiert; zwei Geräte, reale Startzeit, Hintergrund und Zustellung |
| KI, Agent und Workflows | Öffentliche Phasen heißen in DE/EN Auftrag/In Arbeit/Ergebnis; Android-Farbe ist von übersetztem Text entkoppelt. Keine pauschale 30-Tage-Memorybehauptung, Statusdetail wird nicht auf eine Zeile abgeschnitten | Tatsächliche Eingabe → Vorschlag → Bestätigung → Ausführung, verlässliche Entitlements/Kosten und alle weiteren Sprachen |
| Studio und Kontakt | Titel, Tagline, Foto und Credits erhalten; vollständige Biografie beidseitig optional aufklappbar, nächste Aktion früher erreichbar | Native Aufklapp-/Fokus-/Kontaktwege und korrekte Inhalte/Partnercredits |
| Profil und Einstellungen | My account/My tools/Administration bzw. Mein Konto/Meine Werkzeuge/Verwaltung angeglichen. Anbieterkennung ohne Aktivnachweis neutral benannt; Kontoüberschriften kompakter | Vollständige Daten-/Featureparität der Abostatuswerte, native Profil-/Speicher-/Restorefälle |
| Owner und Verwaltung | Gemeinsame kompakte Workspace-Rolle statt großer Editorialtypografie für Editorauftakte; zwei gezielte Android-Quiet-Flächen. Managed-Accountheader als Value-only-Leaf extrahiert | Alle tatsächlichen Rollen-/Konflikt-/Preis-/Kosten-/Briefingwege samt Rechtewechsel und Quellenfrische |

### Für Nutzer: einheitliche Bedienung, passende Bereichsidentität

Markenszenen behalten ihre Displaytypografie. Arbeitsauftakte verwenden nun bewusst
eine kleinere, native Leseschrift, weniger Einzug und Abstände, dieselbe Bereichsfarbe
und weiterhin vollständig umbrechende Texte. Nachrichten, Produktansichten und
Ownerformulare erhalten jeweils die ihrem Zweck passende Hierarchie. Kein Bereich
wird durch eine neue Animation oder ein zusätzliches Technikmenü ersetzt.

Konkret verbessert wurden Musikbühne, Videoauftakt, Studiobiografie, Katalogzeile,
Produktkopf, Agentzustand, Profilstatus, Settings-Navigation und Ownerauftakte.
Aktive Künstler-/Werk-, Varianten-/Größen-, Warenkorb-, Account- und Rechtezustände
wurden durch diese Präsentationsrunde nicht neu berechnet oder auf den Server geschrieben.

### Für Entwickler: vorhandene Komponenten, explizite Rollen

- `SkydownWorldSectionHeader` hat auf SwiftUI und Compose die Rollen `editorial`
  und `workspace`. Default bleibt Editorial. Vier neue gepaarte Tokens:
  Workspace-Inset16, Abstand8, Lichtlinie24, Titel18,5. Normale Beschreibungen bleiben
  lesbar mit dem vorhandenen Bodyfont; keine neue Schrift oder Effektbibliothek.
- `SkydownWorkspaceHeader` wählt Workspace explizit. Die Quellsuche findet diese
  Familie in 14 konsumierenden Featuredateien beider Plattformen (plus Definition).
  Zusätzlich verwenden Settings-Hero, verwaltetes Konto und Ownerübersicht die Rolle.
  Das ist Komponentenreichweite, keine Abnahme von 14 vollständigen Bildschirmflüssen.
- Fehlende Footer erzeugen keinen zusätzlichen leeren Inhalts-/Abstandsslot.
  Titel-Semantik, IDs, Hell/Dunkel, umbrechende Texte und Reduce-Motion-Gates bleiben.
- Android `SettingsAdminAccountHeader.kt` erhält nur sieben Werte; keine Rollen-/
  Speicherentscheidung oder SDK-Initialisierung. Der Settings-Root sinkt auf 5906
  Zeilen und bleibt unter dem bestehenden 5945-Ratchet. Keine Limits erhöht.
- Öffentliche Medienänderung: sechs Präsentationsdateien. Shopänderung: vier
  Präsentationsdateien. Keine neuen Bilder/Downloads, RPCs, Player oder Dauerloops.
- Android-Profil kann aus einer Providerkennung keinen aktiven Abovertrag ableiten.
  Es zeigt dort nur „Anbieter verknüpft“. iOS behält seine vorhandene Aktivprüfung
  und zeigt eine sonstige Verknüpfung ebenfalls neutral. Keine neue Kauf-/Zugriffsautorität.

### Für Product Owner: Zustand, Kosten und Freigabe

Lokal auf Yotta/main, kein Commit/Push, Installieren, Store-/Server-/Rules-Rollout
oder kostenpflichtige Aktivierung. Preise, Variantenfreigaben, Zahlungs-/Bestellstatus,
Budgetgrenzen, Kostenquellen und Rollen wurden nicht verändert. Fehlende Rechnungs-/
Billing-/Liveinhalte bleiben offene Facharbeit, keine visuell versteckten Nullwerte.

Nachweise unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/whole-app-world/`:

- `ios-build-final.log`: vollständiger unsigned iOS-Debugbuild erfolgreich.
- `android-build-final.log`: Android Debug- und Release-Kotlin erfolgreich.
- `source-final.log`: 60 lokale Quellguards und Apple-Ressourcensyntax erfolgreich;
  neue Rollen-/Token-/Sprach-/Statusgrenzen ergänzt. Frühere Zwischenprüfung fand
  das Settings-Zeilenlimit; die echte Komponentenextraktion schließt es ohne Limiterhöhung.
- `git diff --check` erfolgreich. Keine neuen funktionalen Testsuiten ausgeführt;
  die zuvor ausdrücklich erlaubten Chat-Speichertests sind im
  [separaten Chatbericht](skydown-chat-messenger-startup-2026-11-04.md) dokumentiert.

Nicht abgenommen: sämtliche nativen Zustandsbilder/Gesten, Screenreader/Keyboard,
Kontrast-/Energie-/Leistungsmessung, echte Käufe/Provider, aktuelle Katalogvollständigkeit
und echte Billingwerte. Keine pauschale 1:1-, Premium-, Kosten- oder Fertiggarantie.
Die bestehenden Cloudtitel-WIP-Punkte werden durch diese visuelle Runde nicht geschlossen.

### Nächste zusammenhängende Pakete

1. **Referenzzustände durchziehen:** Einstieg → Musik → Artist → Video und Kollektion
   → Variante → Warenkorb einschließlich Auswahl, Rückkehr, leer/gesperrt und Fehler;
   vorhandene Stateverträge behalten, tatsächliche native Ansichten vergleichen.
2. **Arbeitsräume abschließen:** Chat/KI/Agent/Workflows, Konto und Ownereditoren mit
   derselben verständlichen Aktionshierarchie, aktuellen lokalen Entwürfen und klarer
   Trennung aus Vorschlag, Speicherbestätigung und ausgeführter Aktion.
3. **Inhalt und Betrieb verifizieren:** vollständige eigene Artist-/Medienzuordnungen,
   Merchbilder/Farben, Versand-/Rechnungs-/Pushwege und echte Kosten-/Briefingquelle.
   Live-/kostenpflichtige Freigaben bleiben jeweils gesondert.
4. **Gesamtabnahme und Hygiene:** Native Sicht-/Flowmatrix, Modularität und verbleibende
   Legacywurzeln; erst danach beauftragtes Sichern/Installation/Update. Ein grüner
   Quellguard ist kein Ersatz für diese Abnahme.

## Ergebnis

Die gesamte App gehört zum Auftrag: Marke, Bedienung, Zustände, Rückwege, Barrierefreiheit und Wartbarkeit auf beiden Plattformen. Kleine Komponentenpakete sind Umsetzungsschritte, keine abgeschlossene Modernisierung. Der Experience-Masterplan bleibt die Gestaltungsgrundlage; diese Liste macht die verbleibende Lieferung explizit.

## Acht zusammenhängende Pakete

| Paket | Umfasst | Noch erforderliche Abnahme |
| --- | --- | --- |
| Ankommen | Launch, Einstieg, Home, Anmeldung/Registrierung, Hauptnavigation, optionale Tour | Nutzbare erste Aktion, Gast-/Kontofluss, kein erzwungener Film, keine überdeckten Steuerelemente, sinnvolle Rückkehr |
| Musik | Einstieg, Suche, Künstler, Werk, kompakte Wiedergabe | Auswahl und Hörposition erhalten; Pause, Fehler und Laden unterscheiden; keine konkurrierenden Player |
| Film und Netzwerk | Videoauswahl, Kategorien, Player, Credits, Kollaborationen | Entfernte Inhalte ehrlich behandeln; Kontext und Filter beim Zurück erhalten; keine falschen Künstlerzuordnungen |
| Pieces und Kauf | Katalog, Varianten, Größenhilfe, Menge, Warenkorb, Checkout, Bestellungen | Jede angebotene Variante bedienbar; passende Bilder oder ehrlicher Hinweis; Abbruch und unklare Zahlung sicher fortsetzen |
| Kommunikation | Chatliste, Gespräch, Support, Meldung/Blockierung, Benachrichtigungen | Entwurf und Verlauf bei Reconnect; zugänglicher Composer; keine erfundene Online-/Push-/Zustellbestätigung |
| KI und Aufgaben | Chat, Verlauf, Agent, Workflows, Kontingente und Hilfe | Klarer Nutzen statt Technikmenü; Vorschlag, Bestätigung und tatsächliche Ausführung trennen; Budgetfehler verständlich |
| Studio und Kontakt | Leistungen, NICMA, Arbeiten, Kalkulator, Anfragen, Socialziele | Verantwortlichkeiten und nächster Schritt erkennbar; Kalkulation transparent; Anfrage nicht als gebuchten Termin ausgeben |
| Konto und Betrieb | Profil/Galerie, Einstellungen, Datenschutz/Impressum, Ownereditoren, Rollen, Abos/Restore, Briefing, Kosten | Rechte-/Kontowechsel absichern; private Kosten privat halten; Konflikt und fehlende Messwerte sichtbar statt falschem Erfolg/Null |

Alle Pakete sind offen, bis ihre jeweiligen Nachweise vorliegen. Bereits kompilierte Einzelverbesserungen sind in der Umsetzungsliste dokumentiert, ersetzen diese Abnahme aber nicht.

## Gemeinsame Grundlage für alle Pakete

1. **Drei Flächenrollen:** Filmische Bühne für Marke und tatsächliche Arbeiten; ruhige Leseflächen für Nachrichten/Zustände; präzise Arbeitsflächen für Eingabe und Ownerpflege. Nicht jeder Screen wird zur gleichen Fotokarte.
2. **Interaktionen:** Erkennbarer Hauptzweck, native Berührung und Abbruch, eindeutige Auswahl, keine zusätzliche Geste über vorhandenem Button. Bewegung erklärt Übergänge, nicht eine künstliche Aktivität.
3. **Zustandsvertrag:** Start, Laden, leer, Inhalt, Fehler, Wiederholung, gesperrt, Erfolg und Rückkehr nach Unterbrechung je Fähigkeit prüfen. Erfolg erst nach fachlicher Bestätigung.
4. **Lesbarkeit:** Skalierende Schrift, umbrochene Labels, ausreichende Touchflächen, Tastatur-/Screenreaderbedienung, Hell/Dunkel sowie reduzierte Bewegung/Transparenz prüfen. Farbton allein erklärt keinen Status.
5. **Technik:** Bestehende SwiftUI-/Compose-/KMP-Grenzen; gemeinsame Tokens statt Kopien von Geschäftsregeln. Kein neuer Player/Listener/Modellaufruf für Dekoration. Keine kostenpflichtige Infrastruktur durch Designarbeit.

## Ursprüngliches Grundlagenpaket vom 01.11.2026

- Android bekommt eine explizite ruhige Panelrolle neben der bisherigen filmischen Rolle. Standard bleibt filmisch; öffentliche Szenen werden nicht pauschal entkräftet.
- Die gemeinsame Android-Statuskomponente nutzt jetzt ruhige Leseflächen wie ihr iOS-Gegenstück. Die Quellsuche findet 79 Vorkommen inklusive Definition, verteilt u. a. auf Profil, Support, KI, Shop, Mitteilungen und Ownereditoren. Das ist Reichweite einer gemeinsamen Komponente, keine Abnahme von 79 Bildschirmzuständen.
- Gemeinsame Android-Eingaben erhalten ruhige Flächen, durchgehende Fokus-/Fehlerkontur statt einer teilweise farbigen Dekorkante und umbrechende Standardlabels. Native Editable-Text-Semantik bleibt erhalten; vorhandener Labeltext und tatsächlicher Fehlertext werden zusätzlich zugänglich gemacht. Die Komponente kommt in 28 UI-Quelldateien inklusive Definition vor.
- Supportanfragen werden auf beiden Plattformen als ruhige Arbeitsflächen behandelt; die lokale Kontakt-/Adresssicherung im Android-Warenkorb ebenfalls. Fachaktionen und Speicherung bleiben unverändert.

## Was noch nicht nachgewiesen ist

Keine neue Vollsichtung jeder einzelnen View, kein visueller Vollabgleich aller Screens, keine neue native End-to-End-, Screenreader-, Kontrast- oder GPU-Messung. Androids neue Quiet-Rolle implementiert nicht automatisch das iOS-Systemverhalten für erhöhten Kontrast/Reduce Transparency. Hartcodierte Texte und Legacy-Wurzeln bleiben eigene Arbeitspakete. Diese Punkte werden nicht durch einen grünen Quellguard geschlossen.

## Arbeits- und Freigaberegel

Lokal auf Yotta/main, Änderungen des Owners erhalten. Pro Paket tatsächliche Änderungen, Kompilierung, erlaubte statische Prüfungen und Restpunkte dokumentieren. Neue funktionale Tests nur nach entsprechender Freigabe. Installation, Commit/Push, Store- und Serveränderungen bleiben außerhalb dieses Auftragsstands.

Nachweise und aktueller Gerätestand: [Umsetzungsliste](../modernization-execution-checklist.md). Gestaltungsgrundlage: [Experience-Masterplan](SKYDOWN_EXPERIENCE_MASTERPLAN_2026-11-01.md).
