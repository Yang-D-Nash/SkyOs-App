# GODAI · Themenwechsel, Übersetzen und Rechenprüfung

Lokale Entwicklungsprüfung auf macOS arm64, Branch main auf Basis 8a320e73. Synthetische Daten. Keine Übernahme echter Gespräche und keine serverseitigen Änderungen.

## Was geändert wurde

- Die gemeinsame Eingabepolitik von SKYDOWN und GODAI gewichtet seltene Wörter im Nutzertext stärker. Kurze Codes mit Buchstaben und Ziffern sowie großgeschriebene Kürzel werden berücksichtigt. Bei mehr als zwei Paaren und über 1.024 geschätzten Bytes werden bis zu zwei stärkste Treffer ausgewählt, chronologisch geordnet. Der letzte Austausch bleibt zusätzlich, wenn er gar keine Treffer hat. Keine Ausweitung des flüchtigen Acht-Paare-Fensters. Kein semantisches Langzeitgedächtnis: Mehrdeutige Kürzel, Pronomen und mehrere verknüpfte Angaben bleiben schwierig.
- Bei einer eigenständigen DE/EN-Übersetzung mit unterstützter Anweisung und Text nach dem Doppelpunkt erhält das Modell keinen alten Gesprächsverlauf. Der Verlauf der Sitzung wird dadurch nicht gelöscht. Freie Folgeaufträge ohne eigenen Quelltext bleiben kontextabhängig. Das Glossar bleibt bei 47 Begriffspaaren.
- Bei „Prüfe: 84 - 19 = 64“ wird die rechte Seite unabhängig neu berechnet und die korrekte Gleichung ausgegeben. Unterstützt: Prüfe:/Check:, ein +, -, * oder ×, zwei nichtnegative ganze Operanden bis neun Ziffern, ganzzahlige Behauptung bis 18 Ziffern mit optionalem Minus. Keine allgemeine Verifikation von Modellantworten. Unbekannte Syntax wird nicht teilweise gerechnet und kann weiterhin ans Modell gehen.

## Ergebnisse · 30.12.2026

[Alle Antworten](godai-phase04-themenwechsel.json), exakte Referenztreffer vor → nach. Pro Profil ein Durchlauf. Bei Kū wurde der zweite Lauf wegen Speicherdruck nach Fall 6 unterbrochen und ab Fall 7 separat fortgesetzt. Jeder dieser Fälle besitzt einen eigenen Verlauf; keine Wiederholung zur Auswahl besserer Antworten.

| Profil | Übersetzungen /6 | Projektzuordnung /4 | Gleichungsformat /4 |
|---|---:|---:|---:|
| Chi | 0 → 0 | 0 → 4 | 0 → 4 |
| Ka | 1 → 1 | 0 → 4 | 0 → 4 |
| Kū | 1 → 2 | 0 → 4 | 0 → 4 |
| Apple | 3 → 3 | 0 → 4 | 0 → 4 |

Der Projektvergleich prüft vier sehr ähnliche Fragen mit wechselndem Kurzcode. Die Verbesserung ist nicht auf beliebige Unterhaltungen übertragbar. Bei Gleichungen waren vorher einige Zahlen richtig, aber nicht im Referenzformat. Nun rechnet eine feste Regel, kein Modell. Bei Übersetzungen ist der einzige zusätzliche exakte Treffer „The room tone is missing.“ statt „Room tone is missing.“ – kein Beleg für bessere Semantik. Chi vermischte Deutsch und Englisch und lieferte teils nur einzelne Wörter; Apple gab einmal nichts aus. „Der Dreh startet um 20 Uhr.“ war inhaltlich richtig, aber nicht wortgleich. Offen: Satzvollständigkeit und Verneinung in neuen, unabhängig bewerteten Fällen sowie Fehlerursache bei leerer Ausgabe.

## Prüfverfahren

[14 Eingaben](../../scripts/godai-bench/phase04-switch.json) gegen vorherige lokale Verified- und neue Switch-Binärdateien: sechs freie Übersetzungen mit störendem Vorverlauf, vier Abfragen in je acht ähnlichen Projektangaben, vier Gleichungen. Die Referenzen sind Entwicklungsfälle, kein unabhängiger Blindtest. Apple-Systemmodell mit --policy und Lite-Profil, Chi/Ka/Kū über lokalen GGUF-Host und GODAI_HOST_POLICY. Der GGUF-Treiber beendet Vorschauen über 120 UTF-8-Bytes. Leere Ausgaben im Treiber sind kein Beweis eines Modellfehlers. Keine Laufzeitmessung der App oder von Android-ONNX.

[Zehn fortlaufende Nachrichten](../../scripts/godai-bench/phase04-live-switch.json) mit echten Modellantworten im jeweiligen lokalen Verlauf: sechs Anweisungen mit Themenwechsel und Korrektur, vier Rückfragen. Beim Apple-Systemmodell vorher und nachher 10/10 exakt, darunter Kiel statt Bremen. Kein Zugewinn bei diesem kurzen Verlauf.

Swift und Kotlin/JVM: identische Direktantworten, Modellanweisungen und ausgewählte Nutzertexte in 38 Fällen (14 neue, 18 aus dem Vorvergleich, sechs Syntax-/Grenzfälle). Vier unzulässige Gleichungen ohne Regelantwort, zwei Grenzwerte korrekt. Swift-Typprüfung des SKYDOWN-Simulatorziels, Kotlin-Release-Kompilierung beider Android-Hosts offline und statische Modulgrenzen erfolgreich. Keine Geräteinstallation.
