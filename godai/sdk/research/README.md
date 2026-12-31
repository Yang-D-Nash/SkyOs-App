# Release Candidate 1

[Interne Abnahme](results-rc1/README.md)

# Wissensprüfung 0.9.0

[Bericht](results-090/README.md) · [Strenger Prüfpfad](validate_knowledge.sh) · [Vergleich mit Modellen](compare_knowledge.sh)

# Vergleich 0.8.0

[Bericht und Rohdaten](results-080/README.md) · [40 feste Aufgaben](paired.cpp) ·
[Lokale Wiederholung](benchmark_mac.sh). Die folgenden sechs alten Aufgaben in
engine_mac.cpp verwenden weiterhin die alten Berechtigungen ohne die neuen Regeln.

# Messplan für GODAI SDK 0.7.0

30.12.2026 · main · lokale Quellen auf Basis 8a320e73. Die lokalen Messwerte stehen im
[Validierungsbericht](results-2026-12-30/README.md). Der frühere
Dialogversuch vom 30.12.2026 hat andere Fälle
und eine andere Schnittstelle verwendet.

## Aufbau

Die optionale CMake-Einstellung `GODAI_SDK_RESEARCH=ON` stellt separate Ziele bereit.
Beide sind vom Standardbuild ausgeschlossen. Keines läuft beim Bauen. Das macOS-Ziel
erfordert ein schon vor dem SDK eingebundenes lokales Ziel `godai_native` samt
[GGUF-Abhängigkeiten](../MODELS.md). Keine Downloads. Beide Programme nutzen
fest eingebaute synthetische Daten und geben weder Eingaben noch Antworttexte aus.

## Regeln und Quellen

[godai_resolve_cases](resolve_cases.cpp) prüft 13 Fälle in Quellreihenfolge ab Index 0.
Je Zeile stehen Index und Übereinstimmung (1 oder 0). Verglichen werden exakter Text,
Status, Einordnung, Quelle und Revision. Zusätzlich muss die geschlossene Sitzung
weitere Anfragen ablehnen. Exitcode 0 erfordert alle Bedingungen. Kein Modellaufruf.

## Engine und Ressourcen

[godai_engine_mac](engine_mac.cpp) wird pro Profil als eigener Prozess mit zwei
Argumenten aufgerufen, etwa `godai_engine_mac chi /absoluter/lokaler/modellordner`.
Für ka und ku denselben lokalen Ordner mit den passenden geprüften Gewichten verwenden.
Nur vertrauenswürdige lokale Datenträger. Die Dateinamen stammen aus godai_filename.
Die Messung verwendet die bestehende Apple-Prüfung bei jedem Engineaufruf.

- Gleicher Mac, Energiezustand, Systemversion und Build für alle Profile. Seriell messen.
  Hardware, Datum, Modellprüfsummen, lokale Quellversion und Startreihenfolge festhalten.
- Pro Prozess sechs feste Aufgaben in drei Runden. Nur die erste Zeile ist der erste
  Aufruf dieses Prozesses. Das Betriebssystem kann Dateien bereits zwischenspeichern.
  Wiederholungen messen Stabilität und sind keine zusätzlichen unabhängigen Aufgaben.
- CSV enthält SDK, Profil, Runde und Fall (ab 0), Status, Enginepfad, exakte Übereinstimmung,
  Dauer in Mikrosekunden und bisherigen maximalen residenten Prozessspeicher in Bytes
  (macOS, -1 bei Messfehler). Zeit per steady_clock um resolveWithEngine, inklusive
  Regelprüfung und Verifikation, ohne Öffnen und Schließen der Datei. Der Prozesshöchstwert
  ist weder der Speicher eines einzelnen Aufrufs noch die Größe der Modellgewichte.
- Je Profil Erstaufruf separat ausweisen. Für Runde 1 und 2 Median der Laufzeit und
  maximalen Prozessspeicher berichten. Exakte Treffer je Runde von sechs ausweisen.
  Nur äußere ASCII-Leerzeichen, Tabulatoren und Zeilenumbrüche werden entfernt.
  Keine semantische Bewertung. Abweichende Formulierungen können sachlich richtig sein.
- Exitcode 2 bedeutet unvollständige oder ungeeignete Messung. Fehler gesondert berichten.
  Exitcode 0 bestätigt die Durchführung, keine Mindestzahl richtiger Antworten.

Die native Engine enthält eigene Regeln. Der Enginepfad belegt
keine reine Modellgenerierung. Aus diesem Versuch folgen weder allgemeine Genauigkeit
noch mobile Eignung, Leistungsgewinne oder Aussagen über den Energieverbrauch.
