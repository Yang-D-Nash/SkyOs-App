# GODAI · Verdeckter Vorher-/Nachher-Vergleich

30.12.2026 · main, Arbeitsstand auf 8a320e73 · nur macOS arm64 · keine Kundendaten

## Ergebnisse

[Antworten, Einzelurteile und Zweitprüfung](godai-phase04-blindvergleich.json). Vorher → Experiment → finale Wiederholung, je 15 bewertbare Aufgaben. Die letzten drei Spalten betreffen nur die finale Fassung.

| Profil | Gesamt | Übersetzung /6 | Verlauf /6 | Entscheidung /3 |
|---|---|---:|---:|---:|
| Chi | 8 → 10 → 11 | 3 | 6 | 2 |
| Ka | 9 → 10 → 11 | 4 | 6 | 1 |
| Kū | 12 → 13 → 14 | 5 | 6 | 3 |
| Apple | 11 → 14 → 13 | 6 | 5 | 2 |

Der gesamte Nettozuwachs kommt aus dem Verlauf: 14 → 24 → 23 von 24. Apple nannte im letzten Lauf einmal das richtige Ziel in einem vollständigen Satz statt ausschließlich den Ortsnamen. Bei freien Übersetzungen (18/24) und Entscheidungen (8/12) kein Nettozuwachs gegenüber vorher. Ka lieferte pro Lauf drei leere Ausgaben im Gesamtkatalog. Einzelfehler wie die Wahl des Autos bei gesperrter Straße und frei angenommene Ballgeschwindigkeiten bleiben relevant. Für eine belastbarere Prüfung: neue verdeckte Aufgaben mit wechselnden Themen, Korrekturen und konkurrierenden Treffern sowie vollständiger Ausgabe ohne Vorschauabbruch. Die Stichprobe erlaubt keine Hochrechnung auf allgemeine Intelligenz.

## Aufbau

- Ein getrennter lokaler Durchlauf des Apple-Systemmodells formulierte die Inhalte anhand von [18 Autorenaufträgen](../../scripts/godai-bench/phase04-author.json). Für die sechs Kontextaufgaben wurden die Angaben in acht synthetische Frage-Antwort-Paare eingebettet. Die erste, zweite oder dritte Nutzerangabe war relevant. Ablenkungen wurden bewusst wiederholt. Das ist kein frei geführter Langzeitdialog.
- [Aufgaben](../../scripts/godai-bench/phase04-blind.json) vor der Änderung eingefroren: SHA-256 6fdf00132a6de41aa8ad48794fafcaf143fabab0fb37b9e86a0d2a31f06452eb. 18 verschiedene Eingaben einschließlich Verlauf, nur 14 verschiedene Fragetexte. Themen und Aufgabenformen waren bekannt, konkrete Texte erst nach Einfrieren des Codes. Das Apple-Modell ist selbst Vergleichsteilnehmer. Keine externe, unabhängige Studie.
- Bewertung vor Sichtung der Ausgaben: pro Fall 0 oder 1. Übersetzung: vollständiger Sinn, Negation, Name, Zahl und Zielsprache; sinngleiche Varianten erlaubt. Verlauf: nur Ziel, Groß-/Kleinschreibung und abschließender Punkt egal. Entscheidung 12/13/16: Zug, tiefer Signalton bzw. Zimmer mit drei Fenstern, ohne widersprüchliche Begründung. 14/15/17 separat explorativ: Eiweiß-Regel, Blendung oder Ballgeschwindigkeit nicht eindeutig festgelegt. Fehlende Ausgabe zählt als nicht erfüllt, nicht automatisch als Denkfehler.
- Die Ausgabe für leere Referenzfelder im Runner ist kein Urteil. Eigene semantische Prüfung: modellverdeckte, nach Version getrennte Gruppen, identische Antworten je Fall einmal. Bewertet wurde der Sinn, keine stilistische Druckreife. Zweitprüfung des ersten A/B-Vergleichs: Apple-Systemmodell in neuer Sitzung ohne Modell- und Versionsangaben, alle 46 unterschiedlichen nichtleeren Freitexte mit klarer Referenz gemeinsam zufällig gemischt. Der Zweitprüfer akzeptierte u. a. „Auto“ trotz gesperrter Straße; daher nicht als maßgeblichen Bewerter verwenden. Die spätere Wiederholung ist ein Regressionstest, kein neuer Blindtest.
- Vergleich der vorhandenen Held-Binärdateien mit neu kompilierten Blind-Binärdateien desselben Prüfpfads. Apple: GodaiSystemQuality.swift ohne direkte Regeln (Lite). GGUF: GodaiDialogue.swift mit GODAI_HOST_POLICY, Qwen3 Q4_K_M Chi, Ka, Kū. Keine fachlichen Direktantworten vorgesehen. Der GGUF-Prüftreiber stoppt bei Vorschauen über 120 UTF-8-Bytes. Leere Ausgaben können auch vom Prüfpfad kommen. Daher keine isolierte Modellrangliste.

## Integration

Bei mehr als zwei Gesprächspaaren und geschätzten über 1.024 Bytes sucht die App nach Wortüberschneidungen in den letzten acht bereinigten Nutzereingaben. Bis zu zwei stärkste Treffer plus der letzte Austausch bleiben chronologisch erhalten. Ohne Treffer gilt das bisherige Fenster. Risiken: gleiche Allgemeinbegriffe, indirekte Verweise, mehrere zusammenhängende Fakten und unterschiedliche Unicode-Zählung. Keine Langzeitspeicherung. Die Übersetzungshilfe nennt Zielsprache, Negation, Uhrzeit und Einheiten explizit. Fragen mit „oder/or“ bekommen eine kurze Aufforderung zum Abgleich der Bedingungen. Das sind Hinweise, keine inhaltliche Garantie.

Swift und Kotlin/JVM produzierten für alle 18 Fälle identische aufbereitete Anfragen und ausgewählte Nutzertexte. Swift-Typprüfung für das SKYDOWN-Simulatorziel, Kotlin-Release-Kompilierung beider Android-Hosts offline und statische Prüfungen erfolgreich. Keine tatsächliche iOS- oder Android-ONNX-Laufzeitabnahme. SDK und Modellgewichte unverändert.

Die experimentellen Pauschalhinweise wurden nach dem ersten A/B-Lauf verworfen: Chi übersetzte bei Nr. 4 die Rettung ins Gegenteil, Ka und Kū scheiterten bei Nr. 13. Die finale Fassung verwendet wieder die bisherige Satzanleitung. Sie behält die Kontextauswahl und ergänzt zwölf Fachpaare außerhalb des Prüfkatalogs. Alle 47 Begriffspaare wurden auf Swift und Kotlin/JVM in beide Richtungen mit der jeweiligen Sollausgabe geprüft. Dies testet den Abruf, nicht die fachliche Validierung durch einen Übersetzer.

Geprüfte Quellen der **finalen** Fassung (SHA-256):

- GodaiDeviceModel.swift: 3682546f3563bc48b42f6a29d4c346fcf72a608aa23b74c70ab7e3386836f4d0
- GodaiLocalEngine.kt: 9c2e99987badd3e895f622d403d75fd889c77d85fbff744f4d79086a0f04adb1

Experimenteller Zwischenstand (SHA-256):

- GodaiDeviceModel.swift: 921d66dad665b9c9d8be85b4ac406f9ea16d237117a54b528fd597715a94c89f
- GodaiLocalEngine.kt: 268133f4c4e7e6d37d80951c10e88ed2b88b3454c9d1ef7d3dcad65c4aaecb05
