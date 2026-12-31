# Godai · Optimierung der lokalen Antwortzeit

30.12.2026 · lokaler Arbeitsstand über main 8a320e73. [Messmethode und Frage](godai-leistung-2026-12-30.md) · [Modellquellen](../../godai/model-candidates.json).
Nur der lokale GGUF-Modus von SKYDOWN und Godai. Kein Nachweis für eine veröffentlichte App, ONNX oder das Apple-Systemmodell.

## Änderungen und Grenzen

- [Gewichtsspeicher](../../godai/native/weights.hpp): maximal ein Modell pro Prozess, nur im RAM bzw. als schreibgeschützte Dateieinblendung. Freigabe nach 45 Sekunden Inaktivität durch einen wartenden Thread. Während einer laufenden Anfrage schützt die bestehende Sperre vor konkurrierender Freigabe. Bei Prozesssuspendierung kann die Freigabe später stattfinden; die nächste Auswahl prüft die Frist erneut.
- [Nativer Aufruf](../../godai/native/godai.cpp): weiterhin vollständiger SHA-256-Abgleich pro Anfrage am geöffneten Dateideskriptor. Zusätzlich Geräte-ID, Inode, Dateigröße und Änderungszeit der Metadaten prüfen. Ein Fehlschlag nach Auswahl verwirft den Cache. Der Dateiname allein berechtigt nicht zur Wiederverwendung.
- Der erste Verarbeitungsschritt endet vor dem ersten Nutzertoken. Nur der Zustand des festen öffentlichen Systemtexts darf serialisiert werden (maximal 32 MiB im Prozess). Bei jeder Anfrage neuer Kontext, neuer Sampler, keine Wiederverwendung von Antworten. Kein persistenter Prompt-Cache. Der Ladecallback behält keine Sitzungsadresse im Modell. Keine Zusage physischer RAM-Löschung.
- CPU-Obergrenze: höchstens zwei/drei/vier Worker je Profil, maximal Anzahl online gemeldeter Kerne minus eins, mindestens einer. Keine Reservierung eines exklusiven Kerns. [Swift](../../godai/native/apple/GodaiGGUF.swift) reicht die tatsächlich gelesenen Bytes direkt an CryptoKit.

## Auswertung

Ein Prozess pro Profil und Version, jeweils drei Aufrufe derselben synthetischen
Einwortfrage. Erster Aufruf = leerer Modellcache im Prozess, **kein** garantierter
kalter OS-Dateicache. Folge = Mittelwert aus Aufruf 2 und 3, nicht Median aller drei.
Startpunkt unmittelbar vor der Modellbrücke; Ende nach Rückgabe. Einschließlich SHA-256,
ohne App-Start, Automatik, Paketentpacken oder Darstellung. Keine echte Hardwaremessung.
Der erste Simulatorlauf überlappte teilweise mit Compilerlast; die Last des Macs war
auch danach nicht konstant. Keine kausale Zuordnung jeder Differenz zur Codeänderung.

iOS 27.0 ARM64: bisher → Cache → bisher (Gegenprobe) → final. Android 37.2 ARM64:
Chi und Kū Cache → bisher, Ka bisher → Cache, anschließend final in der Reihenfolge
Kū, Ka, Chi. Cache = Zwischenstand ohne Begrenzung auf die aktive Kernzahl.
Android lief absichtlich mit nur zwei virtuellen Kernen und 4 GiB; regulär käme
dort höchstens Chi infrage. Die höheren Profile sind Belastungsproben. Unterschiede
im Wortlaut und Antwortlänge zwischen Stufen erlauben keinen generellen Modellvergleich.

## Einzelwerte

Erster Text / komplett in Millisekunden. RSS = höchster Prozesswert der Serie, KiB.
baseIos und postIos = bisheriger Kern vor bzw. nach dem Zwischenstand; oldAnd = bisheriger Android-Kern.
fast = Zwischenschritt; final = mit CPU-Grenze. Vor finalIos wurde der Simulator neu gestartet.

Serie | Modell | Start | Folge 1 | Folge 2 | RSS
--- | --- | ---: | ---: | ---: | ---:
baseIos | Chi | 23458/43393 | 21667/27814 | 25342/29592 | 902288
baseIos | Ka | 33626/36135 | 13936/14174 | 28301/29112 | 1808256
baseIos | Kū | 43836/46686 | 29621/35059 | 34930/37374 | 2698384
fastIos | Chi | 3528/3761 | 850/1130 | 870/1022 | 907632
fastIos | Ka | 6791/6966 | 1611/1697 | 1581/1638 | 2277280
fastIos | Kū | 23835/25334 | 8700/8933 | 5696/5822 | 3156544
postIos | Chi | 2543/2875 | 2147/2380 | 2392/2591 | 907840
postIos | Ka | 7203/7620 | 9952/11094 | 7100/7558 | 2192736
postIos | Kū | 23598/23911 | 19465/19772 | 19882/21829 | 3918592
finalIos | Chi | 25516/33756 | 5109/20918 | 5505/6311 | 901104
finalIos | Ka | 26308/27113 | 3139/3321 | 10213/10493 | 1758304
finalIos | Kū | 39427/39645 | 9570/11138 | 9352/10539 | 3025760
oldAnd | Chi | 2469/7649 | 3383/3811 | 1981/2215 | 642080
oldAnd | Ka | 12032/15788 | 10164/13187 | 19144/23882 | 1331008
oldAnd | Kū | 41203/48724 | 37727/44063 | 36434/43301 | 2763584
fastAnd | Chi | 5725/8921 | 6451/17187 | 3894/4941 | 644464
fastAnd | Ka | 21890/27176 | 10261/13805 | 11818/16937 | 1337824
fastAnd | Kū | 62565/69285 | 26355/32998 | 22156/29559 | 2720928
finalAnd | Chi | 8830/9482 | 2937/3547 | 2810/3332 | 641728
finalAnd | Ka | 27822/28682 | 9664/10467 | 10087/10771 | 1315760
finalAnd | Kū | 51541/52291 | 21824/22724 | 22165/22950 | 2789152

## Zusätzliche Kontrollen

Android-Chi zweite Serie unmittelbar nacheinander (erster Text / komplett, ms):
alt 4454/4855, 4158/4752, 4308/4852; final 7229/7812, 2796/3394, 2800/3334.
Gegenläufig zum ersten Vergleich (Folge alt 2682, final 2874 ms) ist hier final
schneller (alt 4233, final 2798 ms). Daher keine belastbare Beschleunigung für Chi.
Chi antwortete mit „Frankreich: Paris“ statt nur „Paris“. Die zusätzliche Länderprobe
prüft lediglich einen konkreten Antwortwechsel und keine allgemeine Vertraulichkeit.

Die statischen Prüfungen check_godai_local, check_godai_standalone, check_shop_boundaries
sowie die Android-Paketprüfung der drei Hashes und beider ELF-Architekturen waren erfolgreich.
Der optimierte Kern wurde für iOS-Geräte, den ARM64-Simulator und Android ARM64/x86_64
kompiliert. Der bereits dokumentierte SKYDOWN-Gesamtbuild entstand vor diesen Änderungen.
Die Laufzeitmessungen beziehen sich auf die neuen nativen Bibliotheken, nicht auf ein
signiertes Produkt. Keine Installation oder Veröffentlichung. Keine aktiven Cloud-Modellpfade
für diese Versuche. Kein Nachweis zu anderen App-Funktionen.

[Negative Kontrolle im Simulator](../../scripts/godai-bench/GodaiIsolation.swift):
Chi beantwortete Frankreich mit Paris und danach Italien mit Rom ohne Paris.
Derselbe Dateideskriptor-Pfad mit absichtlich ablehnender Verifikation lieferte
GODAI_UNAVAILABLE, Flags 1 (Prüfung aufgerufen, keine Ausgabe). Keine Manipulation der Gewichte.
Keine separate Zeitablauf-, Lastwechsel- oder Kontowechselabnahme.

**Befund:** Ka und Kū bieten kürzere Folgezeiten als der alte Kern in diesen Durchgängen;
Chi ist nicht zuverlässig schneller. Erste Anfragen im finalen Vergleich teils erheblich langsamer.
Keine Freigabe als Latenzgarantie. Nächster Schritt: getrennte Zeitmesspunkte für Hash, Laden,
Systemtext und Ausgabe auf realer Hardware bei vergleichbarer Temperatur und Hostlast.
