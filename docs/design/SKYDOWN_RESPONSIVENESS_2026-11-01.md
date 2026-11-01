# Skydown: unmittelbare Bedienung, räumliche Führung und ehrliche Chat-Zustände

Stand 01.11.2026. Priorisierung nach Rückmeldung auf Nash; kein neuer Release- oder Serverauftrag.

## Was sich aus den Rückmeldungen ergibt

Der Chat funktioniert grundsätzlich. Der Einstieg soll sofort als nutzbare Chatansicht erkennbar sein, statt mehrere Lade-/Informationsflächen vorzuschalten. Formulare für Erstellen/Erinnern, Tastatur und Bot wirken noch nicht zusammenhängend. Einstieg und weitere Screens sollen räumlicher und reaktiver werden. Der genaue Formularablauf aus der Sprachnachricht ist nicht eindeutig reproduziert; die folgenden Codebefunde sind davon getrennt.

## Verifizierte Codebefunde

- Beide Chatclients laden zuerst das Chatprofil über den bestehenden Serverpfad und verbinden danach die begrenzte Echtzeitliste. iOS erzeugt seinen Store beim Aufbau der Chatansicht. Das kann bei einem neuen Einstieg erneut Netzwerkwartezeit bedeuten. Laufzeiten oder ein bestimmter Firebase-Cold-Start wurden hier nicht gemessen.
- Die Liveadapter ignorieren bewusst Firestore-Cache-Snapshots und geben erst Server-Snapshots frei. Dies wurde nicht umgangen. Sofortige Darstellung alter privater Nachrichten ist damit nicht automatisch vorhanden, obwohl Firestore generell Offlinefunktionen besitzt.
- Im Einstieg gab es große Warte-/Leerzustände und auf iOS zusätzlich ein Lade-Overlay. Der Header wechselte abhängig von Listendaten zwischen kompakter Überschrift und großem Intro. Diese Präsentationshürden sind im aktuellen lokalen Paket reduziert.
- Chatnachrichten besitzen einen Backend-Ereignispfad in `functions/src/notifications/events.js`. Er erfordert Umgebungs- und Runtimefreigabe; Dispatch berücksichtigt weitere Prüfungen. Livekonfiguration, Gerätezulassung, Pushberechtigung und tatsächliche Zustellung wurden nicht geprüft. Chat-Pushjobs haben in dieser Quelle eine Stunde Ablaufzeit; der Dispatcher übernimmt die verbleibende Frist in Android-/APNs-Payloads. Das ist nicht die Aufbewahrungszeit der Nachricht selbst.
- Der ursprünglich gefundene Android-Reminder-Abschluss vor Speicherbestätigung wurde lokal korrigiert und gezielt mit simulierten Zuständen geprüft. Derselbe Befund bei Aufgaben/Notizen wird im anschließenden Paket korrigiert: persistenzbestätigte Rückmeldung, feste Wiederholungs-ID und kontogebundene Antwort. Dessen funktionale Transaktionsabnahme bleibt separat offen. Die Rückmeldung aus der Sprachnachricht ist damit nicht automatisch vollständig reproduziert.

## Prioritäten und Abnahme

| Priorität | Lieferung | Nachweis und Grenze |
| --- | --- | --- |
| P0a | Chatansicht sofort aufbauen; kompakter Verbindungsstatus statt großer Wartekomposition | Lokal umgesetzt: keine Prozentfiktion, zusätzliche iOS-Ladeüberlagerung entfernt, kompakter Header bleibt stabil; keine Latenzzusage für Serverdaten |
| P0b | Bootstrap, Wiederöffnen und Empfänger-offline-Verhalten durchgängig prüfen | Noch offen: tatsächliche Profil-/Listenerzeiten messen, Mehrfachinitialisierung untersuchen, Serverannahme von Geräteempfang trennen; keine kostenpflichtigen warmen Instanzen oder Cachefreigabe nebenbei |
| P0c | Chat-Pushfähigkeit und widersprüchliche Hinweistexte abgleichen | Liveprüfung erst im passenden Auftrag; Push ist kein Zustellbeleg. Der bestehende pauschale Footer „Push noch nicht verfügbar“ ist gegen die tatsächliche Freigabe zu prüfen |
| P1 | Reminder-/Aufgaben-/Notizformulare, Tastatur und Bot | Eingabe bleibt bei Fehler; Abschluss erst nach bestätigtem Speichern; eindeutiges Abbrechen statt missverständlichem Fertig; kein Tastatur-/Informationsfenster verdeckt die Hauptaktion |
| P2 | Einstieg mit sichtbarer Bildregie und Lichttiefe | Eigene Bilder/Logo erhalten; gerichtetes Licht, Vorder-/Hintergrund und verlässliche Textzone zusammen beurteilen. Kein pauschaler zusätzlicher Gradient als Ersatz für eine Komposition |
| P3 | Gemeinsame Interaktionsregie über alle acht Reisen | Tippen, Auswahl, Laden, bestätigter Erfolg, Fehler und Zurück erhalten je einen klaren Zustand; Navigation bewahrt Entwürfe/Auswahl. Keine Animation verzögert absichtlich eine Aktion |

### Was „offline“ hier unterscheiden muss

1. **Empfänger nicht in der App:** Eine serverseitig angenommene Nachricht bleibt eine Nachricht, unabhängig von einer zusätzlichen Onlineanzeige. Bei Rückkehr lädt das Gespräch nach dem vorhandenen Zugriffsmodell. Benachrichtigung ist ein separater optionaler Kanal.
2. **Empfängergerät ohne Netz:** Push kann bis zur konfigurierten Frist zwischengespeichert werden; Annahme durch FCM bedeutet nicht Geräteempfang. Kein garantierter Hinweis beim späteren Öffnen und keine unbegrenzte Pushwartezeit.
3. **Absender ohne Netz:** Firestore-Offlineschreiben ersetzt nicht automatisch den bestehenden callable-basierten, kosten-/rechtegeprüften Sendepfad. Eine persistente Outbox mit automatischer Wiederholung ist ein eigenes, hier nicht implementiertes Produkt-/Sicherheitspaket. Entwurf, unklarer Ausgang und sichere Nachrichten-ID müssen erhalten bleiben; nicht einfach einen neuen Sendeversuch erzeugen.

## Recherche und Übertragung auf Skydown

- [Apple Motion](https://developer.apple.com/design/human-interface-guidelines/motion): kurze, zweckgebundene Rückmeldung und kontrollierbare Bewegung. Übertragung: Der Inhalt wartet nicht auf eine Inszenierung; häufige Aktionen bleiben leicht. Apple-Markdown wurde ergänzend direkt gelesen, weil die Browserfassung zunächst nur eine JavaScript-Hülle lieferte.
- [Google Compose Animation](https://developer.android.com/develop/ui/compose/animation/quick-guide): Zustandsanimationen gezielt einsetzen und teure Layoutarbeit berücksichtigen. Übertragung: lokale Effekte und Renderingpfade prüfen, statt die ganze Nachrichtenliste pro Frame umzubauen.
- [Samsung One UI Motion](https://developer.samsung.com/one-ui/motion/basic.html): Übergänge erklären räumliche Zusammenhänge und erlauben vorhersehbare Interaktion. Übertragung: Blatt, Detail und Rückweg gehören räumlich zusammen; kein zufälliger Übergang pro Screen.
- [Xbox XAG 117](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/117): Bewegungsreize und Komfort berücksichtigen. Aus Gaming übernehmen wir direktes Aktionsfeedback und deutliche Zustände, nicht Pflichtloops oder Belohnungszwang.
- [Spotify Wrapped, 2021](https://newsroom.spotify.com/2021-12-01/global-head-of-brand-design-rasmus-wangelin-explains-the-creative-behind-spotify-2021-wrapped/): historischer Brand-Motion-Fall, keine aktuelle Messengerreferenz oder App-Rangliste. Übertragung: eine eigene Bewegungsidentität statt kopierter Farben.
- [Netflix TV, 2025](https://about.netflix.com/en/news/unveiling-our-innovative-new-tv-experience): klarere Inhaltsentdeckung und Navigation. Die Übertragung sichtbarer nächster Schritte auf Skydown ist unsere Designentscheidung, keine geprüfte Gleichsetzung von TV und Mobilgerät.
- [Firestore offline](https://firebase.google.com/docs/firestore/manage-data/enable-offline) und [FCM-Nachrichtenlebensdauer](https://firebase.google.com/docs/cloud-messaging/customize-messages/setting-message-lifespan): lokale Daten, aktuelle Serverantwort und Pushannahme sind unterschiedliche Zustände. Diese Unterscheidung muss das Chat-UI beibehalten.

Das ist ein kombinierter Referenzrahmen, kein objektives Ranking der besten Apps und kein bereits feststehender „2027-Standard“. Keine Aussage über psychologische Leistungssteigerung oder pauschale 60/120 fps ohne Messung.

## Fortsetzung nach dem Formularpaket

1. **P1, konkret umgesetzt im Quellstand:** Android-Aufgaben/Notizen behalten Eingaben bei unbestätigtem Speichern; native Speicheraktionen und Schließen sind während laufender Speicherung gesperrt. Ein eigener Firebaseadapter trennt Transport von Zustandsregie. Explizite Wiederholung desselben Entwurfs verwendet dieselbe Dokument-ID und unveränderte Notizablauffrist, solange der ViewModel lebt. Bereits veränderte Aufgaben werden bei Wiederholung nicht auf offen zurückgesetzt. Tastatur wird vor Speichern geschlossen, Formulare erhalten begrenztes Scrollen über der Tastatur. Das ist keine persistente Offline-Outbox.
2. **P3, kleine Zustandsregie:** Chat-Verbindungszeilen erhalten kurze Größen-/Zustandsübergänge mit bestehenden 200-ms-Tokens; keine künstliche Ladefrist. Android kündigt Änderungen als höfliche Accessibility-Live-Region an. iOS-Formularfeedback vermeidet bei reduzierter Bewegung den laufenden Spinner. Nicht mit bewiesener Livezustellung verwechseln.
3. **P2, nächstes sichtbares Paket:** Home/Einstieg als Gesamtkomposition beurteilen: Logo ohne Bildkasten, gerichtetes Licht hinter statt über dem Text, dunkler Bildraum und warme/kalte Lichtquelle mit klarer Hierarchie. Eine dominante Aktion, keine gleichzeitigen gleichwertigen Leuchtflächen. Noch keine neue Home-Komposition in diesem Formularpaket geliefert.
4. **Danach pro Reise:** Tabwechsel verbindet Bereich und Lichtstimmung; Medienauswahl behält Artist/Video-Kontext; Merch bestätigt konkrete Farbe/Größe/Anzahl, nicht Zahlung vor Serverbestätigung. Bestehende Zeit-Tokens 160 ms Aktion, 200 ms Status, 240 ms Tab und 300 ms Blatt sind Gestaltungswerte, keine gemessene Bildrate. Keine neuen Endlosschleifen oder zusätzliche Netzaufrufe für Effekte.

Erneut abgeglichen mit [Apple Motion](https://developer.apple.com/design/human-interface-guidelines/motion), [Compose-Übergängen](https://developer.android.com/develop/ui/compose/animation/composables-modifiers) und [Samsung Motion](https://developer.samsung.com/one-ui/motion/basic.html). [Netflix' TV-Neugestaltung](https://about.netflix.com/en/news/unveiling-our-innovative-new-tv-experience) dient als Inhalts-/Orientierungsreferenz, nicht als mobile Kopiervorlage. Gaming bleibt eine Quelle für direkte Aktionsrückmeldung und räumlichen Zusammenhang, nicht für Pflichtanimationen oder Belohnungsdruck. Kein behaupteter 2027-Standard oder vollständiger aktueller Wettbewerbstest.

## Fortgeltende Arbeitsgrenze

Lokal auf Yotta/main. Kein Firebase-/Push-/Kostenrollout, keine neue Installation oder Gitveröffentlichung. Funktionale Tests werden ohne erneute Freigabe nicht ausgeführt. Sourcechecks und Kompilierung belegen nicht Echtzeitlatenz, Offlinezustellung, Speicherberechtigung, native Tastatur- oder Bewegungsqualität.
