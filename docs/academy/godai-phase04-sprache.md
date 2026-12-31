# GODAI · Sprachverständnis und Fachübersetzung

30.12.2026 · main, Arbeitsstand auf Basis 8a320e73 · macOS arm64 · lokal, keine Kundeninhalte

## Was sich geändert hat

Die Swift- und Kotlin-Regeln vor der Generierung erkennen 35 Fachbegriffe (Deutsch ↔ Englisch) und 18 Formulierungen für Listenaktionen. Beispiel: „Translate to German; remove duplicates; sort alphabetically: lens, lens, frame rate“. Nur vollständig verstandene Ketten werden direkt beantwortet. Unbekannte Teile führen zum bisherigen Antwortpfad mit der ursprünglichen Aufgabe, nicht zu einem Teilergebnis. Keine Änderung des SDK oder der Modellgewichte.

- Ein bis vier Anweisungen vor dem Doppelpunkt, danach 1–32 kommagetrennte Elemente (je höchstens 80 UTF-8-Bytes). Zählen nur am Ende. Duplikate ohne Beachtung der Großschreibung entfernen, erste Schreibweise behalten. Einfache Sortierung, keine vollständige sprachspezifische Kollation. Direkte Ausgabe begrenzt auf 2.048 Bytes.
- Bei unterstützten Satzübersetzungen und Zusammenfassungen erhält nur der lokale Generierungsschritt bis zu vier passende Glossarhinweise und die Vorgabe, Namen, Zahlen und Verneinungen zu erhalten. Kein angereicherter Verlauf. Bei Überschreitung der 2.048-Byte-Grenze keine Anreicherung. Keine Garantie für die inhaltliche Richtigkeit.

## Prüfdesign und Nachweise

[24 neue Aufgaben](../../scripts/godai-bench/phase04-unseen.json) nach Implementierung erstellt, vor Ausführung fixiert. Keine identischen normalisierten Fragen in vier früheren Katalogen; keine Nachoptimierung auf diese Antworten. Interne Prüfung, kein unabhängiger externer Blindtest: gleicher Autor, teils bekannte Satzmuster und Glossarbegriffe. Ab jetzt Regressionstest. [Einzelausgaben](godai-phase04-sprache-results.json) mit nullbasierten IDs, „-“ bedeutet keine direkte Antwort. SHA-256 des Katalogs steht in der Ergebnisdatei.

| Exakte Übereinstimmungen | Begriffe /6 | Ketten /6 | Verständnis /6 | Sätze /4 | Zusammenfassung /2 | Gesamt /24 |
|---|---:|---:|---:|---:|---:|---:|
| Apple vorher | 1 | 0 | 5 | 2 | 0 | 8 |
| Apple nachher | 6 | 5 | 5 | 2 | 0 | 18 |
| Chi | 6 | 5 | 5 | 0 | 0 | 16 |
| Ka | 6 | 5 | 4 | 2 | 0 | 17 |
| Kū | 6 | 5 | 5 | 2 | 0 | 18 |

Nach Entfernen äußerer Leerzeichen zählen auch Schreibweise und Satzzeichen. Das misst Formattreue mit, nicht allein Bedeutung. Swift und Kotlin lieferten dieselben 13 direkten Treffer und 11 Weiterleitungen; zusätzlich stimmten zwölf Grenzfälle überein (acht Weiterleitungen, vier direkte Antworten). Unter den elf generierten Antworten waren nur 5 Apple-, 3 Chi-, 4 Ka- und 5 Kū-Antworten exakt. Der Zuwachs bei Apple stammt aus Begriffen und Listen, nicht aus besserer freier Textproduktion.

## Befunde und nächste Abnahme

- Nr. 11: „shot, shot, location“ war nicht vollständig abgedeckt. Kein Modell lieferte exakt die geforderte „2“. Bei Nr. 15 gaben Chi und Kū nur 57 statt 98 aus; Ka lieferte die richtige Rechnung statt allein der Zahl.
- Nr. 18: „sichern“ im Sinne einer Sicherungskopie blieb mehrdeutig. Nr. 21 und 23 zeigen die Grenzen des Vergleichs: formelle Anrede oder eine treffende Paraphrase können trotz korrektem Sinn durchfallen.
- Separater Wiederholungstest aus phase04.json, IDs 0–2, Reihenfolge im Ergebnis: Chi, Ka, Kū. „Fundbüro“ bei Ka und Kū korrekt, Chi ließ den Ausdruck teilweise deutsch. Nur Kū übersetzte den Dreh und 20 Uhr gemeinsam richtig. Diese Fälle zählen nicht zu den 24.
- Nächste Prüfung: unabhängig zusammengestellte neue Dialoge, getrennte Bewertung von Bedeutung, Zahlen, Verneinungen und Format. Gerätemessung von iOS und Android-ONNX steht aus.

## Technische Grenzen

Apple: GodaiSystemQuality.swift mit lokaler Systemmodell-Ausführung, Lite-Profil, vorher vorhandene Vergleichsbinärdatei, danach neu kompiliert. Chi/Ka/Kū: GodaiDialogue.swift mit lokaler Host-Policy und GGUF Q4_K_M (0,6/1,7/4 Mrd. Parameter); kein Vorher-Lauf dieser drei Profile. Swift- und Kotlin-Regeln separat auf dem Mac ausgeführt, nicht die komplette App mit SDK und UI. Keine Aussagen zu Gerätegeschwindigkeit oder Produktionsreife.

Swift-Typprüfung der betroffenen SKYDOWN-Quellen für Simulatorziel, Offline-Kotlin-Release-Kompilierung beider Android-Hosts und check_device_free_quality.mjs erfolgreich. Kein Gerätestart. SHA-256 der geprüften Quellen:

- GodaiDeviceModel.swift: 974b643dd8266d2eab4c933e69a3a301c66b675235138a7041d8b53b9db1ff84
- GodaiLocalEngine.kt: 0b4e08f24c6ca6760db7bbbc5de78efd0b55277ccc53d610018f05083faaa3ae
