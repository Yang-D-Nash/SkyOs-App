# Appweiter Benchmark-Audit · 14. Oktober 2026

## Ergebnis und Aussagegrenze

Schreibweg-Fortschreibung: Reguläre Firestore-Clientschreibwege, eigene Storage-Uploads, Uploadslot-Vergabe und Registrierungs-Bootstrap berücksichtigen nun die Lifecyclebarriere; Root-User-Clientlöschung ist gesperrt. Die zentralen KI-Serverentrypoints prüfen den Status vorab. Ungetestet/nicht veröffentlicht; laufende Vorgänge, direkte KI und weitere privilegierte Writer bleiben ausdrücklich offen. Details im Kontolösch-Sicherheitsbericht.

Aktuellste Fortschreibung: Die Bestellerstellung und der Lösch-Claim schreiben nun eine gemeinsame serverinterne Transaktionsbarriere. Damit ist die zuvor offene Konkurrenz für die zentralen Merch-Bestellwege im Quelltext bearbeitet. Fehler-/Wiederaufnahmezustände und explizite Client-Löschbestätigung sind ergänzt. Kein Test-/Emulatornachweis und kein Deployment. Details und weiterhin offene Grenzen: `account-deletion-commerce-safety.md`.

Weitere Fortschreibung: A3 ist im Quelltext vorläufig entschärft. Die Kontobereinigung löscht keine Bestellungen mehr und blockiert vor ihrer ersten Löschung, sobald eine Bestellung nach UID/aktueller E-Mail gefunden wird. Noch ungeprüft und nicht veröffentlicht. Ein endgültiger Lösch-/Archivierungsprozess sowie die atomare Abstimmung mit neuem Checkout fehlen weiterhin; der Befund ist nicht vollständig geschlossen.

Fortschreibung nach dem Audit: Der Owner-Client-Schreibzugriff auf `orderFinancials` aus A4 ist inzwischen in den lokalen Rules gesperrt; Owner-Lesen bleibt möglich. Kein Deployment und keine Prüfung ausgeführt. A4 ist damit im Quelltext bearbeitet, nicht produktiv geschlossen. Admin-SDK-/IAM-Zugriffe sowie nachvollziehbare Korrektur-/Aufbewahrungsprozesse bleiben separate Aufgaben. Die übrigen Befunde unten beschreiben den Audit-Ausgangspunkt und werden dadurch nicht automatisch erledigt.

Die App besitzt eine tragfähige native Grundlage und erkennbare Markenarbeit. Ein durchgängig weltmarkenreifes Erlebnis oder ein sicher freigabefähiger neuer Gesamtstand ist derzeit nicht nachgewiesen. Hauptlücken: integrierte Kosten-/Commerce-Kontrolle, konsistente plattformübergreifende Abläufe, wartbare Modulgrenzen und aktuelle Qualitätsnachweise. Ein pauschaler Framework-Neubau löst diese Lücken nicht.

Dies ist eine recherchierte, appweite Bestandsaufnahme mit risikoorientierter Quelltext-Stichprobe, kein vollständiger Zeile-für-Zeile-Audit, Penetrationstest oder visueller Gerätetest. Kein Zugriff auf produktive Einstellungen, Store-Artefakte, Nutzungskennzahlen, Zahlungsanbieter oder Lieferantenkonten. Kein Test, Build, Deployment oder Modellaufruf. Der lokale Arbeitsstand ist nicht mit der bereits veröffentlichten App gleichzusetzen.

Frühere Auditnoten wie 7,2/10 aus `skyos-product-design-audit.md` werden nicht als aktueller Messwert übernommen. Frühere erfolgreiche Teiltests belegen nicht die nachfolgenden ungetesteten Änderungen. „2027“ ist ein Zielhorizont und keine heute belegbare Zertifizierung oder feststehende Norm.

## Recherchierter Maßstab

1. Apple: Materialien dienen der Hierarchie von Inhalt und Bedienung; Liquid Glass ist kein Auftrag, jede Inhaltsfläche transparent zu machen. Systemdarstellung und Bedienhilfen berücksichtigen. [Materials](https://developer.apple.com/design/human-interface-guidelines/materials), [Meet Liquid Glass](https://developer.apple.com/videos/play/wwdc2025/219/).
2. Google: Material 3 Expressive ist eine erforschte Designsprache, nicht bloß mehr Animation. Adaptive Darstellung und zugängliche Semantik gehören zum Qualitätsmaßstab. [Designforschung](https://design.google/library/expressive-material-design-google-research), [Compose Accessibility](https://developer.android.com/develop/ui/compose/accessibility), [Adaptive Quality](https://developer.android.com/docs/quality-guidelines/adaptive-app-quality).
3. Spotify: Die veröffentlichte Designargumentation betont Relevanz, menschliche Verständlichkeit und Einheitlichkeit. Das ist eine ältere Primärquelle für Prinzipien, kein Beleg der heutigen gesamten Spotify-Oberfläche. [Spotify Design](https://medium.com/spotify-design/introducing-spotifys-new-design-principles-c99c58ed7558).
4. Betrieb: Stabilität, Reaktionsverhalten und Medienverhalten müssen gemessen werden. [Android Core Quality](https://developer.android.com/docs/quality-guidelines/core-app-quality), [Android Vitals](https://developer.android.com/topic/performance/vitals/).
5. Sicherheit: Firebase fordert mehrschichtige Absicherung; App Check ersetzt weder Benutzerberechtigungen noch Kostenpolitik. MASVS bietet einen mobilen Prüfrahmen. [Firebase Security](https://firebase.google.com/support/guides/security-checklist), [AI Logic Security](https://firebase.google.com/docs/ai-logic/security-checklist), [OWASP MASVS](https://mas.owasp.org/MASVS/).
6. Commerce: Versand muss serverseitig auf bestätigte Zahlung reagieren und wiederholte/gleichzeitige Auslösung vertragen; eine Rückkehrseite allein reicht nicht. [Stripe Fulfillment](https://docs.stripe.com/checkout/fulfillment?payment-ui=stripe-hosted).

Diese Quellen begründen Kriterien, keine Gleichwertigkeit mit den genannten Marken. TikTok-/YouTube-ähnliche Feeds, umfangreiche Personalisierung und KI-Agenten sind hier mögliche Produktmuster, keine bereits bewiesenen Verbesserungen für diese Zielgruppe. Kein behaupteter aktueller Hands-on-Vergleich mit deren Apps.

## Bereichsbild

| Bereich | Lokaler Befund | Lücke zum Ziel / erforderlicher Nachweis |
| --- | --- | --- |
| Marke und Navigation | Gemeinsame Tokens, eigene Schrift-/Farbwelt, native Clients; mehrere Produkt-/Partnernamen und viele Funktionsräume | Eine verständliche Hauptaufgabe und klare Begriffe; Navigation mit neuen Nutzern prüfen statt bloß umbenennen |
| Home | Medienpriorisierung, ruhigere Bereichskacheln, große Schrift berücksichtigt | Nutzwert der Reihenfolge nicht durch Nutzerstudie belegt; aktueller visueller Gerätevergleich fehlt |
| Musik | Künstlersuche, Artwork, separate Artist-/Spotify-Aktionen und ehrlicherer Preview-Playerstatus | Preview-/Embed-/Link-Erlebnis ist kein vollwertiger Spotify-Dienst; Wiederaufnahme, Unterbrechungen und Hintergrundaudio gezielt prüfen |
| Video | Vorhandene Player/Embeds, bessere Inhaltspriorität, zugänglichere Listen | Feed-Verhalten, feste Höhen, Fehler-/Offlinezustände und Lifecycle nicht durchgängig abgenommen; nicht ungefragt TikTok kopieren |
| KI und Agent | Streaming, Stop-UI, Text-/Visualpfade und vorbereitete Serveradapter | Aktiver Direkttextpfad läuft an der vorbereiteten Serverbudgetkontrolle vorbei; Qualität, Sicherheit und Abbruchwirkung nicht Ende-zu-Ende belegt |
| Aufgaben, Notizen, Erinnerungen | Firestore-Repositories und bestehende Produktivitätsfunktionen vorhanden | Zustell-/Zeitzonenverhalten, Konflikte, Offline-Status und Wiederherstellung in dieser Runde nicht funktional geprüft |
| Profil/Galerie | Adaptivere Medienkacheln, Viewer und stärker gebündelte sekundäre Bereiche | Uploadabbruch, Löschung, Bildlast, Screenreader-Fokus und leere/private Profile praktisch prüfen |
| Shop/Warenkorb | Eigener Firebase-Katalog, Varianten, serverseitiger Checkout und Bestandslogik vorhanden; Shopify-Fallback aus beiden Shop-ViewModels entfernt | Direkte PODpartner-Automatik fehlt; andere Legacy-Verbraucher bestehen, Gebühren-/Refund-/Recovery-Kette nicht vollständig nachgewiesen |
| Admin | iOS-Katalogeditor mit Kosten-/Bestandsdaten, Suche und Löschbestätigung | Android hat keine gleichwertige Katalogpflege; Änderungen nicht allgemein versioniert; keine bestätigte Vorschau-/Freigabekette |
| Konto, Datenschutz, Support | Auth, App-Check-Provider, Lösch-Callable und Supportoberflächen vorhanden | Produktive Enforcement-Einstellungen unbekannt; Aufbewahrung/Anonymisierung von Bestellungen und Belegen separat entscheiden |
| Sprache/Accessibility | DE/EN-Ressourcen und viele lokale Anpassungen | Harte UI-Texte und weitere Sprachstände bestehen; historische Audit-Zählungen nicht aktuell; keine vollständige aktuelle Sprach-/Kontrast-/Screenreader-Matrix |
| Betrieb/Release | CI-Konfiguration, Crashlytics-Plugin, frühere gezielte Tests | Kein aktueller grüner Gesamtstand, keine hier ausgelesenen Crash-/ANR-/Latenzwerte, keine belegte Rollback-/Restore-Übung |

## Priorisierte Risiken mit Fundstellen

### A · Vor Freigabe der betroffenen neuen Funktionen schließen

**A1 · KI-Budget nicht im aktiven Textpfad.** `AIChatViewModel.swift:316` verwendet standardmäßig `FirebaseFunctionsAIChatService`; dessen Textmodell wird in `Services/AI/AIChatServicing.swift` direkt über Firebase AI Logic erstellt. Android `data/AppContainer.kt:35–40` liefert `AiChatClient`. Der Name des iOS-Dienstes darf nicht mit einem serverkontrollierten Textpfad verwechselt werden. Das vorbereitete 15-EUR-Budget in `functions/index.js` schützt diesen Direktpfad nicht. Keine Behauptung eines harten Gesamtkostenlimits. Abnahme: explizites Routing, modellbezogene Kostenschätzung/Reservierung, Fehler-/Abbruch-/Parallelfälle und Betreiber-Konfiguration gemeinsam prüfen.

**A2 · Bezahlte Bestellung ist noch keine direkte PODpartner-Auslieferung.** `functions/index.js:13267` (`shouldSubmitToShopify`) und die Submission-/Zahlungszustände verwenden für `fulfillmentProvider == podpartner` weiterhin Shopify. Der reine Katalogwechsel beseitigt diese Abhängigkeit nicht. Abnahme: direkte Lieferantenschnittstelle, eindeutige externe Referenz, Zustandsabgleich nach Timeout, Wiederholbarkeit ohne doppelte Produktion und bestätigte Benachrichtigung. Bis dahin keine automatische Versandbereitschaft versprechen.

**A3 · Kontolöschung und Bestellaufbewahrung kollidieren potenziell.** `functions/index.js:3137` sucht Bestellungen nach UID beziehungsweise Legacy-E-Mail und löscht Dokumentreferenzen; `purgeCurrentUserAccountData` ruft dies auf, `deleteCurrentUserAccount` startet die Bereinigung. Der serverseitige Admin-SDK-Pfad wird nicht durch das Client-Löschverbot der Rules verhindert. Risiko: operative Bestellhistorie kann fehlen, während andere Belege/Providerzustände fortbestehen. Keine Aussage zur produktiv bereitgestellten Version oder Rechtskonformität. Datenschutz, laufende Bestellungen, notwendige Aufbewahrung und Anonymisierung fachlich entscheiden; danach Lösch-/Archivierungsvertrag gezielt ändern und prüfen.

**A4 · Finanzledger nicht serverexklusiv.** `firestore.rules:1282` erlaubt Owner-Lesen, Erstellen, Ändern und Löschen von `orderFinancials`; bei `orders` sind Client-Zahlungsfelder dagegen geschützt. Das ist keine öffentliche Kunden-Schreibberechtigung, aber eine Integritätslücke gegenüber dem Ziel eines verlässlichen servererzeugten Belegs. Abnahme: Eigentümerrechte bewusst begrenzen, Korrekturen nachvollziehbar modellieren, keine rückwirkende Manipulation/versehentliche Löschung; bestehende Admin-Verbraucher vorher prüfen.

**A5 · Neuer Stand nicht verifiziert.** Viele Quelltextänderungen nach dem ausdrücklichen Teststopp. Keine prozentuale Fertigstellung und keine Freigabe aus früheren Teilergebnissen ableiten. Abnahme erst bei erneuter Erlaubnis: reproduzierbare Builds, kritische Flows, Geräte-/Sprachmatrix und Testmodus-Zahlung einschließlich Fulfillmentfehlern.

### B · Qualitäts- und Wartbarkeitsabstand

**B1 · Zu große Verantwortungsbereiche.** Aktuelle Quelltextgrößen: iOS Settings 8.167 Zeilen, Android Settings 7.815, Android Shop 2.606, Functions-Einstieg 20.518. Größe allein beweist keinen Defekt, erhöht aber Änderungs-/Reviewaufwand. AI, Commerce, Auth und Benachrichtigungen entlang stabiler Verträge auslagern; kein ungetesteter Big-Bang-Umbau.

**B2 · Plattformparität unvollständig.** iOS hat den eigenen Admin-Katalogeditor; Android derzeit Storesteuerung/Settings. Sichtbare Ähnlichkeit ist nicht Funktionsparität. Gleiche fachliche Verträge für Katalog, Varianten, Preise, Zustände und Fehler festlegen; native Oberflächen dürfen unterschiedlich aussehen.

**B3 · Produktfokus nicht validiert.** Musik, Video, KI, Produktivität und Shop können zusammenpassen, müssen aber eine erkennbare Nutzerreise bilden. Die ältere interne Positionierung als umfassendes System ist eine Hypothese. Erst Kernaufgaben und Zielgruppe festlegen, dann Home- und Navigationshierarchie daran messen.

**B4 · Messung statt optischer Vermutung.** Keine aktuellen verlässlichen Werte zu Kaltstart, Scrollruckeln, Bildspeicher, Playerstart, KI-Erstantwort oder Bestellabbrüchen in dieser Runde. Vorhandene Telemetrie-Konfiguration ist kein Messbericht. Als eigene Produktziele später p50/p95-Latenzen, Crash-/ANR-Raten und Fehlerraten mit Geräte-/Netzkontext definieren; keine erfundenen aktuellen Kennzahlen.

## Innovationen: sinnvoll filtern

- **Jetzt sinnvoll:** natives adaptives Layout, konsistente semantische Tokens, reduzierte Bewegung, klare Lade-/Fehlerzustände, serverkontrollierte Kosten und wiederholbare Bestellprozesse. Das sind wirksamere Fortschritte als zusätzliche Effekte.
- **Gezielt evaluieren:** Material 3 Expressive und native Apple-Materialien für Navigation/Controls; Identität und Lesbarkeit erhalten. Kein flächendeckender Glas-/Animationsumbau.
- **Bedingt sinnvoll:** Für echtes eigenes Audioplayback Media3/MediaSession-Lifecycle bewerten. Das löst keine Spotify-/YouTube-Lizenzen oder Embed-Beschränkungen. [Android Media3](https://developer.android.com/media/media3/session/background-playback).
- **Späterer Pilot:** On-device-KI für eng begrenzte Aufgaben kann untersucht werden; Geräte-/Regions-/Modellverfügbarkeit und Ergebnisqualität begrenzen den Einsatz. Kein universeller Gratisersatz des Chats. [Apple Foundation Models](https://developer.apple.com/documentation/FoundationModels/generating-content-and-performing-tasks-with-foundation-models).
- **Vorerst kein belegter Nutzen:** Gesamtmigration auf ein neues UI-Framework, eigener TikTok-Feed, mehr autonome Agenten, neue Infrastruktur nur als Trendsignal. Erst Nutzerbedarf, Betriebskosten und Sicherheitsmodell begründen.

## Empfohlene nächste Reihenfolge

1. Kosten-, Zahlungs-, Fulfillment- und Datenaufbewahrungsverträge schließen; keine verdeckten Legacy-Wege.
2. Eine kurze Kernreise je Bereich definieren und iOS-/Android-Parität dokumentieren.
3. Wiederkehrende Komponenten und große technische Verantwortungsblöcke schrittweise konsolidieren.
4. Visuelle Gesamtabnahme auf echten Ansichten: normale/große Schrift, hell/dunkel, kleine/große Geräte, Tastatur und Screenreader.
5. Wenn Tests wieder erlaubt sind: frische Builds und kritische Integrationsnachweise, danach erst Releaseentscheidung und überwachte Einführung.

Fazit: vorhandene Substanz ausbauen, nicht als „fertig auf Weltbrandniveau“ verkaufen. Die wichtigste Modernisierung ist jetzt die Verbindung von Gestaltung, korrekten Abläufen und belegbarer Qualität.
