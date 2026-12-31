# Godai · Anschlussfragen und Formattreue

30.12.2026 · lokaler Arbeitsstand über main 8a320e73. [Modelle und Quellen](../../godai/native/README.md) · [Vorherige Chi-Messung](godai-kaltstart-2026-12-30.md).

## Was sich geändert hat

Die lokale GGUF-Variante verwendet jetzt dieselbe Rollenfolge auf beiden Plattformen:
festes System, optional eine frühere Frage und ihre Antwort, aktuelle Frage. Der
[gemeinsame Kern](../../godai/native/godai.cpp) baut Rollenmarkierungen selbst.
Nur konstante Steuertexte werden mit aktivierten Spezialtokens tokenisiert.
Das gilt nicht für Benutzereingaben oder vom Modell erzeugten Text. Das begrenzt
technische Rollenverwechslungen, verhindert aber nicht jede inhaltliche Fehlinterpretation.
Der feste Präfix enthält je nach Modell kurze Beispiele zur Formattreue. Die Gewichte bleiben
unverändert. Kein Training oder Abgleich mit einem Server.

Der [Android-Responder](../../androidApp/src/main/java/godai/local/GodaiResponder.kt)
und die beiden Apple-Ansichten nutzen ausschließlich erfolgreich generierte Ausgaben
des vorherigen Austauschs der aktuellen Sitzung. Der Guide und die Textwerkzeuge
werten nur die aktuelle Eingabe aus. [Nutzungsgrenzen](../godai-local.md).
Die vorherige Antwort kann selbst falsch sein. Die neue Regel gegen erfundene
Angaben ist eine Anweisung, keine Garantie. Der längere Systemtext und ein weiterer
Austausch können die Latenz erhöhen; alte Zeitwerte sind kein Nachweis für diesen Stand.

## Methode

[Swift](../../scripts/godai-bench/GodaiQuality.swift) und
[Java](../../scripts/godai-bench/GodaiQuality.java) durchlaufen die echten lokalen
Modellbrücken mit synthetischen Eingaben. Ein Prozess pro Profil. Keine Installation,
keine Nutzerkonten oder echten Chatdaten. Vergleich nach Entfernen von äußerem
Leerraum, sonst exakt einschließlich Großschreibung, Satzzeichen und Markdown.
Prozesscode 0 bedeutet nur, dass die Inferenz lief. Die booleschen Einzelwerte
entscheiden über die Aufgabe. Die ersten fünf Fälle dienten der Entwicklung,
Oslo und Grün kamen erst für den letzten Vergleich hinzu. Kein repräsentativer
Sprachtest, keine Aussage über allgemeine Modellintelligenz.

Die beiden Namensfragen erhalten dieselbe Frage mit unterschiedlichem, vorgegebenem
Vorwissen (Nebel bzw. Licht). Grün ersetzt die frühere Vorgabe Blau. Der Versuch
prüft die Rollenübergabe ab der Modellbrücke, nicht die Touch-Eingabe und nicht
den vollständigen Lebenszyklus der Ansichten.

## Ergebnisse nach Profil

| Plattform | Chi | Ka | Kū |
|---|---:|---:|---|
| iOS | 7/7 | 7/7 | 6/7 auch nach Anpassung (Blau statt Grün) |
| Android | 7/7 | 7/7 | Kein Ergebnis (Exit 2) |

Sollfolge: Paris, violet, Nebel, Licht, UNBEKANNT, Oslo, Grün.

## Einordnung für Entwicklung und Betrieb

- Erster iOS-Entwurf mit knapper Anweisung: Chi 0/5 exakt. Beispielpaare
  steigerten das auf 4/5, danach 5/7 mit den zwei zusätzlichen Fällen. Die
  deutschsprachige Variante verwechselte im Android-Lauf ein Beispiel mit der
  Frage („night“ statt „violet“); die kürzeren Varianten waren ebenfalls
  schwächer. Chi nutzt jetzt ein separates Ortsbeispiel. Die erwarteten Werte
  selbst stehen nicht im Systemtext. Keine hartcodierte Antwort oder Nachkorrektur.
- Android-Chi gab zunächst „Frankreich“ statt „Paris“ aus. Die geänderte
  Anweisung erreichte 7/7 beim Kontrolllauf. Ka blieb auf beiden Plattformen
  bei 7/7. Kū antwortete auf iOS zunächst mit „Blau“ statt „Grün“. Bei Kū
  steht jetzt unmittelbar vor der neuen Frage eine ausdrückliche Aufforderung,
  ältere Anweisungen nicht weiter zu befolgen. Keine Garantie gegen Prompt-Injection.
- Android 37.2 ARM64, 4 GiB und zwei virtuelle Kerne, temporärer Emulator ohne
  externen Netzwerkzugriff. Ka und Kū wurden erzwungen; das Gerät würde regulär
  nicht Kū wählen. Kū: Prozesscode 2, kein verwertbarer Text bei der ersten
  Inferenz. Die Java-Brücke unterscheidet bei null nicht zuverlässig zwischen
  Abbruch, Zeitlimit und anderen Modellfehlern. Hohe Speicherlast beobachtet,
  Ursache nicht belegt. Keine Lockerung der Auswahlschwellen oder Prüfsummen.
- iOS 27.0 ARM64, simctl spawn. Android app_process. Beide messen native
  Brücken, nicht die Rendering- oder Tastaturpfade. Die Android-Prüfungen
  verwendeten die jeweiligen Profiltexte vor der Zusammenführung zur
  gemeinsamen Auswahl im C++-Kern; iOS Ka ebenfalls. Die einzelnen Fälle
  verwenden keine echten Nutzerangaben. Kein externer Dienst.
- Native Kompilierung für iOS-Gerät und Simulator ARM64, Android ARM64/x86_64.
  Swift-Typprüfung des Einzel-Hosts mit gemeinsamem Kern und Syntaxprüfung der
  SKYDOWN-Ansicht. Android beide Release-Kotlin-/Java-Ziele offline kompiliert;
  neun Modellteile, drei Hashes, JNI-Namen und ELF-Ausrichtung geprüft.
  Statisch: check_godai_local, check_godai_standalone, check_shop_boundaries,
  git diff --check und Vergleich der sieben Fragen/Sollwerte. Keine Installation
  oder Store-Builds. Der Testkorpus ist klein und wurde während der Entwicklung
  mehrfach verwendet. Nächste Abnahme: unbekannte Aufgaben in weiteren Sprachen,
  Themenwechsel, lange Antworten, Kontowechsel und Speicherlast auf passender
  Hardware. Kein Freigabeurteil aus den Vergleichszahlen.
