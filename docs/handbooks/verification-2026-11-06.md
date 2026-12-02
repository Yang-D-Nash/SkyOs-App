# Handbuchprüfung - 06.11.2026

Edition 2026.11-D01. Dokumentationsarbeit am lokalen `main`, Basischeckpoint `78b2a292`.
Keine App-/Server-/Rulesänderung, Installation, Cloudmutation, neue funktionale Appprüfung,
Kauf-/Modell-/Nachrichtenanfrage oder GitHub-Actions-Ausführung in diesem Dokumentationsschritt.

## Ergebnis

| Ausgabe | Sprache | Seiten | Kapitel | Publikum |
| --- | --- | --- | --- | --- |
| App-Nutzung | DE | 9 | 7 | Nutzer |
| KI, Agent, Workflows | DE | 8 | 6 | Nutzer |
| Entwicklung | DE | 8 | 6 | Intern |
| Owner/Betrieb | DE | 8 | 6 | Intern |
| Kosten/Finanzierung | DE | 8 | 6 | Intern |
| App-Nutzung | EN | 9 | 7 | Nutzer |
| KI, Agent, Workflows | EN | 8 | 6 | Nutzer |

Insgesamt sieben PDFs, 58 Seiten. Die vier bestehenden PDFs wurden erneuert; drei Ausgaben
kamen hinzu. Keine wichtige Projekt-/Kundendatei gelöscht. Alte Generator-Textkopien sind
durch kanonische Markdownquellen ersetzt, nicht parallel als ungenutzter Code belassen.

## Ausgeführte Prüfungen

- Offlinegenerierung mit dem vorhandenen Python-/ReportLab-Runtime, keine Paketinstallation.
- `scripts/check_handbooks.py`: Quelle/PDF per SHA256 zugeordnet, alle Kapitel im PDF-
  Lesezeichenbaum, vollständige Kapiteltexte einschließlich Listen und Befehlen, keine erkannten
  Ersatz-/Blockglyphen, keine über die geprüften Seitenränder laufenden Wörter, keine Leerseiten.
- Alle 58 Seiten mit Poppler als PNG gerendert; sieben Seitenübersichten visuell gesichtet.
  Einzelansichten zusätzlich für Inhaltsverzeichnis und den befehlsführenden Technikabschnitt.
- Bei Sichtprüfung gefundener unsicherer Zeilenumbruch im Shellbefehl durch explizite
  Fortsetzungszeile ersetzt; automatische Codeumbruchfunktion entfernt, neu generiert und geprüft.
- Nutzer- und KI-Texte DE/EN gegen zentrale Sicherheitsgrenzen abgeglichen: Speicherung versus
  Entwurf, Zahlung versus Rückkehr, bestätigte Aktion versus KI-Text, Wiederholung/Recovery,
  Chatprivatsphäre, keine unbegrenzte KI, Support und tatsächliche Verfügbarkeit.
- Dokumentationsindex auf Quellenidentität 1.0.8/10060 und aktuelle Releaseakte umgestellt;
  ältere Checkpoints klar als historisch verlinkt. Veraltete Shopify-Bedienhinweise in den
  Plattform-Einstiegen entfernt; JDK-Laufzeit von JVM-Zielbytecode unterschieden.
- Whitespaceprüfung erfolgreich. Korrektur nach Lognachprüfung: Der damalige 99-Quellguardpfad
  enthielt einen fehlgeschlagenen Formatguard und war nicht insgesamt grün. Der korrigierte
  aktuelle 100-Guard-Nachweis steht im [Zahlungsnachfolger](../release/payment-compatibility-2026-11-06.md).
- IPA-/AAB-SHA256 der ursprünglichen 10060-Ausgaben unverändert; kein neues Archiv/Storepaket.

## Werkzeuge und Ablage

Gebündeltes Python:
`/Users/yangd.nashblank/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3`.
Vorhandenes Poppler: `pdftoppm`. PDF-Ausgaben und Hashmanifest: `output/pdf/`.
Renderzwischenstände: ignoriertes `tmp/pdfs/handbooks-2026-11-06.CbOrbc/` auf der SSD.
Statische Evidenz: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/handbook-static.log`.
Kein Hochladen privater Dokumente an einen externen PDFdienst.

## Nicht damit nachgewiesen

Keine professionelle Übersetzer-/Lektoratfreigabe, keine PDF/UA-Zertifizierung und keine
fachanwaltliche oder steuerliche Freigabe. Barrierefreiheit der nativen App und tatsächliche
UI-Bezeichnungen/Verfügbarkeit im künftigen Kandidaten separat prüfen. Quellen-/Renderprüfungen
garantieren weder vollständige Appfehlerfreiheit noch Cloud-/Provider-/Storekompatibilität.

Die [Releaseakte](../release/company-release-dossier-2026-11-06.md) bleibt maßgeblich für
offene Gates. Nutzer-PDFs sind zur späteren Weitergabe vorbereitet, nicht automatisch veröffentlicht
oder in App/Hosting eingebaut. Keine behauptete Übersetzung interner Bücher oder weiterer Sprachen.
