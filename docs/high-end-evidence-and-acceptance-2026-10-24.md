# High-End-Gesamtqualität: Recherche und Abnahmevertrag

Stand: 24.10.2026. Rechercheauftrag, kein Implementierungs-/Sicherheitsnachweis. Keine Installation, Testsuite, Cloudänderung oder Veröffentlichung. Ergänzt den bestehenden Gesamtplan, ersetzt ihn nicht. „Alle Fälle“ bedeutet einen systematischen Szenarienkatalog, nicht die unmögliche Zusicherung, jede denkbare Störung auszuschließen. Keine Vorhersage eines „2027-Standards“.

## 1. Ergebnis

Eigenständige Inszenierung und native Verlässlichkeit sind keine Gegensätze. Für 22kydwn folgt daraus: Skydown-Welt, echte Arbeiten, klare Credits und dramaturgische Verbindungen auf einer stabilen Plattformbasis. Keine wissenschaftliche Begründung für eine bestimmte Wolkenfarbe, Sloganwirkung oder ein bestimmtes Layout aus allgemeinen Plattformrichtlinien ableiten.

Die folgende Matrix ist unsere anwendungsspezifische Ableitung, keine wörtliche Vorgabe von Apple/Google. Alle Zeilen benötigen noch ihren konkreten Implementierungs- und Abnahmenachweis.

## 2. Anforderungen je Bereich

| Bereich | Verbindliche Produktanforderung | Nachweis / Quelle |
| --- | --- | --- |
| Markenwelt/Home | Ein verständlicher Einstieg, echte Werke, klare Aktionsziele; Himmel/Street/Cinema als zusammenhängende Ebenen, keine zusätzliche rätselhafte Navigation | reale native Screens und Nutzerverständnis; Motion [S1], Qualität [S2] |
| Typografie | Markenschrift für Ausdruck, skalierende lesbare Texte für Bedienung; lange Namen/Preise dürfen nicht verschwinden | große Schrift, mehrere Sprachen; Dynamic Type [S3] |
| Bedienelemente | Auswahl erkennbar, Symbole benannt, Android wirksame Touch-Ziele mindestens 48 dp; keine überlappenden Touch-Flächen | TalkBack/Touch und Layout; [S4] |
| Räumlichkeit/Motion | Tiefe zeigt Hierarchie; kurze abbrechbare Reaktionen, reduzierte Bewegung; kein Pflicht-Kameraflug und keine Gyroskop-Abhängigkeit | Reduce Motion und wiederholte Aktionen; [S1]. visionOS-Tiefe [S5] nur Inspiration, keine iPhone-Implementierungsvorschrift |
| Musik/Film | nur beabsichtigte Wiedergabe, korrekte Zuordnung, Original-Seitenverhältnis, Audiofokus und Unterbrechungen, keine überlagerten Tonquellen | Song → Clip → zurück, Kopfhörer/Anruf/Appwechsel; [S6], [S7] |
| Künstler/Mitwirkende | Artist, Mitwirkung, gefilmter Auftritt und Kontorechte getrennt; bestätigte Namen und Quellen, keine aus Fotos erratene Identität | Credit-/Rechteprüfung; Privacy [S8], Mobile Security [S9] |
| Studio/Projekte | Angebot → verständlicher Umfang → Anfrage → bestätigter Versand bzw. wiederherstellbarer Entwurf; kein falscher Erfolgsstatus | fehlende Felder, Netzabbruch, Wiederaufnahme; State-Verträge [S10] |
| Shop Käufer | Produktbild folgt Farbe; Größe/Menge/Verfügbarkeit eindeutig; Gesamtkosten vor Kauf, keine dekorativen Gesten als einzige Auswahl | jede Variantenkombination und nicht verkäufliche Zustände; [S2], [S4] |
| Shop Owner | öffentliches Produkt und private Kosten getrennt; geldbezogene Regeln serverseitig, Versionskonflikte sichtbar; unbekannte Kosten nicht als null | Rollen-/Konflikt-/Publikationsabnahme; [S9], [S11] |
| Checkout/Bestellung | bestätigte Zahlung, idempotente Verarbeitung, verlorene Antworten und asynchrone Zahlungen berücksichtigt; Bestellung/Benachrichtigung/Beleg getrennte Zustände | doppelte/verspätete/ungeordnete Providerereignisse; [S12]. Manuelle POD-Bestellung bleibt bestehender Produktvertrag |
| Nutzerchat | nachvollziehbarer Versand-/Fehlerstatus, Blockieren/Melden, Bearbeitung von Meldungen, veröffentlichter Kontakt; private Threads kein allgemeines Owner-Lesewerkzeug | Missbrauchs-/Rechteprüfung; Apple UGC [S13], [S9] |
| KI/Agent | Streaming/Abbruch/Retry mit Operationsidentität; Quoten, authentifizierter Zugang und Kostenkontrolle; Modellantwort nicht ungeprüft als Fakt/Handlungsautorität | Budget-/Session-/Providerfehler; [S14]. AI-Logic-Checkliste ist Referenz, keine Behauptung, unser Genkit-Backend verwende dieses SDK |
| Profil/Uploads/Teilen | eigene Freigaben, passende Zugriffszwecke, Größen-/Typ-/Pfadgrenzen; keine privaten Entwürfe/Metadaten in öffentlichen Share-Payloads | abgelehnte Berechtigungen, Abbruch, Retry, Kontowechsel; [S8], [S15] |
| Settings/Auth | reale Systemzustände statt Behauptungen; Änderungen speichern/konfliktieren sichtbar; Datenwechsel strikt accountgebunden | Tokenablauf, Logout/Login derselben UID, Rechteentzug; [S9], [S10] |
| Layout/Navigation | vertikaler Grundfluss, gezielte horizontale Künstler-/Medienleisten, Wiederkehr zur Auswahl; Fenstergröße nicht aus Orientierung allein ableiten | schmale/kurze Fenster, Tastatur, große Schrift; [S2], bestehende Scroll-Recherche |
| Betrieb/Skalierung | Listenerlebensdauer, Cursor statt Offset, begrenzte Medien, Fehlersignale, Kostenbeobachtung und Wiederherstellung | Lastprofil und reale Messung; [S11], [S16], [S17], [S18] |

## 3. Szenarienmatrix statt nur Happy Path

Jeder Bereich bekommt zutreffende Fälle aus diesen Achsen; nicht pauschal alle Kombinationen ausführen und keine unerreichbaren Rollen erfinden:

- Rolle: Gast, angemeldet, explizit zugeordneter Artist, Creator, Owner; nicht zugeordnet, gesperrt oder gerade entzogene Rechte.
- Daten: leer, ein Eintrag, große Liste, fehlendes Bild, ungültiger Link, entfernte Variante, geänderte Kosten, unbekannte Währung, veraltete Cache-Daten.
- Netz: offline vor Start, Abbruch nach Absenden, langsame Antwort, Retry, doppelte Antwort, alte Antwort nach neuem Request.
- Lebenszyklus: Hintergrund/Vordergrund, Provider-App öffnen/zurück, Unterbrechung, Navigation während Laden, Prozessende, erlaubte Rotation/Fensterwechsel.
- Eingabe: Doppeltipp, abgebrochene Wischgeste, langes Paste, Unicode, Tastatur über Formular, Screenreader und alternative Eingabe.
- Darstellung: Hell/Dunkel, hohe Schriftgröße, mehrzeilige Übersetzungen, Reduce Motion/Transparency, kleine Höhe und schwächeres unterstütztes Gerät.
- Ergebnis: eindeutig bestätigt, fehlgeschlagen mit nächstem Schritt, noch unklar, Konflikt oder bewusst abgebrochen. Unklar darf nicht als bezahlt/versendet/gespeichert angezeigt werden.

Datenschutzbewusste Telemetrie darf technische Abläufe erklären, aber keine privaten Nachrichten, Prompts, Adressen, Tokens oder Zahlungsdaten ungefiltert protokollieren. Konkreter Loggingvertrag noch zu auditieren.

## 4. Performance: Messplan, keine vorgetäuschten Messwerte

Bei 60 Hz stehen rechnerisch rund 16,7 ms pro Frame zur Verfügung, bei 120 Hz rund 8,3 ms. Das sind Zeitbudgets, keine Garantie, dass jeder Screen jede Bildrate erreicht. Android bezeichnet Frames über 700 ms als eingefroren [S16]; das ist eine schwere Störungsschwelle, kein akzeptabler Zielwert.

Zu messen: Start, Screenwechsel, Künstler-/Katalogscrollen, Tastatureingabe, Playerwechsel; Framezeiten und Hitches, Main-Thread-Arbeit, Speicherzuwachs über wiederholte Zyklen, Energie und Netzwerkmenge. Apple empfiehlt einen Vorher-/Nachher-Messzyklus und echte Geräte für aussagekräftigere Profile [S17]. Derzeit keine neue Installation oder Gerätemessung autorisiert: diese Gates bleiben offen. Compilerfolg und entfernte Schatten beweisen keine Ruckelfreiheit.

Eigene vorläufige Assetbudgets aus der Yotta-Auswahl bleiben Entwurfsgrenzen, keine Plattformvorgaben. Komprimierte Datei ist nicht gleich geringer Decodespeicher. Medienauflösung, Cachegrenzen und mehrere gleichzeitig dekodierte Bilder beachten. Keine pauschale Behauptung ökologischer Nachhaltigkeit aus kleinen JPEGs.

## 5. Kosten: aktueller, wichtiger Unterschied

Die aktuelle Firebase-Dokumentation unterscheidet Alerts-only budgets von Spend-cap budgets [S18]. Warnungen allein stoppen keine Dienste. Dienstbezogene Caps werden für Firebase AI Logic, App Hosting, Cloud Functions und Extensions beschrieben; daraus folgt kein Gesamtcap für Firestore, Storage und alle externen Provider. Verfügbarkeit, Scope, Verzögerungen/Abrechnung und Verhalten bei Erreichen eines Caps im eigenen Projekt separat prüfen. Keine Cloudkonfiguration geändert. Das vorhandene 15-EUR-Owner-KI-Budget nicht als globale Rechnungsobergrenze bezeichnen. Ein Service-Stopp kann zudem Produktfunktionen unterbrechen.

## 6. Konkreter Quellabgleich dieser Recherche

- Letzter vorhandener Source-Commit: b3e8199; allgemeine Pläne/Guards sind keine Abnahme.
- In `ArtistMusicVideoCatalog.kt` und zwei HomeScreen-ExoPlayer-Erzeugungen ist am jeweiligen Builder keine explizite Audiofokus-/Becoming-Noisy-Konfiguration sichtbar. Das ist ein gezielter nächster Prüfpunkt aus [S7], noch kein Beweis jedes Laufzeitfehlers. Keine Änderung im Rechercheauftrag.
- Android-Shell enthält weiterhin kein entsprechendes DirectChat-Ziel; allgemeine Chatdesign-Recherche ersetzt diese Funktionslücke nicht.
- Bestehende animierte Blur-Stellen im iOS-Designsystem benötigen Profiling/Reduce-Motion-Prüfung; nicht ungeprüft überall Effekte entfernen.
- Private Owner-Kalkulationsparität, komplette Rollen-/Unterseitenaufnahme sowie Geräte-/Funktionsabnahme bleiben aus dem Gesamtplan offen.

## 7. Nächste Umsetzung in sinnvoller Reihenfolge

1. Medienfluss inklusive Audiofokus, Unterbrechung und Lebenszyklus schließen; keine neue Playerbibliothek allein wegen Mode.
2. Home/Discovery an realer nativer Referenz visuell zusammenführen, nicht an verworfenem HTML-Mockup; dann alle Media-/Artistunterflächen.
3. Checkout/Owner-Pricing und Rollen-/Datenverträge vollständig abgleichen, bevor Verkauf freigegeben wird.
4. Android-Nutzerchat mit Moderations-/Datenschutzvertrag aufbauen; nicht nur Icon hinzufügen oder live aktivieren.
5. KI, Profil, Auth, Settings und Administration gegen dieselbe Szenarienmatrix vervollständigen.
6. Messbare Abnahme erst, wenn sie autorisiert ist; keine Freigabe nur aufgrund dieser Recherche.

## Quellen – offizielle Primärquellen, geprüft 24.10.2026

- [S1 Apple Motion](https://developer.apple.com/design/human-interface-guidelines/motion)
- [S2 Android Core app quality](https://developer.android.com/docs/quality-guidelines/core-app-quality)
- [S3 Apple Dynamic Type](https://developer.apple.com/documentation/uikit/scaling-fonts-automatically)
- [S4 Compose Accessibility defaults](https://developer.android.com/develop/ui/compose/accessibility/api-defaults)
- [S5 Apple Spatial layout – visionOS](https://developer.apple.com/design/human-interface-guidelines/spatial-layout/)
- [S6 Apple Playing video](https://developer.apple.com/design/human-interface-guidelines/playing-video)
- [S7 Android Audio focus](https://developer.android.com/media/optimize/audio-focus)
- [S8 Apple Privacy](https://developer.apple.com/design/human-interface-guidelines/privacy/)
- [S9 OWASP MASVS](https://mas.owasp.org/MASVS/)
- [S10 Android architecture recommendations](https://developer.android.com/topic/architecture/recommendations)
- [S11 Firestore best practices](https://firebase.google.com/docs/firestore/best-practices)
- [S12 Stripe Webhooks](https://docs.stripe.com/webhooks)
- [S13 Apple Review Guidelines, insbesondere 1.2](https://developer.apple.com/app-store/review/guidelines/)
- [S14 Firebase AI Logic production checklist](https://firebase.google.com/docs/ai-logic/production-checklist)
- [S15 Firebase Storage Rules reference](https://firebase.google.com/docs/reference/security/storage)
- [S16 Android slow rendering](https://developer.android.com/topic/performance/vitals/render)
- [S17 Apple performance improvement](https://developer.apple.com/documentation/xcode/improving-your-app-s-performance)
- [S18 Firebase budgets](https://firebase.google.com/docs/projects/billing/budget-alerts)

Keine Stripe-Fulfillment-Detailseite als gelesen behauptet: deren variantenspezifische Vollseite war über das Recherchewerkzeug nicht zugänglich; Zahlungsableitungen oben stützen sich auf die gelesene Webhook-Dokumentation. Keine Rechts-/Steuerprüfung oder tatsächliche Konformitätszertifizierung aus diesen Quellen ableiten.
