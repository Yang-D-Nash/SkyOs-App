# Nutzerchat: Quelltextstand mit Moderation/Löschung, nicht live

Stand 17.10.2026. Keine Installation, Cloudveröffentlichung oder funktionale/Sicherheitsabnahme.

## Inspiration und konkrete Entscheidung

- [Signal: Usernames und Nachrichtenanfragen](https://signal.org/blog/phone-number-privacy-usernames/): exakter teilbarer Chatname statt öffentlich durchsuchbarem Nutzerverzeichnis; Kontaktanfrage vor der ersten Nachricht. Keine Telefonnummer/E-Mail in den Chatprofilen. Signals Kryptografie wurde **nicht** übernommen.
- [WhatsApp: Blockieren und Melden](https://faq.whatsapp.com/414631957536067/): beide Aktionen direkt im Gespräch auffindbar; Meldung benötigt einen ausdrücklichen Schritt. Keine Übernahme von Markenassets.
- [Firebase: Cursor-Pagination](https://firebase.google.com/docs/firestore/query-data/query-cursors): begrenzte Seiten statt unbegrenzter Listen/Listener. Diese Quelle beschreibt Technik, keine kostenlose Nutzung oder Sicherheitsgarantie.

Eigenes natives Sprechblasen-Icon, Home-Toolbar-Einstieg statt sechstem Haupttab. Inbox trennt eingehende Anfragen, aktive Gespräche, gesendete Anfragen und blockierte Kontakte. Suche betrifft ausdrücklich nur geladene Chats. Nachrichten sind Text, selektierbar, mit Uhrzeit; keine erfundenen Online-/Gelesen-/Zugestellt-Indikatoren. Laden beim Öffnen/manuellen Aktualisieren, keine Livezustellungs- oder Pushzusage.

## Modulgrenzen

- Models/Chat: SDK-freie Datentypen und Servicevertrag.
- Services/Chat: accountgebundener Firebase-Callable-Transport, vor/nach Await Prüfung der Auth-UID, keine Firestore-Listener oder lokale Nachrichtenpersistenz.
- ViewModels/Chat: Lade-/Fehlerzustand, begrenzte Pagination, ID-wiederverwendender Sendeversuch.
- Views/Chat: native Inbox, Profilanlage, Anfrage, Unterhaltung und Bestätigungen. Deutsche Erstfassung; Übersetzungen und visuelle Brand-Abnahme offen.
- functions/src/chat: separate Eingabevalidierung und injizierter Handler. index.js verdrahtet nur.

## Daten- und Sicherheitsvertrag

`directChat` ist ein App-Check-erzwungener Callable, normale Anmeldung erforderlich, anonyme Anmeldung abgelehnt. Eigene Auth-UID kommt ausschließlich aus dem Request-Kontext. Ein exakter Handle-Lookup darf nur eine Anfrage erzeugen, kein Profilverzeichnis liefern.

Neue Collections: directChatAccounts, directChatHandles, directChatInboxes/{uid}/items, directChats/{pair}/messages, directChatLimits, directChatReports. Sie haben **keine** Client-Firestore-Freigaben; der bestehende abschließende Deny-Match greift. Auch Owner erhalten damit keine pauschale Client-Inbox-Leseberechtigung. Admin SDK umgeht Rules: sämtliche Berechtigungen müssen daher im Handler geprüft und vor Veröffentlichung funktional nachgewiesen werden.

Deterministische Paar-ID, Teilnahmeprüfung, Annahme nur durch Empfänger, Nachrichten nur im aktiven Chat. Blockieren sperrt beide Schreibrichtungen. Ein Report blockiert und übermittelt ausdrücklich bis zu fünf letzte Nachrichten und den Grund in eine private Moderationsqueue. Derselbe Chat kann von derselben Person nicht wiederholt als neue Meldung eingereicht werden. Entsperren ist weiterhin offen.

Nachrichten: maximal 2.000 Zeichen, 1 Sekunde Sendepause je Absender/Chat. Retries mit derselben ID und demselben Text erzeugen keine zweite Nachricht. Kontoweite Quote: 120 Aktionen/Minute, 2.000/UTC-Tag, davon maximal 10 Kontaktanfragen/Tag. Limits gelten auch für Leseaktionen; keine verlässliche Schutzwirkung gegen Account-Farmen behauptet. Transaktionen berühren die bestehenden Kontolösch-Barrieren.

## Moderation und Löschung: ergänzter Quelltext

Owner-Einstieg über das Flaggen-Icon im Chatbereich, auch während pausiertem Chat. Eigener accountgebundener Service/Store und native Prüfoberfläche. `directChatModeration` verlangt App Check und zusätzlich zum bestehenden Owner-Check explizit den signierten `role: owner`-Claim, nicht nur den bisherigen E-Mail-Fallback. Legitimer Owner muss ggf. Claims/Sitzung aktualisieren. Liste mit 25 Meldungen pro Seite; Ausschnitte werden erst für eine ausgewählte Meldung geladen. Keine allgemeinen privaten Chat-/Nachrichtenabfragen im Moderationsmodul.

Abschließen mit Pflichtbegründung, wahlweise ohne globale Chatkontosperre oder mit Sperre des gemeldeten Chatkontos. Revision und offener Status werden transaktional geprüft; konkurrierende Entscheidungen scheitern mit Neuladehinweis. Die ursprüngliche private Kontaktsperre bleibt auch bei Abschluss ohne Kontosperre bestehen. Eine Kontosperre verhindert Anfragen, Annahmen und Senden; Profilspeichern kann sie nicht entfernen. Shop/übrige Kontofunktionen werden nicht gesperrt. Es gibt noch kein Entsperr-/Beschwerdeverfahren in der UI.

`direct-chat-cleanup.js` ist vor der übrigen Bereinigung in `deleteCurrentUserAccount` verdrahtet. Es benötigt die vom Server erzeugte Löschoperations-ID und `deleting`-Status, erneuert nur deren Lease und stellt niemals `active` wieder her. Nachrichten werden in transaktionalen Paketen bis 100 gelöscht, anschließend beide Inbox-Verweise und zuletzt der Chatkopf. So bleibt ein abgebrochener Chat für Wiederaufnahme auffindbar. Zusätzlich Handle-Zuordnungen, eigene Inbox/Kontodaten/Quoten und Meldungen entfernen, an denen das Konto als meldende/gemeldete/prüfende Person beteiligt ist. Zeitbudget 60 Sekunden für den Chatanteil; Überschreiten lässt die bestehende Account-Löschung gesperrt/fehlgeschlagen und wiederholbar zurück. Kein automatischer Hintergrund-Wiederholungsdienst hinzugefügt.

**Noch abzunehmende Produkt-/Aufbewahrungsentscheidung:** Dieser Entwurf löscht den gemeinsamen Verlauf auch für die andere Person und zugehörige Report-Ausschnitte vollständig. Keine gesetzliche Aufbewahrungsbewertung oder Rechtsfreigabe. DE-/EN-Löschbestätigung erklärt die Wirkung; andere Übersetzungen bleiben offen. Unabhängige Auth-Löschungen über Firebase Console/andere Tools durchlaufen diesen Callable nicht: dafür vor Livebetrieb einen kontrollierten Support-/Recoveryprozess vorsehen. Es wurden keine Daten tatsächlich gelöscht.

Technische Grundlage: [Firebase-Transaktionen](https://firebase.google.com/docs/firestore/manage-data/transactions) für gemeinsam geprüfte Lese-/Schreibstände; [Firebase-Datenlöschung](https://firebase.google.com/docs/firestore/manage-data/delete-data) zur notwendigen separaten Bereinigung von Unterkollektionen. Die gezielte seitenweise Umsetzung ist projektspezifisch und noch nicht funktional verifiziert.

Cloud-Chat ist **nicht Ende-zu-Ende-verschlüsselt**. Betreiber/privilegierte Serverzugriffe können technisch Nachrichten lesen. Keine andere Verschlüsselungs- oder Vertraulichkeitszusage. Datenschutzinformation, Aufbewahrung, Löschung und Moderationsprozess sind vor Livebetrieb zu klären.

## Freischaltung bleibt gesperrt

Runtime-Sanitizer nimmt drei standardmäßig falsche Flags auf:

- directChatEnabled
- directChatModerationReady
- directChatDeletionReady

Alle müssen explizit true sein, außerdem kein Lockdown/Schreibstopp. **Die Flags jetzt nicht setzen:** Quelltext für Moderation und Löschung ist vorhanden, jedoch fehlen Sicherheitsabnahme, Betriebs-/Aufbewahrungsentscheidungen und gezielter Rollout. Maximal drei Chat- bzw. zwei Moderations-Function-Instanzen sind Betriebsbegrenzungen, keine finanziellen Kostenlimits. Auch Textnachrichten kosten Firestore-Lese-/Schreibvorgänge und Callable-Rechenzeit; jede Nutzeranfrage prüft eine transaktionale Quote. Keine Zusage eines kostenlosen Dauerbetriebs.

## Noch bis Livebetrieb

1. Implementierte Owner-Moderation abnehmen; Supportkontakt, Bearbeitungsverantwortung, Entsperr-/Beschwerde- und Missbrauchsprozess festlegen.
2. Implementierte Account-Löschung verifizieren, gemeinsame Verlaufslöschung und Report-Aufbewahrung bestätigen; Recovery bei externen Auth-Löschungen vorsehen.
3. Backend-/Berechtigungsabnahme: Fremdzugriff, Blockieren gegen paralleles Senden, Löschung gegen Schreiben, doppeltes Senden, Handle-Rennen, Cursor/Quoten/App Check. Nach bestehender Betreiberentscheidung nicht automatisch ausgeführt.
4. UI-Abnahme: Tastatur, große Schrift, Hell/Dunkel, langsame Verbindung, Abbruch, Kontowechsel und Navigation. Keine vollständige Premium- oder Fehlerfreiheitsabnahme aus Kompilieren ableiten.
5. Ungelesen/Lesemarkierungen, Push, automatisches Aktualisieren/Scrollen, Übersetzungen und Android-Parität ergänzen. Aktueller Chat ist iOS-Erstfassung ohne diese Funktionen.
6. Geprüfte Callables `directChat`, `directChatModeration` und aktualisierte `deleteCurrentUserAccount` gemeinsam gezielt deployen; nicht nur den Nachrichten-Callable. Keine pauschale Veröffentlichung anderer Functions/Rules. Danach kontrollierte Aktivierung, Kostenbeobachtung und abschaltbarer Rollout. Store-/Geräteupdate bleibt gesondert.

## Bisherige Prüfungen

Statische Hygiene einschließlich aller 41 Backendmodule bestanden; erneutes Syntaxparsing nach Cursor-/Datenminimierung ebenfalls bestanden. Keine Tests oder Cloudaufrufe durch diese Prüfungen.

Signierter iOS-Debugbuild für generic/platform=iOS erfolgreich: `/tmp/skyos-direct-chat-build-20261017.log`, `BUILD SUCCEEDED`. Keine Installation oder Laufzeitabnahme. Android wurde in diesem Chatpaket nicht geändert oder erneut kompiliert.

Ergänzung Moderation/Löschung: sieben Modul-Guards einschließlich neuem Chat-Guard, Syntaxparsing aller 43 Backendmodule und Strings-/Privacy-Prüfungen erfolgreich. Signierter iOS-Debugbuild `/tmp/skyos-chat-moderation-build-20261017.log` erfolgreich. Ein zunächst gefundener SwiftUI-Section-Initializerfehler wurde korrigiert. Keine Tests, Cloudmutation, Installation oder Veröffentlichung. Statische Guards prüfen gezielte Quelltextgrenzen, nicht tatsächliche Berechtigungssicherheit, Datenvollständigkeit oder Löschkonkurrenz.
