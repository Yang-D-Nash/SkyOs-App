# GODAI · Freier Dialog mit E5 · 31.12.2026 MEZ

Lokaler Entwicklungsvergleich, kein Blindtest und keine mobile Abnahme.
[Antworten](godai-phase04-e5-dialogues.json) · [Kontexte](../../scripts/godai-bench/E5Dialogues.swift)
· [Hostlauf](../../scripts/godai-bench/e5_dialogues.py) · [E5](godai-phase04-e5-memory.md).

## Änderung

Swift und Kotlin reichen statt zwei nun höchstens drei direkte aktive
Relationsangaben plus einen eindeutig verknüpften Folgesatz weiter.
Beispiel: Meteor → Verlag Nord → Zentrale Bremen. Bei mehreren möglichen
Anschlüssen keine willkürliche Wahl des jüngsten. Der E5-Favorit bleibt am
Ende. Unveränderte Grenzen: acht Gesprächspaare, 32 Schritte je Relation,
kein globaler Speicher. Ein Namensgleichklang ist kein Identitätsnachweis.
Bei vier Belegen können weniger letzte Gesprächsbeiträge Platz finden.

## Manuelle Wertung

Nur wenn alle gefragten Werte vorliegen und kein Widerspruch dazu, zählt
ein Treffer. Reihenfolge: Lio (Bern), Ida (Linz statt Basel oder Arbeitsort
Graz), Meteor (Nord und Bremen), Vera (Lima und Bern), Orion (Mira und Kiel).
Fakten, nicht Grammatik oder Antwortsprache. Ein Durchlauf pro unterschiedlichem
Kontext. Keine Schätzung einer allgemeinen Erfolgsquote.

| GGUF | Alt ohne E5 | Neu mit E5 | Vollständige Folgeantworten |
|---|---:|---:|---:|
| Chi | 0/5 | 4/5 | 1/2 |
| Ka | 0/5 | 3/5 | 1/2 |
| Kū | 0/5 | 4/5 | 1/2 |

Der Gewinn kommt überwiegend vom größeren Belegfenster. Bei neuem Fenster
änderte E5 nur die Reihenfolge für Lio und Meteor (noE5ChangedOnly).
Ohne E5 ebenfalls 11/15 vollständige Antworten. Chi gibt mit E5 nur Nord
statt beider Werte, ohne E5 Bremen als Verlag. Kein isolierter Nachweis
eines E5-Qualitätsgewinns. Kompakte Zusammenfassung als ein Beitrag (compact)
nicht übernommen: Ka verbessert Ida, Kū verliert Mira. Zwei zusätzliche
Negativfragen (negativeBefore, Kontext nach Änderung identisch) bleiben
kritisch: bei widersprüchlichem Wohnort nennt nur Kū die Unsicherheit;
beim fehlenden Geburtsort erfinden alle drei eine Antwort. Nicht im
Hauptnenner, da dort nur lösbare Fälle geprüft wurden.

## Verfahren und Reproduktion

Mac ARM64 auf Yotta, lokaler GGUF-Host freeapp, Qwen3 0.6/1.7/4B Q4_K_M.
SHA-256 des Hostprogramms im Python-Skript. Kein Apple-Systemmodell oder
Android-ONNX. Swift-Snapshot mit 2–4 synthetischen Fakten und 12 anderen
Fragen; vorgegebene kurze Antworten, nicht 16 frei generierte Gesprächsrunden.
Echte Modellantworten für Endfragen und je zwei Fortsetzungen. Modellkontext
über GodaiTurnPolicy, nicht die gesamte UI oder nachgelagerte Antwortprüfung.
Atlas ausgeschlossen (direkter Speicherpfad). Erste live-Zeilen des alten
Hosts ohne Verlauf ausgeschlossen. Maßgeblich für followUp ist nur der
erste Teil von replay mit erneutem Snapshot und echter Modellantwort:
Vergleich Bern/Essen (Chi: Blau, Ka vollständig, Kū nur Essen) und Satz über
Idas Wohnort (Ka übernimmt den eigenen Fehler). Diese Fortsetzungen sind
zwei getrennte Dialogzweige. Keine dauerhafte Ablage privater Eingaben.

Labor: /Volumes/SkyOS-Workspace/BuildCache/E5Talk.M4CUOUS7, v2 = neue
Kontexte, verify = identische erneute Aufbereitung nach Eindeutigkeitsprüfung.
Für neue Läufe leeres Verzeichnis verwenden. E5Dialogues.swift mit
GodaiConversationMemory.swift, GodaiRelationEmbedding.swift, GodaiDeviceModel.swift,
GodaiE5.swift und der nativen E5-Bibliothek auf macOS kompilieren.
PREP mit Argumenten E5-Modellordner und Arbeitsordner ausführen.
Danach e5_dialogues.py mit Host, GGUF-Ordner, Arbeitsordner, Profilnummer
0/1/2; erneut mit zusätzlich PREP und E5-Modellordner für replay.
Für Kū kompakte Variante separat mit Host und 1replay.json --full 2 3 4 5 6.
Host-FAIL ist exakter Textvergleich, keine semantische Wertung.

Swift und Kotlin jeweils 139/139 plus neue Verknüpfungsprüfungen,
statische GODAI-/Standalone-, Foundation-, Shop- und Whitespace-Prüfungen.
Offen: Unsicherheit vor der freien Generierung, vollständige Antworten
bei Mehrfachfragen, längere echte Rückkopplung, mobile Laufzeiten.
