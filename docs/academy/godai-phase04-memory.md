# Phase 04 · Lokales Gesprächsgedächtnis · 30.12.2026

Nachtrag 31.12.: [Lokaler E5-Vergleich und neue Transferprobe](godai-phase04-e5.md).
Die unten genannten 8/12 dokumentieren den Stand vor der Optimierung.

**Umfang:** SKYDOWN und eigenständige GODAI-App, je eine gemeinsame native
Komponente in [Swift](<../../Skydown App/GodaiCore/GodaiConversationMemory.swift>)
und [Kotlin](../../androidApp/src/main/java/godai/local/GodaiConversationMemory.kt).
Kein Training, kein Netzwechsel und kein zusätzlicher persistenter Speicher.

## Bedienung

„Der Drehort ist Lübeck.“ und „Die Tonaufnahme findet in Kiel statt.“ belegen
zwei verschiedene Felder. „Die Tonaufnahme verschieben wir nach Bremen.“
ändert nur die Aufnahme. Nach einer Zwischenfrage liefern „Wo drehen wir?“
und „Wo nehmen wir den Ton auf?“ Lübeck und Bremen.

„Drehort: Bonn“ gefolgt von „Drehort: Essen“ erzeugt dagegen eine Rückfrage.
Mit „Korrektur: Drehort: Essen“ den Widerspruch auflösen. Eine bloße Wiederholung
ist keine bestätigte Änderung. Das lokale OK bestätigt nur die Gesprächsangabe,
keine Buchung, Freigabe, Datenbankänderung oder Zahlung.

## Vertrag und Grenzen

- Der bestehende sichtbare Verlauf liefert höchstens acht abgeschlossene Paare.
  Keine zusätzliche globale Sitzung, kein Benutzerprofil, keine Datei, kein SDK- oder
  Cloud-Aufruf in der Komponente. Nur Nutzertexte werden als Angaben gelesen.
  Zusätzlich hält ein flüchtiger Snapshot pro Fenster je Feld Wert oder
  Konflikt-/Unbekannt-Status und Alter. Ein Eintrag bleibt einschließlich
  seiner letzten Angabe 32 abgeschlossene Runden erhalten. Bloße Rückfragen
  verlängern das nicht. Löschen des Fensters verwirft den Index mit dem Verlauf.
  Ältere Angaben sind für unterstützte Abfragen verfügbar, nicht automatisch
  als zusätzlicher Prompt für die freie Generierung. Kein Langzeitprofil.
- Zehn begrenzte Bereiche: Drehort, Aufnahmeort, Interviewort, Fotoort, Treffpunkt,
  Zimmer, Projekt, allgemeine Startzeit sowie Zeiten für Ton und Fotos.
  Deutsche und ausgewählte englische Formulierungen, nicht alle UI-Sprachen.
  Nicht jede Umschreibung, Negation, Ortsangabe oder Kombination wird korrekt
  erkannt. Bis zu vier getrennt erkennbare Teilsätze, bis zu drei verbundene
  Fragen. Kurze Angaben bevorzugen (256 UTF-8-Bytes für die Erkennung).
- „Die Tonaufnahme findet um 14:30 in Kiel statt.“ → „Den Ton nehmen wir
  jetzt in Lübeck auf.“ → „Und wann?“ ergibt 14:30. Kurzbezüge betreffen
  nur die unmittelbar vorherige erkannte Angabe oder einfache Frage zu Ton
  oder Fotos. Bei beiden Themen fragt GODAI nach. Ortsvergleiche vergleichen
  Schreibweisen unabhängig von Großschreibung, nicht Adressen oder Geodaten.
  Ein Feldsatz pro Sitzung, keine getrennten Projektakten. Bei einem neuen
  Projekt Sitzung leeren. Keine allgemeine Auflösung beliebiger Pronomen.
- Spezifische Ortsverlegungen und markierte Korrekturen ersetzen Werte. Ungültige
  Werte im erkannten Feld sperren den alten Wert. Uneindeutige Angaben werden
  nicht durch Modellantworten entschieden. Für einige direkte Freigabe- und
  Zahlungsfragen gibt es einen Hinweis auf die fehlende Verifizierbarkeit.
  Das ist keine allgemeine semantische Absicherung freier Antworten.
- Vor der Relevanzauswahl werden erkannte alte und strittige Einträge sowie
  Antworten auf bekannte Feldabfragen herausgenommen. Andere freie Texte können
  weiterhin veraltete Informationen enthalten. Direkte Antworten der TurnPolicy
  bleiben wie komponierte Texte im Fenster. Die bisherigen getrennten SDK-,
  Guide-, Abbruch- und Löschpfade bleiben bestehen und können den Verlauf leeren.

## Freie Beziehungen · 30.12.2026

Neben den zehn Feldern indiziert jede Sitzung maximal eine Beziehung pro
abgeschlossener Runde (höchstens 32). Aus „Die Mentorin von Mira ist Lea“
und „Lea lebt in Bonn“ ergibt sich für „Wo wohnt die Mentorin von Mira?“
Bonn. Der Pfad wird bei der Frage neu aufgelöst, nicht als Schlussfolgerung
gespeichert. „Lea wohnt jetzt in Wien“ ändert das Ergebnis. „Lea wohnt nicht
mehr in Wien“ setzt den passenden Wohnort auf unbekannt. Ein Widerspruch
ohne Korrektur liefert eine Rückfrage. Auflösung bis drei Kanten; keine Rekursion.

Subjekte und Attribute sind frei benennbar, Satzmuster begrenzt: etwa
„[Attribut] von [Subjekt] ist [Wert]“, Wohnort, Name, Zuordnung und
Präferenz, dazu einzelne englische Muster. Eine Angabe pro Nachricht,
maximal 192 UTF-8-Bytes und je Teil bis vier kurze Wörter. Gleichnamige
Personen werden nicht unterschieden. Keine allgemeine Negations-, Synonym-
oder Mehrzahlauflösung. Mehrere Werte pro Attribut können Rückfragen auslösen.
Ein kurzer Pronomenbezug nutzt nur den unmittelbar vorigen passenden Eintrag.
Keine Treffer bedeutet normalerweise Weitergabe an die bisherige lokale Logik.

Der Index enthält auch den erkannten bereinigten Aussagewortlaut, nicht den
gesamten älteren Chat. Vor der normalen Relevanzauswahl werden maximal zwei
passende Nutzerangaben mit neutralem OK in das Acht-Paar-Fenster aufgenommen.
Auswahl über benanntes Subjekt, ggf. verknüpftes Ziel oder unmittelbar letzte
Angabe. Einfache Wortfilter sind keine zuverlässige Erkennung sensibler Daten.
Keine Persistenz, Vektordatenbank oder externen Dienste. Kein Modelltraining.

## Lokale Wort-Kontext-Embeddings · 30.12.2026

[Swift](<../../Skydown App/GodaiCore/GodaiRelationEmbedding.swift>) und
[Kotlin](../../androidApp/src/main/java/godai/local/GodaiRelationEmbedding.kt)
berechnen pro Prozess einmalig eine Wort-Kontext-Matrix aus 27 handverfassten
Kontextzeilen. Jede Zeile ist eine Dimension. L2-normalisierte Worthäufigkeiten
werden über die gemeinsamen Wörter der Kontextzeilen einmal geglättet.
Keine vortrainierten Satzvektoren, kein Training mit Nutzereingaben.

Nur nach erfolgloser exakter Abfrage: genau ein wörtlich passendes Subjekt,
Frage bis 192 Bytes, Stoppwörter und Subjekt entfernen. Unbekannte oder
unvereinbare Inhaltswörter → keine Vektorantwort. Normalisierte Vektorsumme
der Frage gegen normalisierte Attributvektoren per Kosinus vergleichen.
Minimum 0,70 und Vorsprung 0,12; heuristische Grenzen, keine Wahrscheinlichkeiten.
Nur den hinterlegten Wert, Konflikthinweis oder Unbekannt-Status zurückgeben.
Ein Nichttreffer lässt die übrige lokale Verarbeitung weiterlaufen.
Der Abgleich erweitert das Abrufen, nicht die Erkennung neuer Aussagen,
die exakte Mehrschrittsuche oder die Gewichte von Chi, Ka oder Kū.

## Prüfung auf dem Mac

[139 synthetische Fälle](../../scripts/godai-bench/phase04-memory.tsv):
Spalten Soll, Eingabe, dann frühere Nutzerangaben. Tilde bedeutet Weiterleitung,
kein erwarteter Modelltext. Die ersten 16 Zeilen sind Regressionen aus dem
[Chi-Test](godai-phase04-chi-tuning.md), kein neuer Blindtest. Die Testtreiber
setzen absichtlich eine falsche Modellantwort ein. Sie prüfen außerdem alte
Rückantworten, Konfliktfilter, unabhängige Felder und leeres Fenster.

Die ersten 44 Fälle bleiben als ursprüngliche Messreihe dokumentiert:

| Prüfung | Erster Lauf | Nach Korrektur |
| --- | ---: | ---: |
| [Swift-Host](../../scripts/godai-bench/GodaiMemoryCheck.swift) | 41/44 | 44/44 |
| [JVM-Host](../../scripts/godai-bench/GodaiMemoryCheck.java), SKYDOWN Release-Klassen | 41/44 | 44/44 |
| JVM-Host, GODAI Release-Klassen | 41/44 | 44/44 |

Die vorangestellte Tonaufnahme wurde zunächst nicht als Verlegung erkannt,
der alte Ort blieb erhalten und die unbelegte Freigabefrage wurde weitergeleitet.
Korrigiert auf beiden Plattformen. Vergleich ohne Unterscheidung der Großschreibung.

Erweiterung vom 30.12.2026: 28 zusätzliche Fälle, zunächst Swift 72/72,
beide JVM-Ziele 71/72. Fall 69: photoTime wurde im Anschlussbezug falsch
zu photo statt photos gekürzt. Nach expliziter Zuordnung alle drei 72/72.
Die TSV prüft die Rekonstruktion aus maximal acht Paaren. Separate Snapshot-
Prüfungen auf allen drei Hosts: 25 Zwischenfragen, Widerspruch, Filter,
Korrektur, unabhängiger Ablauf an der 32er-Grenze und frischer Zustand.
Getestet wurde der Zustandswert, nicht der Lebenszyklus auf Geräten.

Freie Beziehungen: 35 weitere Fälle, insgesamt 107/107 Swift-Host,
107/107 SKYDOWN-JVM und 107/107 GODAI-JVM. Zusätzlich je ein Pfad mit
23 Zwischenfragen, Korrektur, Kontextprüfung vor der Modellrangfolge,
Namensabgrenzung, frischer Sitzung und getrenntem Ablauf der Beziehungen.
Geprüft mit synthetischen Aussagen, keine Inferenz oder Blindstudie.

Embeddings: 32 neue Entwicklungsfälle, je Host 133 → 138 → 139/139 nach
Kontextglättung, Stoppwort- und Korpusabgleich. Zusätzliche Sitzungsprüfungen
für 27 Zwischenfragen, Wohn-/Arbeitsort, Widerruf und Neustart des Zustands.
Beim Swift-Host beide Dateien GodaiConversationMemory.swift und
GodaiRelationEmbedding.swift zusammen mit GodaiMemoryCheck.swift kompilieren.

[Separate Nachprobe](../../scripts/godai-bench/phase04-embedding-probe.tsv)
als alternatives erstes Argument, nach dem letzten Abgleich erstellt und
nicht nachoptimiert, keine unabhängige Blindstudie: je Host 8/12 (4/8
gesuchte Antworten, 4/4 korrekte Enthaltungen). Fälle 2, 3, 5 und 7 geben
weiter statt direkt zu antworten; deshalb Exit 1. „Lebensmittelpunkt“,
„Woraus besteht …?“ und „gefärbt“ liegen außerhalb des Wortschatzes;
„Stadt“ und „geboren“ liefern konkurrierende Signale. Keine falsche
Direktantwort in dieser kleinen Probe. Die nachgelagerte Modellantwort
wurde nicht bewertet.

Die Hosts nehmen die TSV-Datei als erstes Argument. Swift mit der isolierten
Komponente kompilieren; Java mit Release-Klassen und Kotlin-Standardbibliothek
im Klassenpfad ausführen. Kotlin-Release-Kompilierung beider Ziele offline,
Swift-Typprüfung des SKYDOWN-Ausschnitts für Simulatorziel, plutil für das
eigenständige Xcode-Projekt, check_godai_local (inkl. Feldparität),
check_godai_standalone, check_shop_boundaries, check_skydown_foundation und
git diff --check erfolgreich. Kein vollständiger iOS-Build, keine Geräte- oder
UI-Abnahme. Die Tests messen die Gedächtnislogik, nicht die Modellintelligenz.
