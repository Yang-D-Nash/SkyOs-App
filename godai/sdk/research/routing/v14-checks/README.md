# GODAI Embedding V14 · 31.12.2026

Lokale Forschungsvariante für Deutsch und Englisch mit 32 Themen. Pro Sitzung
eine eigene Instanz von `GodaiEmbeddingV14` wie in [V13](../v13-checks/README.md)
verwenden. Der Aufrufer bestätigt abgeschlossene Antworten mit `finish`.
`resolvedByContext` umfasst auch die neue Zuordnung. Kein Einbau in einen Host.

## Lernverfahren

[generate.py](generate.py) erzeugt aus V13 beide Implementierungen. Der
Generator verwendet das synthetische V10-Training, die Anschlussfragen aus
V12 und V13, die V13-Wortlisten und alle [512 Benchmarkfragen](../intelligence-v13/questions.txt).
Der bisherige Benchmark ist damit Entwicklungsdaten. Die V5-Vektoren und die
numerischen V10-Gewichte bleiben erhalten. Es gibt kein laufendes Training
mit Nutzereingaben und keine neue Speicherung von Gesprächen.

* 21 gelernte Gesprächseinstiege aus einem oder zwei Wörtern kommen mindestens
  dreimal als Anschluss und mindestens doppelt so oft als Anschluss wie in
  anderen Beispielen vor. Wortlisten zählen beim Einlesen mit.
* 1.301 Merkmale aus Wörtern und Präfixen mit fünf Buchstaben kommen in
  mindestens zwei Beobachtungen und nur bei einem Thema vor. Kontrollfragen
  und allgemeine Wörter sperren Merkmale. Präfixe gelten ab sechs Buchstaben.
* Zwei unterschiedliche Wortanfänge müssen zum selben Thema passen. Bei
  einem gelernten Einstieg reicht im aktiven Kontext ein Hinweis, falls
  sämtliche Inhaltswörter zum Wortschatz passen. Widersprüchliche Treffer
  stoppen diese Ergänzung. Die bestehenden Prüfungen auf jüngsten bestätigten
  Bezug, Profilsimilarität, Konflikte und Tiefe bleiben davor aktiv.
* Bei eigenständigen Fragen greift der neue Vorschlag zuletzt nach V10.
  Die Konfidenzprüfung kann ihn weiterhin verwerfen. Ein Präfix ist nur
  eine Annäherung an Wortverwandtschaft. Gleichlautende Begriffe können
  trotz dieser Filter falsch zugeordnet werden.

## Prüfung

[160 neue synthetische Fragen](fresh.txt) nach Festlegung der Regeln,
normalisiert gegen ältere Fragenlisten geprüft. Je Thema zwei indirekte
Fragen, zwei Anschlüsse und ein Themenwechsel. Die korrekte Antwortmarke
zählt als Gesprächsbezug. Die Gegenproben verwenden ein benachbartes Thema,
eine leere Sitzung und gezielte Bedeutungswechsel. Der zweite Dialogversuch
verwendet Fragen aus V11 als Einstieg mit vier registrierten Profilen.
[Einzelmessungen](../v14-results.json) enthalten beide Versionen.

| Messung | V13 | V14 |
|---|---:|---:|
| Bezug nach bestätigtem Profil | 13/64 | 18/64 |
| Vollständiger Dialog nach frei formuliertem Einstieg | 11/64 | 16/64 |
| Indirekte Frage mit richtiger Themenzuordnung | 45/64 | 46/64 |
| Richtiger Wechsel zwischen vier Profilen bei indirekter Frage | 42/64 | 43/64 |
| Fälschlich übernommene Antwortmarken in Gegenproben | 0/160 | 0/160 |

Beide Versionen erkannten 51 der 64 frei formulierten Einstiege. Die fünf
zusätzlichen Bezüge betreffen Verspätungen, Klausurvorbereitung, Refrain,
Hinterreifen und Aufhelllicht. Bei 46 von 64 Anschlüssen fehlte V14 nach
bestätigtem Profil weiterhin der erwartete Bezug. Bei indirekten Fragen
enthielt sich der Encoder 18 Mal. Es gab in dieser Gruppe keine falsche
Themenprognose. In den älteren 112 V11-Fällen blieben vier unerwünschte
Zuordnungen bei 48 Misch- und Fremdfragen bestehen. Die Ergebnisse dieser
112 Fälle und der V9-Langdialoge waren für V13 und V14 identisch.

Auf den 128 bereits zum Lernen verwendeten Benchmarkanschlüssen stiegen
die Treffer von 16 auf 28. Diese Zahl misst keine Generalisierung.
Die Stichprobe ist synthetisch und klein. Getestet wurden Routing und
Kontextbezug auf macOS ARM64 und Kotlin/JVM mit lokalem JNI. Die Qualität
generierter Antworten und der Betrieb auf Mobilgeräten bleiben offen.

## Lokale Wiederholung

In einer isolierten Kopie der Forschungsdateien mit den lokalen Bibliotheken
gemäß [V7](../v7-checks/README.md), JAVA_HOME und GODAI_INCLUDE im
Routing-Verzeichnis ausführen. Die Skripte laden keine Abhängigkeiten nach.

```sh
python3 -B v14-checks/generate.py
bash v14-checks/run.sh
```

Der Generator muss dieselben Quellen wie im eingefrorenen Manifest liefern.
Der Vergleich verlangt übereinstimmende Entscheidungen beider Implementierungen
und prüft Vektoren mit einer Toleranz von 1e-12. Laufzeiten fließen nicht ein.
