# GODAI · E5 als zweite Sortierung im Gespräch · 31.12.2026 MEZ

Lokale Entwicklungsoption in SKYDOWN und GODAI. Kein neues Sprachmodell.
Chi, Ka und Kū teilen den Abruf vor dem generativen Modell. Direkte Antworten,
Hilfen, Grammatik und Überarbeitungen behalten ihre bisherigen Wege.

## Was wird übergeben?

Nur bereits akzeptierte Relationsangaben der laufenden Sitzung, nicht der
ganze Verlauf. Bei genau einem genannten Subjekt und 2–4 aktuellen Treffern
vergleichen Swift und Java die Frage (query:) mit den Aussagen (passage:).
Ab 0,85 Kosinus und 0,015 Vorsprung wird die beste Aussage ans Ende des
Kontexts gestellt. Das sind heuristische Grenzen, keine Wahrscheinlichkeit.
Im ersten Versuch höchstens zwei Beziehungen; der [Dialogvergleich](godai-phase04-e5-dialogues.md)
erweitert dies auf drei direkte und eine eindeutige Folgerelation. Das Textbudget bleibt bestehen.
E5 erzeugt keine direkte Antwort. Es ersetzt weder die Konfliktprüfung noch
die Prüfung realer Freigaben. Bei unbekannter Person, fehlendem Paket,
Abbruch oder knappen Abständen keine semantische Umordnung. Ein abgebrochener
Auftrag soll keine neue Generierung starten.

Die Sitzung liefert einen Snapshot. Kein globaler Index, keine Speicherung von
Texten oder Vektoren. Pro Abruf ein Encoder; auf iOS Abbruch auch während
des Encodings, auf Android Abbruchprüfung zwischen den Sequenzen.
Nur das statische Modell und das Wörterbuch dürfen im Android-Appcache liegen.
Erste Verwendung prüft SHA-256; danach Vertrauensannahme: unveränderliches
App-Bundle bzw. privater Cache. Android benötigt zusätzlich rund 104 MiB
Platz für die extrahierten Dateien. Keine Netzabfrage, kein Modellbezug zur Laufzeit.

## Lokale Reproduktion auf Yotta

Arbeitsordner LAB: `/Volumes/SkyOS-Workspace/BuildCache/E5Memory.pYwC62qx`.
Buildcache ist regenerierbar, keine dauerhafte Modellquelle.
[Gewichte und Referenz](godai-phase04-e5-native.md) unverändert.
Mit [e5_vocab.py](../../scripts/godai-bench/e5_vocab.py) aus der festgelegten
tokenizer.json ein neues e5.vocab erzeugen (Eingabe und Ziel als Argumente).
SHA-256: f91322dc694b29c9662fffbda20f3a16d0452904de8c6cba5d80ad21608ed577.
Beide Dateien in LAB/assets/GodaiE5. Für Android ARM64 godai_e5.cpp,
tokens.cpp und android.cpp gemeinsam als libgodai_e5.so bauen (NDK 29,
API 26, C++17, NEON, 16 KiB, statische C++-Runtime), nach LAB/jni/arm64-v8a.
Nur diese Laborartefakte in den jeweiligen Verzeichnissen bereitstellen.
Android Debug: `-PgodaiE5Lab=$LAB`, iOS: `GODAI_E5_ASSETS=$LAB/assets`.
Ohne Parameter keine zusätzlichen Gewichte. Kein Releasewechsel.

## Prüfnachweise und Grenzen

- GODAI iOS: unsignierter Debug-Build für generisches iOS-Gerät erfolgreich.
  Android: mit lokalem ANDROID_HOME und --offline liefen
  :godaiAndroid:compileDebugJavaWithJavac und :androidApp:compileDebugJavaWithJavac
  einschließlich Kotlin erfolgreich (SDK-XML-Warnung: Leser v3, Datei v4).
  Keine APK-Paketprüfung.
  Beide SHA-256 im gebauten Godai.app/GodaiE5 bestätigt. SKYDOWN iOS:
  Projektdatei und gemeinsamer Code geprüft, kein Gesamtbuild dieses Hosts.
- Das Labor verwendet denselben ARM64-Kern in der macOS-Bibliothek und im
  Android-NDK-Build. Der JVM-Test lädt die macOS-Bibliothek über JNI.
  Zum Wiederholen: [Token-Check](../../scripts/godai-bench/e5_tokens_check.py)
  mit Bibliothek, e5.vocab und reference.bin; beide E5Memory-Programme mit
  LAB/assets/GodaiE5 als einzigem Argument. Für die JVM java.library.path
  auf LAB setzen. Labspeicher enthält keine privaten Gesprächsdaten.

- [Tokenizer](../../scripts/godai-bench/e5_tokens_check.py): alle 129 Sequenzen
  stimmen mit der Referenz überein. NFKC und Metaspace-Unigram sind eine
  Teilimplementierung, kein Gleichheitsnachweis für alle Unicode-Zeichen.
  Keine Kürzung bei über 128 IDs, unbekannte Segmente werden abgelehnt.
- [Swift](../../scripts/godai-bench/E5Memory.swift) und
  [Kotlin-Snapshot mit Java/JNI](../../scripts/godai-bench/E5Memory.java):
  ARM64-Mac, synthetische Aussagen. Wohnort Bern statt Geburtsort Essen
  oder Lieblingsfarbe Blau im letzten Kontextplatz. Nach Korrektur auf
  Bonn kein Bern; Konflikt, ähnliche Namen, leere Sitzung, Gleichstand
  und fehlende Datei geprüft. Englische Frage zum deutschen Beleg:
  0,8423, keine Umordnung. Keine Blindstudie. JVM prüft die JNI-Rangfolge,
  nicht Android AssetManager. Die 139 bestehenden Fälle je Sprache prüfen
  das bisherige Gedächtnis, nicht 139 neue E5-Antworten.
- [Native Rangprobe](../../scripts/godai-bench/e5_rank_check.py) mit
  reference.bin, libgodai_e5.dylib und e5.bin als Argumenten. Von 54
  Referenzfragen hatten 21 zwei bis vier Belege: 13 richtige Priorisierungen,
  8 Enthaltungen und 0 falsche Priorisierungen. 33 außerhalb des Mengenfilters.
  Geprüft sind nur Scores und Abstand mit festen Eingabe-IDs, nicht
  der vorgeschaltete Subjektfilter oder Antworten eines Sprachmodells.
  Bekannte Stichprobe; nicht als Fehlerquote für reale Gespräche verwenden.
- Offen: mobile End-to-End-Prüfung mit allen drei Profilen, echte
  Kontextkürzung, Unicode-Randfälle, Speicher/Latenz/Energie auf Geräten,
  Android nach R8, Verteilungsentscheidung. Kein Nachweis besserer freier Antworten.
