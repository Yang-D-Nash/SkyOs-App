# GODAI · Zweite Lesart statt automatischer Korrektur

31.12.2026 · Yotta · Arbeitsbaum main auf Basis 8a320e73. [Messwerte](godai-reflection-results.json)

## Verwendung

„Gegencheck: Alle Teammitglieder haben einen Schlüssel. Lea hat einen Schlüssel. Ist Lea zwingend im Team?“
Englisch: „Cross-check: All members hold a key. Lee holds a key. Must Lee be a member?“

Nur für in sich geschlossene Ja/Nein-Fragen. Der Befehl prüft Länge (bis 1200 UTF-8-Bytes nach dem Präfix) und Fragezeichen, nicht die Eindeutigkeit der Fragestellung. Der normale Chat bleibt bei seinem bisherigen Pfad. Lokale Werkzeuge und bestehende direkte Antworten haben Vorrang. Kein Zugriff auf externe Belege, keine Modellupdates.

GodaiReflection in GodaiProof erzeugt zwei unterschiedlich formulierte Aufträge an dasselbe lokale Modell. Beide ohne Gesprächshistorie, der zweite ohne erste Antwort. Nur exakte, gleichlautende Ja/Nein- bzw. Yes/No-Voten (Groß-/Kleinschreibung, Randabstände und optional ein Punkt toleriert) ergeben ein gekennzeichnetes Modellurteil. Bei unklarem Erstvotum entfällt der zweite Durchlauf. Keine Vorschau von Rohantworten. Uneinigkeit führt zur Rückfrage statt Übernahme in die Gesprächshistorie. Bei fehlender Ausgabe gilt der Fehlerpfad. Laufzeit und Energiebedarf können durch den zweiten Durchlauf steigen.

## Auswertung

Lokaler GGUF-Host auf dem Mac mit expliziter Profilwahl 0/1/2 und --full. Entwicklungsrunde: 12 Aufgaben deutsch/englisch × 2 Prompts × 3 Profile. semantic_holdout.py verwendete Seed 1627494243. Die erste Gegenbeispiel-Instruktion erzeugte bei Chi zwölfmal Nein nach zwölfmal Ja. Zwei Alternativen bei Chi (24 Ausgaben); auch das A/B-Format blieb einseitig. Für den separaten Test wurde vorab die kürzere Frage nach der logischen Konsequenz festgelegt.

Acht neue, manuell formulierte Aufgaben (nicht extern verblindet), je vier deutsche und englische Fragen pro Profil. Keine Optimierung auf deren Antworten. Unter anderem Reihenfolge, Mengenbeziehungen, Bedingungen, zeitliches Zusammentreffen und Budget. Beim Laborfall „nur Akkreditierte kommen ins Labor“ wird vorausgesetzt, dass die Zutrittsregel eingehalten ist.

| Profil | Erstvotum richtig / falsch | Nach Vergleich richtig / falsch / offen |
|---|---:|---:|
| Chi | 5 / 3 | 3 / 2 / 3 |
| Ka | 7 / 1 | 7 / 1 / 0 |
| Kū | 4 / 4 | 4 / 2 / 2 |
| Gesamt | 16 / 8 | 14 / 5 / 5 |

Der Vergleich hielt drei falsche und zwei richtige Antworten zurück. Fünf Fehler blieben. Die Trefferquote unter den ausgegebenen Entscheidungen lag bei 14/19 statt 16/24, die Zahl richtiger Antworten insgesamt sank. Die kleine Stichprobe begründet keinen allgemeinen Genauigkeitsgewinn. Keine automatische Aktivierung. Beispiel: Beim Umkehrschluss „Bus hält am Bahnhof“ lagen bei Ka beide Durchläufe falsch.

## Reproduktion und Abgrenzung

- scripts/godai-bench/semantic-pairs.json: Entwicklungspaare, gerade Indizes Original, ungerade erste Prüfvariante; die alternativen Chi-Prompts ersetzen die letzte Formatanweisung. Rohurteile OK/FAIL des Hosts vergleichen Zeichenketten inklusive Punkt; sie sind keine semantische Bewertung.
- scripts/godai-bench/phase04-reflection.tsv: Profil, Befehl, beide Prompts, Soll, beide Rohantworten. Reflection.swift bzw. Reflection.java mit den jeweiligen GodaiProof- und Gedächtnisquellen ausführen, TSV als erstes Argument. Beide prüfen Prompts, unerlaubte Antworten und Bytegrenze. Ausgabe: Profil, Soll, Erstvotum, Ergebnis (~ = offen). 24/24 Replay-Zeilen wortgleich, keine 24 richtigen Modellantworten.
- Eigenständiges GODAI: Android Debug Kotlin/Java offline kompiliert; iOS generischer Debug-Build unsigniert mit Xcode-Hinweis zur Platzhalter-OS-Version. Statische Checks godai_local, godai_standalone, skydown_foundation, shop_boundaries und git diff --check. Keine vollständigen SKYDOWN-Builds, physischen Geräte, UI-Laufzeit-, Abbruch- oder Apple-Systemmodell-/ONNX-Messungen. Host-Ergebnisse sind keine Geräteergebnisse.
