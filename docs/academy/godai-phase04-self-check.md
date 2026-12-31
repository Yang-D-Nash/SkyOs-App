# GODAI · Rückfragen und Korrekturen · 31.12.2026 MEZ

## Verhalten

Die eingebettete und die eigenständige App verwenden pro Plattform dieselbe
Prüfung vor dem allgemeinen Antwortpfad. Sie benötigt weder E5 noch
Sprachmodellgewichte. Keine Änderung an Chi, Ka oder Kū selbst.

Für eine eindeutig benannte Person oder Sache im aktuellen Relationsspeicher
prüft GODAI unterstützte deutsche und englische Fragen zu Wohnort, Geburtsort,
Arbeitsort, Farbe, Material, Autor, Verlag und Sprache. Die vorhandene
Wort-Kontext-Suche ordnet die Frage einem Attribut zu, nicht einem ähnlichen
Wert. Ein Ortsname im falschen Feld ist kein Beleg. Für ausgewählte kombinierte
Geburts- und Wohnortfragen werden beide Werte verlangt. Fehlende, zurückgezogene
und widersprüchliche Angaben führen zu einer Rückfrage mit Eingabemuster.
Beispiel: „Korrektur: Wohnort von Karim ist Ulm.“ Danach die Frage erneut
stellen. Keine automatische Zuordnung isolierter Einwortantworten.

Bei „Stimmt das?“ und unterstützten Umformulierungen identifiziert nur die
letzte Nutzerfrage das Thema. Die Antwort entsteht aus dem aktuellen
Nutzerbeleg. Alte erkannte Faktenfragen werden mitsamt der damaligen
Modellantwort aus dem freien Kontext gefiltert, nicht aus der Anzeige gelöscht.
Kein persistenter Speicher, kein Training, keine Onlineprüfung.

## Lokale Prüfung auf Yotta

[Gespeicherte Ausgaben](godai-phase04-self-check.json) in Eingabereihenfolge.
Nur künstliche Personen und Daten. Labor: E5Check.l7Ks60q5 unter BuildCache.

1. [Sechs Gesprächsausschnitte](../../scripts/godai-bench/phase04-evidence.json)
   mit dem lokalen GGUF-Host freeapp, je ein Lauf mit --full und Profil 0, 1, 2.
   Host und Gewichte wie beim [Dialogvergleich](godai-phase04-e5-dialogues.md).
   Die vorgegebenen Dialoge gehen direkt an den Host, ohne App-Filter; kein
   Vorher-Nachher-Test eines vollständigen App-Builds. Inhaltlich geprüft:
   Alle drei wählten bei Karim trotz Konflikt eine Stadt und wiederholten bei
   Ida und Nika die falsche frühere Antwort. Nur Ka benannte die Lücke bei
   Elins Geburtsort. Nur Kū lieferte beide Orte für Dina. Alle fanden Bonn.
2. [27 Kontrollfälle](../../scripts/godai-bench/phase04-evidence.tsv) mit
   [Swift](../../scripts/godai-bench/Evidence.swift) und
   [JVM](../../scripts/godai-bench/Evidence.java) gegen die jeweilige
   GodaiConversationMemory und GodaiRelationEmbedding. Erste sechs Fälle
   entsprechen den Nutzerangaben aus Schritt 1. Keine Assistentenantwort
   als Eingabe für die Belegentscheidung. 27/27 erwartete Textbestandteile
   bzw. Nichtentscheidungen je Plattform, alle Ausgaben wortgleich.
   Tilde = keine Übernahme durch die vorgeschaltete Prüfung, nicht
   zwangsläufig eine Ablehnung durch die App. Separater Test mit falscher
   früherer Antwort „Graz“: Kontextfilter entfernt sie. Bestehende
   Gedächtnisfälle 139/139 je Plattform. Keine unabhängige Blindstudie.
3. GODAI iOS Debug für generisches Gerät unsigniert gebaut; Xcode meldete
   fehlende Versionsinformationen des Platzhalters. GODAI Android Debug
   Kotlin und Java offline kompiliert. Statische Checks godai_local,
   godai_standalone, skydown_foundation, shop_boundaries und git diff --check.

## Grenzen

Die Prüfung erkennt nicht alle Formulierungen. Bei unbekannten Subjekten,
mehrdeutigen Namen oder anderen Aufgaben bleibt der bestehende Pfad aktiv.
Frühere freie Antworten außerhalb der erkannten Fragen können weiterhin
falsch sein. Nutzerangaben sind kein Nachweis objektiver Wahrheit. Ausstehend:
weitere Sprachen, längere selbst generierte Dialoge, gesamte SKYDOWN-Builds,
physische Geräte und die vollständigen Apple-Systemmodell-/ONNX-Pfade.
