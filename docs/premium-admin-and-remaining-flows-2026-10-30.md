# Premium-Pass: Verwaltung und weitere Abläufe

Stand 30.10.2026: lokaler main-Arbeitsstand auf Yotta. Nach gesondertem
Betreiberauftrag als iOS-Debug 1.0.7 (10059) auf „iPhone von Yang D. Nash“
installiert; Android nicht installiert. Kein Push, Storeupload, Cloud-Rollout
oder echter Kauf/Modellaufruf.

Der inkrementelle Gerätebuild zeigte bei der Paketprüfung eine ungültige
Ressourcensignatur und wurde nicht installiert. Der getrennte Neuaufbau auf
Yotta bestand die strikte tiefe Signaturprüfung; devicectl bestätigte danach
die Installation von `com.skydown.ios`. Kein vorheriges Deinstallieren,
bewusster Datenreset oder automatischer Appstart. Protokolle und Buildpfad
stehen in der Modernisierungs-Ausführungsliste. Die Betreiberabnahme bleibt
offen; beim manuellen Start verwendet die App bestehende konfigurierte Dienste.

## Für Nutzer

| Ablauf | Neue oder klarere Rückmeldung | Grenze |
| --- | --- | --- |
| Anmeldung / Registrierung | Tatsächliche Verarbeitung und Fehler nahe der Aktion; iOS-Login scrollbar für Tastatur/Großschrift | Kein neues Authverfahren und kein vorgetäuschter erfolgreicher Login |
| Supportanfrage / Gespräch | Lade-, Verarbeitungs-, Fehler- und Leerzustand getrennt; kein überlagerter generischer Spinner | Anfrage heißt weder verfügbare Live-Betreuung noch sofortige Antwort |
| Bestellungen | Reines Laden/Wiederholen vom Kauf getrennt, vorhandene Bestellungen bleiben während Aktualisierung sichtbar | Bestellstatus, Zahlungsbestätigung und tatsächliche Zustellung sind verschiedene Dinge |
| Abo | Store-Abfrage, laufender Kauf/Wiederherstellung und Kontoabgleich erklärt | Ein Startbutton bestätigt noch keinen Kauf oder Anspruch |
| Abo-Laufzeit auf Android | Startbutton nur für tatsächlich vorhandenes Produkt der ausgewählten Laufzeit | UI startet nicht versehentlich den alternativ vorhandenen Zeitraum; Billing-/Plan-ID-Logik unverändert |

Android-Bestellfehler werden nicht mehr durch den bisherigen Drei-Sekunden-
Toasttimer gelöscht und danach als leere Bestellliste dargestellt. Sie bleiben
als lesbarer Fehler mit bewusster Wiederholung sichtbar. Der separate
Erfolgstoast darf weiterhin ablaufen, ohne einen neu eingetroffenen Fehler
zu löschen. Backend/OrderViewModels und der Zahlungspfad bleiben unverändert.

## Für Owner und Admins

### Manuelle Abwicklung

- Gespeicherter Serverstand und lokaler Entwurf sind ausdrücklich getrennt.
  Ein noch nicht geladener Snapshot heißt unbekannt, nicht „Vorbereitung gespeichert“.
- Neue Status-/Tracking-/Kostenangaben warnen bis zum bestätigten Speichern.
  Eine vorherige iOS-Erfolgsanzeige wird bei neuen Änderungen nicht weiter als
  Bestätigung der neuen Eingaben gezeigt.
- Die Android-Rückmeldung ist ohne typisierte Erfolgsart bewusst neutral.
  Ein Ende des Ladezustands allein erzeugt keinen grünen Erfolg.
- Private Kosten bleiben private Felder. Kein neuer Kundenzugriff, keine
  PODpartner-Bestellung/Zahlung und keine Änderung finanzieller Berechnungen.
- Historie unterscheidet Laden/Fehler von leer; reine Historien-/Zustellabfragen
  senden keine erneute Bestellung oder Nachricht.

### Owner-Einstieg und Moderation

- Fehlende Kennzahlen werden ausdrücklich als nicht angebunden/unbekannt
  statt als vermeintliche echte Nullwerte erklärt.
- Zugriff auf einen Bereich oder das Öffnen eines Agent-Entwurfs ändert noch
  keine Rolle, Einstellung oder Freigabe.
- Moderationslisten unterscheiden Laden, Fehler, tatsächlich leere Listen und
  leere Filter. Gründe zeigen ihren Zeichenumfang; laufende Aktionen sperren
  passende Eingaben und verhindern damit unklare Zwischenentwürfe.
- Chatbetriebsgrenzen und Begründung sind zunächst lokal. Eine neue
  Bestätigung kommt nur aus dem bestehenden erfolgreichen Server-Rückgabepfad.
  Pause/Neuladen behalten ihre ursprüngliche Semantik und Berechtigungsprüfung.
- Keine Live-Billinganbindung, neue Kostenabfragen oder kostenlose
  Eurodeckel-Garantie durch diesen UI-Pass.

## Für Entwickler

Wiederverwendet werden die vorhandenen Statuskarten, nativen Bedienelemente,
Micro-Interaction-/Content-Reveal-Tokens und Reduced-Motion-Helfer.
Kosten-Aufklappen, Moderationsfilter/-listen und Größenanpassung sind begrenzt;
keine neue Daueranimation oder Animation als Ersatz für echten Serverstatus.

`AiMembershipFeedback` und `SupportOperationFeedback` sind kleine UI-Blätter.
Die beiden Android-Abooberflächen teilen die Zustandsdarstellung; die
Store-/Konto-/Fehlernachrichten werden nicht in neue Entitlement-Logik verwandelt.
Die Aboansichten sind scrollbar. Bestehende Restore-/Manage-Callbacks bleiben,
während laufender Kauf-/Abgleichphasen werden konkurrierende Aktionen deaktiviert.

AuthManager, Stores, ViewModels, Provider, Rollen-/Revision-/Steuerlogik,
Backend-Funktionen und Rules wurden in diesem Pass nicht geändert. Vorhandene
Rückgabewerte entscheiden weiterhin, ob eine Speicherung tatsächlich bestätigt
ist. Die UI darf unbekannte Zustände erklären, nicht in Erfolg umdeuten.

## Prüfung und offene Abnahme

Die Ausführungsliste protokolliert die lokalen Builds und statischen Prüfungen.
`check_admin_feedback_boundaries.mjs` kontrolliert fokussierte Quellverträge,
ersetzt aber weder funktionale Tests noch Rollen-/Zahlungs-/Sicherheitsprüfungen.

Vor Veröffentlichung manuell bzw. nach erneuter Testfreigabe prüfen:

- fehlender/entzogener Ownerzugriff und Kontowechsel;
- parallele Bearbeitung/Revision-Konflikt und Antwortverlust beim Speichern;
- neue ungespeicherte Eingaben nach früherem Erfolg;
- fehlende Historie, nicht geladener Serverstand und Lieferantenkosten ohne Wert;
- abgebrochene/ausstehende Storevorgänge, fehlendes Produkt einer Laufzeit,
  Restore ohne aktive Ansprüche und Preisabfragefehler;
- Bestellladefehler über mehr als drei Sekunden sowie sichere reine Wiederholung;
- Support-Teilabschluss, doppelte Übermittlung und fehlende Livebetreuung;
- Großschrift, Tastatur, Querformat, Hell/Dunkel und reduzierte Bewegung.

Es handelt sich um einen weiteren bereichsübergreifenden Premium-Pass, nicht um
eine behauptete vollständige 1:1-, Geräte- oder Sicherheitsabnahme aller
Nischen-/Admineditoren. Storeveröffentlichung und Livefreigabe sind separat.
