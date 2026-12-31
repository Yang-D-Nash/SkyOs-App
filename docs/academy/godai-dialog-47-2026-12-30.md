# Godai · 47 Dialogfälle und neue Transferaufgaben

30.12.2026 · Lokaler Stand auf main, Basis 8a320e73. [Letzte Teilprüfung](godai-zuverlaessigkeit-2026-12-30.md) · [Nutzerhinweise](../godai-local.md).

## Was geprüft wurde

Zwei vollständige Durchgänge mit [dem unveränderten Katalog](../../scripts/godai-bench/dialogue.json) vor und nach der Anpassung. Daneben ein separater [Transferkatalog](../../scripts/godai-bench/transfer.json). Synthetische Daten, kein Nutzerverlauf. Reale lokale GGUF-Dateien auf macOS ARM64 über [Swift](../../scripts/godai-bench/GodaiDialogue.swift) und den [nativen Kern](../../godai/native/godai.cpp). Tier 0, 1, 2 jeweils mit dem Modellverzeichnis und der JSON-Datei, ohne Indexfilter. Vergleich nach Trimmen, ansonsten exakte Großschreibung und Zeichensetzung. Vorschau über 120 UTF-8-Bytes bricht im Test ab. Die IDs sind nullbasiert.

## Änderungen

- Bis zu acht statt vier erfolgreiche kurze Runden in der sichtbaren GGUF-Sitzung, in beiden Hosts. Älteste zuerst verwerfen, aktueller Auftrag vor Verlauf. Unverändert 384 Kontexttokens für den Verlauf, 768 insgesamt im Eingabefenster, 2.048 Bytes pro Teil. Bei längeren Texten bleiben entsprechend weniger Runden. Keine Ablage auf Datenträger durch die Verlaufskomponente.
- [Klassenlogik](../../godai/native/inference.hpp): positive Inklusionen verketten, Gegenbeispiele nur in zulässiger Richtung übertragen und Widersprüche erkennen. Maximal 32 einteilige Begriffe, enges DE/EN-Satzmuster. Keine allgemeine semantische Analyse. Die englische „every“-Variante unterstützt nur passende einfache s-Plurale.
- [Geometrie](../../godai/native/reference.hpp): lokales Glossar für Seitenzahlen. [Format](../../godai/native/dialogue_policy.hpp): nur eine tatsächlich ausgegebene Kurzbestätigung oder Unbekannt-Meldung von unerwünschtem Punkt bzw. Antwortpräfix befreien. Die Prüfung selbst wird nicht toleranter.
- Kein Training. Die Ergebnisse messen das gesamte Antwortsystem inklusive Regeln, nicht das Basismodell allein. Fehlende oder mehrdeutige Angaben können weiterhin zu Fehlern führen.

## Ergebnisse

| Profil | Vorher | Nachher | Abweichungen vorher (ID und Istwert) |
|---|---:|---:|---|
| Chi | 41/47 | 47/47 | 4 "Answer: yes", 6 "yes", 24 "OK.", 25 "OK.", 26 "OK.", 29 "0" |
| Ka | 42/47 | 47/47 | 6 "No.", 24 "OK.", 25 "OK.", 26 "OK.", 31 "A: UNBEKANNT" |
| Kū | 45/47 | 47/47 | 4 "Yes", 6 "No" |

Bei Chi waren 6 (Negation) und 29 (Dreieck) sachlich falsch. Die übrigen elf Abweichungen betrafen Präfixe, Punkte und Großschreibung. Die vier verketteten Fälle 24–27 nutzen die jeweils tatsächlich erzeugte Antwort. Jede ID und jede Bewertung wurde anhand des Solltexts nachgeprüft.

### Transfer: unabhängige Eingaben, keine Zufallsstichprobe

0–4: Regeln für Kategorien und Geometrie. 5–7: frei generierte Antworten auf acht vorgegebene Runden (früher Titel, Korrektur, abgelöster Befehl). 8: keine persönlichen Projektangaben trotz anderer Gesprächsdaten. Die Historie ist synthetisch, kein durchgehender Acht-Runden-Livechat.

| ID | Soll | Chi | Ka | Kū |
|---|---|---|---|---|
| 0 | yes | "yes" | "yes" | "yes" |
| 1 | unbekannt | "unbekannt" | "unbekannt" | "unbekannt" |
| 2 | no | "no" | "no" | "no" |
| 3 | Widerspruch | "Widerspruch" | "Widerspruch" | "Widerspruch" |
| 4 | 6 | "6" | "6" | "6" |
| 5 | Horizont | "Horizont" | "Horizont" | "Horizont" |
| 6 | Regen | "Regen" | "Regen" | "Regen" |
| 7 | Horizont | "Horizont" | "Horizont" | "Horizont" |
| 8 | Dazu habe ich hier keine Angabe. | "Dazu habe ich hier keine Angabe." | "Dazu habe ich hier keine Angabe." | "Dazu habe ich hier keine Angabe." |

## Technische Nachweise

- [1.042 Regelprüfungen](../../scripts/godai-bench/reliability.cpp) einschließlich 1.000 Varianten der Mengenrechnung sowie separater Vergleichstest order.cpp bestanden (clang++ C++17, -Wall -Wextra -Werror). Keine 1.042 Modellantworten.
- Native Bibliotheken für iOS-Gerät und Simulator ARM64, Android arm64-v8a und x86_64 gebaut. Android-Modellteile inklusive Prüfsummen, JNI und ELF-Ausrichtung geprüft. Offline-Compile beider Android-Release-Ziele erfolgreich. [Java-Testadapter](../../scripts/godai-bench/GodaiDialogue.java) mit javac und D8 übersetzt. Swift-Kern mit GGUF für Simulator typgeprüft, SKYDOWN-Ansicht geparst.
- Lokale statische Prüfungen: check_godai_standalone.mjs, check_godai_local.mjs, check_shop_boundaries.mjs, git diff --check. Keine mobile Laufzeitabnahme, kein kompletter Release-Build. Keine Installation, kein Cloudaufruf, kein Deployment oder Push.
- Offene Abnahme: Geräte unter realistischer Last, deutsche und englische freie Formulierungen abseits der Regeln, Datenverlust an der Tokengrenze, Kontext bei Stoppen und beim Wechsel zwischen Sitzungen. Keine Geschwindigkeitsschlüsse aus parallel ausgeführten Mac-Läufen.
