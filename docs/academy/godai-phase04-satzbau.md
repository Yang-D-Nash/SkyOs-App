# GODAI · Satzbau und Tonfall

30.12.2026 · main, Arbeitsstand auf Basis 8a320e73. Synthetische Entwicklungsfälle, kein unabhängiger Blindtest. [Antworten und Einzelfälle](godai-phase04-satzbau.json)

## Was in beiden Apps greift

1. „Korrigiere die Grammatik:“ mit genau einer erkannten Mengenangabe vor Szene, Video, Clip, Bild, Termin oder Kamera: Das Modell erhält Singular und Plural sowie nur den zu korrigierenden Text. Zahlen 2–999 oder deutsche Zahlwörter zwei bis zehn. Gibt das Modell den Ausgangstext unverändert zurück, ersetzt eine lokale Regel nur das identifizierte Wort. Kein Eingriff in anders formulierte Antworten. Das ist keine umfassende Kasusprüfung: Dativ, Eigennamen und Zitate bleiben Risiken.
2. „Etwas freundlicher bitte“ oder „Make it warmer“ nach einer unterstützten direkten Aufforderung nutzt nur den letzten Austausch mit getrennten Nachrichtenrollen. Die Eingabe im Verlauf bleibt der Originaltext. Keine pauschale Veränderung anderer Gespräche. Die Bitte kann unpassend sein, wenn etwa „Check“ kein Imperativ ist.
3. Übersetzungen ins Deutsche mit „We/I need/have“, einem Artikel, optional „new“ und einem von 17 Filmbegriffen: lokaler Satzbau mit Akkusativ, Artikel und Adjektivendung. Nur vollständige positive Einzelsätze mit Punkt. Die Antwort bleibt für Folgefragen verfügbar, ohne Modellkennzeichnung. Mehrere Objekte, Verneinungen und Zusätze bleiben im bisherigen Pfad.

## Ergebnisse

[Sechs Mengenaufgaben, jeweils mit und ohne Hilfe](../../scripts/godai-bench/phase04-plural.json). Wortgleiche Antworten im macOS-Host, ein Durchlauf. Die letzte Spalte zeigt die **separate** Wiedergabe der Modellantworten durch die lokale Regel, keine zusätzliche Modellmessung.

| Profil | bisher | mit Sprachhinweis | mit anschließender Regel |
|---|---:|---:|---:|
| Chi | 2/6 | 5/6 | 6/6 |
| Ka | 5/6 | 5/6 | 6/6 |
| Kū | 4/6 | 6/6 | 6/6 |
| Apple | 6/6 | 6/6 | 6/6 |

Ka verbesserte „vier Clips“, verlor aber „sechs Kameras“. Die lokale Regel griff dort und bei Chi („zwei Termine“). 24/24 ist das Ergebnis dieses eng begrenzten Satztyps, keine allgemeine Sprachquote.

[Sprachproben](../../scripts/godai-bench/phase04-language.json): Bei den beiden übernommenen Höflichkeitsaufgaben (Index 10 und 13) übernahmen Chi und Ka vorher den Befehl wortgleich. Danach formulierten sie jeweils eine Bitte mit derselben Frist. Apple war schon vorher höflicher. Kū wurde für diese beiden Umformulierungen nicht gemessen. Keine Beispiele als Teil der laufenden Anweisung: Im Versuch kopierte Chi Inhalte eines fremden Beispiels. Allgemeine neue Übersetzungsprompts wurden wegen Bedeutungsfehlern verworfen. Freie Grammatik, die Kongruenz bei „das Team“ und komplexe Übersetzungen bleiben offen.

Swift und Kotlin/JVM: 69 identische Entscheidungen mit Sollvergleich, darunter 24 Wiedergaben, zehn explizit gebildete Sätze und Negativfälle. Getestet wurden extrahierte App-Regeln und die jeweiligen Modellanweisungen separat, nicht die UI. Lokale Modelltreiber: Apple-Systemmodell und GGUF-Host (Vorschaugrenze 120 Bytes), nicht Android-ONNX. Swift-Typprüfung des SKYDOWN-Simulatorziels, Kotlin-Release-Kompilierung beider Android-Hosts offline und statische Prüfungen erfolgreich. Keine vollständige iOS-Einzel-App- oder Geräteabnahme.
