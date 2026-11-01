# 22kydwn · Modernisierungs- und Produktplan

> Historischer Plan vom 14.10.2026. Aktive Experience-Recherche und nächste Umsetzung: [Skydown Experience Masterplan, 01.11.2026](design/SKYDOWN_EXPERIENCE_MASTERPLAN_2026-11-01.md). Frühere Angaben zu Tests, Budgets, Nutzerchat, Shopify oder POD-Automatik sind kein aktueller Betriebs-/Freigabestatus. Maßgeblich sind die aktuellen Nutzerentscheidungen, `AGENTS.md` und die [Umsetzungsliste](modernization-execution-checklist.md).

Stand: 14. Oktober 2026. Arbeitsplan, keine Releasefreigabe. Dieser Plan ordnet die weitere Arbeit; ältere Änderungsprotokolle bleiben als Historie erhalten. Grundlage: `product-direction-creative-business.md` und `app-wide-benchmark-audit-2026-10-14.md` mit recherchierten Primärquellen.

## 1. Ziel und Leitplanken

22kydwn verbindet Videoproduktion, Recording/Mixing/Mastering, App-Entwicklung, KI-Kompetenz und Merch als zusammenhängendes kreatives Geschäft. Die App soll Arbeiten zeigen, Vertrauen schaffen, qualifizierte Anfragen ermöglichen und verlässlichen Einkauf unterstützen. Sie soll dem Betreiber Arbeit abnehmen, nicht zusätzliche unbetreute Kommunikationskanäle eröffnen.

Langfristig hoher Unternehmenswert ist eine Ambition, keine heutige Bewertung und kein UI-Abnahmekriterium. Skalierbarkeit bedeutet wiederverwendbare Produkte, nachvollziehbare Prozesse und weniger Abhängigkeit von manueller Betreiberarbeit. Keine erfundenen Kunden, Umsätze, Zertifizierungssiegel oder Erfolgsversprechen.

Verbindliche Grenzen:

- Bestehende Marke modernisieren; vorhandene Nutzerfunktionen nicht stillschweigend entfernen.
- Native SwiftUI-/Compose-Basis weiterverwenden. Neue Frameworks nur bei belegtem fachlichem Nutzen und geklärter Migration.
- Kein Live-Deployment, Store-Upload oder produktiver Datenumbau ohne gesonderte Freigabe.
- Aktuell keine Tests, Builds, Simulatorläufe oder automatischen Validatoren. Nur Quelltextarbeit und lesende Inspektion. Das erzeugt keinen verifizierten Releasekandidaten.
- Keine kostenpflichtigen Modell-, Zahlungs- oder Lieferantenaktionen im Rahmen gewöhnlicher lokaler Umsetzung.
- Keine Geheimnisse in App, Logs, Repository oder Anfrageformularen.

## 2. Was vorhanden ist – und was nicht

| Arbeitspaket | Status am Planbeginn |
| --- | --- |
| Native Apps und gemeinsames Designsystem | Vorhanden; Konsistenz nicht appweit abgenommen |
| Viele UI-/Accessibility-Verbesserungen | Im Quelltext umgesetzt; neuere Etappen ungetestet |
| Geschäftliche Home-Texte und Leistungsübersicht | iOS/Android DE/EN ergänzt; manuelle Header haben Vorrang |
| Firebase-Shopkatalog statt Shopify-Fallback | Beide Shop-ViewModels lokal umgestellt; Shopify nicht appweit entfernt |
| Eigene Admin-Katalogpflege | iOS vorhanden, Android nicht gleichwertig |
| Allgemeine Projektanfrage | Noch nicht implementiert; Support und Produktionsrechner sind kein Ersatz |
| KI-Serveradapter und Owner-Budget | Vorbereitet; aktiver Direkttextchat nicht vom Budget geschützt |
| Direkte PODpartner-Automatik | Fehlt; Backend-Fulfillment enthält Shopify-Abhängigkeiten |
| Aktueller Gesamtbuild / Gesamt-QM | Ausstehend; frühere Teilnachweise nicht als heutige Freigabe verwenden |

## 3. Ziel-Nutzerreisen und Navigation

Besucher: Home → Arbeit/Leistung → strukturiertes Briefing → bestätigter Eingang. Käufer: Kollektion → Piece/Variante → Warenkorb → bestätigte Zahlung → nachvollziehbarer Bestell-/Versandstatus. Betreiber: Eingang/Bestellung → gezielte Bearbeitung → nachvollziehbare Rückmeldung.

Home erklärt das Geschäft in wenigen Zeilen, zeigt ausgewählte echte Arbeiten und einen eindeutigen Einstieg in die Projektanfrage. Video erhält redaktionelle Priorität, ohne Studio/Entwicklung zu verstecken. Merch bleibt ein echter Shop, kein Ersatz für eine Dienstleistungsanfrage. Produktivität und Chat bleiben erreichbar, führen aber nicht die Geschäftserklärung.

Ein neuer Haupttab oder die Entfernung alter Tabs ist noch nicht beschlossen. Zuerst Routen und Aufgaben erfassen, dann eine konsistente Navigation für beide Plattformen festlegen. Keine Karte mit leerer Aktion; keine CTA „Buchen“, solange nur eine unverbindliche Anfrage möglich ist.

## 4. Arbeitsphasen und Abnahmekriterien

### Phase A · Sprache und gemeinsame UI-Verträge

Arbeiten:

1. Kurzes Marken-Vokabular: 22kydwn als Absender, eindeutige Namen für Video, Studio, Apps/KI und Shop. Keine neuen Submarken ohne Bedarf.
2. Home-/Leistungstexte auf Nutzen, Umfang und nächsten Schritt reduzieren; DE/EN gleichwertig formulieren, nicht mechanisch übersetzen.
3. CTA-System: „Arbeiten ansehen“, „Projekt anfragen“, „Auswahl prüfen“, „Zum Shop“ nur bei passenden Zielen. Speichern, Versenden und Bezahlen klar unterscheiden.
4. Gleiche Zustandsregeln für Laden, leer, offline, Fehler, Erfolg und deaktivierte Aktionen; keine irreführenden Erfolgsmeldungen.
5. Semantische Tokens für Typografie, Abstände und Farben; vorhandene Komponenten konsolidieren statt weitere lokale Varianten erzeugen.

Ergebnis: dokumentierte Begriffe, überarbeitete Kerntexte und wiederverwendbare Komponenten. Abnahme später: verständliche Hauptaufgabe, keine abgeschnittenen Pflichtinformationen, große Schrift und Screenreader. Keine Behauptung, ein neuer Claim allein schaffe Premiumqualität.

### Phase B · Allgemeine Projektanfrage als eigener Fachprozess

Reihenfolge: Eingabevertrag → serverseitige Verarbeitung → Benachrichtigung → Clients → Betreiber-Inbox. Nicht zuerst einen hübschen Senden-Button bauen.

Minimaler Vertrag:

- Leistung: Video, Recording, Mixing, Mastering, App-Entwicklung, KI-Projekt oder noch offen.
- Projektbeschreibung/Ziel, optional Format/Umfang und Wunschtermin als Wunsch, nicht Terminbuchung.
- Budgetrahmen optional mit Währung und „noch offen“; keine automatische verbindliche Preiszusage.
- Name, E-Mail und klare Information über Zweck/Empfänger der Anfrage. Notwendige Datenschutz-/Einwilligungstexte fachlich bestätigen.
- Keine vertraulichen Zugangsdaten, kein beliebiger Datei-Upload in Version 1. Portfolio-/Referenzlinks nur mit validiertem Format.
- Explizite Grenzen für Längen und Werte, serverseitige Validierung und Missbrauchsschutz; Clientvalidierung dient nur Bedienung.

Neuer fachlicher Typ neben `support` und `production_consultation`; alte Payloads unverändert unterstützen. Eindeutige Anfrage-ID und definierter Idempotenz-/Wiederaufnahmevertrag gegen doppelte Eingänge. Kein blindes Retry nach unklarem Timeout.

Zustände getrennt führen: Entwurf → sendet → serverseitig gespeichert; unabhängig davon Benachrichtigung ausstehend/erfolgreich/fehlgeschlagen. „Gespeichert“ bedeutet nicht „E-Mail angekommen“ und nicht „Auftrag angenommen“. Bei unklarer Verbindung keine sichere Nichtzustellung behaupten.

Admin-Inbox: neu, in Bearbeitung, Rückfrage, abgeschlossen; nur berechtigte Personen sehen Kontaktdaten. Änderungsverlauf, Filter und klare Zuständigkeit. Kein Kundendatenzugriff durch einen allgemeinen Chat.

Abnahme später: beide Clients, ungültige Eingaben, Doppel-Tap, Timeout, Wiederaufnahme, fehlende Mailkonfiguration und gescheiterte Pushzustellung. Speicherung bleibt auch bei fehlgeschlagener Benachrichtigung nachvollziehbar. Eine Kontaktaufnahme nach außen erfolgt in dieser Umsetzung nicht tatsächlich.

### Phase C · Portfolio und Leistungsseiten

Video: ausgewählte echte Arbeiten mit Rolle, Format und freigegebenen Medien. Studio: Recording/Mixing/Mastering unterscheidbar erklären und passenden Anfragebereich vorauswählen. Apps/KI: reale Projekte, Problem und Beitrag; Qualifikation nur mit bestätigten Angaben. Keine Zertifikatslogos erfinden.

Inhalte modular pflegen: Titel, Kurztext, Beschreibung, Bilder/Video, Reihenfolge und Sichtbarkeit. Entwurf/Vorschau/Veröffentlichung als eigene Zustände planen, nicht versehentlich alles nach Speichern öffentlich machen. Vorhandene Medienmodelle prüfen, bevor parallele Inhaltsbestände entstehen.

Abnahme später: leere Portfolios, fehlende Bilder, langsames Netz, lange Texte, Medienunterbrechungen. Keine unberechtigte Veröffentlichung von Kundenmaterial. Ohne freigegebene Referenzen sachlich Leistungen darstellen statt Beispiele zu erfinden.

### Phase D · Shop ohne Shopify fertigstellen

1. Verbleibende Shopify-Verbraucher in Clients, Settings, Backend, Warenkorb und Fulfillment erfassen. Nicht nur sichtbare Schaltflächen löschen.
2. Eigene Produkt-/Variantenidentität und Datenverträge festigen. Bestehende importierte Produkte nicht löschen; Migration mit Vorschau, Sicherung und Rückweg separat freigeben.
3. Adminpflege auf Android nachziehen: Kategorien, Pieces, Varianten, Sichtbarkeit, Bestand und private Kosten. Konflikterkennung und klare Validierung statt stiller Überschreibung.
4. Checkout: serverseitiger Preis-/Währungs-/Bestandsabgleich, wiederholbare Anfragen, zeitversetzte Zahlungen, Abbruch und Wiederaufnahme. Unterstützte Zahlarten erst nach tatsächlicher Anbieter-/Konto-/Länderprüfung anzeigen.
5. Direkte PODpartner-Schnittstelle anhand bestätigter Dokumentation und verfügbarer Kontoberechtigungen planen. Produktmapping, Versandkosten, Adresse, eindeutige Referenz, Statusabgleich und Doppelauslöseschutz. Keine vorhandene `podpartner`-Bezeichnung als Nachweis direkter Integration behandeln.
6. Bestellmails und Push mit separatem Zustellstatus, Deduplizierung und kontrollierter Wiederholung. Fehlschlag muss für den Betreiber sichtbar sein.
7. Finanzsicht: erwartete und tatsächliche Kosten trennen, Währungen getrennt führen; Rückgaben, Erstattungen, Zahlungsgebühren und Korrekturen berücksichtigen. Deckungsbeitrag nicht als garantierten Nettogewinn bezeichnen.

Abnahme später: eine vollständige Testmodus-Kette einschließlich verspäteter Zahlung, doppeltem Webhook, unklarer Lieferantenantwort und negativem Margenfall. Keine Livebestellung. Shopify erst dann vollständig ausbauen, wenn alle betreffenden Verbraucher ersetzt sind.

### Phase E · Datenintegrität und Kontosicherheit

Diese Arbeit ist ein Freigabeblocker für betroffene neue Funktionen, kein nachgelagerter Schönheitsfehler:

- Kontolöschung gegen aktive Bestellungen, Finanzbelege und notwendige Aufbewahrung abgrenzen; fachlichen Archivierungs-/Anonymisierungsvertrag bestätigen, bevor Löschcode geändert wird.
- Finanzbelege serverseitig schützen; Änderungen als nachvollziehbare Korrekturen modellieren. Bestehende Owner-Verbraucher vorher prüfen.
- Rollen, Firebase Rules, App Check und Adminzugriff getrennt prüfen. Lokaler Provider-Code ist kein Beweis aktivierter Produktionserzwingung.
- Personenbezogene Daten aus Logs entfernen; Zugriffe, Export, Löschung und Backups konsistent behandeln.

Abnahme später: negative Zugriffsfälle, kompromittierte/fehlende Rollen, Datenwiederherstellung und Lösch-/Archivierungsfälle. Rechts-/Steuerfragen nicht durch ungeprüfte technische Standardwerte beantworten.

### Phase F · KI auf einen sinnvollen, kontrollierten Einsatz begrenzen

Aktuellen Chat nicht weiter zum Hauptprodukt ausbauen. Bestehende Funktion nicht ohne Auftrag entfernen. Erst aktiven Textpfad bewusst an den kontrollierten Serverpfad anbinden und Ausgabe-/Budget-/Parallelitätsverträge schließen; kein stiller Rückfall auf den direkten Providerweg.

15 EUR bleibt das gewünschte Owner-KI-Monatsbudget, kein öffentliches Gesamtbudget und kein Firebase-Gesamtkostendeckel. Tatsächliche Modellkosten, Reservierungsannahmen, Zeitzone/Monatswechsel und Kosten weiterer Dienste sichtbar unterscheiden. Verhalten bei ausgeschöpftem Budget explizit festlegen.

Projektassistent erst nach funktionierendem Formular evaluieren: Briefing strukturieren, Rückfragen vorschlagen, keine autonomen Preise oder Termin-/Auftragszusagen. Ein Kunden-Messenger ist ein anderes Produkt mit eigenem Betreuungsaufwand und bleibt unbeschlossen.

Abnahme später: Budgetgrenze/Parallelfälle, Auth, Timeout, Abbruch und tatsächlicher Providervertrag. On-device-KI nur als begrenzter Pilot, nicht als universeller Gratisersatz.

### Phase G · Technische Konsolidierung und restliche App

Schrittweise Module für Anfrage, Commerce, KI, Auth und Benachrichtigungen aus großen Dateien lösen. Fachmodelle und Verträge von UI/Transport trennen. Pro Schritt begrenztes Verhalten statt kompletter ungetesteter Neuschreibung. Dependencywechsel mit Support-/Kompatibilitätsmatrix begründen; „2027“ ist kein Versionsname.

Musik/Video: Preview, Embed und eigene Wiedergabe unterscheiden; Lifecycle, Audiounterbrechung, Fehler und Wiederaufnahme vereinheitlichen. Profil/Galerie: Lade-/Upload-/Löschzustände, Bildspeicher und Fokus. Aufgaben/Notizen/Reminder: Offline-/Sync-Konflikte, Zeit-/Zeitzonenfälle und Rückmeldungen. Settings: Kundenfunktionen, Konto und Owner-Werkzeuge klar trennen; globale Navigation konsistent halten.

Abnahme später: Modul- und Integrationsprüfungen sowie Performance-Messungen. Kein Fortschritt nur anhand reduzierter Zeilenzahlen behaupten.

### Phase H · Gesamt-QM und kontrollierte Veröffentlichung

Erst starten, wenn der Betreiber Tests/Builds wieder erlaubt. Keine implizite Freigabe durch „weiter“ unterstellen, solange die ausdrückliche Einschränkung gilt.

Matrix: iOS/Android, kleine/große Geräte, hell/dunkel, normale/große Schrift, DE/EN, VoiceOver/TalkBack, reduzierte Bewegung, Tastatur, langsames Netz/offline und Authwechsel. Weitere angebotene Sprachen mit explizitem Fallback-/Qualitätsstatus behandeln.

Technische Nachweise: reproduzierbare Builds, Domain-/Rules-/Integrationstests, Checkout im Testmodus, Benachrichtigung und Fulfillmentfehler. Messungen zu Start, Scrollen, Bildern, Playerstart, KI-Erstantwort und kritischen Fehlern auf definierten Geräten erfassen. Bestehende Analytics-/Crash-Konfiguration nicht mit vorhandenen Messwerten verwechseln.

Release separat entscheiden: offene Blocker, Sicherung/Migration, Storeangaben, Betreiberkonfiguration und Rückweg. Backend-/Rules-Änderungen müssen mit der bereits installierten App kompatibel sein; alte Clients verschwinden nicht mit einem neuen Storeupload. Kein blindes Rollback nach Datenmigration oder bereits ausgelöster Produktion.

## 5. Umsetzungstakt und Fortschrittsbericht

Nächste lokale Etappen:

1. Kerntexte/CTA-Vokabular konsolidieren und den Projektanfragevertrag spezifizieren.
2. Anfrage-Domain und serverseitige Verarbeitung einschließlich Eingangs-/Benachrichtigungszuständen ergänzen.
3. iOS-/Android-Formular an denselben Vertrag anbinden; zunächst keine neue öffentliche Funktion freischalten.
4. Owner-Inbox und Fehlerwiederaufnahme nachziehen.
5. Portfolio-/Leistungsziele verbinden; danach Commerce-/KI-/Integritätsblöcke gemäß Abhängigkeit schließen.

Integritäts-/Kostenrisiken dürfen nicht hinter der sichtbaren Produktarbeit verschwinden: Sie bleiben ausdrücklich Freigabeblocker. Wenn für sichere Fortsetzung aktuelle Tests nötig sind, am isolierten Entwurf/Vertrag weiterarbeiten oder gezielt neue Freigabe erfragen, nicht ungetestete Aktivierung vornehmen.

Nach jeder Etappe berichten: was geändert ist, welche Plattformen betroffen sind, was nur vorbereitet ist, welche Nachweise fehlen und welches nächste Paket folgt. Statusbegriffe: geplant → im Quelltext → geprüft → freigegeben → veröffentlicht. Aktuell sind viele Änderungen lediglich „im Quelltext“. Keine pauschale Prozentanzeige und keine Terminzusage ohne belastbare Schätzung.

## 6. Entscheidungen und fehlende Eingaben

Ohne Rückfrage vorbereitbar: native Basis, DE/EN, bestehende Marke, formularbasierter Einstieg ohne KI, keine verbindliche Preis-/Terminberechnung, vorhandene Funktionen erhalten.

Vor externer Freigabe erforderlich:

- Betreiber bestätigt Empfänger, Antwortprozess und Darstellung echter Leistungen/Referenzen.
- Zertifikatsbezeichnung/Herausgeber und Nutzungsrechte an Referenzen/Assets bestätigen.
- Produktkosten, Versand-/Rückgabepolitik, Zahlungsanbieter-/Lieferantenkonfiguration und Datenaufbewahrung fachlich klären.
- Entscheiden, ob und in welcher Form Kunden später überhaupt einen KI-Chat/Messenger benötigen.
- Tests/Builds, Staging-/Providerprüfungen, Datenmigration und Produktion jeweils im nötigen Umfang freigeben.

Für den nächsten lokalen Schritt sind diese Angaben noch kein Blocker. Sie werden nicht durch erfundene Platzhalter oder heimliche Livekonfiguration ersetzt.
