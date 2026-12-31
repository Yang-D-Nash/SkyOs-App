# GODAI Intelligence Benchmark V18 · 31.12.2026

Die unveränderte Forschungsvariante [GODAI Embedding V18](../v18-checks/README.md)
erkennt viele direkt benannte Themen. Bei indirekten Fragen enthält sie sich
häufig. Die größte Hürde für vollständige Dialoge ist der erste Anschluss
an eine zuvor richtig zugeordnete Frage.

## Stichprobe

1.024 synthetische Fragen, je 512 auf Deutsch und Englisch, 32 Themen.
Die [Fragenliste](questions.txt) enthält vier Zeilen pro Thema, abwechselnd
Deutsch und Englisch. Auf das Thema folgen zwei direkte, zwei indirekte
Fragen, zwei aufeinanderfolgende Rückfragen, eine Mischfrage und eine
fachfremde Frage. Die erste direkte Frage dient auch als Gesprächseinstieg.
Die Absicht ergibt sich aus der beim Schreiben vergebenen Kategorie.
Manche Einzelfragen lassen mehrere Lesarten zu. „Direkt“ bezeichnet
explizite Fachbegriffe, „indirekt“ meist eine Situation oder ein Problem.
Die Abgrenzung ist redaktionell und wurde nicht extern bewertet.

Vor der Ausführung wurden vier bereits verwendete Fragen ersetzt.
[check.py](check.py) gleicht nach Unicode-Normalisierung, Vereinheitlichung
der Großschreibung und Entfernung der Interpunktion gegen die lokalen
Testlisten und Ergebnisdateien einschließlich V13 und ausgeschriebener
Satzpaare ab. Das schließt ähnliche Inhalte und bekannte Wörter nicht aus.
Die Themen und Regeln waren beim Schreiben bekannt. Keine privaten Chats,
kein Training. Zusatzvarianten, Profilbeschreibungen, Wiederholungen und
Kontrollläufe zählen nicht als neue Fragen.

## Ergebnisse auf beiden Plattformen

| Encoder auf Originaltexten | Richtig | Falsch zugeordnet | Enthaltung |
|---|---:|---:|---:|
| Direkt, Deutsch | 77 | 0 | 51 |
| Direkt, Englisch | 93 | 2 | 33 |
| Indirekt, Deutsch | 36 | 8 | 84 |
| Indirekt, Englisch | 36 | 3 | 89 |
| Zusammen | 242 | 13 | 257 |

Direkt gelangen 170 von 256 Zuordnungen (66,4 %), indirekt 72 von 256
(28,1 %). Bei den 255 tatsächlich vergebenen Themen waren 242 richtig
(94,9 %). Dieser Anteil lässt die 257 Enthaltungen außer Betracht.
Die Wertung verwendet das ähnlichste der 32 Profile bei Kosinusähnlichkeit
ab 0,80 und mindestens 0,10 Vorsprung. Mischfragen und fachfremde Fragen
erwarten jeweils Enthaltung. Dies gelang in beiden Gruppen je 124 von
128 Mal. Die jeweils vier Fehlzuordnungen sind in der CSV ausgewiesen.
Beispielsweise wurde „Wächst Rosmarin im Schatten?“ der Beleuchtung
zugeordnet und „Where does a meteor trail end?“ dem Wandern.

Beim Wechsel aus einem anderen aktiven Thema mit vier registrierten
Profilen gelangen 165 von 256 direkten und 65 von 256 indirekten
Zuordnungen. Bei den Mischfragen und fachfremden Fragen gab es je zwei
Wechsel in 1.024 Versuchen je Gruppe mit acht Profilkonfigurationen pro
Frage. Ein unverändertes Thema ist keine Aussage über die Antwortqualität.

## Dialoge mit freiem Einstieg

| Aufeinanderfolgende richtige Schritte | Deutsch | Englisch | Gesamt |
|---|---:|---:|---:|
| Einstieg | 45/64 | 46/64 | 91/128 |
| Einschließlich erster Rückfrage | 12/64 | 14/64 | 26/128 |
| Einschließlich zweiter Rückfrage | 5/64 | 10/64 | 15/128 |

Die erste Frage muss auf das erwartete Thema wechseln. Jede Rückfrage
muss die unmittelbar vorherige Antwortmarke mit der richtigen Tiefe
übernehmen. 37 Folgen scheiterten am Einstieg, 65 am ersten und 11 am
zweiten Bezug. Somit gelangen nach einem korrekten Einstieg 26 von 91
ersten Bezügen und danach 15 von 26 zweiten Bezügen.

Bei vorgegebenem Profil gelangen 38 von 128 ersten Bezügen und 20
vollständige Folgen. Die isoliert gestellte zweite Rückfrage erhält im
Kontrollversuch keinen konkreten Gegenstand. Ihre 0 von 128 übernommenen
Marken sind kein Maß für die Erkennung im vollständigen Dialog.
In jeweils 256 Einzelproben mit fremdem bzw. leerem Kontext wurde keine
Antwortmarke übernommen. Das ist keine umfassende Datenschutzprüfung.
Die separaten [Positivkontrollen](controls.json) erreichten 64 von 64
einfachen und 59 von 64 älteren V13-Folgen. Ein Vergleich mit früheren
Erfolgsquoten auf anderen Fragen erlaubt keinen Rückschluss auf eine
Verschlechterung oder Verbesserung der Version.

## Reproduzierbarkeit und Plattformunterschied

Je 24.224 Treiberaktionen pro Hauptlauf auf Swift unter macOS ARM64 und
Kotlin/JVM mit lokalem JNI. Die Originalvektoren, Konfidenzstufen und
Dialogentscheidungen stimmten überein. Maximale Vektorabweichung bei
Originalen und Profilen null. Der erste strenge Vergleich stoppte bei
zwei abweichenden Zusatzvarianten. Die Auswertung trennt seitdem
Originale und Varianten. Die Fragen und V18 blieben unverändert.
Zwei anschließende Messungen ergaben bytegleiche CSV- und JSON-Hauptdaten.

Für die Zusatzprobe wurden Großschreibung, Unicode NFD, dreifache
Wortabstände, äußere Leerzeichen und zusätzliche Satzzeichen kombiniert.
Swift lieferte bei den Varianten von Nr. 36 (Regionalexpress) und Nr. 364
(Keramikschale) weiterhin das richtige Thema. Kotlin enthielt sich.
Die [Einzelprüfung](diagnostic.json) kombiniert die fünf Faktoren in der
genannten Reihenfolge. Bei beiden Fragen unterscheiden sich die Plattformen
genau in den 16 von 32 Kombinationen mit dreifachen Wortabständen.
Ein Ansatzpunkt ist die Zerlegung vor dem Aufruf von infer in
[Swift](../GodaiEmbeddingV18.swift) und [Kotlin](../GodaiEmbeddingV18.kt).
Der Benchmark ändert die Implementierungen nicht.

## Dateien und lokale Wiederholung

[Fragen mit Ergebnissen](questions.csv) · [Themenübersicht](topics.csv) ·
[Vollständige Messdaten](results.json) · [Prüfsummen](frozen.sha256)

In einer isolierten Routing-Kopie mit vorhandenen Bibliotheken gemäß
[V7](../v7-checks/README.md), JAVA_HOME und GODAI_INCLUDE
`bash intelligence-v18/run.sh` ausführen. Die Messung verwendet die
lokalen V18-Treiber. Sie bewertet Themenzuordnung und Gesprächsbezüge.
Sie umfasst keine generierten Modellantworten, Geräteabnahme oder
allgemeine Intelligenzmessung.
