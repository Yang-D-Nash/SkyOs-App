# GODAI SDK 1.0.0-RC.1

Interner Stand vom 30.12.2026 auf main, lokale Quellen zur Basis 8a320e73.
C++17 mit Exceptions. Das SDK ist eine statische Bibliothek im Repository.
Keine App bindet sie automatisch ein. Kein Download, Konto, API-Key, Server oder Abrechnungsdienst.

## Release Candidate 1

[Pakete und Einbindung](RELEASE.md) · [Abnahmebericht](research/results-rc1/README.md) ·
[Lizenzhinweise](NOTICES.md). Dieser Stand dient ausschließlich der internen Prüfung.

## Version 0.9.0 · Knowledge Reliability & Factual Grounding

[Quellen, Schnittstellen und Fehlerfälle](KNOWLEDGE.md) · [Validierung](research/results-090/README.md)

ground gibt nur lokale Nachschlagewerte mit Quellenstand zurück. In C++ prüft
groundFrom mehrere ausdrücklich ausgewählte Tabellen auf abweichende Werte.
Bei fehlenden oder widersprüchlichen Belegen bleibt der Antworttext leer.
Die direkte Modellfunktion ask behält ihr bisheriges Verhalten.

## Version 0.8.0 · Intelligence Optimization & Benchmarking

[Vergleich mit 0.7.0](research/results-080/README.md) · [Regeln](src/instructions.hpp)
Zwei neue, standardmäßig gesperrte Werkzeuge für resolve und resolveWithEngine.
Direktes ask und die Filmprüfung bleiben getrennt. Es werden keine Gewichte verändert.

- instructions verarbeitet genaue deutsche und englische Satzmuster für Wortkopien,
  erstes oder letztes Listenelement, nächsten Monat oder Wochentag sowie Multiplikation
  und ganzzahlige Division von zwei nichtnegativen Operanden mit je maximal neun Ziffern.
  Listen enthalten 1 bis 32 einzelne Wörter, getrennt durch Komma und Leerzeichen.
  Nicht passende Anweisungen liefern noMatch. Bei explizit aktiviertem
  resolveWithEngine kann dann die lokale Engine übernehmen.
- fields prüft einzelne Schlüssel-Wert-Paare innerhalb der aktuellen Anfrage.
  Beispiel: `Daten: Stadt=Berlin; Jahr=2026. Feld: Ort? Falls unbekannt, antworte nur unbekannt.`
  Schlüssel sind exakt und unterscheiden Groß- und Kleinschreibung. Höchstens 32
  eindeutige Schlüssel, je Schlüssel und Wert bis zu 96 UTF-8-Bytes. Ein fehlendes
  Feld ergibt insufficient. Ein vorhandener Wert „unbekannt“ bleibt als abgeleiteter
  Wert erkennbar. Die Präfixe `Daten:` und `Data:` sind in der automatischen
  Auflösung ohne Tabellenname reserviert. Bei fehlender Freigabe oder fehlerhaftem
  Format stoppt die Auflösung ohne Modellaufruf.

## Version 0.7.0 · Validation & Performance

[Messbericht und Rohdaten](research/results-2026-12-30/README.md) · [Lokaler Ablauf](research/validate_mac.sh)
Die neue Budgetabfrage erläutert Gerätesperren, ohne die Schutzgrenzen zu ändern.
Das Swift-Paket wurde mit und ohne natives Modellarchiv geprüft.

## Version 0.6.0 · Lokale Modelle

[Chi, Ka und Kū über Swift und Kotlin](MODELS.md) lassen sich explizit mit einer
kompatiblen lokalen GGUF-Laufzeit anfragen. Beide Adapter unterstützen Vorprüfung,
Prüfsummenabgleich und Abbruch. Die mobile Laufzeitabnahme steht aus.

## Phase 5 · Lokale Pakete

[Swift Package](Package.swift) und [Android-Bibliothek](android/build.gradle.kts)
bieten gemeinsame Regeln, Glossar und Filmprüfungen. [Einbindung und Grenzen](MOBILE.md).
Die folgenden Abschnitte beschreiben den vollständigen C++-Funktionsumfang.
Eigene Tabellen bleiben der C++-Schnittstelle vorbehalten.

## Phase 4 · Antworten einordnen

[Beispiel](examples/resolve.cpp) · [Entscheidungslogik](src/resolve.cpp) · [Messplan](research/README.md)

`resolve(request)` prüft die aktuelle Eingabe einmal und versucht nur freigegebene
Regeln in der Reihenfolge Anweisungen, Vergleich, Klassenlogik, Mengenrechnung und Glossar.
Reservierte Feldanfragen werden separat verarbeitet.
Der erste gültige Treffer entscheidet. Eine ausdrücklich benannte Tabelle über
`resolve(request, "film")` ist die einzige Quelle dieses Aufrufs. Ein fehlender
Schlüssel löst keine weitere Suche aus. Der Katalog wird nie in den Modellkontext
kopiert. Sitzungen speichern weiterhin keine vorherigen Fragen oder Antworten.

`Resolution.result` enthält Status, Antwort, Quelle und Stand. `evidence` erklärt
die Grundlage des Ergebnisses, ohne eine Wahrscheinlichkeit vorzutäuschen.

| Evidence | Bedeutung |
| --- | --- |
| derived | Schluss folgt aus den Angaben oder die Behauptung ist widerlegt |
| insufficient | Die Angaben reichen für die Schlussfolgerung nicht aus |
| contradiction | Aussagen widersprechen sich oder die Entnahme übersteigt den Bestand |
| calculated | Ergebnis der Mengenrechnung |
| reference | Treffer in einer benannten Tabelle oder im eingebauten Glossar |
| unverifiedEngine | Antwort der lokalen Engine ohne unabhängige Bestätigung |
| none | Kein verwertbares Ergebnis, Status auswerten |

Beispiel: Aus „Alle Eulen sind Tiere“ folgt nicht, dass alle Tiere Eulen sind.
Die Regel liefert hier `unbekannt` mit Status `ok`. Unbekannt und Widerspruch sind
abschließende Ergebnisse. Ein nicht erkanntes Sprachmuster liefert dagegen `noMatch`.
Ohne erlaubte Werkzeuge gilt `toolDenied`. Die Klassenlogik verarbeitet bis zu 32
einzelne Begriffe in engen deutschen und englischen Satzmustern. Die Einordnung
verwendet die festen Antworttexte des nativen Kerns. Bei Änderungen dessen Ausgaben
müssen die Zuordnungen und synthetischen Fälle erneut geprüft werden.

Nur der separate Aufruf `resolveWithEngine(request, weights)` kann nach `noMatch`
die lokale Engine einbeziehen. Er verlangt dafür `allowEngineOnMiss`, `allowOrder`,
`allowCategories`, `allowQuantity` und `allowGlossary`. Auch ohne diese zusätzliche
Freigabe bleiben erlaubte direkte Regeltreffer verfügbar. Kein Wechsel auf ein
anderes Modell oder einen Server. Der ältere direkte Aufruf `ask` bleibt unverändert
und prüft diese zusätzliche Freigabe nicht. Wer nur Regeln zulässt, verwendet
`resolve` und stellt keine Gewichte bereit.

## Phase 3 · Wissen und Werkzeuge

[Beispiel mit zwei Tabellen](examples/knowledge.cpp) · [Implementierung](src/tools.cpp)

```cpp
using namespace godai::sdk;
PrivatePermissions tools;
tools.allowCatalog = true;
Catalog catalog{{"film", "demo-1", {{"FPS", "Bilder pro Sekunde"}}}};
PrivateSession session(Model::chi, tools, catalog);
auto result = session.run(Operation::lookup, {"FPS"}, "film");
session.close();
```

Erwartet werden bei Erfolg der Text „Bilder pro Sekunde“, die Quelle `local/film`
und der Stand `demo-1`. Jeder direkte Aufruf über `run` braucht eine eigene Freigabe.
Die Modellwahl bleibt im Konstruktor für spätere Modellfragen erhalten.
Keines dieser sieben Werkzeuge benötigt Gewichte oder ruft bei einem Fehler ein Modell auf.

| Operation | Freigabe | Ergebnis und Herkunft |
| --- | --- | --- |
| instructions | allowInstructions | Listen, Wortkopie, Kalender und Rechnen |
| fields | allowFields | Werte aus der aktuellen Anfrage |
| compare | allowOrder | [Strikte Vergleiche](vendor/rules/order.hpp) |
| categories | allowCategories | [Klassenlogik](vendor/rules/inference.hpp) mit Gegenbeispielen |
| quantity | allowQuantity | [Mengenrechnung](vendor/rules/quantities.hpp) für feste deutsche und englische Satzmuster |
| glossary | allowGlossary | [Mitgeliefertes Glossar](vendor/rules/reference.hpp) für ausgewählte Hauptstädte, Elementsymbole und Vielecke |
| lookup | allowCatalog | Exakte Zuordnung aus einer vom Host benannten lokalen Tabelle |

`ToolResult` enthält bei Erfolg Text, Quelle und Revision. Das Glossar liefert den Stand der
Wissensquelle, die übrigen eingebauten Regeln die SDK-Version.
Bei Tabellen liefert der Host den Stand. Bei Fehlern bleiben die drei Textfelder leer.
Der bisherige Aufruf `compare` liefert weiterhin nur Status und Text.

### Eigene Fachregeln

Der Host stellt vor Sitzungsbeginn nur freigegebene öffentliche Tabellen bereit.
Jede Tabelle kann etwa einem bekannten Kürzel eine Definition oder einem Lieferformat
einen festen Hinweis zuordnen. Exakter UTF-8-Vergleich einschließlich Großschreibung
und Leerzeichen. Keine unscharfe Suche, Skripte oder automatisch ausgeführten Antworten.
Neue Berechnungsverfahren erfordern eine Erweiterung des SDK-Quellcodes.

Pro Sitzung sind 1 bis 16 Tabellen mit jeweils 1 bis 128 Einträgen möglich.
Name und Revision bestehen aus 1 bis 64 ASCII-Buchstaben, Ziffern, Punkt, Bindestrich
oder Unterstrich. Schlüssel bis 128 UTF-8-Bytes und Werte bis 2.048 Bytes müssen
gültig und nicht leer sein. Doppelte Tabellennamen oder doppelte Schlüssel innerhalb
einer Tabelle sperren den gesamten Katalog. Bei abgeschalteter Freigabe verwirft
das SDK die übergebenen Tabellen. Bei aktiver Freigabe sind alle übergebenen Tabellen
lesbar. Der Host darf keine privaten, betrieblichen oder ungeprüften Inhalte einfügen.
Die Sitzung besitzt ihren unveränderlichen Katalog bis zur Zerstörung. Schließen sperrt
den Zugriff. Weder Modellfragen noch die Filmprüfung erhalten den Katalog automatisch.

## Getrennte Zugriffe

Die bisherige `Session` bleibt eine `PrivateSession`. Ein Wechsel in eine Projektprüfung
ist ausgeschlossen. Die [Berechtigungen](include/godai/permissions.hpp) gelten pro
Objekt. Es gibt keine globale Freigabe und keinen generischen Datenquellenzugriff.

| Kontext | Zulässige Quelle | Zulässige Funktion |
| --- | --- | --- |
| Privat | Aktuelle Eingabe | Lokale Modellfrage, direkte Werkzeuge nur nach Freigabe |
| Filmprüfung | Zwei ausgewählte Untertitel- oder Laufzeitfelder | Einmaliger Regelvergleich ohne Modell |
| Andere Kombinationen | Keine | Gesperrt |

### Lokaler Pilot mit synthetischen Angaben

[Beispiel](examples/film_review.cpp) und [Schnittstelle](include/godai/film_review.hpp).
Vor Übergabe prüft der Host, ob das Projekt bestätigt ist, die Person berechtigt ist,
die Prüfung angefordert wurde und beide Felder ausgewählt sind. Nur dann darf er die
beiden Werte lesen und übergeben. Sämtliche Angaben in FilmGrant sind anfangs falsch.
Der Host muss sie je Vorgang neu ermitteln. Eine Eingangsbestätigung einer Anfrage
reicht nicht als Projektbestätigung. Alte Workspace-Daten belegen keine Berechtigung.

Je Objekt ist eine einzige Prüfung möglich. Für Untertitel werden Pflicht und Verfügbarkeit
übergeben. Für die Laufzeit gelten eigene Freigaben (allowDurationCheck, shareTarget,
shareActual). Verglichen werden positive ganze Soll- und Ist-Sekunden ohne Toleranz.
Null bedeutet unbekannt. Der Host muss negative Werte und Überläufe vor der Umwandlung
ausschließen. Die Regel liest weder Videodateien noch Zeitcodes.
Es gibt keine Texte, Anhänge, Kennungen, Kosten, Rollen, Chatverläufe oder Modellaufrufe.
Die erste Prüfung verbraucht das Objekt auch bei Ablehnung. Ein vorheriges close()
sperrt es. Bei gleichzeitigen Zugriffen entscheidet die erste atomare Sperre.

| Ergebnis | Bedeutung |
| --- | --- |
| denied | Projektbestätigung, Werkzeug- oder Feldfreigabe fehlt |
| closed | Objekt gesperrt oder bereits verwendet |
| incomplete | Mindestens ein Wert unbekannt oder ungültig |
| missingRequiredSubtitles | Vorgeschriebene Untertitel fehlen |
| durationMismatch | Die gemeldete Laufzeit weicht vom exakten Soll ab |
| noConflict | In diesen beiden Angaben ist kein Widerspruch erkennbar |

Kein Ergebnis genehmigt das Projekt. Die Entscheidung bleibt beim Creative Director.
Der Host muss veraltete Ergebnisse bei Projekt-, Konto- oder Berechtigungswechsel
verwerfen. Der Pilot besitzt keine Schreibfunktion und aktiviert keine Unternehmens-API.

**Vertrauensgrenze** Der Host kontrolliert die Herkunft der Angaben. Das SDK kann
weder eine falsch gesetzte Bestätigung erkennen noch verhindern, dass Hostcode eine
neue Prüfung erzeugt oder Daten selbst kopiert. Es ist keine Prozess-Sandbox.
Die lokale Prüffunktion für Gewichte gehört ebenfalls zum vertrauenswürdigen Host.
Es gibt keinen SDK-Pfad zu Netzwerk, Abrechnung, Training oder Academy.

## Erstes Werkzeug ohne Modell

Das Beispiel prüft, ob A größer als C sein muss. Der Vergleich nutzt die vorhandene
[Ordnungsregel](vendor/rules/order.hpp). Mögliche Antworten sind `yes`, `no`, `unknown`
und `contradiction`. Ungültige Syntax liefert einen Fehler. Die Regel versteht
strikte Vergleiche mit ASCII-Bezeichnern, keine beliebigen Sätze.

```cpp
#include <godai/sdk.hpp>
using namespace godai::sdk;

Session session(Model::chi, /*allowOrder=*/true);
auto result = session.compare({"A > B, B > C. A > C?"});
session.close();
// Erwartet werden Status::ok und der Text "yes".
```

[Vollständiges Beispiel](examples/compare.cpp). Im eigenen lokalen CMake-Projekt
`add_subdirectory(pfad/zu/godai/sdk)` verwenden und das eigene Ziel mit
`target_link_libraries(mein_ziel PRIVATE Godai::SDK)` verbinden.
Die benötigten Header liegen im SDK unter vendor.
Für reine Vergleiche genügt das SDK-Archiv mit normaler statischer Verlinkung.

## Einzelne Modellfrage

[Apple-Beispiel](examples/apple_ask.cpp) mit lokalem SHA-256-Abgleich über CommonCrypto.
Für `ask` zusätzlich die vorhandene [native GGUF-Laufzeit](MODELS.md)
mit ihren lokalen Abhängigkeiten linken, etwa über das separat bereitgestellte
Ziel `godai_native`. Die SDK-Konfiguration baut oder beschafft die Engine nicht.
Modellgewichte sind nicht enthalten. Die drei Werte wählen das GGUF-Profil fest aus.

| Modell | Stufe | Basis |
| --- | --- | --- |
| Model::chi | 0 · Lite | Qwen3 0.6B |
| Model::ka | 1 · Standard | Qwen3 1.7B |
| Model::ku | 2 · Advanced | Qwen3 4B |

Der Host prüft Gerätebudget und Verfügbarkeit, öffnet die passende lokale Datei
schreibgeschützt und hält sie bis zur Rückkehr offen und unverändert. Für jeden Aufruf
einen eigenen Dateideskriptor verwenden. Der Host stellt eine vertrauenswürdige lokale
Prüffunktion bereit, die die vollständige Datei gegen die Vorgabe der Engine prüft.
Bei fehlender Prüfung oder abweichender Prüfsumme bleibt das Modell gesperrt.
Keine automatische Auswahl einer Alternative. Apple-Systemmodell und Android-ONNX
bleiben außerhalb dieser ersten Schnittstelle.

## Vertrag und Datenschutz

[Öffentliche API](include/godai/sdk.hpp) mit `godai::sdk::version`.
Alle Aufrufe sind synchron. Modellfragen gehören auf einen Hintergrundthread.
`Request.text` verweist auf Text des Aufrufers, der bis zur Rückkehr gültig bleiben muss.
Maximal 2.048 UTF-8-Bytes. Kein NUL, kein leeres oder nur aus ASCII-Leerraum bestehendes
Feld und kein führendes # nach ASCII-Leerraum. Kein stilles Abschneiden.
`Response` besitzt den Antworttext. Nur bei `Status::ok` ist er verwertbar.

| Code | Status | Bedeutung |
| --- | --- | --- |
| 0 | ok | Ergebnis verfügbar |
| 1 | unavailable | Lokales Modell oder Verifikation nicht verfügbar |
| 2 | busy | Engine belegt |
| 3 | cancelled | Bearbeitung abgebrochen |
| 4 | inputLimit | Eingabe- oder Kontextgrenze erreicht |
| 5 | engineError | Enginefehler oder unbrauchbare Ausgabe |
| 6 | invalidInput | Text oder Vergleichssyntax ungültig |
| 7 | closed | Sitzung bereits beendet |
| 8 | toolDenied | Werkzeug nicht freigegeben |
| 9 | invalidModel | Unbekanntes Profil |
| 10 | noMatch | Muster, Tabelle oder Eintrag nicht gefunden |
| 11 | invalidCatalog | Leerer oder ungültiger Katalog bei freigegebenem lookup |
| 12 | conflict | Abweichende Werte in ausgewählten Tabellen |
| 13 | sourceUnavailable | Ausgewählte Quelle oder Revision fehlt |

Jede private Modellfrage geht einzeln über [godai_answer](vendor/godai.h) an die Engine.
Die private Sitzung hält Modellwahl, Freigaben, Schließzustand und optional den lokalen Katalog.
Kein Chatverlauf, keine Datenbank, kein Protokoll und kein Zugriff auf SKYDOWN.
Die private Werkzeugfreigabe gilt für run und resolve. Die Engine kann bei ask
weiterhin interne Rechen- und Logikregeln anwenden. Keine allgemeinen Werkzeugrechte.

`close()` ist endgültig und signalisiert laufenden Aufrufen einen kooperativen Abbruch.
Bis zur Rückkehr aller Aufrufe muss die Sitzung bestehen bleiben. Der Host verwirft
verspätete Ergebnisse bei Sitzungswechsel und entfernt eigene Eingabe- und Antwortkopien.
Kein garantiertes Überschreiben des Speichers. Die Engine kann Gewichte und öffentliche
Systempräfixe zwischenspeichern. Keine Freigabe für Unternehmensdaten oder Privatverläufe.

## Prüfnachweis und Grenzen

Statische Syntaxprüfung aus godai/sdk auf dem Mac am 30.12.2026 mit lokalen Headern

```sh
clang++ -std=c++17 -Wall -Wextra -Werror -pedantic -fsyntax-only -Iinclude -Ivendor/rules -Ivendor -Imobile/include src/*.cpp mobile/*.cpp examples/*.cpp checks/*.cpp research/*.cpp
```

Quellen, Beispiele und statische Berechtigungsbedingungen bestanden die Syntaxprüfung.
Die Swift-Prüfung mit allen drei Modellen auf dem Mac ist bestanden.
[Geräteabnahme und offene Punkte](research/results-rc1/README.md).
