# Ein Produkterlebnis statt einzelner überarbeiteter Screens

## Auftrag und Befund

Nutzerfeedback: Musik-Einstieg noch nicht überzeugend, leerer Shop nicht präsentativ genug, Nutzerchat häufig gebraucht, Einstellungen und sämtliche Userflows bis zum Ende durchdenken. Nutzerchat ausdrücklich zwischen Nutzern, nicht KI oder Support.

Quelltextbefund: Der Musik-Tab startet bisher in einem zusätzlichen Hub vor MusicView. Die neu komponierte Künstlerbühne ist deshalb nicht der direkte Einstieg. Die Tabbar hat bereits fünf Ziele (Home, Musik, Video, Merch, KI, mit internen Enum-Namen). Shop unterscheidet Ladefehler, Laden, geschlossen und leeren Katalog; ein leerer Shop darf nicht pauschal als geschlossen oder bevorstehender Drop dargestellt werden. Vorhandene Chatmodule betreffen KI, keine hier gefundene fertige Nutzer-Messagingfunktion.

## Produktprinzipien

- Erst Inhalt, dann Vertiefung: Künstler/Film/Piece vor Menüs und technischen Statusbeschreibungen.
- Pro Screen ein erkennbarer Hauptzweck und ein klarer nächster Schritt; Rückwege und Abbruch gehören zum Flow.
- Wiederkehrende Navigation und Controls, aber unterschiedliche Komposition für Hören, Sehen, Kaufen und Schreiben.
- Keine erfundene Aktivität: keine angekündigten Drops ohne Inhalte, künstlichen ungelesenen Nachrichten, Fake-Player oder falschen Erfolgsmeldungen.
- Gast-, Nutzer-, Owner- und gesperrte Zustände getrennt betrachten. UI-Gates ersetzen keine Serverautorisierung.

## Navigation: Zielbild (noch kein vollständiger Umbau)

Home verbindet die Welten. Musik und Video führen direkt zum Inhalt, Merch zeigt Kollektionen beziehungsweise einen bewussten leeren Markenraum. Nachrichten erhalten wegen erwarteter häufiger Nutzung ein dauerhaftes Tabziel, nicht nur einen Floating-Button. Kein sechster Tab: bevorzugter Entwurf ist Home / Musik / Video / Shop / Nachrichten. KI bleibt eigenständig und wird über Home sowie einen konsistenten direkten Toolbar-Einstieg erreichbar, nicht mit menschlichen Chats vermischt. Diese Umplatzierung wird erst zusammen mit einem funktionsfähigen Nachrichtenbereich integriert; bestehende KI-Deep-Links und Zugriffe sind zu erhalten. Profil und Einstellungen bleiben konsistent über Konto-/Toolbar-Einstiege erreichbar.

## Arbeitspakete und Reihenfolge

1. **Informationsarchitektur und Flowinventar:** Hauptrouten, Sheets, externe Übergänge, Rechte und Rückwege erfassen. Nicht allein Sichtbarkeit eines Views als Fertigstellung zählen.
2. **Musik direkt:** doppelten normalen Einstieg entfernen, Künstlerbühne als Tabstart; Studio direkt erreichbar. Künstler → Tracks → Preview/Fehler/Ende → Rückkehr. Kein ungestütztes Autoplay. Wiederholte Hero-/Auswahlflächen weiter reduzieren, echte Bilder/Content gerätebasiert prüfen.
3. **Shop präsentativ ohne Ware:** eigener klarer Katalog-leer-Zustand, Markeninhalt aus vorhandenen Assets, kein leeres Filtermenü, kein Kaufbutton ohne Piece; sinnvoller Rückweg zu Home/Medien. Geschlossen, Ladefehler und Suche ohne Treffer dürfen nicht dieselbe Aussage erhalten. Owner separat zur Katalogpflege. Erst mit Produkten werden Kollektionen/Pieces im Vordergrund gezeigt.
4. **Nachrichten-Grundlage:** verbindliche 1:1-Verträge, privates Datenmodell, Mitgliedschaft/Blockierung/Anfragen, serverseitige Schreibpfade und Zugriffsschutz. Erst danach produktive Inbox/Thread und Navigation.
5. **End-to-End-UX je Flow:** Formulare, Fehler, Abbruch, Entwurfserhalt, Authwiederkehr und Netzwerkunterbrechung durchgehen. Kein weiterer reiner Typografiepass als Ersatz.
6. **Geräteabnahme und Konsolidierung:** visuell beide Farbschemata, große Schrift/VoiceOver, kleine/größere Geräte; funktionale Betreiberabnahme. Anschließend bewusstes Git-, Backend- und Installationspaket, keine automatischen Releases.

## Nutzerchat: erster Umfang und Schutz

Arbeitsannahme: private 1:1-Textnachrichten mit Nachrichtenanfragen. Öffentliche Gruppen, Anrufe, Medienanhänge, verschwindende Nachrichten, Online-/Tippstatus und Lesebestätigungen zunächst nicht enthalten. Keine Ende-zu-Ende-Verschlüsselung behaupten; Firebase allein liefert diese Eigenschaft nicht.

- Einstieg aus Profil → Anfrage senden → Empfänger kann akzeptieren/ablehnen/blockieren. Keine Nachrichten an beliebige interne UID ohne autorisierten Discovery-/Profilvertrag. Keine E-Mail-Adressen für öffentliche Suche verwenden.
- Mitgliederbezogene Inbox und Thread, begrenzte/paginierte Nachrichtenabfragen. Kein globaler Listener über alle Nutzer/Nachrichten. Alte Listener und Entwürfe bei Kontowechsel isolieren.
- Nachricht mit Client-ID gegen Doppelsenden; `sending`, `confirmed`, `failed` unterscheiden. Keine Bestätigung nur aufgrund optimistischer Darstellung. Offline-Reconnect und Retry ohne Duplikat bedenken.
- Senderidentität/Mitgliedschaft/Anfragestatus/Blockierung und Ratelimit serverseitig prüfen. Zeichenlimit und erlaubte Felder festlegen; keine vertraulichen Kontofelder in Chatprofilen. Kritische Metadaten nicht frei vom Client setzen lassen.
- Ungelesenzähler aus kanonischem Zustand; „gelesen“ und „zugestellt“ nicht vermischen. V1 kann ohne öffentlich sichtbare Lesebestätigung starten.
- Blockieren beendet neue Kontaktaufnahme. Melden braucht einen privaten, begrenzten Moderationspfad und erreichbaren Betreiberprozess; bloßer Button reicht nicht. Regeln für bereits erhaltene Historie, Löschwünsche, Kontoende und Aufbewahrung vor Livefreigabe festlegen.
- Push standardmäßig ohne Nachrichtentext; Benachrichtigungsoptionen, abgemeldete Geräte und Tokenwechsel berücksichtigen. Keine vertraulichen Inhalte in Logs/Analytics.
- Missbrauchs-/Spamgrenzen, Kontosperren und Kill-Switch. Falls Minderjährige zugelassen sind, zusätzliche Schutz-/Altersentscheidungen vor Freigabe treffen.
- Firestore/Functions/Push sind nicht pauschal kostenlos. V1 reduziert Kosten über Text-only, Pagination und aktive-Thread-Listener; Kosten müssen anhand tatsächlicher Nutzung kalkuliert werden. Bestehendes KI-Limit ist kein Chat-/Firebase-Gesamtkostenlimit.

## Abnahmematrix: Mindestumfang pro Flow

| Flow | Erfolgsweg | Pflichtfälle neben Erfolg |
| --- | --- | --- |
| Einstieg/Session | Start → Home → Welt → Rückkehr | Gast, Sitzung abgelaufen, Konto gewechselt, deaktivierte Funktion |
| Musik | Tab → Künstler → Track → Preview → Ende | Keine URL, Laden, Fehler/Retry, anderer Track, Verlassen/Audioende |
| Video | Tab → Clip wählen → ansehen → zurück | Alle Provider, Fehler, externer Rückweg, kein Clip, Kontextwechsel |
| Shop | Kollektion → Piece → Variante → Cart | Leer/geschlossen/Fehler getrennt, nicht verfügbar, Preis-/Bestandsänderung |
| Checkout | Adresse → Servercheckout → Zahlung → Bestellung | Abbruch, Pending, Doppelaufruf, Webhookverzug, Fehlbetrag serverseitig, Refund; Betreiber-/Backendabnahme erforderlich |
| Profil/Auth | Anmelden → Profil ändern → speichern | Entwurf, Konflikt, Uploadfehler, Logout/Kontoende, fremder Zugriff |
| Nachrichten | Anfrage → Annahme → senden → Inbox/Thread | Blockieren/Melden, Offline/Retry/Duplikat, Fremdzugriff, Token-/Kontowechsel, Lösch-/Aufbewahrungsfall |
| Einstellungen | Wert ändern → speichern → zurück | Rolle ohne Rechte, ungültiger Wert, Netzwerk-/Serverfehler, Speicherkonflikt, ungespeicherter Entwurf |
| KI | Einstieg → Eingabe → erlaubter Lauf → Ergebnis | Kein Entitlement, Kosten-/Quotaende, Abbruch, Retry, Sitzungswechsel; getrennt vom Nutzerchat |
| Anfragen/Studio | Leistung → Kontakt/Anfrage → Bestätigung | Unverbindlichkeit klar, Validierung, Doppelversand, unbestätigte Zustellung |

Keine funktionalen Testsuites ohne erneute Nutzerfreigabe. Kompilierung und statische Guards belegen keine Ende-zu-Ende-Korrektheit. Sicherheits-/Kauf-/Messagingfreigabe erfordert tatsächliche Abnahme; ohne sie kein Anspruch „alle Flows fehlerfrei“.

## In diesem Paket bereits konkret geändert

Musik startet standardmäßig direkt in MusicView statt dem zusätzlichen Hub. Studio hat dort eine eigene direkte Aktion und kehrt in den Katalog zurück. Alter Hub bleibt als Legacyroute für bestehende Sonderrückwege erhalten; noch nicht vollständig entfernt. Chat-/Tabbar-Zielbild und Shop-Leerzustand sind Plan, keine bereits implementierten Funktionen. Keine Backendänderung oder neue Geräteinstallation.

Verifikation dieser Quelltextänderung: generischer iOS-Geräte-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/product-flow-entry-ios.log`, BUILD SUCCEEDED), sechs statische Boundaryguards, DE-/EN-Stringprüfung und Git-Whitespaceprüfung erfolgreich. Lokal auf main, kein Commit/Push oder funktionaler Nachweis. Der Simulator-Dienst meldet weiterhin einen Versionskonflikt; kein Simulatornachweis.
