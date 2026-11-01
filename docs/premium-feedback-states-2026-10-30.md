# Shop, Chat und KI: verständliche Zustände

Stand: 30.10.2026, lokale Entwicklung auf Yotta. Keine Installation, kein Push,
kein Store-/Cloud-Rollout. Funktionale Tests wurden nicht ausgeführt.

## Für Nutzer

| Bereich | Anzeige | Bedeutung / nächster Schritt |
| --- | --- | --- |
| Shop | Kollektion lädt / wird aktualisiert | Bereits geladene Pieces können bei Aktualisierung sichtbar bleiben. Nicht erneut kaufen oder bestellen, nur weil etwas lädt. |
| Shop | Aktualisierung nicht möglich | Bei einem bekannten vorübergehenden Netzfehler kann die vorherige Auswahl älter sein. Bewusst erneut laden; Preise und Kaufbarkeit sind dadurch nicht bestätigt. |
| Shop | Auswahl zum Warenkorb hinzugefügt | Lokale Auswahl wurde übernommen. Das ist noch keine Bestellung und keine Zahlung. Warenkorb prüfen. |
| Chat | Nachrichten werden geladen | Der Verlauf wird gelesen. Der Ladezustand ist keine leere Unterhaltung und keine fehlgeschlagene Nachricht. |
| Chat | Wird gesendet | Bitte nicht doppelt senden. Die vorhandene Sende- und Entwurfslogik bleibt zuständig. |
| Chat | Einzelnes Häkchen / Gesendet | Senden wurde serverseitig bestätigt beziehungsweise die Nachricht stammt aus dem serverseitigen Verlauf. Keine Zustell- oder Lesebestätigung. |
| Chat | Aktion nicht bestätigt | Erklärung und Details prüfen, bevor eine Aktion wiederholt wird. Unklare Bestätigung ist kein Beweis dafür, dass der Server nichts ausgeführt hat. |
| KI | Anfrage wird gesendet / Antwort entsteht | Bestehende Anfrage arbeitet. Kein automatischer zweiter Modellaufruf durch die Anzeige. |
| KI | Unvollständige Antwort | Text entsteht noch und ist kein abgeschlossenes Ergebnis. |
| KI | Antwort / Ergebnis liegt vor | Antwort prüfen. Das bestätigt weder eine gespeicherte Aufgabe noch eine Zahlung oder den Erfolg jeder externen Aktion. |
| Agent | Teilweise abgeschlossen / Abschluss nicht bestätigt | Bereits erledigte und offene Schritte sowie mögliche Kosten prüfen, bevor ein Auftrag wiederholt wird. |

Die Ansichten unterscheiden Information, Erfolg, Warnung und Fehler durch
verständliche Texte und Symbole, nicht nur durch Farbe. Bei großer Schrift
werden die gemeinsamen Statuskarten untereinander angeordnet. Bei reduzierter
Bewegung ersetzt dort eine statische Sanduhr den drehenden Ladeindikator.

## Für Betreiber

- Keine automatische Wiederholung von Chat-Sends, Käufen, KI-Aufträgen oder
  externen Agent-Aktionen ergänzt.
- Keine neuen Modellaufrufe, Hintergrundabfragen, Pushs oder kostenpflichtigen
  Dienste durch diesen UI-Pass aktiviert.
- Grüne Rückmeldung bedeutet nur den konkret benannten Schritt. Ein Warenkorb
  ist kein Umsatz und ein KI-Ergebnis keine bestätigte Workflowausführung.
- Shop-Zugriffsfehler/Unbekanntes behalten keinen alten Katalog. Eine erfolgreich
  geladene leere Kollektion ersetzt frühere Inhalte weiterhin vollständig.
- Originale Fehlermeldungen bleiben für Diagnose/Support zugänglich; sie wurden
  nicht durch eine pauschale Erfolgsmeldung ersetzt.

## Für Entwickler

### Gemeinsame Darstellung

`SkydownFeedbackTone` und die bestehenden `SkydownStatePanel` /
`SkydownPremiumStatePanel` kapseln ausschließlich Darstellung. Bestehende
Aufrufer bleiben durch den optionalen neutralen Standard kompatibel.
Die iOS-Erfolgsfarbe entspricht den vorhandenen Android-Success-Tokens; der
Farbvertrag kontrolliert jetzt 20 Hell-/Dunkelrollen.

### Shop-Datenzustand

- Beide Plattformen behalten den letzten Katalog nur bei klar begrenzten
  vorübergehenden Netzfehlern. Bei Berechtigungs-/unbekannten Fehlern wird er
  verworfen; beim Anzeigen werden weiterhin die aktuellen Sichtbarkeitsregeln
  angewendet.
- iOS verwirft verspätete Beobachter-Callbacks einer ersetzten Katalogbeobachtung
  über eine Generation. Android ignoriert Ergebnisse überholter Refresh-Aufrufe.
- Das ist keine neue Preis-/Verfügbarkeitsautorität im Client. Checkout und
  Zahlungszustand bleiben unverändert serverseitig zu prüfen.
- Warenkorb-Rückmeldung kommt erst nach dem bestehenden erfolgreichen Add-Pfad
  und wird bei Kontowechsel ausgeblendet. Sie ist ausdrücklich historisch
  „hinzugefügt“, nicht eine dauerhafte Aussage über den späteren Warenkorbinhalt.

### Chat

Die bestätigten eigenen Nachrichten werden erst nach erfolgreichem Send-Return
oder aus serverseitiger Historie angezeigt; keine optimistischen Bubble-Einträge
wurden in diesem Pass eingeführt. Sende-/Transport-/Quota-/Entwurfslogik bleibt
unverändert. Bestehende Nachrichtendetails/-aktionen bleiben erreichbar.

### KI und Agent

Neue kleine Präsentationsmapper decken die bestehenden Bot-/Agent-Phasen ab.
Status erscheint im Scrollbereich der Hauptunterhaltung und im vollständigen
Composer, nicht doppelt im Hintergrund während der Composer geöffnet ist.
Bestehende Scrollregeln bleiben erhalten; Android-Listenslots berücksichtigen
das zusätzliche Status-Element.

Verlaufswiederholung unter iOS verwendet weiterhin die reinen Lesecallbacks.
Android besitzt an dieser Stelle keine gleichwertige paginierte Verlaufskomponente;
dieser Pass behauptet deren vollständige Parität ausdrücklich nicht.

## Prüfung und noch offene Abnahme

Lokale Android-Debugkompilation/Detekt, generischer iOS-Debugbuild und statische
Quell-/Farb-/Komponentengrenzen bestanden. `check_feedback_boundaries.mjs`
prüft fokussierte Quellverträge und explizite Bestätigungsgrenzen; es führt keine
Nachrichten, Modellanfragen, Bestellungen oder Sicherheitstests aus.

Vor Freigabe weiterhin manuell beziehungsweise mit erneut autorisierten Tests
prüfen: Erstladen, Aktualisieren mit vorhandenem Inhalt, bekannter Netzfehler,
Zugriffsfehler, erfolgreicher leerer Katalog, überholte parallele Refreshes,
Kontowechsel, verlorene Sendebestätigung, partielles Streaming und externe
Teilabschlüsse. Große Schrift, Tastatur, Hell/Dunkel, Screenreader und
Scrollpositionen benötigen eine echte Geräteabnahme. Ein erfolgreicher Build
ist kein Nachweis für Laufzeit-, Zahlungs- oder vollständige 1:1-UX-Parität.
