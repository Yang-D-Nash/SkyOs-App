# GODAI Embedding V9 · 31.12.2026

Lokale Forschungsvariante für Swift und Kotlin, basierend auf dem
[V8-Router](../v8-checks/README.md). Der [Generator](generate.py) übernimmt
die unveränderten V8-Quellen als Eingabe und erzeugt eigenständige V9-Dateien.
Dies ist eine regelbasierte Erweiterung im bisherigen 24-dimensionalen
Vektorraum. Es wurden keine Gewichte neu trainiert.

## Verwendung

Pro privater Sitzung eine Instanz von GodaiEmbeddingV9. Profile über
setEmbeddedProfile setzen. Bei begin die Sprache angeben und die Entscheidung
des Routers beachten. Bei einer freien Frage nur die übergebene reference
verwenden. Erst die über finish bestätigte Antwort kann den nächsten
V9-Bezug liefern. Abgebrochene Arbeit mit cancel verwerfen. clear löscht
die Sitzung, close schließt sie dauerhaft.

Swift liefert bei fehlendem Kontext `case .needsContext(let reason)`,
Kotlin `is GodaiEmbeddingV9.Result.NeedsContext` mit `result.reason`.
`reason.prompt(language)` liefert eine [lokalisierte Rückfrage](prompts.txt)
für fehlenden Kontext, Mehrdeutigkeit, unpassendes Stichwort oder erreichte
Grenze. Die Präzisierung ist eine neue Eingabe für begin. reply bleibt den
Auswahlprompts von GodaiClarifier vorbehalten. Der bisherige V8-Typ bleibt
unverändert.

V9 verwendet die jeweils letzte bestätigte Antwort je Thema. Eine vage
Rückfrage wie „Warum?“ darf bis Tiefe zwei anschließen. Für Tiefe drei
und vier ist ein passendes Profil nötig (Kosinus mindestens 0,80) und
zusätzlich ein vollständiges [Satzmuster](patterns.txt) oder ein geprüftes
Stichwort. Das gemischte Stichwort muss zum Profil passen. Die fünfte
erkannte Rückfrage bittet um erneute Formulierung. Es gibt keinen
zusätzlichen Langzeitspeicher. Unbekannte Formulierungen können im lokalen
Standardpfad ohne Bezug landen. Ein expliziter Themenrücksprung kann den
letzten Bezug des gewählten Themas wieder aufnehmen.

## Vergleich

[Ergebnisse](../v9-results.json) aus zwei bytegleichen Durchläufen auf
macOS ARM64 und Kotlin/JVM mit lokalem JNI. Swift und Kotlin stimmten
bei den geprüften Entscheidungen, Antwortmarken und Tiefen überein.
Vektortoleranz 1e-12. Beide bestanden die 606 bisherigen Zustandsprüfungen,
vier Konfliktfolgen mit 24 Aktionen und 110 Aktionen zu Rückfragegründen,
Sprachen, Profilgrenzen, Abbruch, Themenwechsel und Wiederaufnahme.

| Messung | V8 | V9 |
|---|---:|---:|
| V8-Einstiege mit richtigem Wechsel | 29/32 | 29/32 |
| Wechsel und beide bisherigen Rückfragen | 18/32 | 25/32 |
| Neue Folgen mit mindestens zwei richtigen Bezügen | 2/32 | 22/32 |
| Neue Folgen mit vier richtigen Bezügen | 0/32 | 22/32 |
| Alte Antwort bei themenfremden Kontrollfragen übernommen | 0/16 | 0/16 |

[16 neue Folgen](dialogues.txt) mit vier Rückfragen, je acht Folgen auf
Deutsch und Englisch, wurden jeweils in zwei vorgegebenen Themen getestet.
Das ergibt 64 verschiedene Rückfragen plus [16 Kontrollen](controls.txt).
Die Texte wurden nach dem Festschreiben der Regeln mit Kenntnis der Regeln
erstellt. V8 war auf zwei Rückfragen begrenzt. Die Wiederholungen sind
keine unabhängigen Stichproben. Bei fünf verschiedenen Folgen erkannte
V9 bereits den Einstieg in die Rückfragen nicht. Dazu gehört „Was bringt
mir das konkret?“. Auf den bisherigen V8-Kontrollen blieben fünf von
32 Einzelzuordnungen unerwünscht. Gemessen wurde die Übergabe der unmittelbar
vorherigen synthetischen Antwortmarke. Antwortqualität, freie Gespräche
mit echten Nutzern und mobile Abnahme sind offen.

## Lokale Wiederholung

In einer isolierten Testumgebung gemäß [V7](../v7-checks/README.md) mit
vorhandenen Bibliotheken, JAVA_HOME und GODAI_INCLUDE im kopierten
Routing-Verzeichnis `bash v9-checks/run.sh` ausführen. Die Treiber nutzen
den historischen Opcode v6 für die jeweilige Version. Optional erzeugt
`python3 v9-checks/generate.py` die V9-Quellen erneut. Die Manifeste
frozen.sha256 und inputs.sha256 sichern die Quellen und Testfragen ab.
