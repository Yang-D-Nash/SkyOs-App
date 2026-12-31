# Komponenten und Weitergabe · GODAI SDK 1.0.0-RC.1

Interner Prüfstand vom 30.12.2026. Die lokale Bestandsaufnahme ist keine rechtliche
Freigabe. Die Pakete sind für die interne Abnahme vorgesehen. Es wurden weder Lizenzen
erworben noch Dateien veröffentlicht.

| Bestandteil | Im Paket | Lokaler Nachweis und offener Punkt |
| --- | --- | --- |
| SDK-Quellen, Regelheader, Glossar | Quellen, teils kompiliert | Eigene Projektquellen und fünf Kopien der lokalen Header. Keine ausdrückliche externe SDK-Lizenz im geprüften Projektstamm gefunden. Rechte für Code, Daten und Marken vor Weitergabe klären. |
| Android-NDK 29.0.14206865 | Android-Binärdateien mit statischen Laufzeitanteilen | [NDK](release/notices/NDK.txt) und [Toolchain](release/notices/NDK-toolchain.txt) aus der lokalen Installation. Umfang der tatsächlich notwendigen Hinweise vor Verteilung abgleichen. |
| Kotlin | Klassen in classes.jar | Kein vollständiges Kotlin-stdlib-JAR im AAR. Die Anwendung stellt die Kotlin-Laufzeit. Kotlin 2.3.20, API- und Sprachstand 2.2. |
| Apple-Plattform | Swift-Quellpaket und C++-Archiv für macOS ARM64 | Keine Apple-SDK-Dateien oder Systemframeworks beigepackt. Plattformbedingungen für das Zielprodukt prüfen. |
| llama.cpp | Nur optionaler Anschluss und Lizenzhinweis | [MIT-Text](release/notices/llama-cpp.txt) aus dem lokalen Quellstand 6f307ed553de21f8b0164268d3d32fafea76cef9. Laufzeit nicht enthalten. Vor Bündelung alle enthaltenen Unterkomponenten prüfen. |
| Qwen3-GGUF, Tokenizer, Modellvorlagen | Keine Gewichte | Lokale Prüfsummen und Dateinamen sind keine Nutzungsrechte. Keine vollständigen Lizenzunterlagen neben den drei geprüften Dateien gefunden. Herkunft und Weitergaberechte für jeden Export separat prüfen. |

Modellquellen laut internem Katalog

- unsloth/Qwen3-0.6B-GGUF · 50968a4468ef4233ed78cd7c3de230dd1d61a56b
- unsloth/Qwen3-1.7B-GGUF · d7f544eead698dbd1f15126ef60b45a1e1933222
- Qwen/Qwen3-4B-GGUF · bc640142c66e1fdd12af0bd68f40445458f3869b

Für die Bereitstellung des AAR
die Hinweise aus dem vollständigen Quellpaket mitführen. Keine externe Recherche
oder Lizenzprüfung bei Drittanbietern im Rahmen dieses lokalen RC.
