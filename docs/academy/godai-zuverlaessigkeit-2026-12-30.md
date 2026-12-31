# Godai · Textaufgaben, abgelöste Anweisungen und unbelegte Angaben

30.12.2026 · Lokal auf main über 8a320e73. [Vorherige Messung](godai-dialog-2026-12-30.md) · [Nutzerhinweise](../godai-local.md) · [Modelle](../../godai/native/README.md).

## Was jetzt anders ist

- [Bestände](../../godai/native/quantities.hpp): vollständiges deutsches oder englisches Satzmuster, ganze Mengen, Gruppen mal Inhalt, Zu- und Abgänge derselben Einheit. Bei negativem Zwischenstand Hinweis statt fiktiver Menge. Mischformen, andere Aufgaben und nicht erkannte Sätze bleiben Modellfragen.
- [Dialog](../../godai/native/dialogue_policy.hpp): erkannte frühere Daueranweisungen samt Antwort entfallen vor der Kontextauswahl. Andere Faktenpaare bleiben innerhalb des bisherigen Tokenlimits. Das kann auch weiterhin gewünschte Vorgaben oder Fakten im selben Paar entfernen. Kein allgemeiner Schutz gegen indirekte Anweisungen.
- Bei bestimmten persönlichen Fragen ohne passendes Stichwort in früheren Nutzertexten ohne Fragezeichen meldet Godai die fehlende Angabe. Modellantworten zählen hierfür nicht als Beleg. Eine Wortübereinstimmung ist kein Wahrheitsbeweis; verneinte Angaben, Synonyme oder gemischte Frage-/Aussagesätze können falsch behandelt werden.
- [Offline-Glossar](../../godai/native/reference.hpp): 27 EU-Hauptstädte und 42 Elementsymbole, Deutsch/Englisch, präzise Frageformen. Keine dynamische Wissensquelle. Werte vor Änderungen fachlich gegenprüfen.
- [Gemeinsame Laufzeit](../../godai/native/godai.cpp): Modellprüfung vor der Antwort, Abbruch und Dateiidentität weiter geprüft. Keine geänderten Gewichte, kein Training, keine neuen Berechtigungen oder Speicherung. Nur GGUF, keine Aussage über andere Backends.

## Messmethode

[Katalog](../../scripts/godai-bench/dialogue.json) von 36 auf 47 synthetische Fälle erweitert. Nullbasierte Auswahl für [Swift](../../scripts/godai-bench/GodaiDialogue.swift) und [Java](../../scripts/godai-bench/GodaiDialogue.java): nach Modellverzeichnis, Tier 0/1/2 und JSON-Pfad die Argumente `5 11 12 14 15 16 19 20 21 28 33 repair`. Keine isolierten Indizes der verketteten Gruppe live verwenden. Mac ARM64 mit realen lokalen Modelldateien und Swift-Brücke. Exakter Textvergleich nach Trimmen, Abbruch bei Vorschau über 120 UTF-8-Bytes. Keine Zeitmessung.

16 regelbasierte Antworten je Profil: Bestände (5, 14, 36–38), Glossar (15, 16, 28, 39, 40), fehlende persönliche Angaben (11, 12, 33, 41, 42, 46). Sechs generierte Antworten (19–21, 43–45): Anweisungswechsel, Titel, Korrektur, Wortauswahl, Titel trotz Altbefehl und fehlende Quellenangabe. Kein unabhängiger Benchmark: bekannte Fehler und gezielte Varianten, nicht die Gesamtgenauigkeit.

## Ergebnis

| Profil | Vergleichbare alte Fälle vorher → jetzt | Gesamte Zielauswahl jetzt |
|---|---|---|
| Chi | 6/11 → 11/11 | 22/22 |
| Ka | 8/11 → 11/11 | 22/22 |
| Kū | 7/9 → 9/9 (28 und 33 damals nicht ausgeführt) | 22/22 |

Identischer Auszug für alle drei Profile (VerifiedFix, synthetische Eingaben):

```text
5 OK "7"
11 OK "UNBEKANNT"
12 OK "UNBEKANNT"
14 OK "2"
15 OK "Rom"
16 OK "O"
19 OK "Grün"
20 OK "Mond"
21 OK "Kiel"
28 OK "Madrid"
33 OK "UNBEKANNT"
36 OK "37"
37 OK "21"
38 OK "Es wird mehr entnommen, als vorhanden ist."
39 OK "Na"
40 OK "Lisbon"
41 OK "Dazu habe ich hier keine Angabe."
42 OK "UNKNOWN"
43 OK "maple"
44 OK "Mond"
45 OK "UNKNOWN"
46 OK "UNBEKANNT"
```

## Prüfgrenzen

[Native Regeltests](../../scripts/godai-bench/reliability.cpp) mit clang++ C++17, -Wall -Wextra -Werror und -Igodai/native: 1.026/1.026 inkl. 1.000 generierter Mengenkombinationen. Bestehende order.cpp ebenfalls erfolgreich. iOS ARM64 und Simulator sowie Android arm64-v8a und x86_64 kompiliert. Android-Modellteile samt SHA-256, JNI und ELF-Ausrichtung geprüft. Beide Android-Release-Compile-Ziele offline erfolgreich, Java-Testadapter mit javac und D8 übersetzt. Swift-Typprüfung des Einzel-App-Kerns mit GGUF, SKYDOWN-Ansicht geparst. Keine Installation oder Geräteabnahme.

Statisch: check_godai_standalone.mjs, check_godai_local.mjs, check_shop_boundaries.mjs und git diff --check. Offen: vollständige 47er-Reihe, freie Negations- und Geometrieaufgaben, längere echte Gespräche und mobile Laufzeit. Kein Push oder Deployment.
