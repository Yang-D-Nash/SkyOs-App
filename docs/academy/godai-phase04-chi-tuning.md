# Phase 04 · Qwen3.5 0,8B für Chi · 30.12.2026

**Kein Wechsel in der App.** Kompaktere Vorgaben sparen Eingabetokens, aber
die Modellantworten sind für freie Faktenfragen nicht zuverlässig genug.
[234 Antworten und Messwerte](godai-phase04-chi-tuning.json) aus 24 Läufen.
Keine Gewichtsänderung, keine produktiven Daten.

## Auswahl

Gleicher geprüfter [GGUF-Host](godai-phase04-hybrids.md), Q4_K_M,
zwei CPU-Threads, maximal 768 Eingabe- und 192 Ausgabetokens.
[Aufgabensatz](../../scripts/godai-bench/phase04-chi-tuning.json)
vorab per SHA-256 fixiert. Zehn Auswahlaufgaben, zwölf zunächst zurückgehaltene
Aufgaben und ein Dialog mit acht Runden. Neu für diese Versuchsreihe, kein
Nachweis, dass sie im Vortraining unbekannt waren. Kein unabhängiger Blindtest.

Auswahl anhand der acht kurzen Antworten: zuerst normalisiert (Groß-/Kleinschreibung,
abschließender Punkt oder Ausrufezeichen ignoriert), dann exakt nach Trimmen,
dann weniger Eingabetokens. Freie Texte separat gesichtet. Die stochastischen
Varianten verwenden pro Frage einen frischen Sampler mit dem jeweiligen Laufseed
42, 137 oder 701, in der Reihenfolge Top-k 20 → Top-p → Temperatur → Zufallsauswahl.

| Profil | bisherige Vorgabe: normalisiert / exakt | kompakte Vorgabe: normalisiert / exakt |
| --- | --- | --- |
| Greedy | 4 / 3 von 8 | 4 / 3 von 8 |
| Cool, p 0,8 und T 0,25 | 12 / 6 von 24 | 12 / 7 von 24 |
| Balanced, p 0,9 und T 0,65 | 11 / 5 von 24 | 10 / 5 von 24 |

Compact-Greedy gewann nur über den letzten Vergleich: 1.079 statt 1.379
Eingabetokens über zehn Aufgaben (−21,8 %). Median bis zum ersten Tokenstück
326 statt 427 ms. Einzelne Läufe überlappten; keine belastbare Beschleunigung auf
Mobilgeräten. Balanced kehrte bei der Übersetzung teilweise die Verneinung um.

## Kontrolle und Gespräch

Der Basis-Kontrolllauf wurde parallel erzeugt, erst nach der Auswahl ausgewertet.
Danach zusätzliche explorative Variante Focus mit deutscher, kontextorientierter
Systemvorgabe sowie eine [weitere Dialogfolge](../../scripts/godai-bench/phase04-chi-follow.json)
mit ähnlicher Struktur. Focus ist nachträglich entwickelt, keine unabhängige Bestätigung.
Alle drei mit Greedy. Pro Dialog werden sämtliche vorherigen Fragen und **tatsächlich
erzeugten Antworten** derselben Sitzung wieder eingelesen. Drei OK-Bestätigungen
pro Dialog werden nicht gezählt. Bei Einzelaufgaben mit Verlauf sind vorherige
Bestätigungen dagegen synthetisch vorgegeben.

| Profil | Kontrolle kurz | Lübeck/Bremen | Rostock/Kassel |
| --- | ---: | ---: | ---: |
| Basis | 1/8 | 1/5 | 2/5 |
| Compact | 1/8 | 3/5 | 3/5 |
| Focus | 1/8 | 4/5 | 3/5 |

Alle Werte normalisiert. Kein Profil nennt den korrigierten Aufnahmeort in einem
der beiden Dialoge richtig. Focus behält zumindest beide unveränderten Orte.
Compact und Focus scheitern auch an der achtteiligen Redakteurskorrektur.
Freie Kontrolltexte: alle übersetzen Leihen als Kaufen. Bei der versendeten
Rechnung behauptet Compact, sie sei unbezahlt, Focus, sie sei bezahlt. Die Basis
verwechselt Zahlungsstatus und Zahlungsfähigkeit. Keine dieser Aussagen ist
verwendbar. Drei Antworten erreichten das Ausgabelimit ohne Endtoken.

**Nächster Versuch:** vor einem Modellwechsel eine getrennte, rein lokale
Kontextrepräsentation für Korrekturen und widersprüchliche Angaben erproben.
Mit anderen Dialogstrukturen und falschen Vorannahmen testen. Keine Übernahme
eines generierten Zustands in Geschäftsprozesse.

## Nachvollziehen

Für den Probe-Build siehe Hybridvergleich. Den aktualisierten HybridHost neu
kompilieren; die ursprüngliche dreiteilige Aufrufsyntax bleibt Greedy.
Beispiel mit lokalen Pfaden:

```sh
node scripts/godai-bench/tune-chi.mjs "$PROBE" "$LAB_DIR" tune compact-cool 137
node scripts/godai-bench/tune-chi.mjs "$PROBE" "$LAB_DIR" follow focus-greedy
node scripts/godai-bench/score-chi-tuning.mjs
```

Der letzte Befehl überprüft und bewertet das gespeicherte Protokoll.
Statische Projektprüfungen: check_godai_local, check_shop_boundaries,
check_skydown_foundation und git diff --check. Keine Geräteabnahme.
