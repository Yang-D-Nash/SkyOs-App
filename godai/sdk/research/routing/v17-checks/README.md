# GODAI Embedding V17 · 31.12.2026

Lokale Forschungsvariante für Swift und Kotlin. Eine Instanz von
`GodaiEmbeddingV17` pro Sitzung wie in [V16](../v16-checks/README.md)
verwenden. Der Aufrufer verarbeitet bei einem Widerspruch das bestehende
Ergebnis `NeedsContext` mit Grund `MISMATCH` bzw. `.needsContext(.mismatch)`.
Es gibt keine Änderung am Host oder an RC.1.

## Verfahren

Der [Generator](generate.py) ergänzt V16 um eine gemeinsame Liste mit
[383 Substantivformen](forms.txt) und [Verbformen](grammar.txt). Mehrere
mögliche Merkmale werden als Bitmaske kombiniert. Für Deutsch stehen
1, 2, 4 und 8 für Maskulinum, Femininum, Neutrum und Plural, für Englisch
16 und 32 für Singular und Plural. Diese Kennung wird beim Abschluss
einer kontextbezogenen Anfrage im flüchtigen Frame gespeichert. Es wird
kein zusätzlicher Fragetext gespeichert und kein Gespräch zum Training benutzt.

Bei genau einer erkannten Form übernimmt V17 die möglichen Merkmale.
Bei zwei benachbarten englischen Substantiven mit einem ersten Wort im
Singular bestimmt das letzte den Numerus. Sonst bleibt der Wert unbekannt.
Bevor der Router eine Antwortmarke weitergibt, prüft er ausgewählte
Modalfragen und Nebensätze mit „wenn“, „falls“ oder „if“. Er unterscheidet
Subjekt und Objekt und prüft bei bekannten Verbformen die Übereinstimmung
im Numerus. Ein erkannter Widerspruch stoppt die Übernahme und führt zu
einer Rückfrage. Die neue Regel erzeugt selbst keinen Bezug.

Unbekannte Wörter, mehrere Gegenstände, eingeschobene Adverbien und
mehrdeutige Pronomen können die Prüfung einschränken. Der Router analysiert
keine vollständige Satzstruktur. Die Wortlisten sind handgeschrieben.
Die numerischen Modellgewichte bleiben unverändert.

## Vergleich

Pro Paar wurde dieselbe Sitzung zweimal neu aufgebaut und jeweils genau
ein Pronomen oder Verb geändert. Als Treffer zählt nur die richtige
vorherige Antwortmarke bei Tiefe zwei. Die falsche Variante darf diese
Marke nicht übernehmen. Ein fehlender Bezug kann eine Rückfrage oder
eine Weitergabe ohne Marker sein.

| Synthetische Satzpaare | Richtige Bezüge V16 → V17 | Falsche Bezüge V16 → V17 |
|---|---:|---:|
| [48 Entwicklungspaare](pairs.txt) | 38 → 38 | 37 → 0 |
| [12 englische Wortgruppen](compound.txt) | 7 → 7 | 7 → 0 |
| [24 abschließende Paare](fresh.txt) | 18 → 18 | 17 → 0 |

Die ersten beiden Gruppen dienten zur Entwicklung. Im ersten Durchlauf
blieb „revision notes“ falsch verknüpft. Nach der ersten Korrektur waren
„logo fonts“ und „logo layout“ noch problematisch. Die endgültige Regel
wertet bei englischen Wortgruppen nur die englischen Numerusmerkmale aus.

Die [Schlussprüfung](fresh.json) wurde erst danach erstellt. Ihre
48 Varianten sind nach Normalisierung von den beiden Entwicklungsgruppen
verschieden. 23 von 24 Einstiegen gelangen. Sechs gültige Rückfragen
blieben einschließlich des verfehlten Einstiegs ohne passenden Bezug.
Alle gültigen Varianten in allen drei Gruppen ergaben dieselbe Ausgabe
wie V16. Die Stichproben sind klein und in Kenntnis der Regeln erstellt.
Sie messen die Zuordnung von Gesprächsbezügen, keine allgemeine Sprachkompetenz.

Im [Hauptlauf](../v17-results.json) blieben alle 43 vollständigen
V16-Dialoge und alle 52 vollständigen Dialoge aus der älteren V15-Reihe
erhalten, jeweils von 64. Die unpassenden Kombinationen „clips / it“
und „bishop / them“ führten zur Klärung. „Teig / wenn er zunimmt“ bleibt
grammatisch plausibel und wurde im themenfremden Kontrolllauf weiter
verknüpft. Nach Wechsel und Löschen gab es in beiden Reihen keine
Übernahme. Bei [freien Einstiegen](extra.json) blieben 34 von 64
Dialogen vollständig. Die 112 V11-Fälle und der V9-Langdialogvergleich
stimmten mit V16 überein. 606 Zustandsprüfungen, 118 Rückfrageaktionen,
67 Aktionen an Sitzungsgrenzen und 24 Konfliktaktionen bestanden.

## Lokale Wiederholung

In einer isolierten Kopie der Forschungsdateien mit vorhandenen Bibliotheken
gemäß [V7](../v7-checks/README.md), JAVA_HOME und GODAI_INCLUDE im
Routing-Verzeichnis ausführen.

```sh
python3 -B v17-checks/generate.py
bash v17-checks/run.sh
python3 -B v17-checks/extra.py
python3 -B v17-checks/fresh.py
```

Die Quellgenerierung lieferte wiederholt identische Prüfsummen. Swift
auf macOS ARM64 und Kotlin/JVM mit lokalem JNI lieferten übereinstimmende
Entscheidungen. Die Prüfung umfasst keine Mobilgeräte oder generierten Antworten.
