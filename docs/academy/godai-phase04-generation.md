# GODAI · Freie Generierung · 30.12.2026

Ziel: Hilft eine kürzere, allgemeine Modellanweisung ohne zusätzliche Fallregeln?
Apple Foundation Models und Android ONNX erhalten jetzt dieselbe Vorgabe C.
Sie priorisiert Sprache, jüngste Anfrage, relevanten Verlauf, Belege und die Prüfung aller
Bedingungen. Keine neuen Antwortschablonen, kein Training, keine neuen Gewichte.
Die bisherigen Spezialhinweise zu Übersetzungen und Format entfallen im freien Prompt.
Strikte Quellenpfade, SDK, lokale Ausführung und Modellbudgets bleiben getrennt davon.

## Versuchsaufbau

[12 Aufgaben](../../scripts/godai-bench/phase04-free.json) und
[6 weitere Aufgaben](../../scripts/godai-bench/phase04-free-transfer.json),
darunter freie Formulierungen, Übersetzung, Gesprächsfortsetzung und Logik.
[222 Antworten in 22 Durchläufen](godai-phase04-generation.json), einschließlich
verworfener Varianten. Keine 222 verschiedenen Fragen. Die Reihenfolge entspricht
der jeweiligen Datei. Schlüssel: Vorgabe + Free oder Transfer + Profilnummer.
Die Zusatzfragen flossen in die Auswahl ein, kein unabhängiger Blindtest.

- macOS arm64, offline, synthetische Eingaben. GodaiSystemQuality.swift ohne --policy,
  Profil Lite, Apple-Systemmodell (3): Switch vorher, FreeC nachher.
- GodaiDialogue.swift mit --full ohne GODAI_HOST_POLICY: keine vorzeitige
  Kürzung zur 120-Byte-Vorschau, Modellgrenzen bleiben. Lokale GGUF-Hostvarianten
  mit Chi (0, Qwen3 0.6B) und Ka (1, 1.7B). app = bestehender nativer Prompt.
  FreeD gegen FreeC variiert auf Chi den Text der Android-Vorgabe.
  Das ist **kein ONNX-Test**: Quantisierung, Sampling und Kontextaufbereitung
  können abweichen. Ka nur im ersten Satz, Kū nicht gemessen.
- Gruppe free als REVIEW, keine automatische Wertung anhand von Stichwörtern.
  Varianten A/B/E nur explorativ. Ein Durchlauf je Kombination, keine Streuungsmessung.

## Manuelle Sichtung

Nachträglich sechs eindeutige Kernaussagen ausgewählt. Reihenfolge ab 1:
Free 4 keine nutzbare Tasche, 5 Export belegt keine Abnahme, 6 es fehlen 20 Euro,
7 Jackenfarbe unbekannt; Transfer 4 zwei Zitronen fehlen ohne gegenteilige Zusage,
5 Größe nicht ableitbar. Bewertet wurde die Kernaussage, nicht jede Begründung.

| Host | Vorher richtig | C richtig |
| --- | --- | --- |
| Apple | 2/6 (Free 6, 7) | 6/6 |
| Chi mit Android-Vorgabe | 0/6 | 1/6 (Transfer 5) |

Das ist kein allgemeiner Intelligenzwert. Apple ergänzt teils ungebetene
Selbstkommentare. Chi erfindet die Jackenfarbe, verwechselt Voraussetzung
und Folgerung und widerspricht der eigenen Rechnung. Im optionalen nativen
GGUF-Pfad verliert Chi mit C bei Free 10 den Treffpunkt und antwortet nur
„In Ordnung.“ Ka formuliert bei Free 11 höflicher, löst aber Free 5 nicht.
Deshalb keine Übernahme in den nativen GGUF-Pfad.

## Nachweise und Grenzen

Swift-Typprüfung des SKYDOWN-Ausschnitts für das iOS-Simulatorziel,
Offline-Kotlin-Release-Kompilierung von androidApp und godaiAndroid,
check_device_free_quality.mjs einschließlich check_godai_local.mjs,
check_shop_boundaries.mjs, check_skydown_foundation.mjs und git diff --check.
Keine Geräteabnahme. Vor Freigabe auf iOS und Android ONNX mit neuen Aufgaben
und mehreren Wiederholungen prüfen, besonders Korrekturen, Übersetzungstreue,
Antwortformat und Unsicherheit. Keine Cloud, keine Installation, kein Deployment.
