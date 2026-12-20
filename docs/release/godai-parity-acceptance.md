# Godai · Android-/iOS-Abnahme

Ziel: dieselbe Bedienlogik bei nativen SwiftUI- und Compose-Oberflächen.
Kompilierung ist kein Nachweis der Laufzeit. Diese Abnahme ist noch nicht
ausgeführt. Für lokale Funktionsprüfungen nur synthetische Prompts und
simulierte Antworten; keine echten Käufe, Modellaufrufe oder Livekonten.

| Fall | Auf beiden Plattformen erwartet |
|---|---|
| Aus älterem Verlauf senden | Zum neuen Antwortplatzhalter springen; beim Weiterlesen oder Hochscrollen stiehlt der Stream nicht erneut den Fokus. |
| Senden im großen Eingabefenster | Status und Stopp-Aktion sichtbar; ein Doppeltipp startet keinen zweiten Lauf. |
| Stopp vor/nach dem ersten Text | Zurück im selben Chat. Bereits sichtbarer Text bleibt mit erkennbarem Abbruch stehen; verspätete Deltas überschreiben ihn nicht. |
| Timeout, mit und ohne Teiltext | Fehler bleibt erkennbar, Teilantwort und neuer Entwurf bleiben erhalten. Nur mit ausdrücklicher Aktion einen neuen Versuch im selben Chat starten. |
| Anmeldung oder Limit fehlt | Keine automatische Wiederholung und keine Darstellung als erfolgreicher Abschluss. Ein neuer Versuch bleibt den normalen Serverprüfungen unterstellt. |
| Chat- oder Kontowechsel (A → B → A) | Alte Antworten und Wiederholungsaktionen verändern nicht den neu geöffneten Chat. |
| Große Systemschrift und reduzierte Bewegung | Eingabe, Status und Stopp bleiben erreichbar; visuelle Hinweise sind nicht nur über Farbe oder Animation erkennbar. |

Für die Performance getrennt erfassen: **Tap → sichtbares Feedback**, **Tap →
erster sichtbarer Text**, **Tap → Abschluss**. Kalt- und Warmstarts getrennt
auswerten. Serverzeit für Zulassung, Kontext und Gateway getrennt messen, damit
eine schnelle Animation keine Backend-Latenz verdeckt. Keine Prompts oder
Antwortinhalte in Messlogs erfassen. Der lokale Client-Stopp belegt noch nicht,
dass der Gateway-Lauf sofort abbricht; dieser Nachweis bleibt separat offen.

## Debug-Messung vorbereiten

Die lokale Textdiagnose erfasst nach bestandener clientseitiger Eingabeprüfung
bis zu drei **ViewModel-Zeitpunkte** mit monotoner Uhr: Platzhalter gesetzt,
erste nichtleere Antwort (Stream-Delta oder finales Ergebnis) und Abschluss.
Ein Wert `-` bedeutet, dass der Schritt nicht erreicht wurde. Ein
Abbruch endet als solcher, statt als erfolgreicher schneller Lauf zu zählen.
Die Werte sind keine Zeitmessung des gerenderten Frames und enthalten keine
getrennte Firebase-/Gateway-Zeit. Der Startpunkt ist nicht der physische Tap;
er liegt im Text-Sendepfad, vor dem Vorbereiten der Anfrage.

Die Debug-Ausgabe ist über die Kategorie bzw. den Tag `GodaiTextTiming`
filterbar. Sie enthält nur Dauerwerte, Transportart, erste Antwortquelle
und Ergebniszustand. Keine Prompts, Antworten, Konten, IDs oder Rohfehler;
kein Analytics-Event und kein zusätzlicher Backendaufruf. Für die spätere
Messung kalte und warme Durchläufe und Stream- bzw. Komplettantworten getrennt
auswerten. Dieses Protokoll enthält noch keine erhobenen Antwortzeiten.
Bei einer späteren freigegebenen Geräteprüfung die Kategorie in der
Xcode-Konsole bzw. den Tag in Logcat filtern. iOS kompiliert den Recorder
nur mit `DEBUG`; Android verwendet getrennte Debug-/Release-Quellsets.

## Kalt-/Warmvergleich aus vorhandenen Logs

- **Kalt:** Erster Versuch nach App-Prozessstart, ein Messwert pro Start.
  Lokalen Testdaten- und Anmeldestatus über alle Starts identisch halten.
- **Warm:** Weitere Versuche im selben Prozess nach einem vorher
  festgelegten, nicht gewerteten Aufwärmlauf.
- Pro Auswertung genau einen Build und ein Szenario je Plattform verwenden
  und Gerät/OS separat notieren. Gleiche synthetische Eingaben und denselben
  geplanten Antwortverlauf verwenden. Messung nur mit einem isolierten
  Testadapter ohne Firebase- oder Providerzugriff, bis echte Messungen
  ausdrücklich gewünscht sind. Die Diagnose allein ersetzt diesen Adapter
  nicht. Keine vollständigen Gerätelogs oder personenbezogenen Daten ablegen.

```sh
node scripts/summarize_godai_timing.mjs \
  ios:cold=ios-kalt.log ios:warm=ios-warm.log \
  android:cold=android-kalt.log android:warm=android-warm.log
```

Die Auswertung druckt nur aggregierte Zahlen, keine Eingabezeilen. Stream,
Komplettantwort und Quelle des ersten Texts bleiben getrennt. Fehler und
Abbrüche gehen nicht in die Abschluss- und Ersttextzeiten erfolgreicher
Anfragen ein. Pro Kennzahl werden Anzahl, Median und Min–Max ausgewiesen.
Unter 40 Werten bleibt p95 offen; 40–99 sind ein Richtwert, ab 100 ist die
geplante Stichprobengröße erreicht. Ein schneller synthetischer Lauf ist
kein Nachweis schneller Live-Antworten.

### Isolierter Vertrag der Timing-Recorder

Der Standalone-Probelauf kompiliert die tatsächlichen Debug-Recorder mit
einer künstlichen Uhr. Er lädt keine App, kein Konto und kein Firebase-SDK.
Die Szenarien setzen auf beiden Plattformen dieselben Zeitpunkte:

| Fall | Erstes Feedback | Erster Text | Ende |
|---|---:|---:|---:|
| Stream mit mehreren Deltas | 5 ms | 80 ms (erstes Delta) | 150 ms |
| Komplettantwort | 5 ms | 110 ms (finale Antwort) | 125 ms |
| Abbruch vor Text | 5 ms | nicht erreicht | 45 ms |

Die Werte sind **Eingaben der künstlichen Uhr**, keine Benchmarks. Ein
verspäteter Text nach Abbruch und ein zweiter Abschluss dürfen keine
zusätzliche Zeile erzeugen. Das prüft Recorder und Ausgabeformat, nicht den
gesamten nativen Chat, Bildaufbau oder echte Providerlatenz.

Ergebnis: beide Host-Programme erfolgreich kompiliert und ausgeführt; die
drei Debugzeilen stimmen bytegenau überein. Kein Sample nach dem Abbruch.
Siehe [lokale Wiederholung](../../scripts/godai-timing-probe/README.md).
Nachweis auf Yotta im Arbeitsabbild unter
`BuildCache/GodaiTimingProbe.bdfJo7/` (`ios-timing.log`, `android-timing.log`).

### Native Probe im Simulator/Emulator

Separates Testpaket `com.skydown.godai.timingprobe` mit synthetischem
Textverlauf. Der Test startet drei Fälle automatisch und misst die
Veröffentlichung am nativen Textelement, nicht das gerenderte Bild. Start 1
und 2 sind zwei App-Prozesse im selben Gerätestart; das ist **kein**
Kalt-/Warmvergleich aus demselben Prozess. Die Wartezeiten sind programmiert.
Kleine Stichprobe, keine p95-Aussage.

| Ereignis | Programmierte Wartezeit | iOS, Starts 1/2 | Android, Starts 1/2 |
|---|---:|---:|---:|
| Erstes Streamfragment | 80 ms | 85 / 82 ms | 81 / 83 ms |
| Streamabschluss | 150 ms | 151 / 152 ms | 309 / 153 ms |
| Erste Komplettantwort | 110 ms | 117 / 115 ms | 163 / 132 ms |
| Abbruch vor Text | 45 ms | 48 / 48 ms; kein Ersttext | 64 / 46 ms; kein Ersttext |

iOS-Nachweise: `BuildCache/GodaiNativeProbe.z73QFo/` auf Yotta; zwei Logs und
ein Screenshot der Probe. Android-Nachweise:
`BuildCache/GodaiTimingAndroidNative.CXrDqQ/` mit Log und Probe-Screenshots.
Die UIKit- bzw. Android-View-App enthält weder Firebase noch den produktiven
Skydown-Chat. Keine Store-Screenshots daraus erzeugen. Das erste Android-Muster
enthält größere Abweichungen zwischen geplantem und beobachtetem Callback.
Aus zwei Starts lässt sich weder die Ursache noch ein stabiler
Plattformunterschied bestimmen.

Mit verlängertem iOS-Probeharness zusätzlich ein erneuter Batch im selben
Prozess nach 500 ms Pause: erster Streamtext 82 → 83 ms, erste
Komplettantwort 117 → 114 ms, Abbruch ohne Text 48 → 66 ms. Protokolle
`ios-same-process-first.log` und `ios-same-process-reused.log` im selben
Prüfverzeichnis. Für Android ist nur der Vergleich der zwei Prozessstarts
belegt. Die isolierten Simulator-/Emulator-Sitzungen wurden anschließend
beendet; keine Simulator- oder AVD-Bestandsdaten gelöscht.

## Backend-Zeitpunkte (nur lokaler Functions-Emulator)

`generateAiText` misst mit `FUNCTIONS_EMULATOR=true` und dem zusätzlichen
Opt-in `GODAI_LOCAL_TIMING=1`. Die Flags ändern keine Zulassung oder
Providerwahl; Cloud-Run-Markierungen deaktivieren die Ausgabe zusätzlich.
Ohne Opt-in wird kein Recorder erzeugt. Den Emulator nur in einem isolierten
Lab verwenden; die Flags allein blockieren keine externen Netzwerkaufrufe.

| Feld | Zeitpunkt relativ zum Eintritt in den Callable-Handler |
|---|---|
| `security_ms` | Sicherheits-, Konto- und Route-Prüfungen abgeschlossen |
| `workspace_ms` | Arbeitsbereich aufgelöst |
| `admission_ms` | Berechtigung und Kontingentprüfung abgeschlossen; Generierung darf beginnen |
| `context_ms` | Antwortkontext fertig, direkt vor dem ersten Modellaufruf |
| `first_chunk_ms` | Erstes nichtleeres Fragment wurde an den Callable-Transport übergeben; keine Empfangs- oder Renderbestätigung |
| `gateway_ms` | Modell-/Gateway-Aufruf hat geantwortet; ggf. inklusive Wiederholung/Fallback |
| `complete_ms` | Serverhandler erfolgreich abgeschlossen, inklusive nachgelagerter Verarbeitung |

`total_ms` und `outcome` beenden den Datensatz; nicht erreichte
Messpunkte bleiben `null`. Pro Anfrage gibt es höchstens einen Eintrag
unter `GodaiBackendTiming`. Die neue Ausgabe enthält weder Prompts noch
Konten, IDs, Antworten, Modellparameter oder rohe Fehler. Das betrifft nur
die neue Diagnose, nicht andere bereits vorhandene Betriebslogs. Die
Millisekunden sind kumulativ; für eine Phasendauer zwei benachbarte
Zeitpunkte **aus derselben Backend-Messung** vergleichen. Clientuhren
nicht mit Serveruhren verrechnen. Firebase-Routing und Startzeit vor
Eintritt in den Handler sind nicht enthalten.

`node scripts/godai-timing-probe/backend.mjs` verifiziert isoliert den
Diagnosevertrag mit künstlicher Uhr, Autorisierung, Chunk-Übergabe, Ablehnung
und Abbruch. Erfolgreich geprüft; kein Functions-Emulator gestartet und kein
echter Handler mit Cloud-/Providerzugriff aufgerufen. Die Probe belegt keine
Live-Latenz und keine sofortige Abbruchweitergabe ans Modell.

### Lokaler HTTP-Nachweis

`node scripts/godai-timing-probe/backend-http.mjs` mountet den gemeinsamen
Text-Callable-Handler über die installierte Firebase-v2-HTTP-Bibliothek auf
`127.0.0.1`. Es lädt nicht `functions/index.js`. Die produktive Verdrahtung
behält ihre bestehenden Auth-, Workspace-, Budget- und Modellports; nur im
separaten Probelauf werden sie durch Fixtures ersetzt.

Bestanden: zwei getrennte SSE-Textstücke erreichen den Client vor dem
Abschluss; die Nicht-Streaming-Antwort entspricht dem finalen Stream-Resultat.
Eine simulierte Kontingent-/Zugriffsablehnung startet keine Generierung; bei
fehlendem kostenlosen Gateway wird vor jeder Kontingentreservierung
abgebrochen. Die Zeiten im Messprotokoll sind vorgegeben, keine gemessenen
Firestore- oder Providerzeiten. Kein Deployment, keine Storeänderung.

## Kompilierung des lokalen Zwischenstands

Arbeitsbaum auf `main` (Basis `301e3905`, mit lokalen Änderungen), kein
signierter Releasekandidat. Android: `:androidApp:compileDebugKotlin`
offline mit dem SkyOS-Gradle-Cache auf Yotta erfolgreich. Warnungen aus SDK-
und bestehendem Kotlin-Code blieben bestehen; kein APK-/AAB-Release-Nachweis.

iOS: unsignierter Debug-Build für den Simulator erfolgreich. Nach dem
Type-Checking-Fehler im ersten Build wurde die Sheet-Komposition aus dem
großen SwiftUI-Ausdruck getrennt und neu gebaut. Das vollständige Buildlog
liegt auf Yotta unter
`BuildCache/GodaiParityCompile.xmw1uZ/xcodebuild-verified.log` im
SkyOS-Arbeitsabbild. Keine Installation oder Funktionssuite durchgeführt.

Der nachfolgende iOS-Simulator-Debug-Build mit Timing-Instrumentierung war
ebenfalls erfolgreich (`xcodebuild-local-timing.log` im selben Prüfverzeichnis).
Die Android-Tasks `:androidApp:compileDebugKotlin` und
`:androidApp:compileReleaseKotlin` liefen offline erfolgreich. Die
kompilierte Release-Timingklasse enthält weder den Logger noch einen
Zeitmesser; die Debug-Klasse enthält nur den lokalen Logcat-Aufruf.
