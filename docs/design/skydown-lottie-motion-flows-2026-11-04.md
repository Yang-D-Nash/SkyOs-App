# Skydown: Lottie-Motion und Flowkontrolle — 04.11.2026

Aktuelle Fortsetzung: [Nutzerchat und KI-Motion](skydown-conversation-motion-2026-11-04.md)
mit kompakteren Statusflächen, ruhigeren Streams und gezielter nativer Paritätskorrektur.

## Folgepass: Lichtauftritt, Musiktransport und echte lokale Erfolgsmomente

Auf den Auftrag „weiter besser krasser“ lokal umgesetzt, weiterhin ohne Installation, Push
oder Liveänderung:

- **Licht mit Tiefe:** Der vorhandene Horizon-Cue erhält eine tiefer versetzte Reflexion und
  einen einmaligen Lichtzug. Der Zug ist im Ruheframe wieder unsichtbar. Sechs Vektorlayer,
  keine Partikel, Blur-/Shader-/Maskenstapel oder zusätzliche Animation im Leerlauf.
- **Größere Bühne:** Im Einstieg liegt der Cue jetzt in der Fotobühne statt in einem kleinen
  Feld hinter dem Logo. Auf Home bildet er eine endliche Lichtsignatur unter der Brandzeile.
  Ausschließlich dieser abstrakte Lichtstreifen darf sich horizontal anpassen (`scaleToFill` /
  `FillBounds`); Logo, Schrift und Statussymbole behalten ihre Proportionen. Der Quellreview
  fand die vorherige AspectFit-Begrenzung trotz FullWidth-Layout, die damit gezielt behoben ist.
  Die zusätzliche Light-View belegt keine neue Inhaltszeile oder Interaktionsfläche.
- **Konsistenter Musiktransport:** Reine Swift-/Kotlin-Darstellungspriorität `Failed → Paused →
  Playing → Pending → Idle`. Genau ein Player im festen 28×20-Slot; Pause bleibt statisch.
  Das redundante Android-`waiting`-UI-Argument wurde entfernt, ohne die Session zu ändern.
  Beschriftung, Aktion und Cue werden nicht mehr aus unterschiedlichen Warteflags abgeleitet.
  Die Mini-Leiste reserviert bei normaler Schrift zwei Statuszeilen, Accessibility darf wachsen.
  Nur Text/Aktionssymbol wechseln weich, Reduce Motion schaltet unmittelbar um; laufende
  Signal-/Pending-Player werden nicht überblendet oder übereinander gehalten.
- **Warenkorb-Rückkehr:** Ein neues rein präsentatives Gate lässt ein initial/restauriert
  dargestelltes `Added` statisch. Sichtbar beobachtetes `Idle`/Fehler/`Adding` armiert eine
  nachfolgende lokale Erfolgsanimation. Das funktioniert auch für synchrones `Idle → Added`,
  wenn `Adding` keinen eigenen Renderframe erhält. Verlassen entwaffnet die Darstellung.
  Keine Bestell-/Zahlungsautorität, neue Add-ID, Persistenz oder Datenmigration.
- **Modularität:** Native `HomeBrandSignature` und `MusicPreviewActivityIndicator` als fokussierte
  Leaves, reine testbare Präsentationspolicies; neue 60-Zeilenbudgets. Die bestehenden 120-Zeilen-
  Budgets der kompakten Musikzeilen wurden nicht erhöht.

Nachweise dieses Folgepasses:

- **35/35 gezielte Android-JVM-Tests**, keine Fehler/Skips: Warenkorb-Motiongate 7,
  Musikdarstellung 3, Lottie-Playbackpolicy 7, injizierte Musiksession 18. Keine echten Streams,
  Konten, Nachrichten, Käufe oder Provideraufrufe.
- Swift-Produktionspolicies erfolgreich: 16 Musikzustandskombinationen plus siebenteilige
  Zustandsfolge/Aktionssymbole; Warenkorb-Erfolg/Fehler/Remount/Rückkehr gemeinsam mit endlichem
  Playback; 64 Lottie-Kombinationen plus Lebenszyklusfolgen. Keine nachgebaute Testentscheidung.
- Vollständiger unsigned iOS-Debugbuild erfolgreich; Android-Kotlin/Ressourcen/Asset-Merge und
  Detekt erfolgreich. Alle 58 Quellchecks plus Apple-Ressourcensyntax bestanden. Das sind keine
  nativen Renderer-, Gesten-, Screenreader- oder Performancebeweise.
- Sechs gebündelte/verlinkte Ressourcen und beide Lizenztexte mit dem Quellstand verglichen;
  Artwork jetzt **21.617 Bytes pro Plattform** (vorher 19.553), weiterhin unter 24 KiB.
  Runtime-/Appgröße ist darin nicht enthalten. Keine zusätzliche Abhängigkeit oder laufender
  Dienst wurde eingerichtet.

Logs auf SSD: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/lottie-followup/`, insbesondere
`ios-build.log`, `android-tests-build.log`, `source-guards.log`, `music-activity.log`,
`cart-confirmation.log` und `playback-policy.log`.

Erneut geprüfte Primärreferenzen, nicht als Beweis für die eigene Implementierung:
[Apple Motion](https://developer.apple.com/design/human-interface-guidelines/motion),
[Compose Animation](https://developer.android.com/develop/ui/compose/animation/quick-guide),
[Airbnb Lottie Compose](https://github.com/airbnb/lottie/blob/master/android-compose.md).
Gestaltungsentscheidung: endliche, zustandsbezogene Rückmeldung und getrennte dekorative
Darstellung; keine künstliche Wartezeit oder simulierte Fortschrittswerte.

## Ziel und tatsächlicher Umfang

Lottie wertet konkrete Rückmeldungen auf, ohne die Skydown-Lichtwelt durch beliebige
Fremdanimationen zu ersetzen. Bedienung, Text, Auswahl und echte Featurezustände bleiben
maßgeblich. Dieser Durchgang ergänzt die vorherige
[appweite Flowprüfung](../quality/whole-app-flow-audit-2026-11-04.md) um Motion-Parität und
Wiederaufnahme. Er ist keine vollständige native oder pixelgenaue Abnahme der gesamten App.

Nur lokale SwiftUI-/Compose-Arbeit auf der SSD. Keine Installation, Git-Sicherung/Push,
Server-/Storeänderung, echte Nachricht, Zahlung, Modellausführung oder Aktivierung eines Dienstes.
Die vorherigen funktionalen Korrekturen bleiben erhalten; dieser Pass ändert keine Datenmodelle,
Abrechnung, Kontingente, Rollen oder Speicherpfade.

## Für Nutzer: Rückmeldung mit einer eindeutigen Bedeutung

| Bereich | Sichtbare Rückmeldung | Fehler, Rückkehr und Grenzen |
| --- | --- | --- |
| Einstieg/Home | Einmaliger Licht-Horizont in der Fotobühne bzw. unter der Home-Signatur | Keine zusätzliche Einstiegslänge, kein blockierendes Intro; nicht der statische OS-Launchscreen |
| Musik | Signal bei tatsächlicher Wiedergabe, Pending bei echtem Laden, Attention bei Fehler; Pause statisch | Vorschauzeilen reservieren 28 × 20 Punkte; Titel springen bei Play/Pause nicht. Keine verdeckten oder überlappenden Aktivitätsloops |
| Video/Medienübergabe | Vorhandene native Auswahl-/Playerzustände bleiben maßgeblich | Kein Lottie-Erfolg für einen externen Stream. Auswahl-/Rückkehrlogik wird nicht aus der Animation abgeleitet |
| Shop/Warenkorb | Kurze Bestätigung nach lokal bestätigtem Hinzufügen; Aufmerksamkeit bei echtem Fehler | Keine Aussage über Bezahlung, Bestellannahme oder Versand. Text, bisheriger Warenkorb und vorhandene Aktionen bleiben erhalten |
| Checkout | Vorhandene servergebundene Zustände | Keine neue Erfolgsanimation aus Rückkehr-URL oder Checkoutstart. Diese Pfade sind im vorherigen Commerce-Audit getrennt geprüft |
| Nutzerchat | Pending bei bestehendem Verbindungs-/Sendezustand; ruhiger Hinweis bei Verbindungsfehler | Ein gleich großer Indikator statt übereinander ausgeblendeter Player. Keine erfundene Zustellung, Tippanzeige, Onlinepräsenz oder Fortschrittszahl; Wiederholen bleibt direkt bedienbar |
| KI/Agent | Pending nur bei bestehenden aktiven Arbeitsphasen; Aufmerksamkeit nur bei nichtladendem Fehler | Sperren, Bestätigungsanforderung und Abschluss behalten ihre Bedeutung. Keine Animation behauptet einen gespeicherten Workflow oder abgeschlossene Zahlung |
| Optionale Tour | Orientierung pro Schritt/Session; Bestätigung des Tourendes | Schließen/Überspringen bleibt möglich. Keine echte KI-/Workflowausführung, kein neuer schwebender Balken und keine Feldüberdeckung |
| Formulare, Konto und Ownereditoren | Vorhandene native Controls und Statuskomponenten | Keine pauschale Ersetzung durch Lottie. Standardindikatoren bleiben erhalten, sofern ein Consumer den neuen Präsentationsslot nicht ausdrücklich nutzt |

Die Animationen sind dekorativ: keine eigenen Touchziele oder Screenreaderansagen. Lesbarer
Text, Beschriftung, Fehlermeldung und Wiederholungsaktion gehören weiterhin dem jeweiligen Feature.

## Für Entwickler: gemeinsamer Motionvertrag

Beide Plattformen nutzen dieselben Entscheidungseingaben: `active`, `visible`, `foreground`,
`suppressed` sowie Wiederholung/Verbrauch des endlichen Cues.

1. Nicht sichtbar oder nicht im Vordergrund: **Pause**, momentane Darstellung erhalten.
2. Sichtbar, aber inaktiv, Bewegung reduziert oder Energiesparen: **statische Ruheposition**.
3. Ein endlicher Cue gilt nach statischer Darstellung oder regulärem Abschluss als verbraucht.
   Das spätere Ausschalten von Reduce Motion/Energiesparen löst ihn nicht überraschend erneut aus.
4. Wiederholende Aktivitätscues dürfen nach einer Pause/Ruheposition fortsetzen; ihre echte Phase
   bleibt getrennt von der angezeigten Ruheposition erhalten.
5. Neue Cueidentität setzt Player/Policy zurück. iOS schützt alte Abschlusscallbacks zusätzlich
   über Cueart und Wiedergabegeneration; Android verwendet `key(cue)`.

Die Priorität ist wichtig: Ein unsichtbarer Cue wird nicht allein deshalb verbraucht, weil
gleichzeitig Energiesparen aktiv ist. Die reinen Policies sind ohne UI-, Firebase- oder
Playerinitialisierung lokal testbar.

### Konkrete Korrekturen

- iOS und Android unterscheiden Hintergrund-Pause von einer sichtbaren statischen Alternative.
- iOS behält nach Resume den vollständigen Schleifenbereich `0...1`. `currentProgress` als
  Schleifenuntergrenze hätte nach einer Pause dauerhaft nur den Restabschnitt wiederholt.
  Der gepinnte Lottie-4.6.1-Quellcode berücksichtigt den aktuellen Frame bereits als Startoffset.
- Musik reserviert den Signalplatz auch bei Pause. Nur echte Wiedergabe erzeugt den Player;
  kein unsichtbar weiterlaufender Player als Platzhalter.
- Chat wechselt Pending/Attention in einem stabilen Slot; die iOS-Indikatortransaktion übernimmt
  keine implizite Überblendung vom umgebenden Statuspanel.
- Allgemeine Statuspanels erhalten einen optionalen `statusIndicator` mit Default `nil`/`null`.
  Dieser gilt nur für nichtladende Zustände. Bestehende Standarddarstellung und Sperrbedingungen
  anderer Aufrufer bleiben unverändert.
- Der neue Attention-Cue blendet das vorhandene Fehlerzeichen kurz ein, ohne Schütteln,
  Endlosschleife, künstliche Verzögerung oder neue Fehler-/Bestätigungsdialoge.

Native Adapter: `Utilities/Design/SkydownLottieAccent.swift` und
`ui/component/SkydownLottieAccent.kt`. Reine Policies:
`Utilities/Design/SkydownLottiePlaybackPolicy.swift` und
`ui/model/SkydownLottiePlaybackPolicy.kt`. Kein globaler Featurezustand wird in diesen
Präsentationskomponenten gespeichert.

## Für Owner: Assets, Kosten und Wartung

Sechs eigene, auf beiden Plattformen bytegleiche Vektordateien; insgesamt **21.617 Bytes pro
Plattform** für die Artwork-Dateien, nicht die Größe der Runtime oder der gesamten App.

| Asset | Art | Begrenzung |
| --- | --- | --- |
| `skydown_horizon.json` | Einmalig | 54 Frames bei 30 fps; Ruheframe 53 |
| `skydown_signal.json` | Aktivitätsloop | Nur echte Medienwiedergabe |
| `skydown_pending.json` | Aktivitätsloop | Nur bestehende Lade-/Arbeitszustände |
| `skydown_confirmation.json` | Einmalig | Lokale Warenkorb-/Tourbestätigung; kein Zahlungsbeweis |
| `skydown_guidance.json` | Einmalig | Optionaler Tourschritt |
| `skydown_attention.json` | Einmalig | Bestehender Fehlerzustand |

Nur einfache Vektorformen und Keyframes: keine externen Bilder, Fonts, Skripte, Maskenstapel
oder Remote-Assets. Native statische Ersatzzeichen erhalten das Layout bei fehlender Ressource.
Die bestehenden Farbrollen bestimmen die Tönung, nicht eine zusätzliche bunte Assetpalette.

Airbnb Lottie iOS **4.6.1** und Compose **6.7.1** bleiben gepinnt; Apache-2.0-Texte werden auf
beiden Seiten mitgeliefert. Kein LottieFiles-Abo, Hosting/CDN, Telemetriedienst oder zusätzlicher
Firebase-/Modellabruf wurde eingerichtet. Es sind eigene Lottie-kompatible Projektassets,
keine heruntergeladenen Marketplace-Animationen. Bestehende Backend-/Medienkosten ändern sich
dadurch nicht; neue Animationen müssen weiterhin Zweck, Lizenz, Größenbudget und Fallback haben.

## Nachweise des ersten Motionpasses

- Swift: Produktionspolicy mit **64 Eingangskombinationen** und zusätzlichen endlichen/Loop-
  Lebenszyklusfolgen erfolgreich geprüft. Keine simulierte Kopie der Produktionsentscheidung.
- Android: **7/7 gezielte JVM-Tests**, keine Fehler/Skips; ebenfalls 64 Kombinationen sowie
  Abschluss, Inaktivität, Hintergrund, Offscreen, statische Alternative und Cue-Neubeginn.
- Android Debug: Kotlin, Ressourcen, Asset-Merge und Detekt erfolgreich.
- Vollständiger unsigned iOS-Debugbuild für generisches Gerät nach dem Resume-Fix erfolgreich.
  Die bestehende AppIntents-Metadatenwarnung ohne Frameworkabhängigkeit ist nicht blockierend;
  kein signiertes Releaseartefakt oder installierte App daraus abgeleitet.
- Vollständiger gerätefreier Quellrunner: **58 Checks** plus Apple-Ressourcensyntax erfolgreich.
  Der Lottieguard prüft sechs bytegleiche Ressourcen, Budget unter 24 KiB, lokale Vektorstruktur,
  vollständigen iOS-Schleifenbereich und gezielte Consumer-/Lifecycleverträge. Keine Limits erhöht
  oder Prüfungen entfernt.
- Sechs Dateien im erzeugten iOS-Bundle und verlinkten Android-Ressourcen bytegleich zum
  Quellstand bestätigt; beide Runtime-Lizenztexte mitgeliefert.
- Ein unabhängiger Quellreview fand den beschriebenen iOS-Resume-Bug; keine weiteren konkreten
  Abweichungen in den fokussierten Consumern festgestellt. Quellreview ersetzt keine Geräteprüfung.

Lokale Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/lottie-flow/`:
`android-tests-build.log`, `source-guards-final.log`, `ios-build-resume-fix.log`.
Swift-Policyprogramm: `../lottie-motion-swift/` im selben CI-Tagesverzeichnis.
Gezielter Androidfilter: `com.nash.skyos.ui.model.SkydownLottiePlaybackPolicyTest`.
Swift-Runner: `bash scripts/tests/run-lottie-policy-local.sh <SSD-IDE-Ausgabeverzeichnis>`.

## Verbleibende Grenzen vor einer nativen Gesamtfreigabe

- Tatsächliches Rendering, Framepacing, Energieverbrauch, große Schrift, VoiceOver/TalkBack,
  Tastatur/Gesten und Übergänge auf beiden nativen Renderern. Die Policytests messen keine
  Wiedergabephase des echten Players und garantieren keine visuelle 1:1-Gleichheit.
- Der Folgepass schließt das anfängliche Warenkorb-Remount-Replay im lokalen Präsentationsvertrag.
  Das ist keine dauerhafte globale Ereignisdeduplizierung: Es gibt weiterhin keine Identität pro
  erfolgreicher Addition. Native Lebenszyklusreihenfolge eines leeren SwiftUI-Roots, Sheetremount
  und Navigation bleiben separat abzunehmen. Der stabile iOS-Container kann im leeren Zustand
  einen zusätzlichen 10-Punkte-Elternabstand erhalten; keine negative Paddingkorrektur eingebaut.
- Weitere funktionale/providerseitige Grenzen bleiben in der verlinkten appweiten Flowmatrix
  offen. Aus diesem Motionpass folgt keine vollständige Sicherheits-/Checkout-/Offlineabnahme.
