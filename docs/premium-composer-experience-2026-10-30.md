# KI und Agent: Gestaltung und Eingabefluss

Stand: 30.10.2026, lokaler main-Arbeitsstand auf Yotta. Keine Installation,
kein Commit/Push, Storeupload oder Cloud-Rollout. Dieser Stand ist neuer als
die auf Nash installierte Version. Keine echten KI-/Workflowaufrufe ausgeführt.

## Für Nutzer

KI und Agent erhalten dieselbe Gestaltungsfamilie: eine markante Kopfleiste
mit dem vorhandenen runden 22kydwn-Logo, lokaler Akzentbeleuchtung, klarer
Überschrift und gut erreichbarem Schließen. Das Logo bleibt im Original;
die Rundmaske entfernt nur die äußeren Ecken des quadratischen Bildträgers.
Es wurden keine neuen Fotos erzeugt, Medien geladen oder Logoassets verändert.

Die Anfrage ist nicht mehr hinter sämtlichen Options- und Inspirationslisten
versteckt. Breite Sendeaktionen und eine deutlich gerundete Eingabefläche mit
Fokusrahmen trennen Schreiben, Auswahl und Ausführung optisch voneinander.
Die Kopfleiste und Optionsbereiche lassen Text umbrechen, statt den Titel in
eine Zeile zwischen mehreren Bedienelementen zu pressen.

| Bereich | Eingabefluss |
| --- | --- |
| KI | Kopfleiste / echter Anfragezustand → Eingabe → optionale Einstellungen mit sichtbarer Auswahlzusammenfassung → optionale Ideen → Senden |
| Agent | Kopfleiste / echter Anfragezustand → sichtbarer Modus und Workflowkontrollen → Eingabe und Anhänge → optionale Ideen → gegebenenfalls Social-Konfiguration → Senden / vorhandener Sperrhinweis |

Die optionalen Bereiche öffnen nur lokale Inhalte. Sie ändern keine Auswahl
und starten keinen Vorgang. Beim Agent bleiben Ausführungsmodus und bestehende
Workflowentscheidungen sichtbar; erforderliche Social-Konfiguration wird nicht
automatisch ausgeblendet oder aktiviert.

### Vorlagen ohne versehentlichen Textverlust

| Ausgangspunkt | Verhalten in den bearbeiteten Composern |
| --- | --- |
| Entwurf leer | Vorlage wird in die Eingabe übernommen; kein Versand |
| Eigener Text vorhanden | Systemdialog fragt ausdrücklich nach Text-Ersetzung |
| Abbrechen | Bestehender Text bleibt unverändert |
| Ersetzen | Nur der lokale Entwurf wird geändert; kein Versand |
| Laufender Vorgang | Eingabe und Ersetzen passend zum vorhandenen Busy-Zustand gesperrt |

Vorlagenaktionen werden nicht mehr als unmittelbares Starten/Rendern bezeichnet,
wenn sie lediglich Text auswählen. Sichtbare Übernehmen-Texte und ein iOS-
Bedienungshinweis unterscheiden Vorlagenwahl vom tatsächlichen Senden. Diese
Bestätigung gilt für die Bot-/Agent-Composer, nicht als Nachweis, dass jede
Vorlagenaktion in allen anderen Appbereichen bereits geschützt ist.

## Für Owner

Dieser UI-Pass verändert weder Modellwahl, Preise, Abos, Budgets, Quoten,
Konten, Berechtigungen, Providerstatus noch Workflow-Ausführungsregeln.
Bestehende Sendecallbacks und Sperrbedingungen bleiben maßgeblich. Eine
Textvorlage oder ein aufgeklappter Bereich reserviert kein neues Budget und
bestätigt keinen Servererfolg. Serverseitige Autorisierung bleibt unabhängig
von den sichtbaren Bedienelementen notwendig.

Das vorhandene lokale Logo wird wiederverwendet; neue Netzwerkmedien,
Frameworks, zusätzliche Hintergrundabfragen oder Dauerschleifen gibt es nicht.
Die normalen App-Dienste und deren Kosten bleiben separat zu betrachten.

## Für Entwickler

- `PromptStageHeader.swift/.kt` enthalten die fokussierte Brand-Kopfleiste und
  optionale Aufklappbereiche. Die bestehende Swift-Chrome-Komponente delegiert
  an die neue Kopfleiste; beide Compose-Composer verwenden denselben Header.
- `PromptStarterConfirmation.swift/.kt` halten die native Dialogdarstellung
  für lokale Vorlagenersetzung. Sie besitzen keinen Sendecallback und keinen
  SDK-/Datenbankzugriff. Die Auswahlentscheidung bleibt im jeweiligen lokalen
  Composer. Die Dialogaktion prüft die vorhandene Busy-Freigabe erneut.
- `PremiumPromptCard` akzeptiert optional einen Fokuszustand. Das gemeinsame
  Compose-Eingabefeld akzeptiert optional Radius und Akzent; vorhandene Aufrufer
  behalten ihre Standardwerte. Fokus und Fehler besitzen eine deutlichere
  Kontur; Fehler haben weiterhin Vorrang vor dem normalen Akzent.
- Aufklappen verwendet endliche native Übergänge und respektiert reduzierte
  Bewegung. iOS-Kontrast-/Transparenzeinstellungen schalten den dekorativen
  Headerglanz ab. Keine automatische Ausführung oder Feldänderung durch eine
  Animation. Die normale Plattformtastatur bleibt zuständig.
- Sendelogik, ViewModels, Repositories und Backend wurden nicht neu verdrahtet.
  Eingabereihenfolge und vorhandene Anzeigen wurden in den Legacy-Roots
  umgestellt, fachliche Entscheidungen nicht in neue UI-Helfer verschoben.
- Neue beziehungsweise korrigierte Texte sind für Deutsch und Englisch
  hinterlegt. Vollständige Übersetzung aller vorhandenen Appsprachen ist offen.

## Prüfung und verbleibende Arbeit

`check_prompt_experience_boundaries.mjs` kontrolliert gezielte Quellverträge:
begrenzte SDK-freie UI-Dateien, ursprüngliche Logoproportionen, Input-Reihenfolge,
sichtbaren Agent-Modus, Entwurfsbestätigung, getrennte Ausführungsbeschriftung
und Motion-Rückfallpfade. Dies sind statische Checks, keine Funktionstests.
Die Ausführungsliste protokolliert die abschließende Kompilation und Detekt.

Vor Veröffentlichung weiterhin prüfen:

- leere/gefüllte Entwürfe, Abbrechen und Ersetzen sowie Busy-Wechsel im Dialog;
- erhaltene Auswahl beim Auf-/Zuklappen, Text-/Bildmodus, Agent-Workflowkontrollen;
- Dateiimport und Rückkehr, lange Social-Einträge und Sperrhinweise;
- Tastatur/Scrollposition, Großschrift, VoiceOver/TalkBack, Hell/Dunkel,
  reduzierte Bewegung und schmale Geräte;
- tatsächliche Layoutgleichheit und Leistungs-/GPU-/Akkumessung.

Die Umstellung umfasst die gemeinsame Aktions-/Eingabefamilie und die beiden
Composer, nicht die vollständige visuelle Abnahme aller Appseiten. Verlauf,
Ergebnisaktionen, weitere Dialoge und die restlichen Medien-/Shop-/Profil-
Feindetails bleiben eigene anschließende Prüfabschnitte. Es wird weder eine
vollständige 1:1-Darstellung noch eine fehlerfreie Gesamt-App behauptet.
