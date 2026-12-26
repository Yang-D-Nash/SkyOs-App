# Skydown Handbücher / Handbooks

Edition **2026.11-D01**, Quellenstand **06.11.2026**. Neu aufgebaute, aufeinander abgestimmte
Anleitungen mit getrennten Zielgruppen. Die PDF-Ausgaben haben Inhaltsverzeichnis, Lesezeichen,
eingebettete Unicode-Schriften und Seitenzahlen. Sie lassen sich ohne GitHub lesen.

Die Markdown-Quellen für Nutzung (DE/EN) und Entwicklung enthalten inzwischen den
aktuellen Ablauf für Filmanfragen. Die verlinkten November-PDFs wurden für diesen
Nachtrag nicht neu exportiert. Fachlicher Einstieg:
[SKYDOWN-Angebotsbetrieb und Produktionsstandard](../skydown-angebotsbetrieb.md).

## Bücher und Sprachen

| Zielgruppe | Deutsch | English |
| --- | --- | --- |
| App nutzen | [Quelle](de/nutzung.md) · [PDF](../../output/pdf/22kydwn-nutzerhandbuch.pdf) | [Source](en/user.md) · [PDF](../../output/pdf/22kydwn-user-handbook-en.pdf) |
| KI, Agent, Workflows | [Quelle](de/ki.md) · [PDF](../../output/pdf/22kydwn-ki-handbuch.pdf) | [Source](en/ai.md) · [PDF](../../output/pdf/22kydwn-ai-handbook-en.pdf) |
| Entwicklung | [Quelle](de/entwicklung.md) · [PDF](../../output/pdf/22kydwn-technik-handbuch.pdf) | Noch nicht übersetzt / not translated |
| Owner und Betrieb | [Quelle](de/betrieb.md) · [PDF](../../output/pdf/22kydwn-owner-handbuch.pdf) | Noch nicht übersetzt / not translated |
| Kosten und Finanzierung | [Quelle](de/kosten.md) · [PDF](../../output/pdf/22kydwn-kosten-handbuch.pdf) | Noch nicht übersetzt / not translated |

Weitere Sprachen wie Französisch, Spanisch oder Portugiesisch sind **nicht** als fertige
Handbücher enthalten. Sprachdateien der App und verfügbare Buchübersetzungen sind verschiedene
Umfänge. Keine automatische Auslieferung oder Laufzeit-Sprachauswahl durch diese Dokumentation.

## Was „öffentlich“ hier bedeutet

Die vier Nutzer-/KI-Ausgaben enthalten keine Betreiberbudgets, privaten Bestände oder Secrets
und sind für spätere Nutzerweitergabe vorgesehen. Sie beschreiben einen lokalen Kandidaten,
nicht eine bestätigte öffentliche Version. Vor Veröffentlichung muss der Owner den angebotenen
Funktionsumfang, installierte Version, Supportkontakt und tatsächliche Freigaben abgleichen.
Interne Technik-/Owner-/Kostenbücher nicht als Kundenanleitung verteilen.

The English public guides preserve the German safety and confirmation boundaries. They are
not independent pricing or contractual offers. Public distribution still requires a matching
released product. Internal operating guides are currently German-only.

## Aktueller Freigabestand

Die lokale Hygiene und gezielte Servervorbereitung sind nachgewiesen. Der neue Gesamtstand
bleibt **NO-GO für Veröffentlichung**, solange die offenen Cloud-, Zahlungs-, Rechts- und
Kandidatengates nicht erledigt sind. [Unternehmens-Releaseakte](../release/company-release-dossier-2026-11-06.md).
Keine Liveänderung, Installation, Push, Budgeterhöhung oder Änderung der Originalartefakte 10060.

## Pflege und Quellenhierarchie

1. Markdown unter `de/` und `en/` ist die gepflegte Inhaltsquelle; `manifest.json` definiert die Edition.
2. `scripts/build_handbooks.py` erzeugt daraus PDFs und ein Hashmanifest in `output/pdf/`.
3. `scripts/check_handbooks.py` prüft Ausgabe-/Quellenzuordnung, vollständige Kapitel, Text und Seitengeometrie.
4. PDFs rendern und visuell prüfen; Textprüfung allein beweist kein sauberes Layout.
5. Änderungen an Funktionen in Apphilfe (`functions/src/help/app-faq.json`), Tour und Büchern abgleichen.

Der Generator liest keine Livekonten und installiert keine Abhängigkeiten. Vorhandenes Python
mit ReportLab und pypdf/pdfplumber sowie Poppler für die Sichtprüfung verwenden:

```sh
python3 scripts/build_handbooks.py
python3 scripts/check_handbooks.py
pdftoppm -r 85 -png output/pdf/22kydwn-nutzerhandbuch.pdf tmp/pdfs/nutzung
```

Der tatsächlich verwendete gebündelte Pythonpfad steht im [Prüfprotokoll](verification-2026-11-06.md).
Schriften müssen als Arial oder DejaVuSans regulär/fett vorhanden sein; alternativ `--font-dir`.
Der Generator lädt keine Schrift aus dem Netz. Keine funktionale Appabnahme durch PDFprüfung.
