# Premium-Pass: weitere App-Bereiche

Stand 30.10.2026, lokale Entwicklung auf Yotta. Keine Installation, kein Push,
kein Cloud-/Store-Rollout und keine funktionalen Tests.

## Umgesetzte Orientierung

| Bereich | Rückmeldung / Interaktion | Was daraus nicht folgt |
| --- | --- | --- |
| Home | Sync-Hinweise bleiben vollständig lesbar; erneutes Laden bewusst per vorhandener Aktion | Eine unvollständige Übersicht bedeutet nicht, dass keine Aufgaben existieren |
| Home | Verständliches „weitere Bereiche anzeigen“ statt R/T/N-Kurzform, größere Bedienflächen und bestehende begrenzte Aufklappbewegung | Keine neue Aufgabe oder Automation durch bloßes Aufklappen |
| Owner-Briefing | Vorbereitung, unbestätigter Abschluss und neutrale Rückmeldung getrennt; Momentaufnahme vor Teilen prüfen | Keine neue Kostenanbindung oder Behauptung vollständiger Livezahlen |
| Musik/Video | Laden, Fehler, fehlende Verknüpfungen und leere Filterergebnisse unterschieden, wo der bestehende Datenzustand diese Unterscheidung hergibt | Kein automatischer Wiedergabestart durch Laden, Filter oder Lesewiederholung |
| Kategorien | Auswahlmarker mit reserviertem Platz; begrenzte Auswahl-/Filterübergänge | Kein Verschieben von Beschriftungen nur wegen eines ein-/ausgeblendeten Häkchens |
| Profil | Ausblendbare Rückmeldung aus bestehenden bestätigten Erfolg-/Fehlerereignissen; bei Kontowechsel verworfen | Ein ausgewähltes Bild oder geöffneter Editor ist noch kein erfolgreicher Upload |
| Profil/Galerie | Echte Uploadaktivität, fehlgeschlagene Vorschau und Öffnen klarer; Vorschaufehler bewusst erneut lesbar laden | Keine automatische Uploadwiederholung; Vorschauladen verändert keine Galeriedaten |
| Einstellungen | Auswahl, ungespeicherte Änderung, Verarbeitung und bestätigtes Speichern getrennt | Eine lokale Schalteränderung ist noch kein gespeicherter Kontowert |
| Benachrichtigungen | Systemerlaubnis ausdrücklich von tatsächlichem Versand getrennt; Fehler nicht als leerer Verlauf dargestellt | OS-Erlaubnis beweist weder Serverfreigabe noch Zustellung |

## Für Nutzer und Betreiber

Bereits vorhandene Rückwege, Galerieaktionen, Lesen-/Speichern-Buttons und
Berechtigungsaktionen bleiben zuständig. Die neuen Hinweise führen keine
Hintergrundaktionen aus und ersetzen keine ausdrückliche Bestätigung.

Eine alte Profilbestätigung wird beim Beginn einer neuen Bearbeitung bzw.
Speicher-/Uploadaktivität entfernt, damit sie nicht wie die Bestätigung der
gerade laufenden Änderung wirkt. Eine neue echte Fehlermeldung bleibt weiterhin
sichtbar und kann ausgeblendet werden.

Die Home-Syncwarnung erklärt die möglicherweise unvollständige Übersicht.
Der allgemeine Erstbenutzungshinweis „noch nichts aktiv“ erscheint nicht
gleichzeitig mit einem bekannten Syncfehler. Vorhandene Zeilenzähler bleiben
Werte des bestehenden Models, keine erfundenen oder hochgerechneten Zahlen.

## Technische Umsetzung

- Weiterverwendung der gemeinsamen SwiftUI-/Compose-Zustandskarten mit
  neutralem/Erfolgs-/Warn-/Fehlerton.
- Bestehende native Bewegungsbausteine, keine neue Bibliothek, Dauerloops,
  Partikel, künstliche Prozentanzeigen oder zusätzliche Netzwerkabfragen.
- Druckfeedback auf Galeriekacheln, bestehende reduzierte-Bewegung-Vorgaben
  für Auswahl, Filter, Aufklappen und Benachrichtigungslisten berücksichtigt.
- Android-Home erhält kleine UI-Bausteine `HomeOperationalFeedback`, statt
  weitere Statuslogik in die große Home-Datei einzubauen.
- Profil-Rückmeldungen bleiben UI-Zustand. Beobachtung unter iOS in einem
  kleinen Präsentationsmodifier; keine neuen Service-/ViewModel-Schreibpfade.
- Größenbudgets der fokussierten Musik-/Video-/Profil-/Settings-Komponenten
  bleiben erhalten. Bestehende große Container sind dadurch nicht vollständig
  modularisiert oder von Altcode bereinigt.

## Bekannte Grenzen

Das iOS-Musikmodel liefert an der untersuchten Songstelle keinen dauerhaften
Fehlerzustand neben `tracks` und `isLoadingTracks`. Eine leere Auswahl heißt
deshalb „Keine Songs sichtbar“, nicht „es existieren keine Releases“ und auch
nicht ein erfundener konkreter Serverfehler.

Das bestehende Profilmodel stellt keinen ausdrücklichen Erstladezustand der
Galerie bereit. Dieser Pass erfindet ihn nicht aus einer leeren Liste.
Die Einführung dieser Modelsignale und vollständige Parität entsprechender
Lade-/Fehlerfälle bleiben separate Arbeit.

Briefingdaten, Kostenfeeds, Authentifizierung, Uploadtransport, Berechtigungen,
Benachrichtigungsversand und Backend-Freigaben wurden nicht verändert.

## Prüfung und nächste Abnahme

Die Ausführungsliste dokumentiert die aktuellen Build-/Static-Ergebnisse.
`check_secondary_screen_feedback.mjs` prüft einige Quellverträge; zusammen
mit den bestehenden Komponenten-/Farb-/Zustandsgrenzen ist das keine visuelle,
funktionale oder Sicherheitsabnahme.

Auf Geräten weiterhin prüfen: Hell/Dunkel, große Schrift, Screenreader,
Tastatur, Filter ohne Treffer, Netzfehler, Vorschauladefehler, neue Bearbeitung
nach erfolgreichem Speichern, Kontowechsel, laufender Upload, ungespeicherte
Mitteilungskategorien sowie reduzierte Bewegung. Keine 60/120-fps- oder
vollständige 1:1-Paritätsbehauptung ohne tatsächliche Prüfung.
