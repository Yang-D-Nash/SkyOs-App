# Modernisierung: verbindliche Umsetzungsliste

## CI-Aufarbeitung auf Yotta — 30.10.2026

- [x] Drei Android-Lintfehler ohne Suppression behoben: SecurityException beim Pushposten und reaktive Sprachdarstellung in Settings. Vollständige lokale Android-CI-Aufgaben erfolgreich; null Lintfehler, 286 Warnungen und fünf Hinweise bleiben. Metadatenaufgabe war von Gradle übersprungen, keine vollständige Shared-Testabnahme.
- [x] Backendprüfungen an tatsächliche modulare Guards, Shopify-Stilllegung, acht genehmigte Artists und aktuelle Kalkulations-/Persistenzverträge angepasst: 74 Nodeprüfungen sowie vier zugehörige Emulatorfälle bestanden. Echte Emulatortransaktionen lassen nur eine von zwei letzten-Stück-Bestellungen zu; keine Aufweichung produktiver Rules/Finanzautorität.
- [x] CI-Summary propagiert fehlgeschlagene/abgebrochene Voraussetzungen; ausschließlich der Diagnosearchiv-Upload ist bei Quotenfehlern nichtblockierend, mit sichtbarer Warnung und sieben Tagen Aufbewahrung. Kein Artefakt gelöscht oder kostenpflichtiger Speicher aktiviert.
- [x] Veraltete interne Buildumleitung auf nicht-native externe Dateisysteme begrenzt; APFS-Buildausgaben tatsächlich auf Yotta nachgewiesen. Eigene Zwischenprodukte des ersten fehlgeleiteten Laufs bereinigt, Diagnose erhalten; vorhandenes JDK 21 statt erneuter Provisionierung verwendet.
- [ ] Commit/Push auf main und Beobachtung der tatsächlichen neuen GitHub-Gesamt-CI sind im Folgeschritt ausdrücklich freigegeben; Ergebnis erst nach dem abgeschlossenen Lauf bestätigen. Keine Installation, Store-/Serverfreigabe oder vollständige Emulator-/Geräteabnahme aus lokalen Ergebnissen ableiten. [Prüfstand und Grenzen](ci.md#yotta-repair-checkpoint--2026-10-30).

## Sourcefreeze und Speicherbereinigung

Der [Archiv-/Bereinigungsvertrag](source-freeze-and-cleanup-2026-10-30.md) sichert die zuvor separaten KI-/Kosten-/Versionsdateien als Quellcheckpoint. Ziel sind gleicher main-Stand auf GitHub und lokal, zusätzlich überprüfte externe Source-/Git-Sicherung und ausschließlich regenerierbare Projektcaches. Kein neuer Deploy oder Storeupload, kein Löschen von Medien/Secrets/Finanzdaten. Konkrete Speicher-/Prüfsummenresultate siehe Übergabe, nicht aus diesem Plan ableiten.

## Handbücher und optionaler Einstieg

- [x] Achtteilige Offline-Tour aus einem gepflegten Hilfekatalog, Einstiege in Einstellungen und App-Hilfe beider Plattformen. Keine neue Hauptfläche oder Zusatzbibliothek; native Builds erfolgreich. Vier visuell geprüfte PDF-Handbücher mit insgesamt 16 Seiten, reproduzierbarer Generator und konkrete Kostenimportplanung ohne Aktivierung. [Umfang, Befunde, Rolloutvertrag](handbooks-and-rollout-2026-10-30.md).
- [x] Owner übernimmt Geräteabnahme. Ein alter manueller April-Billing-Snapshot wurde als Grund der aktuellen Kostenlücke identifiziert; neue Diagnose unterscheidet Zeitraumfehler von 0 EUR. Automatischer Billingimport bleibt gesondert einzurichten.
- [x] Nach ausdrücklicher Freigabe: 15 gezielte Serverexports bereitgestellt; private Ownerleserechte als eng begrenzte Live-Rules-Ergänzung nach 15 Emulatorassertionen veröffentlicht. Geräteindex READY, alle sechs Notificationexports ACTIVE samt Env-/Runtimefreigaben, Startkontingente 500 global/50 je Konto täglich. Keine Installation, Storefreigabe, Testpushs oder Replays. [Tatsächlicher Umfang/Rücknahme](handbooks-and-rollout-2026-10-30.md).
- [x] GitHub-Hygienepfad auf echte Dateischreibweise korrigiert und erfolgreich gelaufen. 147 Android-Detekt-Befunde vollständig im lokalen Stand beseitigt; Kotlin und Detekt danach erfolgreich, keine Regelabschwächung. Nach zusätzlicher Freigabe Rollen-Testmock um Collections/Transaktionen und Fixtureisolation ergänzt; alle acht lokalen Rollentests bestanden, produktive Rollenlogik unverändert. Tatsächliches Ergebnis der nachfolgenden Gesamt-CI separat prüfen; kein pauschales Gesamtgrün aus lokalen Tests.

## Konsolidierung Chat / Bestellungen / Benachrichtigungen

Der [Checkpoint mit Nutzer-, Entwickler- und Ownerperspektive](notification-commerce-checkpoint-2026-10-30.md) verknüpft Implementierung, Prüfbelege, Grenzen und geordnete Folgeziele. Alte „nicht committed“-Angaben sind historische Prüfstände, keine aktuelle Gitabfrage. Lokaler Commit ist weder Cloudfreigabe noch Storeupdate. Ältere KI-/Kosten-/Versionsänderungen bleiben separat.

## Benachrichtigungen: Verlauf-Fortsetzung 30.10.2026

- [x] iOS/Android: gleichartige Filter für geladene Chats/Bestellungen/Support/Ungelesenes, ehrliche Ausschnittzählung, explizites Gelesen-Icon ohne Zielnavigation. Kategorieentwürfe vor Refresh-Überschreiben geschützt, Verwerfen angeboten und unverändertes Speichern blockiert. Keine neue Pollingschleife oder Filterabfrage. Bestellabschluss als dedupliziertes Ereignis ergänzt, kein Zustellnachweis; alte Versandhinweise/Refunds bleiben unterdrückt. Vier lokale und 20 Emulatorfälle sowie gesamte gerätefreie statische Prüfung bestanden. [Umfang und Grenzen](notification-system-implementation-2026-10-30.md).
- [ ] Gerätesichtprüfung, globale echte Ungelesenzählung/Banner, native Kommunikationsfunktionen, Aufbewahrungsentscheidung und kontrollierter Live-Rollout weiterhin separat; nichts installiert oder live verändert.

## Merch-Status und Versand 30.10.2026

- [x] Ownerstatus-Picker auf iOS/Android angeglichen, nur aktuelle/nächste Stufe, gespeicherten Stand und Kundenvorschau sichtbar. Optionaler Carrier mit Nummer/HTTPS-Link, tatsächlicher öffentlicher Aktualisierungszeit und Kundenanzeige; Kosten einklappbar/privat, unveränderte öffentliche Daten werden nicht unnötig geschrieben. Korrigierte Versanddaten erzeugen ein eigenes dedupliziertes, weiterhin nicht live freigegebenes Benachrichtigungsereignis. [Ablauf/Grenzen](merch-order-progress-2026-10-30.md).
- [x] Vier lokale und sieben Emulatorfälle bestanden, inklusive echter Kunden-Livebeobachtung unter lokalen Rules und verweigerter fremder/privater Lese-/Schreibzugriffe. Kein echter Kauf, Lieferantenauftrag, Push, Deploy oder Geräteinstallation. Geräte-/Liveabnahme offen.

## Benachrichtigungen: Recherche und Planung 30.10.2026

- [x] Lokaler V1-Umfang umgesetzt: modulare callable-only Inbox/Präferenzen/Gerätegenerationen, Chat-/Kontakt-/Zahlungs-/Fulfillment-/Supportereignisse, begrenzter default-geschlossener Dispatch, Legacytokenfilter und operationsgebundene Kontobereinigung. Beide nativen Clients mit Verlauf/Kategorien, Permissionintegration, Empfangs-/Tapbrücke und serverautorisierter Zielauflösung. [Implementierung, Prüfnachweise und offene Ausbaustufen](notification-system-implementation-2026-10-30.md).

- [x] Native Permission-/Tokenpfade, Android Reminder-Only-Empfang, iOS-Delegaterouting-Lücke, Backendreminder und bestehende Kundenmail-Outbox geprüft. Aktuelle Apple-/Android-/Firebase-Primärquellen recherchiert; [vollständiger Plan](notification-system-plan-2026-10-30.md) trennt Vorschläge, Kosten, Privacy und Abnahme.
- [x] Geräte-/Logoutgenerationen, Kategorien/Präferenzen, ereignisbasierte Outbox und authentifiziertes Taprouting lokal implementiert; Android-Kotlin und iOS-Debugbuild erfolgreich, vier lokale und 18 Emulatorprüfungen bestanden. Neue statische Schichtprüfung im gemeinsamen Hygiene-CIpfad und modulare Exportliste nachgezogen. Kein Versand an echte Provider, keine Installation, Cloud-/Storeänderung oder Commit/Push.
- [ ] Praktische Geräte-/Zustellungs-/Offline-/Fokusabnahme, abgestimmte Aufbewahrung, Owneroberfläche und erweiterte Kommunikations-/Mute-/Badge-Funktionen separat ausführen; Livefreischaltung bleibt unautorisiert/aus. [Abgrenzung](notification-system-implementation-2026-10-30.md).

## Chat-Fortsetzung 30.10.2026

- [x] Nachrichtenspezifische native Menüs „Kopieren“/„Teilen“ mit lokalem Feedback, ohne Transkript-/Kontometadaten. Platform-IO in Adaptern, iOS-Menükopie localOnly/Android sensitive markiert (keine identische OS-Aufbewahrungszusage). Nachrichten- und Menü-Semantik getrennt, Absender und Zeitpunkt zugänglich; auch Support nutzt Metadatenaktionen. Gesprächsrefresh in beiden Aktionsmenüs, Androidkopf kompakter. Finale Android-Kotlin-/iOS-Debugkompilation und statische Grenzen erfolgreich; keine Installation/Liveänderung, praktische Share-/Accessibility-/Pixelabnahme offen. [Umfang/Grenzen](chat-lifecycle-hardening-2026-10-26.md).

- [x] Lokale Timeline-Hinweise für beobachtete neue Eingänge statt erfundener Unreadzahl; Suchauswahl verhindert Tail-Autoscroll, expliziter Neueste-Sprung setzt Hinweis und gemeinsam gehaltene Suchauswahl zurück. Android berücksichtigt Scrolloffset, Inboxkopfzeilen bei großer Schrift gestapelt. Finale Android-Kotlin-/iOS-Debugkompilation und statische Grenzen erfolgreich; keine Installation/Liveänderung. iOS-Bottommarker-/Scroll-/Geräte-/Pixelabnahme ausdrücklich offen. [Details und Einschränkungen](chat-lifecycle-hardening-2026-10-26.md).

- [x] Anfrageformulare als native Bausteine angeglichen; SDK-freie Handle-Normalisierung/Validierung auch im Feature-State, führendes @ möglich, eigener Handle mit Erklärung ausgeschlossen. Anfragefehler im offenen Androiddialog sichtbar, kein Wiedereinstieg während busy, Abbruch verwirft Eingabe nicht. Aktivitätsdarstellung heute/Uhrzeit, gestern/Label, sonst Datum angeglichen. Finale Android-Kotlin-/iOS-Debugkompilation und statische Grenzen erfolgreich; keine Installation/Liveänderung, Geräte-/visuelle und funktionale Abnahme offen. [Details/Grenzen](chat-lifecycle-hardening-2026-10-26.md).

- [x] Anfrage-/Block-/unbekannte Zustände in eigenen nativen Karten angeglichen, direkte Anfrageaktionen und deaktivierte Annahme bei gesperrtem Konto; Androidkarten bei großer Schrift scrollbar. Lade-/Leer-/Fehlerhinweiszustände getrennt und unnötige Nachrichtenabfrage für inaktive Kontakte in beiden Feature-States vermieden. iOS-Annahme nutzt aktualisierten Kontaktstatus. Finale Android-Kotlin-/iOS-Debugkompilation und statische Grenzen erfolgreich; Geräte-/Funktions-/visuelle Abnahme offen. Keine Installation/Cloudänderung. [Details](chat-lifecycle-hardening-2026-10-26.md).

- [x] Suchtreffer auf beiden Plattformen sichtbar umrandet, Erstnavigation korrigiert, Trefferzahl vor Auswahl ehrlich dargestellt und Auswahl bei verschwundenem Treffer zurückgesetzt. Großschriftfreundlich getrennte Zähler-/Aktionszeilen; kompakter Gesprächsfehler mit separatem vollständigem Detaildialog statt verdrängender Meldung. Keine neuen Abfragen/Retries. Finale Android-Kotlin-/iOS-Debugkompilation und statische Grenzen erfolgreich, Geräte-/Pixel-/Funktionsabnahme offen; keine Installation/Liveänderung. [Grenzen/Details](chat-lifecycle-hardening-2026-10-26.md).

- [x] Nachrichtensuche in beiden nativen Gesprächen mit Lupe, geladener Trefferzahl, explizitem Ersttreffersprung und älterer/neuerer Treffer-Navigation. Keine zusätzliche Abfrage oder vorgetäuschte serverweite Suche; Ergebnisidentität per Nachrichten-ID, originaler Verlauf bleibt sichtbar. Finale Android-Kotlin-/iOS-Debugkompilation und statische Grenzen erfolgreich. Keine Installation/Liveänderung; visuelle und funktionale Geräteabnahme offen. [Umfang/Grenzen](chat-lifecycle-hardening-2026-10-26.md).

- [x] Gemeinsame Composer-Präsentation mit 48er Sendekreis, 18er Rundung, fünf Textzeilen, UTF16-Zähler ab 1800, Kürzungs- und Versandhinweis; Androidbaustein extrahiert. Gesprächskopf Name/Handle, gekapselte Tagestrenner, Nachrichten-Gegenrand und initiale Android-Leseposition angeglichen. Finale Android-Kotlin-/iOS-Debugkompilation und statische Grenzen erfolgreich; keine Installation/Liveänderung, Geräte-/Screenshotabnahme offen. [Details und verbleibende Grenzen](chat-lifecycle-hardening-2026-10-26.md).

- [x] Native Inboxzeilen auf Android/iOS extrahiert und angeglichen: Initialen, echte Aktivitätszeit, explizite Anfrage-/Block-/Entwurfszustände statt reinem Namen/Handle. Unbekannter Status bleibt unbekannt, keine Online-/Unreadfiktion oder zusätzliche Abfrage. Finale Android-Kotlin-/iOS-Debugkompilation und statische Grenzen erfolgreich; Geräte-/visuelle Abnahme offen. Keine Installation/Liveänderung. [Umfang](chat-lifecycle-hardening-2026-10-26.md).

- [x] Gesprächsentwürfe auf iOS/Android in accountgebundenem Feature-State nach Gesprächs-ID getrennt; Sendebestätigung löscht nur unveränderten ursprünglichen Entwurf, kein stilles Kürzen langer Eingaben. Keine Persistenz-/Neustart-/Offline-Outboxzusage, keine zusätzlichen Firebasewrites. Finale Android-Kotlin-/iOS-Debugkompilation und statische Chat-/Shop-/Settingsprüfung erfolgreich. Keine Installation oder Liveänderung. [Umfang/Grenzen](chat-lifecycle-hardening-2026-10-26.md).

- [x] Gemeinsame Direktchat-UI weiter angeglichen: Tagestrenner, fokussierte iOS-Bubble, vergleichbare Breite/Rundung/Zeitdarstellung und expliziter Sprung zum neuesten Verlauf, ohne ältere Leseposition durch eingehende Nachrichten zu verdrängen. Keine zusätzlichen Serverreads/erfundenen Statusanzeigen. Android-Kotlin und vollständiger iOS-Debugbuild erfolgreich, Geräte-/visuelle Abnahme offen. Keine Installation/Liveänderung. Details im [Lifecycle-/UI-Paket](chat-lifecycle-hardening-2026-10-26.md).

- [x] Zusätzlich echten lokalen Zwei-Teilnehmer-Listenerfluss über Handler-Senden geprüft (1/1 bestanden, kein Polling). Server-Dokument-ID uid_requestID dabei auch für beide nativen bestätigten Sendebubbles vereinheitlicht, um Doppelanzeige beim Liveevent zu vermeiden. Finale Android-APK und unsignierter iOS-Debugbuild erfolgreich. Echtzeitregeln/Flag live, aber keine Geräteinstallation/-zustellungsabnahme oder öffentliche Storeveröffentlichung.

- [x] Nach ausdrücklicher Freigabe Echtzeit serverseitig aktiviert: eng auf Livebasis aufgesetzter Chat-Ruleset (keine weiteren lokalen Regeln mitdeployt), 13/13 Emulatorfälle bestanden, Rulesrelease und einzelner Runtimeflag samt Audit verifiziert. Android-APK und signierter iOS-Debugbuild erfolgreich. **Keine Installation** gemäß letzter Owneranweisung, kein Storeupload. Keine echte Zwei-Geräte-Abnahme oder garantierte Readkostengrenze; Firestore-App-Check nicht global erzwungen. Rollout-/Rollback-IDs und Restgrenzen im [Lifecyclepaket](chat-lifecycle-hardening-2026-10-26.md).

- [x] Initialen Live-Verbindungsversuch auf beiden Plattformen auf 15 Sekunden begrenzt; danach Listenerende und manuelle Wiederverbindung statt Endlosspinner/Retry-Polling. Konkrete Fehler werden nicht durch Timeout überschrieben. Android-Kotlin nach finaler Änderung erfolgreich; iOS-Debugprüfung nach Build-DB-Konflikt neu gestartet, alter irrtümlicher Releasebuild beendet. Keine Cloud-/Rules-/Storeaktion. Siehe [Lifecyclepaket](chat-lifecycle-hardening-2026-10-26.md).

- [x] Updatekandidat lokal auf 1.0.7/10059 für iOS/Android/VERSION angehoben; Releaseidentität/Firebasezuordnung beider Plattformen erfolgreich geprüft. Android-Releasebuild wegen fehlender Upload-Signierung korrekt gesperrt; kein Debugsignatur-Bypass. iOS-Releasekompilation gestartet. Kein Upload/Review/Release; Echtzeit-/Geräte-/Storeverfügbarkeit weiter Freigabeblocker. Maßgeblich: [Release-Runbook](release/store-upload-runbook.md).

- [x] iOS-Authlistener entfernt Liveabonnement aktiv beim Kontowechsel; Android-Callablefehler für Chat/Support/Owner verständlich vereinheitlicht, Cancellation bleibt Abbruch. Android-Kotlin und vollständiger unsignierter iOS-Debugbuild erfolgreich; statische Chat-/Shop-/Settingschecks bestanden. Vorheriger iOS-Ladezustandsbuild ebenfalls erfolgreich. Keine Liveänderung oder funktionale Geräteabnahme. Details im [Lifecyclepaket](chat-lifecycle-hardening-2026-10-26.md).

- [x] Initiale Inboxbereitschaft auf Android/iOS nach erfolgreichen Abruf verschoben; iOS-Verbindungsanzeige ohne Profil entfernt und wartende Kontakte ohne unnötige Nachrichtenverbindung korrekt angezeigt. Keine zusätzlichen Reads oder Liveänderungen. Android compileDebugKotlin und Chat-/Shop-/Settingsstatik erfolgreich; iOS-Build bei Übergabe noch laufend. Siehe Fortsetzung im [Lifecyclepaket](chat-lifecycle-hardening-2026-10-26.md). Geräteabnahme/Release weiter offen.

Statusdefinition: `[x]` bedeutet im Quelltext umgesetzt, nicht getestet, installiert oder veröffentlicht. Funktionale Abnahme übernimmt der Betreiber; keine automatischen Tests ohne neue Freigabe. Kein Cloud-Rollout aus einer Quelltextfreigabe ableiten.

Verbindlicher Gesamtplan ab 22.10.2026: [app-parity-master-plan-2026-10-22.md](app-parity-master-plan-2026-10-22.md).
Consumer-KI, Abos, Planung, Erinnerungen und Betrieb: [consumer-workflow-subscription-cost-master-plan.md](consumer-workflow-subscription-cost-master-plan.md). Enthält aktuelle Quelltextbefunde und P0–P4; nicht als bereits implementierte Gesamtintegration lesen.
P0–P7 trennen Routenvertrag, Funktionsparität, Betreiberabnahme und Auslieferung.
Bestehende Häkchen sind keine Gesamtfreigabe; frühere visuelle Betreiberchecks werden anerkannt.

## Gezielte Livekorrektur 2026-10-25

## Messenger und KI-Diagnose 2026-10-26

- [x] Lokale Chat-Lebenszyklushärtung: iOS-Verbindungen nur aus sichtbarer aktiver View, Android-Generationen gegen verspätete Events nach Abbruch/Navigation/Sperre, iOS-Auswahlprüfung nach manuellem Read. Statische Chatprüfung bestanden; Build-/Abnahmegrenzen im [Lifecyclepaket](chat-lifecycle-hardening-2026-10-26.md). Kein Live-/Rules-/Kostenwechsel.

- [x] Android-Owner-Chatbereiche lokal nachgezogen: gemeldete Ausschnitte/Entscheidung/Chatkontosperre mit Begründung und Bestätigung; Betriebsstatus, Tagesgrenzen und Pause mit Serverrevision. Accountgebundener Callable-only-Adapter, keine privaten Vollchatqueries oder Erstfreischaltung. Statische Grenzprüfung erweitert; Build-/Abnahmestatus im [Owner-Paritätspaket](android-chat-owner-parity-2026-10-26.md). Kein Rollout/Installation/Storeupdate.

- [x] Android-Supportgegenstück lokal ergänzt: eigene/zugewiesene/Owner-Queue, Anliegenformular mit stabiler Wiederholungs-ID, revisionsgebundene Zuweisung/Übernahme/Schließen, serverfreigegebene Unterhaltung mit Nachrichtenpaging und sicherer Sendewiederholung. Schichten/Callable-only-Guard erweitert. Kein Live-Supportversprechen, keine Cloud-/Rules-/Kontoänderung. Build und Restpunkte: [Android-Support](android-support-parity-2026-10-26.md).

- [x] Fehlenden Android-Nutzerchatkern lokal ergänzt: Home-/Settings-Einstieg, SDK-freie Verträge, accountgebundener Callable-/Liveadapter, eigene VM, Inbox/Profile/Anfragen/Threads/Senden/Block/Meldung/FAQ und foregroundgebundene Livefenster. Beide Plattformen mit MetadataChanges-Listenern gegen fehlende reine Serverbestätigung; iOS-Zeichenlimit auf Server-UTF16-Vertrag abgeglichen. Android Debug-APK und iOS-Debugbuild erfolgreich, Chat-/Shop-/Settingsstatik bestanden. Kein Deploy/Installation; Support/Owner-Moderation/Readkosten/Abnahme/übrige Screens bleiben offen. Siehe [Android-Messenger-Parität](android-messenger-parity-2026-10-26.md).

- [x] Betreiberfehler nach Textmigration konkret nachgewiesen: Genkit baut falsches `eu-aiplatform.googleapis.com`, HTTP 400. Fokussierten Text-REST-Transport mit offiziellem EU-Multiregionhost, ADC, vorhandenen Grenzen und Delta-Streaming ergänzt; 9 lokale Routen-/Transportfälle bestanden. Ausschließlich `generateAiText` erneut bereitgestellt, ACTIVE `generateaitext-00026-nuf` separat bestätigt (07:26 UTC). Kein Global-Fallback, keine zusätzlichen Providerläufe, 2-EUR-Gemeinschaftsreservierung unverändert. Echter Reply weiterhin vom Betreiber zu bestätigen. Details im [Transportnachtrag](vertex-text-migration-2026-10-26.md).

- [x] Nach separater Ownerfreigabe KI-Textmigration und 2-EUR-Gemeinschaftsreservierung lokal/emuliert geprüft (4+5 Fälle), ausschließlich `generateAiText` erfolgreich bereitgestellt und ACTIVE-Revision `generateaitext-00025-fex` separat bestätigt. Gemini 3.5 Flash-Lite/EU, 32k UTF-8-Kontext, 1024 Ausgabetokens, Minimal-Thinking, kein automatischer Textfallback, 0,03-EUR-Reservierung pro Request, maximal 66 angenommene Requests je UTC-Monat über alle Rollen. Keine neuen Preise/anderen KI-Deploys/Rules/Modellaufrufe. Erster echter Appreply und Agent-/Bildmigration offen. Siehe [Modellmigration und Kostenvertrag](vertex-text-migration-2026-10-26.md).

- [x] Erster iOS-Messengerumbau im Quelltext: nichtblockierende Oberfläche, Sende-/Ladezustände getrennt, serverbestätigtes Senden ohne zusätzlichen Reload, Verlauf unten und kontrolliertes Nachführen. SDK-freie Liveverträge, eigene Firebasebeobachtung und Vordergrund-/Navigationslebenszyklus; begrenzte Inbox-/Nachrichtenfenster und standardmäßig geschlossene, mitgliedschaftsgebundene Read-Rules. iOS-Build und statische Chatprüfung bestanden; genehmigte lokale Rulesfälle ausgeführt. Siehe [Umsetzung und Grenzen](messenger-realtime-and-ai-diagnosis-2026-10-26.md).
- [ ] Vor Echtzeitrollout: Read-/Reconnectkosten und App Check für direkte Firestorelistener, Geräte-/Mehrgeräte-/Offline-/Accountwechsel-/Listenerentzugsabnahme, Androidparität, neue App und gesonderter Rules-/Gate-Rollout. Direkte Listener unterliegen nicht den bisherigen Callable-Tageszählern. Kein vollständiger Messenger-/Kostenschutz behauptet.
- [x] KI-Ausfall lesend konkretisiert: Livefunktion vom 13.10., zwei aggregierte NOT_FOUND-Fehler für Vertex gemini-2.5-flash-lite; Google bestätigt Retirement 20.10.2026. Keine Prompts ausgegeben, kein Modellaufruf/Deploy. Modell-/Region-/Preis-/Guardmigration weiterhin offen, KI nicht als repariert markiert.

## Fortsetzung der Punkte vom 25.10.2026

- [x] Chat ohne Clientupdate: unabhängige Admission-/Setup-/Kontaktreads in derselben Transaktion parallelisiert, Limits/Auth/App Check/Löschbarrieren und Antwortverträge unverändert. Statische Syntax-/Chat-/Shopguards bestanden; gezielter Deploy `directChat` erfolgreich, ACTIVE-Revision `directchat-00002-jev` separat bestätigt. Keine funktionalen Tests/realen Nachrichten, keine gemessene Ladezeitverbesserung; Clientcall-Kette, US-Region und Kaltstart bleiben. Siehe [Chat-Serveroptimierung](direct-chat-server-latency-2026-10-25.md).

- [x] Nach ausdrücklicher Owner-Livefreigabe vorhandenen Nicht-Owner-KI-Tagesguard gezielt konfiguriert: `adminConfig/aiRuntime.costGuardEnabled=true`, `costGuardrails.dailyBurnCapMicros=100000`, atomarer Commit mit Versionsvorbedingung/Audit und erfolgreichem Readback am 25.10., 16:17 UTC. Keine Store-/Billing-/Rulesänderung, kein Functionsdeploy oder Modellaufruf. Schätzwerte, Owner-Ausnahme und großzügiger Fehlerfallback bleiben Einschränkungen; kein vollständiger 5-EUR-Schutz. Details im [Betriebskostenvertrag](owner-operating-cost-policy-2026-10-25.md).

- [x] Owner-Betriebsvorgabe zentral lokal hinterlegt: 5-EUR-Eigenzuschuss als Richtwert, keine garantierte Rechnungssperre, keine automatische Finanzierung aus Bruttoumsätzen, unbekannte Kosten nicht 0. Statischer Konfigurationsvalidator ergänzt. Noch keine Laufzeitanbindung, Warnung oder Cloudänderung; separater 15-EUR-Owner-KI-Guard unverändert. Siehe [owner-operating-cost-policy-2026-10-25.md](owner-operating-cost-policy-2026-10-25.md).

- [x] Abo-Sicherheitskern im Quelltext: positiver serverseitiger Preisfloor statt Nullschätzung, transaktionale Mengen-/EUR-Reservierung je bestätigter Monatsperiode, stabile Request-ID, erneute Vertrags-/Plan-/Lifecycleprüfung, private Ledger und explizites deaktiviertes Rolloutgate. Apple-Periodenstart aus verifiziertem Kaufdatum ergänzt. Vom Owner freigegebene 18 lokale + 8 lokale Firestore-Emulatorfälle bestanden; kein Provider-/Kauf-/Liveaufruf aus den Tests. Noch kein Deploy/Flag/Preiswechsel. Siehe [paid-ai-period-protection-2026-10-25.md](paid-ai-period-protection-2026-10-25.md).
- [ ] Vor Aktivierung: tatsächliche Modell-/Regionsmigration, verifizierte Routenpreise und Requestobergrenzen, konkrete Kundenkontingente/Bestandsmigration/UX, Google-/Stripeperioden, Proration/Reconciliation/Retention und Store-Kaufabnahme abschließen. Keine vollständige Abo-Freigabe aus dem Sicherheitskern ableiten.

- [x] KI-Abo-Preis-/Leistungsprüfung rein lesend: Apple DE Creator 4,99 EUR, Studio 9,99 EUR, angezeigte Erlöse dokumentiert; Google-Händlerkontosperre, leere Android-Produkt-IDs, tägliche statt monatliche Quoten, teilweise gleiche effektive Plangrenzen und veraltete Modell-Defaults als Freigabeblocker erfasst. Reproduzierbare Cent-Kalkulation mit ausdrücklich vorgeschlagenen Kostenannahmen; keine Preis-/Quota-/Storeänderung. Siehe [ai-subscription-price-audit-2026-10-25.md](ai-subscription-price-audit-2026-10-25.md).

- [x] Berichtserstellung und Billing-Quellenalter im Quelltext getrennt: Monatsbezug, Quellenzeit, fehlend/unbekannt/veraltet/gemeldet; fehlend ist nicht 0 EUR. Projektkosten und KI-Verbrauch getrennt. YouTube-Privatkonfiguration live nicht vorhanden, bestehender Blueprint nicht als fertige Appautomatik darstellen. Metadatenprüfung ohne BigQuery-Query/Ressourcenaktivierung. Siehe [catalog-and-briefing-freshness-2026-10-25.md](catalog-and-briefing-freshness-2026-10-25.md).

- [x] BADMEN — FULL SONG (`3ZJETr5N7f0`) mit Versionsvorbedingung live reversibel archiviert; öffentliche/Homeflags deaktiviert, aktive Abspiel-URLs unter `retiredSource` gesichert und geleert. Readback bestätigt. Andere BADMEN-Inhalte unverändert. Beide vorhandenen Adapter verwerfen URL-lose Karten auch für Owner. Seitenneuladung/Serverabgleich erforderlich; kein Gerätetest.
- [x] App-Ownerbriefing über fokussierten kanonischen Router direkt aus Firebase, ohne Activepieces-/KI-Aufruf. Owner-/Konto-/Datum-/Zielprüfung; Teamtext nur aus ausdrücklich freigegebenen Zusammenfassungen. Sechs ausgewählte Briefing-/KPI-/Gateway-Functions erfolgreich live aktualisiert, einschließlich früherer Künstler-/KPI-Datenkorrekturen. Keine pauschale Backendbereitstellung.
- [ ] Tatsächlichen neuen App-Bericht durch Owner abnehmen; aktuelle Billing-/Analyticsquellen, verifizierte Release-IDs, externe Activepieces-Flowausgaben und automatische Videoprüfung/Reuploadfreigabe weiterhin offen. Details: [briefing-and-badmen-live-fix-2026-10-25.md](briefing-and-badmen-live-fix-2026-10-25.md).

## Entfernte Videos und bestätigte Reuploads 2026-10-24

- [x] FAQ-Helfer: 15 kuratierte Fragen in gemeinsamer Quelle, generierte Swift-/Kotlin-Offlinekataloge, lokale Suche/Aufklappen und E-Mail-Handoff; iOS-Share. Bestehenden KI-FAQ-Default auf gemeinsame Faktenbasis umgestellt statt zweiten bezahlten Bot. Keine Livekonto-/Zahlungszusagen, kein Modell-/Activepieces-Aufruf durch lokale Hilfe. Nicht installiert/deployed; Owner-Live-CRUD und vollständige visuelle/Sprachparität offen. Siehe `faq-helper-2026-10-24.md`.

- [x] Supportunterhaltung im Quelltext: Nachrichten erst nach Übernahme, nur Requester/aktuell zugewiesener Bearbeiter, Reihenfolge/Pagination/Retry-ID/Sendelimits; iOS-Unterhaltung und zugewiesener Support-Arbeitsplatz. Nicht zugewiesener Owner liest keine Transkripte. Löschung entfernt Supportnachrichten vor Ticketkopf. Neun lokale Supportfälle und iOS-Build bestanden, kein Deploy/Installation/Push/echtes Live-Presence-System.

- [x] Erste separate Supportanfrage-/Zuweisungsschicht: iOS-Kontaktentry und Owner-Eingang, SDK-freie Verträge/Store, authgebundener Callableadapter, serverseitige Rollen-/Revisions-/Quotenprüfung, stabile Anfrage-ID, Löschintegration im Quelltext. Sieben Support- plus 17 bestehende lokale Chatfälle bestanden, iOS-Build erfolgreich. Gate aus, kein Deploy/Installation; noch kein Supportnachrichten-/Livekanal. Siehe `support-request-workflow-2026-10-24.md`.

- [x] Ownerbestätigter erster Chat-Liverollout: directChat/Moderation/Operations neu, deleteCurrentUserAccount gezielt aktualisiert. Freigaben und Limits 3.000/500 appweit, 200/50 je Konto atomar geschrieben und zurückgelesen; Support/Retention bestätigt. Endpunkt antwortet unauthentifiziert 401 statt 404. Keine Messages/Profil-/Löschaktionen ausgeführt, kein Store-/Rules-/Hosting-/Reminder-/Briefingrollout. Details `release/chat-first-rollout-2026-10-24.md`; echte Zwei-Konten-Geräteprüfung und Android weiter offen.

- [x] Kostenloser Textchat erhält Owner-Betriebssteuerung im Quelltext: eigener App-Check-/Ownerclaim-Callable für Status, revisionsgeprüfte Limitänderung und Pausieren mit Audit; iOS-Ansicht über Chatmoderation. Keine Freischaltung/Euro-Kostenzusage/Liveänderung. 17 lokale Tests bestanden; ergänzende Emulator-/Buildresultate unter `chat-owner-controls-2026-10-24.md`.

- [x] Nach ausdrücklicher Freigabe gezielte Chatprüfungen: 12 lokale Tests plus 5 Firestore-Emulatortests bestanden (Deduplizierung, finale Quotenkapazität unter Parallelität, Blockieren/Senden, Löschbarriere/Purger und Clientdeny auch mit Ownerclaim). Blockieren/Melden erhält separaten begrenzten Sicherheitspfad unabhängig vom normalen Tageskontingent. Kein Deploy/Cloudchat; Grenzen unter `chat-local-verification-2026-10-24.md`.

- [x] Rein lesender Live-Updateabgleich: Chatfunctions fehlen; Runtime-Freigaben/Chatlimits fehlen; aktueller Billingbeleg fehlt (vorhandener Snapshot April 2026); externer Musiklookup ist bereits false. Maskierter wiederverwendbarer Readiness-Reader ergänzt. Kein Deploy/Flowstart/Modellaufruf. Siehe `release/chat-briefing-update-readiness-2026-10-24.md`.

- [x] Originalbriefing ausgewertet: Auth-Anmeldungen nicht mehr als Appaktivität, unvollständige Orderstichprobe nicht als voller Umsatz, keine rohen Einzelkontodetails oder unbelegte Abo-/Betriebsfreigaben im Bericht. Korrigierte Firebasequelle hat Vorrang vor längerem Activepieces-Text; Fehler der kanonischen Quelle führt nicht zum ungeprüften Ersatz. Quellstand, kein Deploy; Backendsyntax und Briefing-Grenzen bestanden.

- [x] Nach Ownerbefund Briefing-Integritätskorrekturen im Quelltext: externe Artist-Namenssuche unabhängig von Altconfig deaktiviert, null/leere/Boolean-Billingbeträge nicht als 0, explizite EUR-Währung bei Projektsnapshots; Android-Teamfallback aus privatem/unbeschriftetem Text entfernt und laufende Workflows nicht als fertig dargestellt. Kein Deploy/Installation. Vollständiger Inhaltsaudit offen: `briefing-data-integrity-2026-10-24.md`.

- [x] Chat-Kostenadmission im aktiven Backendpfad verdrahtet: explizite runtime-sanitized globale/Konto-Tagesaktions- und Sendeversuchsgrenzen, transaktionales privates Tagesaggregat, ungültige Zähler fail closed. Keine produktiven Limits gewählt/geschrieben, kein Deploy. Betrieb und korrigierte Zugriffsschätzung: `chat-controlled-rollout-2026-10-24.md`.
- [ ] Chat-Livebereitstellung, Owner-Limitoberfläche, Android, Sicherheitskanal bei erreichtem Kontingent und funktionale Abnahme offen; neue Quoten sind kein Euro-Gesamtdeckel.

- [x] AP-Free-Kostenvertrag und dreistufiges Betriebs-/Kalkulationshandbuch ergänzt. SDK-freie Admission-/Deckungsbeitragsarithmetik lehnt unbekannte Kosten/Währung/Usage ab, berücksichtigt Lauf-/Parallelitäts-/Monatsgrenzen plus Reserve. Keine aktiven Limits verändert; Gateway-/Owner-UI-Anbindung und transaktionale Reservierung weiterhin offen. Siehe `automation/activepieces-operating-and-cost-handbook.md`.

- [x] Erste P0-Schicht: Reminder-Scheduler delegiert an injiziertes Deliverymodul, private transaktionale Versandreservierung, kein automatischer Nutzerabschluss nach Push und kein blindes Replay unklarer Versuche. Syntax und gezielter Quellguard; kein Deploy/Push/Funktionstest.
- [ ] Reminder-Deliveryqueue, Revision/Neuterminierung, Claim-Recovery, Kontolöschbereinigung und Client-Zustände weiterhin zwingende Rollout-Sperren. Begrenzter Legacy-Scan ist keine skalierbare fertige Queue. Siehe `reminder-delivery-foundation-2026-10-24.md`.

- [x] Owner-Briefing-Sharing: vorhandenes serverseitiges Erstellungsdatum auf iOS/Android anzeigen, von KPI-Quellzeit unterscheiden; WhatsApp-/Copy-/Share-Export mit Titel, Metadaten und Snapshot-Hinweis. Android-Fehler-/Leerantworten nicht teilbar. Keine neue KI, keine Listener, kein Cloud-/Activepieces-Deploy. Kosten-/Realtimevertrag unter `automation/owner-live-data-cost-contract-2026-10-24.md`.
- [ ] Echter accountgebundener Owner-Livestatus, kanonische deduplizierte KPI-Aggregation, geprüfter Activepieces-Tarif und serverseitig erlaubnisbegrenzte Live-Link-Ansicht bleiben offen; Textnachrichten in WhatsApp aktualisieren sich nicht nachträglich.

- [x] Chat-404 am konfigurierten öffentlichen Endpoint rein lesend bestätigt (24.10.2026). iOS unterscheidet fehlenden Dienst von nicht gefundenem Kontakt und zeigt verständliche Dienst-/Anmelde-/Limit-/Timeoutmeldungen. Initialer Fehler führt nicht in die Profilanlage. Keine Cloudbereitstellung, keine Aktivierungsflags, keine Gesprächsdaten gelesen/geändert. Swift-Parse und statischer Chat-Guard bestanden; funktionale Fehlerpfade nicht getestet.

- [x] iOS-Chat-Einstieg zusätzlich als beschriftete Home-Zeile direkt unter dem Hero eingebunden; vorhandene Inbox-/Loginroute wiederverwendet, keine erfundenen Ungelesen-/Zustellungsanzeigen. Kein Serverflag verändert und keine Cloudfreischaltung. Statischer Chat-Guard und Swift-Parse bestanden; keine Funktionstests.
- [ ] Nutzerchat bleibt ein eigener Fertigstellungsschritt: Serverrollout/-freigabe samt Moderation/Löschung, Android-Oberfläche, Push und funktionale Abnahme sind nicht durch den sichtbaren Einstieg erledigt. Siehe `direct-chat-2026-10-17.md`.

- [x] SDK-freie Verfügbarkeitspolicy an die Syncvorschau angeschlossen: unbekannte Provider-/Netzfehler, wiederholt nicht auflösbare IDs mit mindestens 24 Stunden Abstand, privat/nicht gelistet, Embed-Sperre und wieder verfügbar unterscheiden. Keine automatische Sichtbarkeitsänderung oder Löschung.
- [x] Separater Reupload-Plan mit expliziter Alt-ID/Version, frischem Draft-Fingerprint und zu erhaltender Werk-/Song-/Creditidentität. Maximal 30 Statusänderungsvorschläge/Lauf zusätzlich reserviert, gleiche Metadatenabrufe statt neuer Providerkosten. [Vertrag und Grenzen](youtube-removal-and-reupload-lifecycle-2026-10-24.md).
- [ ] Persistenter versionsgeprüfter Status-/Ersetzungswriter, autorisierte Ownerentscheidungen, Kundenzustände, Runtime-/Kosten-/Mehrgeräteabnahme weiterhin offen. Keine Liveänderung/Installation und keine funktionalen Tests.

## Kostenbegrenzte Upload-Freigabe: erste Backend-Schicht 2026-10-24

- [x] Fünf getrennte Syncmodule: SDK-freie Regeln, offizieller begrenzter API-Transport, Vorschauplan, transaktionale Tagesreservierung und private Create-only-Entwürfe. Default aus; ein gemeinsamer Tageslauf, 20 API-Anfragen/30 Entwürfe und separate 30 Freigabeversuche pro UTC-Tag vorgesehen. Keine automatische Veröffentlichung/Archivierung, keine KI oder Videodateien.
- [x] Kosten-/Freigabevertrag mit Quota-/Operationsszenarien, separaten Firebase-Kosten und ausdrücklich fehlender Euro-Garantie dokumentiert: [youtube-sync-cost-and-approval-2026-10-24.md](youtube-sync-cost-and-approval-2026-10-24.md). Gezielte statische Grenzen ergänzt.
- [ ] Noch nicht exportiert/aktiv: Ownerendpunkte/Autorisierung, begrenzte persistente Orchestrierung, Freigabe-/Ersetzungstransaktionen, native iOS-/Android-Owneroberflächen, Runtime-/Billing-/Mehrgeräte-Abnahme und realer Tarif-/Kontingentabgleich. Kein Deploy/Installation und keine neuen Provideraufrufe aus den Syncmodulen.

## Rein lesender Videolink-Abgleich 2026-10-24

- [x] Authentifizierter öffentlicher Katalogabgleich: 88 öffentliche Dokumente, 84 YouTube-Verweise. 81 oEmbed-Metadatenantworten erfolgreich; BADMEN Full, BADDEST Part 01 und LIFESTYLE Hook liefern oEmbed 404 und auf der Watch-Seite „Video nicht verfügbar“. Andere BADMEN-Clips/Song-Eintrag nicht gleichgesetzt. Frühere anonyme 403-Auflistung umgangen durch berechtigten CLI-Lesepfad, ohne Rulesänderung.
- [ ] Reversibles Ausblenden und bestätigter Reupload-Link separat freigeben. Keine Liveänderung/Installation aus dem Check. Bericht: [public-video-link-audit-2026-10-24.md](public-video-link-audit-2026-10-24.md).

## Gerätefeedback: Main Artists, Markenlink und KI-Löschung 2026-10-24

- [x] Adnan/J3r-ry bleiben Main Artists statt öffentlicher Doppelanzeige unter Kollabos; gespeicherte Informationen/Rollen unverändert. Topracks bestätigten Highlightclip lokal normalisiert. Home-ZweiZwei-Link von JANNOs Artist Page entkoppelt, beide Plattformen.
- [x] KI-Sessionlöschung in servergelesene 200er-Seiten aufgeteilt, Auth-/Abbruchprüfung und alte UUID-Schreibweisen berücksichtigt; Sessionköpfe zuletzt löschen. Keine tatsächlichen Nutzerchats gelöscht. Android-Kotlin und vollständiger unsignierter iOS-Debug-Build erfolgreich; Sourceguard ergänzt.
- [ ] Konkrete Laufzeitursache der gemeldeten Löschmeldung, mehrgerätefeste Löschmarker, aktuelle Social-/Inhaltsmigration und neue Geräteinstallation offen. Details: [artist-placement-home-and-history-fixes-2026-10-24.md](artist-placement-home-and-history-fixes-2026-10-24.md).

## Portfolio-Discovery und gemeinsame Raumtiefe 2026-10-24

- [x] Kollabo-Suche sowie extrahierte native Portfolio-Komponenten in iOS/Android: explizite öffentliche Zuordnung, deduplizierte YouTube-IDs, Werksuche, Treffer/Reset, leere Credits separat von leeren Suchtreffern. Vier Clips initial und jeweils vier weitere lokal einblenden; kein neuer Firebase-Abruf. Bestehende Einzel-/Socialaktionen erhalten.
- [x] Gemeinsame Atmosphären mit fünf abgeglichenen Horizont-/Vordergrund-Tokens ergänzt, ohne zusätzliche Medien/Timer. iOS-Kontrast-/Transparenzfallback; entsprechende Android-Systemanbindung offen. Vollständiger unsignierter iOS-Debug-Build und Android-Release-Kotlin erfolgreich; gezielter Portfolio-/Tokenguard ergänzt.
- [ ] Vollständige Live-Werkinventur, stabile Personen-/Credit-IDs, appweite visuelle/Performance-/Accessibility-Abnahme und echte Player-Rückkehr offen. Kein Deploy oder Installation. Details: [portfolio-discovery-and-spatial-depth-2026-10-24.md](portfolio-discovery-and-spatial-depth-2026-10-24.md).

## Betreiberangaben und Credit-/Pseudonymgrenzen 2026-10-24

- [x] Owner-bestätigten Betreibernamen in lokalen Legal-/Rechnungsdefaults und Editor-/Kontakttexten beider Plattformen korrigiert; alte exakte Standardwerte nur zur Migrationserkennung erhalten. Keine bestehenden Rechnungen oder Live-Konfigurationen geändert.
- [x] Lokale KI-Hilfetexte verweisen für Betreiberangaben auf aktuelles Impressum; keine öffentliche Pseudonymauflösung, Produktion getrennt von Nicma-Mix/Master und Rechtezuordnung. Neue statische Konsistenzprüfung; Android-Release-Kotlin, vollständiger unsignierter iOS-Debug-Build und gerätefreie Prüfungen bestanden.
- [ ] Rechtliche Livefreigabe, Geschäftsanschrift/Rechtsform, Steuerkennung, werkbezogene Credits/Nutzungsrechte und Anonymitätsprüfung weiterer Datenquellen offen. Keine Zusage „rechtssicher“. Details: [legal-identity-and-production-boundaries-2026-10-24.md](legal-identity-and-production-boundaries-2026-10-24.md).

## Personen, Werke und räumlicher Gesamtvertrag 2026-10-24

- [x] Aufklappbare explizit zugeordnete YouTube-Werkauswahl pro Kollabo in iOS/Android; bestehende Social-/Einzellinkaktionen erhalten. Namenvergleich ist noch kein stabiler Personen-ID-Vertrag. Vollständiger iOS-Debug-Build, Android-Release-Kotlin und statische Guards bestanden.
- [x] Rein lesendes öffentliches Kollabo-Inventarskript und appweiter Inhalts-/Raumvertrag ergänzt: [universe-content-and-spatial-experience-2026-10-24.md](universe-content-and-spatial-experience-2026-10-24.md).
- [ ] Vollständige aktuelle Liveinventur: Videoauflistung antwortet HTTP 403. Keine Berechtigungen geändert; fehlende Socials/Produktionscredits nicht erfunden. Stabile Personen-/Rollenbeziehungen, appweite räumliche Umsetzung und visuelle Abnahme bleiben offen. Keine Liveänderung/Installation.

## Medienfluss und Katalogqualität 2026-10-24

- [x] Zusammenhängendes iOS-/Android-Medienpaket: validierte YouTube-Links, tatsächlicher Android-App-Referer, Lade-/Fehler-/Langsamzustände, manuelles Neuladen und Rückmeldungen außerhalb des Players. Android-Katalog deutsch/englisch lokalisiert, Treffer/Videozahlen pluralisiert, Formatfilter umbrechend; horizontale Künstlerleiste erhalten. Hörproben-Buffering auf Android mit begrenztem Wartezustand. Details: [media-flow-quality-2026-10-24.md](media-flow-quality-2026-10-24.md).
- [x] Android-Release-Kotlin, vollständiger unsignierter iOS-Debug-Build und gerätefreie statische Qualitätsprüfungen erfolgreich. Keine funktionalen Tests, Installation oder Liveänderung.
- [ ] Echte Wiedergabe, Netzwechsel, Hintergrund/Rückkehr, große Schrift und Anbieterbeschränkungen abnehmen. Webdokument geladen bedeutet nicht Video abspielbar; Android-Positionswiederherstellung und vollständige App-Parität bleiben offen.

## Pausenstand 2026-10-16

### Plattformangleichung 2026-10-20

- [x] Optionalen verschlüsselten Android-Kontakt-/Adressentwurf mit bestätigtem Speichern/Übernehmen/Löschen, Kontoabgrenzung und eingeklapptem Einstieg ergänzen; Kontoänderung leert Formular, Profilupdates überschreiben keine laufenden Eingaben mehr. Keine Zahlungsdaten/Liveänderung. Release-Kotlin/Gesamtstatik bestanden; iOS-UI-Vertragsabgleich, Lokalisierung und Laufzeitabnahme offen.

- [x] Normalen Android-Warenkorb vor Checkout verschlüsselt je Gast/Konto sichern; serverseitige Katalogrekonstruktion bei Start/Kontowechsel, generationengebundener Restore, keine stille Teilwiederherstellung. Gastmerge ohne Mengensummierung, Retry/Verwerfbestätigung, Bestellstart bei unsicherer Sicherung sperren. Release-Kotlin/Gesamtstatik bestanden; keine Liveänderung, Formularpersistenz und Laufzeitabnahme offen (android-cart-persistence-2026-10-22.md).

- [x] Checkout-Auswahl (Produkt-/Varianten-ID, Farbe/Größe/Menge) atomar mit Anfrage vor Netzstart sichern; nach bestätigt unbezahltem Abschluss aus Serverkatalog mit Preis-/Währungs-/Bestandsprüfung wiederherstellen, gefüllten Warenkorb nicht überschreiben. Explizites Verwerfen nur nach terminalem Servernachweis. Gewöhnlicher Warenkorb vor Checkout/Formulare weiterhin nicht persistent. Erste Shell-Routenaufnahme dokumentiert, vollständiges P0 offen.

- [x] 22.10.: Android-Checkoutreferenzen verschlüsselt/kontogebunden und atomar vor V2-Start sichern; offene Vorgänge sperren Neubestellungen, Server-Recovery/Owner-/Session-Abgleich und bestätigter Abschluss nicht angenommener Anfragen. Rücksprünge sind kein Zahlungs-/Stornonachweis. Recoverykarte auch ohne Warenkorb; gezielter Sourceguard. Kein Deploy/Livekauf; vollständige Auswahlpersistenz, Backendkompatibilität und Provider-/Prozessabnahme offen (android-checkout-reference-recovery-2026-10-22.md).

- [x] 22.10. größerer Ownerblock: zusätzliche einzelne Varianten anlegen (stabile Entwurfs-IDs/SKUs, Preis0/Verkauf aus, alte IDs/Finanz-/Bestandswerte erhalten, 200er-Limit, keine persistierten Varianten löschen); fehlende Größentabellen explizit leer strukturieren und Tabellenänderungen separat zurücksetzen. Neuer Wartungsgrenzen-Guard im Gesamtcheck. Gesamte Statik und Release-Kotlin bestanden, keine Liveänderung. Visuellen Betreibercheck von funktionaler/offener versionsbezogener Abnahme trennen; parity-functional-status-2026-10-22.md.

- [x] Musik-Discovery auf Android mit iOS-Sechserseiten für Künstlerleiste und Suche, nativer Einrastbewegung, Positionsreset und Auswahlhäkchen ergänzen; Song-/Videozuordnung unverändert. Kotlin-Release/Designguard bestanden, Sicht-/Bedienabnahme offen.

- [x] Android-Profilkopf inhaltsgetrieben statt fester Höhe, Mindesthöhe286/Innenabstand22/Avatar96 und iOS-Identitätsabstand44; Status, Avatar/Identität und soziale Links bei großer Schrift stapeln, Bio ohne Zweizeilengrenze. Kotlin-Release bestanden, Sichtabnahme weiterhin offen.

- [x] 22.10.: Android-Profilgalerie auf acht Medien je Seite wie iOS begrenzen, Konto-/Listenwechsel setzt Seite zurück; Profilkopf Normalhöhe286 und mehr Platz bei großer Schrift, Nutzername nicht mehr einzeilig erzwungen. Adaptive Identity-Anordnung und visuelle Abnahme bleiben offen.

- [x] 22.10.: Bestehende Android-Größentabellen in Ownerpflege bearbeitbar: Maße je Größe, Hinweis/Prüfdatum, gemeinsame cm-Validierung vor Speichern und Adapterprüfung in Konflikttransaktion. Keine erfundenen Maße/automatischen Prüfdatumsänderungen. Release-Kotlin/Shopguard bestanden; Tabellenanlage und Geräteabnahme offen, keine Liveänderung.

- [x] 21.10.: GitHub-main 50c151cf wegen fehlendem externem Projektlaufwerk in separatem lokalem Checkout wiederherstellen; keine alten Dateien überschrieben. Android-Titelbildübersteuerung in Ownerpflege sichtbar machen, Galeriebild als Titel auswählen oder zum ersten Galeriebild zurückkehren. Explizites Speichern/Konfliktprüfung bleiben; keine Liveänderung.

- [x] Android-Produktgalerie zusätzlich zu Variantenbildern: Fotopickerupload, Vorschau, Reihenfolge/Zuordnungsentfernung, Acht-Bild-Limit, ausdrückliches Speichern mit Konfliktprüfung. Beide Firebase-Bildarrayfelder synchron, separates Titelbild bleibt erhalten. Keine Liveänderung; Uploadbereinigung und Funktionsabnahme offen.

- [x] Android-Pieceentwürfe mit Farb-/Größenmatrix, stabilen IDs/SKUs und create-only-Transaktion anlegen; Preis null und sämtliche Verkaufs-/Sichtbarkeitsflags aus. Bestätigte revisionsgeprüfte Archivierung ohne Datenlöschung; Variantenbildreihenfolge und Zuordnungsentfernung im Entwurf. Keine Liveänderung. Private Kalkulation/Produktbilder/Publikationsprüfung und Vollparität offen; Release-Kotlin/Shopguard bestanden.

- [x] Android-Variantenbilder per Systemfotopicker hochladen: vorhandenen serverseitigen Asset-Slot-Adapter wiederverwenden, Vorbereitung auf IO-Dispatcher, Produkt-/Varianten-/Kontobindung, Acht-Bild-Grenze und Vorschau. Explizites Katalogspeichern nötig. Release-Kotlin/Shopguard bestanden; kein echter Upload. Verwaiste Draftdateien/Bildreihenfolge/Produktbilder und Funktionsabnahme offen.

- [x] Android-Kategorieneditor: ausgeblendete Entwürfe anlegen; Name, Untertitel, HTTPS-Bild, Sortierzahl und Entwurfssichtbarkeit pflegen. Create-only-/Originalvergleich, beständige IDs/Slugs, Fehlerversuch behält Entwurf und Verwerfbestätigung. Ausblenden sichtbarer Kategorien/Löschen mangels sicherem Referenzprotokoll gesperrt; keine Liveänderung. Release-Kotlin/Shopguard bestanden.

- [x] Android-Einstellungsnavigation wie iOS als Bereichsmenü mit Erklärung statt drei horizontalen Segmentflächen; konten-/rollenabhängige Optionen und DE/EN. Katalogeditor: „Zurück zum Bestand“ nach Verwerfen schließt nicht mehr die gesamte Pflege. Visuelle und funktionale Abnahme offen.

- [x] Android-Ownerpflege: echte servergelesene Kategorieauswahl und kanonische categoryId-Zuordnung mit Unsaved-Änderungsstatus; Kategorieexistenz und Sichtbarkeit bei sichtbarem Piece in derselben Produkttransaktion lesen. Kategorieanlage/Reihenfolge/Archivierung weiterhin offen; keine Liveänderung.

- [x] Android-Pflege bestehender Varianten ergänzen: einzeln aufklappbare Farbe/Größe/SKU/HTTPS-Bildreferenzen, stabile IDs und unveränderte Preis-/Bestands-/Verkaufsfelder; doppelte Kombinationen/lokale SKUs und Konflikte ablehnen. Kotlin-Release/Shopguard bestanden; keine Liveänderung. Uploads, Variantenanlage, Kategorien und private Kalkulation bleiben offen.

- [x] Android-Katalogpflege beginnen: paginierter durchsuchbarer Serverbestand, Farb-/Varianten-/Bildzahlen, Produktname/Beschreibung mit Transaktionskonfliktschutz bearbeiten. Separater Adapter, kontogebundenes ViewModel und Dialoglebensdauer; Owner-Rules bleiben Autorität. Keine Liveänderung, vollständiges CRUD/Varianten/Bilder/Kategorien/Privatkosten weiterhin offen.

- [x] Android-Videoseitenreihenfolge an iOS angleichen: Filter/Player/Filmauswahl vor Rechner; Equipment und Kooperationen standardmäßig eingeklappt, Heroaktionen öffnen Zielbereiche. Filmauswahl klappt zu und aktualisiert Player statt direktem externem Ziel. Hero-/Zeilendetails und Wiedergabeabnahme bleiben offen.

- [x] Tatsächlich vorgeschalteten Android-Altmusikhub entfernen: Musik öffnet direkt den Katalog, Artist-/Studiorückkehr dorthin, Studioaktion sichtbar. Discoveryüberschrift/Akzent und adaptive Fokusaktionen angleichen; Videofilmliste separat einklappbar mit sichtbaren Filtern und datenbasierten Kategorien. Künstlerkatalog-Kategoriefilter ergänzen. Kotlin-Kompilierung statt Funktions-/Sichtabnahme.

- [x] Android-Arrival aus großem Composition Root als eigene Komponente nach iOS-Hierarchie aufbauen: identische Kerntexte, Logo-Luminanzmaske, Home und drei direkte Ziele, große Schrift/Scroll. Alte Landing-Implementierung entfernen. Musik-Masthead aus Konfiguration, Artistbild-Fallback und markenkonforme Aktionen angleichen. Kotlin-Releasekompilierung; visueller Vergleich und Gesamtparität bleiben offen.

- [x] Vorhandene Firebase-Farbbilder lesend bestätigen und Vorschau von Größen-/Kaufprüfung trennen: iOS sofortige Farbvorschau, Android-Variantenbildmodell/Mapping und Detail-/Vollbildgalerie ergänzen. Swift-Syntax, Release-Kotlin und Shopguard bestanden; iOS-Vollbuild, Geräteabnahme und Veröffentlichung offen. Keine Firebaseänderung.

- [x] Android-Build auf externem macOS-Volume gegen AppleDouble-Klassendateien absichern: generierte Subprojekt-Artefakte liegen unter ~/Library/Caches/SkyOS/gradle-builds mit checkout-spezifischem Schlüssel statt auf /Volumes. Vorhandene Quelldaten/alte Buildordner bleiben unverändert. Gradle-Sync in Studio erforderlich; keine Funktionsabnahme daraus ableiten.

- [x] Android-Benachrichtigungseinstellung wie iOS als echte Systemstatuskarte statt simulierter App-Schalter darstellen; separate wertbasierte Komponente, DE/EN-Texte und mindestens 48-dp-Aktion zu Android-Einstellungen. Bestehender Resume-Abgleich bleibt erhalten; einzelne Kanalzustände werden nicht als geprüft behauptet. Geräteabnahme offen.

- [x] iOS als verbindliche visuelle/funktionale Referenz festhalten; Screen-/Bereichsledger in platform-parity-2026-10-20.md.
- [x] 15 gemeinsame Layoutwerte ausrichten und statischen Vertragscheck ergänzen; Android-Eintritts-/Status-/Dockdauer angleichen.
- [x] Android-Musik-/Artistkatalog mit Firebase-Metadaten, Preview und Clipauswahl ergänzen; doppelte Songliste entfernen und veraltete Artistantworten abfangen.
- [x] iOS-Artist-Rail, Fokuskarte und kompakte Songzeilen in Compose ergänzen; Home-Reihenfolge und nummerierte Einzelaufklappung mit Studio-/Merchzielen angleichen. Aktueller Kotlin-Releasequelltext kompiliert.
- [x] Android-Video-Katalogfelder in Create/Edit bis Firestore verdrahten; Songauswahl, sechs Filterdimensionen einschließlich Suche und Sechserseiten für Kundenkatalog, Sechserseiten für Owner-Bibliothek. Visuelle/Funktionsabnahme offen.
- [x] Android-Shopauswahl an iOS angleichen: alle Farben vor Größen anzeigen, keine erfundenen Standardgrößen, explizite Größenwahl bei Farbwechsel, Menüfelder statt horizontaler Chiplisten und positiver Preis vor Warenkorbaktion. Kotlin-Releasekompilierung und gezielte statische Guards bestanden; keine Zahlungs-/Geräteabnahme.
- [ ] Aktuellen Release-Build, APK-Signatur, visuelle Hell-/Dunkelabnahme und sämtliche weiteren Bereiche abschließen. Keine Gesamtparität behaupten.
- [x] Android-Shop: Suche, Sechserseiten und eingeklappte redaktionelle Auswahl; Katalog auch bei pausiertem Shop sichtbar, Kauf bleibt gesperrt. Galerie als eigene 390-dp-Komponente, Name/Preis darunter und Käuferauswahl direkt anschließend. Bereitschaftsmeldung an dieselbe gültige Auswahl wie Warenkorbaktion binden. Release-Kotlin und statische Shop-/Designguards bestanden; keine visuelle oder funktionale Abnahme.

### Gesamtapp: Verlässlichkeitsblock 2026-10-17

- [x] KI-History-Präsentation auf Source-gefilterte 12-/60-Fenster und explizite Cursorseiten umstellen; ausgewählten Chat gezielt in 30er-Seiten lesen, Konten-/Auswahlgenerationen und serverbestätigte Cursor. Bot/Agent teilen Window/Ladekomponente, partielle Cache-Merges statt Löschannahmen; drei Indexdefinitionen nur lokal ergänzt.
- [x] Codec, SDK-freie Verträge, Anzeigeadapter und Wartung separieren; Migration mit zwei begrenzten Existenzprüfungen und vollständige Pruning-Scans pro Adapter/Konto/Quelle/Retention für 15 Minuten zusammenfassen. Keine globale Firebase-Kostenobergrenze.
- [ ] KI-Cursor-/Offline-/Kontowechsel-/Mehrgeräte-Abnahme, Indexrollout vor Clientfreigabe, paginierte konfliktfeste Wartung, Lösch-Tombstones und Android-Parität. Details: ai-history-window-2026-10-17.md.
- [x] Anschlussblock: persistente iOS-UUID bis Backend, atomare Request-/Order-/Finanz-/Bestandszuordnung, unveränderliche Stripe-Eingaben und stabiler Provider-Wiederholungsschlüssel, separater Recovery-Callable im Quelltext. Kein Deploy oder Zahlungsnachweis.
- [x] Alte Clients ohne Anfrage-ID kompatibel behandeln, Account-Cleanup für private Zuordnungen verdrahten und neue Module statisch schützen. Android erhält dadurch noch keine persistente Request-ID.
- [x] V2-Checkout mit eigenem Endpunkt ohne Legacy-Fallback und ausdrücklichem terminalem Abschluss noch nicht angenommener Anfragen ergänzen; gleiche Request-Transaktion sperrt verspätete Starts. Native Freigabe nur nach gebundenem Servernachweis, keine Stornierung vorhandener Bestellungen. Nur Quelltext, kein Deploy.
- [ ] Abschluss-/Start-Transaktionsrennen, Antwortverlust, Altversion/Backend-Rollback und vorhandene Bestell-/Finanzdaten funktional abnehmen; V2 vor Clientfreigabe separat deployen.
- [ ] Parallel-/Crash-/Webhook-/App-Check-/20h-/Schlüsselwechsel-Abnahme und gezielter Backendrollout; alte/unbekannte Vorgänge und gecachte Providerfehler können weiterhin Support brauchen.

Anschlussdetails: [checkout-request-recovery-2026-10-17.md](checkout-request-recovery-2026-10-17.md).

- [x] KI-History-Listener: gemeinsamen Accumulator für beide Listener stark halten, statt ihn nach Methodenrückkehr zu verlieren; Live-Sync weiterhin nicht funktional abgenommen.
- [x] Kontoindividuelle Warenkorb-/Checkout-Sicherung in separatem Keychain-Adapter und Resume-Store ergänzen; minimales versioniertes Auswahlformat, Intent vor Netzwerkrequest, kein lokaler Zahlungsnachweis.
- [x] Server-Order-/UID-/Session-Abgleich, bestehende Session wiederöffnen, explizite Wiederherstellung erst nach expired/failed und direkten Bestelleinstieg implementieren. Browser-Abbruch ist keine Stornierung.
- [x] Betroffenen Checkout-Button und Bereitschaftstexte an offene/unklare Vorgänge anbinden; gezielten Reliability-Guard in lokalen/CI-Statik-Einstieg aufnehmen.
- [ ] Implementierte Request-ID/Idempotenz sowie KI-History-Lese-/Indexvertrag funktional abnehmen; weitere Sicherheits-/Zahlungsabnahme, Wartungskonflikte, Übersetzungen und Android-Parität.

Verhalten und wesentliche Restgrenzen: [core-reliability-2026-10-17.md](core-reliability-2026-10-17.md).

### Nutzerchat-Erstfassung 2026-10-17 — nicht freigeschaltet

- [x] Messenger-Vorbilder recherchieren und native iOS-Inbox mit Home-Icon, exakten Chatnamen, Kontaktanfragen, Textunterhaltung, Blockieren/Melden und begrenzter Pagination implementieren.
- [x] Modularen App-Check-erzwungenen Backend-Callable mit Teilnahmeprüfung, Quoten, Idempotenz und Kontolösch-Barrieren verdrahten. Keine Client-Firestore-Freigaben.
- [x] Owner-Moderationsliste/-Detail mit begründeter, revisionsgeprüfter Entscheidung und Chatkontosperre im Quelltext ergänzen; keine allgemeine private Inbox für Owner.
- [x] Chatdatenbereinigung mit begrenzten Transaktionspaketen in serverseitige Kontolöschung verdrahten; Chatkopf zuletzt, Operationsbindung und Lease-Erneuerung, keine tatsächliche Löschung ausgeführt.
- [x] Chat-Modulguard in statischen lokalen/CI-Prüfeinstieg aufnehmen und signierten iOS-Debugstand kompilieren. Kein Funktions-/Sicherheitsnachweis.
- [ ] Moderation/Löschung funktional abnehmen, Support-/Entsperr- und Aufbewahrungsprozess einschließlich gemeinsamer Verlaufslöschung bestätigen; alle drei Freischaltungsflags bleiben aus.
- [ ] Ungelesen, Push, automatische Aktualisierung, Übersetzungen, Android-Parität und funktionale/Sicherheits-/UI-Abnahme. Keine Livezustellung/E2EE behaupten.

Vertrag, Quellen und Rolloutgrenzen: [direct-chat-2026-10-17.md](direct-chat-2026-10-17.md).

### Gerätefreier Qualitätsdurchgang 2026-10-17

- [x] Sechs Modul-/UI-Guards, alle 39 produktiven Backend-JS-Dateien, zehn Strings-Dateien, Privacy-Manifest und Brand-Microcopy statisch prüfen.
- [x] Integrierten signierten iOS-Debugstand und unveränderte Android-/Shared-Kotlinquellen kompilieren; keine Funktionstests.
- [x] Checkout-Rückkehr mit gestarteter Bestellung korrelieren und konfliktfreie lokale Warenkorbwiederherstellung ergänzen.
- [x] Alle hinterlegten Farben zeigen, passende Größen nach Farbe anbieten und explizite Größenwahl verlangen.
- [x] Falsche Erfolgsmeldung vor Warenkorbmutation beseitigen; Bestätigung und Checkout-Leiste modularisieren und für große Schrift vorbereiten.
- [x] Einheitlichen statischen Prüf-Einstieg und erweitertes Backend-Syntaxparsing in Hygiene-CI hinterlegen; keinen CI-Erfolg daraus ableiten.
- [ ] Persistente Checkout-Wiederaufnahme, Nutzerchat, weitere Modularisierung, Android-Parität und serverseitige Katalogpagination.
- [ ] Funktionale/Sicherheits-/Sandboxprüfungen nach Testfreigabe sowie gezielte Cloud-/Store-Schritte und Betreiberabnahme.

Aktueller Nachweis und Grenzen: [device-free-quality-2026-10-17.md](device-free-quality-2026-10-17.md).
Ältere Pausen-/Sicherungsnotizen darunter sind zeitgebundene Historie, keine aktuelle Releasefreigabe.

### Musikeinstieg 2026-10-17

- [x] Artist-Auswahl vorziehen, Fokusdarstellung kompakter machen und zugeordneten Katalog direkt im Musikeinstieg anbieten.
- [x] Direkte Playeraktion mit echten Vorschauen, aufklappbaren Begleitclips, Song-/Clipsuche und Formatfilter als wiederverwendbare Komponenten umsetzen.
- [x] Öffentlichen Kataloglistener beim Artistwechsel wiederverwenden; Artistkontext vor Anzeige prüfen und Hintergrundbeobachtung bei Artist-Sheet pausieren.
- [ ] Visuelle/funktionale Betreiberabnahme; serverseitige Katalogpagination, globale Songsuche, Playback-Koordination und Android-Parität bleiben offen.

Details: [music-entry-experience-2026-10-17.md](music-entry-experience-2026-10-17.md).

### Musik-/Medien-Recovery 2026-10-17

- [x] Wiederholen bei Songlistenfehler und beschriftete Spotify-Alternative ohne Hörprobe ergänzen.
- [x] Preview-URL-Prüfung zentralisieren, Start-Timeout und Schutz vor alten Player-Ende-Callbacks ergänzen.
- [x] Artist-Hörprobe beim Öffnen verknüpfter Katalogvideos stoppen; YouTube-Hinweise/Reload DE/EN verbessern.
- [ ] Betreiberabnahme von Titelwechsel, schlechter Verbindung, Videowechsel und großen Schriftgrößen; appweiter Player-Koordinator weiterhin offen.

Details: [media-flow-quality-2026-10-17.md](media-flow-quality-2026-10-17.md).

### Forschungsbasierte UI-Arbeit 2026-10-17

- [x] Aktuelle Google-/CHI-2026-, Apple-, W3C- und ergänzende Verlagsquellen recherchieren; Aussagekraft und Grenzen getrennt dokumentieren.
- [x] Home-Schnellnavigation vor Leistungsübersicht platzieren und verzögerte Navigationseinblendung entfernen.
- [x] Gemeinsame Zielkarten in eigene Komponente/Tokens modularisieren, erhöhten Kontrast/deaktivierte Darstellung ergänzen.
- [x] Druckeffekte bei Reduce Motion ohne Skalierung und Verschiebung darstellen; statische Komponentenprüfungen erweitern.
- [ ] Betreiberabnahme der Navigation und Barrierefreiheitszustände; nachfolgende Musik-/Shop-/Chat-Flows anhand expliziter Kriterien prüfen.

Recherche, Entscheidungen und Abnahmekriterien: [ux-research-and-implementation-2026-10-17.md](ux-research-and-implementation-2026-10-17.md).

### Qualitätsdurchgang 2026-10-17: Einstellungen

- [x] Irreführenden Push-Schalter durch differenzierten iOS-Berechtigungsstatus und explizite Aktionen ersetzen.
- [x] Berechtigungsadapter aus AppServices ausgliedern; Anfragesperre, Fehlerdarstellung, Refresh bei Rückkehr und Schutz vor veralteten Antworten ergänzen.
- [x] Redundantes Push-Badge entfernen, Design-/Konto-Beschriftungen DE/EN lokalisieren und responsive Infozeile für große Schrift ergänzen.
- [ ] Visuelle und funktionale Geräteabnahme einschließlich iOS-Rückkehr und tatsächlicher Pushzustellung durch Betreiber.

Details und anschließende Screen-Prüfbereiche: [settings-quality-pass-2026-10-17.md](settings-quality-pass-2026-10-17.md).

### Anschlussarbeit: öffentlicher Artist-/Song-/Videokatalog

- [x] 36 vorhandene Medieneinträge über stabile Song-IDs zuordnen und Firebase-Readback prüfen; keine Rollen-/Artist-Seitenänderungen.
- [x] iOS-Artist-Seiten um aufklappbaren Song-/Videokatalog, begrenzte sichtbare Gruppen, Lade-/Fehlerzustände und YouTube-Wiedergabe ergänzen.
- [x] Songfilter und bestehende Song-Auswahl in der Owner-Metadatenpflege implementieren; signierter Debugbuild erfolgreich, keine Funktionstests.
- [x] Source-Regeln um importierte YouTube-Metadaten ergänzen; bestehende Admin-/Owner-Grenzen beibehalten.
- [ ] Regelkorrektur separat prüfen und gezielt veröffentlichen, native Owner-Bearbeitung und Wiedergabe vom Betreiber abnehmen lassen.
- [ ] Anschließenden Store-Build erstellen/hochladen; bereits eingereichtes 1.0.5 (10053) unverändert lassen.

Details: [artist-song-video-links-2026-10-16.md](artist-song-video-links-2026-10-16.md).

Übergabe: [pause-handoff-2026-10-16.md](pause-handoff-2026-10-16.md).
Rechnungs-/Outboxmodule sind noch nicht verdrahtete Entwürfe. Keine neue Installation,
kein Cloud-Rollout beim Pausenabschluss. GitHub-Checkpoint auf `main` anschließend ausdrücklich
beauftragt; tatsächlichen Push über Remote-Commit prüfen, CI für diesen Sicherungsstand übersprungen.
Firmenanschrift und steuerliche
Identifikation/Kleinbetragsbehandlung bleiben zu klären; keine Rechnung live erzeugt oder versendet.

## A. Architektur und Shopify-Ablösung

- [x] Tangajoe007 als dritten freigegebenen YouTube-Kanal ergänzen: 44 eindeutige Inhalte live importiert (2 Videos, 17 Shorts, 26 Release-Zuordnungen mit einer Überschneidung), 42 bestehende Einträge unverändert; öffentlicher Readback 86 insgesamt. Verifizierte Release-Credits und tatsächliche Topic-/Kollaborations-Herausgeber berücksichtigen; keine Konto-/Artist-Seitenrechte vergeben, keine Videodateien oder Store-Reviewänderung: tangajoe-youtube-import-2026-10-16.md.

- [x] Ersten nativen iOS-Katalogschritt umsetzen: Suche, kombinierte Kanal-/Format-/Artistfilter, paginierte Kunden-/Adminlisten, pflegbare Kategorie-/Artist-/Song-Metadaten, DE/EN und accountbezogener UI-Reset. Signierter Debug-Build erfolgreich; keine Tests/Geräteabnahme/Installation oder Live-Datenänderung. Nicht im eingereichten Build 10053; Android, echte Artist-/Songverknüpfung und serverseitige Skalierung offen: video-catalog-navigation-2026-10-16.md.

- [x] Auf ausdrücklichen Auftrag alle aktuell öffentlichen Inhalte der Owner-Kanäle Skydown und ZweiZwei als YouTube-Verweise live in `videographyHub` ergänzen: 37 neue Einträge (9/28, davon 35 Shorts), fünf bestehende unverändert, öffentliche Readbacks verifiziert. Originaltitel/Publikationsdatum, keine Videodatei-Uploads oder neue App-Builds, kein automatischer Folgesync: youtube-channel-import-2026-10-16.md.

- [x] Nach Betreiber-Vertragsfreigabe Apple Business Free/Paid Apps als Active bestätigen; iOS-Updateentwurf 1.0.5 mit Build 10053, deutschen Updatehinweisen und ergänztem Reviewhinweis zum geschlossenen Shop speichern. Veröffentlichung auf MANUAL umgestellt. Keine Review-Einreichung, Veröffentlichung, Preis-/Tester-/Bankänderung: release/ios-update-preparation-2026-10-16.md.

- [x] App Store Connect read-only prüfen: TestFlight 1.0.5 (10053) zeigt `Ready to Submit`, Verarbeitung abgeschlossen. Blocker: aktualisierten Paid Applications Schedule muss Account Holder prüfen/akzeptieren; keine Verträge angenommen, keine Review-Einreichung/Veröffentlichung oder Testeränderung vorgenommen. Details: release/ios-update-preparation-2026-10-16.md.

- [x] Bestehendes iOS-App-Update 1.0.5 (10053) vorbereiten: Release-Identitätsprüfung, signierter Release-Build und Archiv erfolgreich; nach ausdrücklicher Fortsetzungsfreigabe Xcode-Upload nach App Store Connect erfolgreich (`EXPORT SUCCEEDED`). Drei gRPC-dSYM-Warnungen offen; Apple-Verarbeitung, Geräteabnahme und Review-Einreichung nicht bestätigt/ausgeführt. Shop live read-only geschlossen bestätigt, keine Cloudänderung: release/ios-update-preparation-2026-10-16.md.

- [x] Separaten Kundenmail-Handler nach bestätigter Zahlung ergänzen: Artikel/Farbe/Größe/Menge, abgeglichene Bruttobeträge und Lieferhinweis; private Versandstatus ohne interne Kalkulation. Syntax/Boundary/Whitespace geprüft, keine Tests oder Cloud-Veröffentlichung. Rechnungs-PDF, Versandwiederherstellung und Versandnachweis weiterhin offen: customer-order-communication-2026-10-16.md.

- [x] Aktuellen Build mit entfernter Home-Fußnote und X-only-Settingsschließen auf iPhone von Yang D. Nash installieren; devicectl bestätigt `com.skydown.ios`, Sequenz 3916. Buildlog `/tmp/skyos-settings-close-icon-20261016.log` erfolgreich. Keine Deinstallation/Datenlöschung oder Cloud-/Storeänderung; funktionale Geräteabnahme offen.

- [x] Settings-Hauptansicht und Verwaltungs-Sheet: Schließen auf gemeinsames X-only-Toolbaricon umstellen, lokalisierte VoiceOver-Beschriftung/44pt-Touchfläche erhalten. Keine Rechte-/Datenänderung; Installation/Geräteabnahme offen.

- [x] Funktionslose Home-Fußnote `home.hero.tagline` („Öffnen und abspielen.“) am Ende der Seite entfernen; vorhandene Musik-/Videoaktionen unverändert. Quellstelle eindeutig bestätigt, keine neue Interaktion oder Datenänderung. Geräteabnahme/Installation dieses Fixes offen.

- [x] Ausdrücklich im Gespräch bestätigte Ownerabnahme für bestehenden Kauf-/Zahlungs-/Benachrichtigungsweg und manuelle POD-Beschaffung nach Zahlung speichern; sechs Wochen Lieferziel hinterlegen. Firebase-Readback: Freigabe true, Store weiterhin false. Owner-Freigabe-/Liefertexte aktualisieren, signierter Build erfolgreich. Kein eigener Kauf-/Open-/Close-Test: owner-manual-shop-release-2026-10-16.md.

- [x] Nach Betreiberbefund Käuferauswahl auffindbar machen: expliziter Produktbutton und Listenbildaktion führen zur Auswahl, native Größen-/Farbpicker und Mengenstepper direkt unter Hero, alten späten Auswahlblock/überlange fixe Confidenceleiste entfernen. Verkaufsfreigabe unverändert; Geräteabnahme offen: buyer-selection-entry-fix-2026-10-16.md.

- [x] Aktuellen Käufer-Katalogstand read-only abgleichen (17 Pieces/33 Colorways/149 Varianten, errors leer), aktuellen Build erfolgreich erstellen und auf iPhone von Yang D. Nash installieren, Sequenz 3892. Käufer-Auswahl im Quelltext vorhanden, funktionale Geräteabnahme offen; Shop bleibt geschlossen: customer-catalog-device-install-2026-10-16.md.

- [x] Gemeinsamen Loginabschluss mit optionalem einmaligem Callback und tatsächlicher Sitzungsänderung ergänzen; zentralen Login aus Warenkorb korrekt kontextualisieren und nach erfolgreichem Schließen zum vorherigen Aufgabenmodal zurückführen. Neutraler Musik-Logintext DE/EN statt unbelegtem Libraryversprechen. Abbruch-/Formresume-/Social-/Geräteabnahme offen: auth-task-return-2026-10-16.md.

- [x] Bereichsübergreifende Hierarchie über gemeinsame Hero-, SectionCard-, StatePanel- und Aktionskomponenten umsetzen: Home-Signature vs. fachliche Redaktion, lesbare Hero-Beschreibungen, ruhigere Funktionsüberschriften, klare erste Zustandsaktion und stabile Iconladegeometrie. Betroffenheitsliste für Home/Musik/Studio/Video/Shop/KI/Profil/Settings/Bestellungen dokumentiert. Kein vollständiger Screenredesign-/Abnahmenachweis: cross-app-hierarchy-2026-10-16.md.

- [x] Musikbühne nach Urban Cinema/Clear Control trennen: fotografischer Fokus oben, ruhige themengerechte Aktionen unten; redaktioneller Künstlername statt konkurrierendem Brush-Hero, Disc-Dekoration entfernen. Artistselektion klarer umranden und nur bei Wechsel auslösen. Visuelle Geräte-/Kontrastabnahme offen: urban-cinema-music-stage-2026-10-16.md.

- [x] Bestell-/Checkoutantworten an UID und lokale Sitzung binden, parallele Vorbereitung/Warenkorbmethoden sperren und kontofremde Checkout-Rückkehr in Kundenansicht ignorieren. Hinzufügen 1–10 pro Variante begrenzen und Varianten-ID für Mengenänderung berücksichtigen. Backend-/Zahlungs-/Geräteabnahme offen: checkout-account-context-2026-10-16.md.

- [x] Home-Projektentwurf um lesbare Textvorschau und nutzerbestimmte native Weitergabe ergänzen; keine Versand-/Buchungsbestätigung suggerieren. Account-/Locked-/Feldgrenzengates erhalten, deutsche Texte und statischen Bausteinguard ergänzen. Automatischer Anfrage-/Empfangsabschluss und bestätigte Kontaktziele bleiben offen: project-inquiry-user-handoff-2026-10-16.md.

- [x] Appweiten evidenzbasierten Audit mit Primärquellen, Rollen-/Nutzerwegmatrix, 16 priorisierten Befunden, eigenständiger Designrichtung und IA-Alternativen erstellen. Quellenindex: 117 Viewdateien / 68 Präsentationsstellen, keine Runtimevollständigkeit. Artist-/Musikkatalogantworten requestgebunden absichern und Typografie-Fallback dynamisch machen. Signierter Build/statische Prüfungen erfolgreich; visuelle und funktionale Abnahme offen: global-product-design-audit-2026-10-16.md.

- [x] Settingsbereichsauswahl in reinen Präsentationsbaustein mit erklärten Zielen auslagern; Rechte unverändert. Avatarzuschnitt explizit begrenzen, lange Profilnamen/Kurzzeilen umbrechen lassen und Socialaktionen mit Text-/Iconfallback versehen. Geräte-/Kontoflowabnahme offen: profile-settings-orientation-2026-10-16.md.

- [x] Gemeinsame iPhone-Kopfleiste vereinfachen: direkter Warenkorb statt doppelter Settingsaktion, Menü/Konto bleibt erreichbar; 44pt-Touchflächen und zugängliche Badges ergänzen. Video-Rückweg/Hinzufügen auf kompakte Toolbaraktion umstellen, Clipauswahl reaktiv machen ohne erneuten Auswahlaufruf auf aktivem Clip. Geräte-/Providerabnahme offen: video-session-toolbar-2026-10-16.md.

- [x] Wiederverwendbare zugänglich benannte Toolbaraktion mit 44pt-Touchfläche/Text-Icon-Fallback ergänzen; Artist- und Katalogeditoraktionen platzsparend integrieren. Bot-/Agentstatus und KI-Bildtitel nicht mehr schrumpfen. Neue Komponenten statisch auf Schicht/Größe begrenzen. Gesamt-Screen-/Geräteabnahme offen: compact-actions-typography-2026-10-16.md.

- [x] Artist-Editor gegen unbeabsichtigtes Verlassen absichern: Verwerfbestätigung, interaktives Schließen während Editieren sperren, Zurück bei Speichern/Uploads sperren, Mehrfachsave verhindern. Identitätsänderung nur Owner auch in UI/Save-Vorbedingung; Artist-Editor verständlich benennen. Geräte-/Kontowechselabnahme bleibt offen: artist-edit-exit-role-2026-10-16.md.

- [x] Home-Studioeinstieg mit bestehendem NICMA-Angebot verbinden und Projektentwurf als Nebenaktion erhalten; Musikrouter erkennt NICMA STUDIO. NICMA-Profilwechsel in erklärenden Präsentationsbaustein auslagern, während Bearbeitung sperren, lokale Viewzustände je Profil trennen. Deutsche Settings-Bereiche verständlich benennen. Funktionale Abnahme und Übersetzungen offen: home-nicma-connected-flow-2026-10-16.md.

- [x] Appweites iOS-Einstiegs-/Rolleninventar mit priorisierten vollständigen Nutzerwegen erstellen; belegte Befunde und offene Abnahme trennen. Musik-Shell/Präsentation aus MainTabView herauslösen und Artist-Rückweg zum normalen Katalog vereinheitlichen. Gesamtinventar/Android/Runtime bleiben offen: app-experience-inventory-2026-10-16.md.

- [x] Konkreten Kunden-Shopblocker im Quelltext beheben: geschlossener Store verdeckt nicht mehr den gesamten veröffentlichten Katalog; Pausenhinweis oben. Admin-Browse nicht mehr als geöffneter Shop behandeln. Appweiten UX-/Rollen-/Modularisierungsplan neu auf funktionale Wege ausrichten; keine Gesamtfertigquote. Geräteabnahme offen: product-experience-reset-2026-10-16.md.

- [x] Finalen 17-Piece-/Colorway-Build auf iPhone von Yang D. Nash installieren; `devicectl` bestätigt Bundle `com.skydown.ios`, Sequenz 3844. Keine Deinstallation/kein Datenreset. Funktionale Geräte-/Zahlungsabnahme und Storeöffnung bleiben offen: full-merch-collection-2026-10-16.md.

- [x] Gesamte vereinbarte 17-Piece-Kollektion fotografisch vervollständigen: 33 Colorways, 66 echte PODpartner-Ansichten, alle 149 Varianten mit Bildern. Import/Download-Hashes und Readback erfolgreich; öffentlicher Katalogaudit ohne Befunde. Alle Pieces sichtbar konfiguriert, 15 verkaufsfreigegeben, Full-Zip/Tank nur Vorschau. iOS-Farb-/Größenanzahlen und nicht kaufbare Vorschau ergänzen, finaler Build erfolgreich. Neue Installation, Geräte-/Checkoutabnahme und Storeöffnung offen: full-merch-collection-2026-10-16.md.

- [x] MAIN-T-Shirt im offenen PODpartner-Designer ohne Vorlagenspeicherung erfassen: sechs echte Front-/Back-Renderings in Black, Off White, Heather Gray. 270.424 Bytes in Firebase Storage ergänzen, Download-Hashes prüfen, allen 18 bestehenden Varianten passend zuordnen und zurücklesen. Keine Preis-/Storeänderung. Andere Pieces und neue Geräteinstallation offen: main-t-shirt-colorway-import-2026-10-16.md.

- [x] Optionale echte Variantenbilder durch Modell, Firebase-Lesen/-Schreiben und Admineditor führen; Detailgalerie auf exakte Variante abstimmen, Bildindex zurücksetzen und fehlende Farbaufnahme ausdrücklich kennzeichnen. Maximal acht HTTPS-Bildadressen pro Variante. Echte weitere Mockups, gebündelte Farbpflege, Android und Geräteabnahme offen: merch-variant-images-2026-10-16.md.

- [x] 15 vorbereitete Start-Pieces, drei Kategorien und 127 Varianten in Firebase freigeben und zurücklesen; Store geschlossen und Owner-Kostenfreigabe unverändert lassen. Farbauswahl lokal als adaptives Raster, keine erfundenen Ersatzgrößen und positiver Detailpreis. Farbbezogene Mockups und Geräteabnahme offen: merch-catalog-publication-2026-10-16.md.

- [x] Geladenen leeren Shop als eigenen Markenraum ohne leere Filter/Null-Kennzahlen gestalten; direkter Musikweg mit Reviewgate, Owner-Shopsteuerung und Refresh erhalten. Geschlossen/Laden/Fehler getrennt. shop-waiting-experience-2026-10-16.md.

- [x] Gesamterlebnis-/Flowplan mit explizitem Nutzerchat (nicht KI), Navigationszielbild und Abnahmematrix festhalten; normalen doppelten Musik-Einstieg durch direkten Katalogstart plus Studioaktion ersetzen. Chat und Shop-Leerraum im Plan, noch nicht umgesetzt. integrated-product-experience-plan-2026-10-16.md.

- [x] Kuratierten Shop-Einstieg auslagern und Textzettel-Leiste durch visuelle Piece-Auswahl mit Katalogbildern ersetzen; adaptive Überschrift, lesbare Produktnamen und neutrale Bildfallbacks ergänzen. Preise/Detailnavigation unverändert. shop-editorial-experience-2026-10-16.md.

- [x] Kollaborationszeile/Socialaktionen aus VideoHub auslagern; horizontale 28pt-Linkkapseln durch klar benannte, vertikal erreichbare Aktionen mit 44pt-Mindesthöhe ersetzen und ungenutzten Altbutton entfernen. Link-/Geräteabnahme offen. collaboration-social-2026-10-16.md.

- [x] Equipment-Detailansicht aus VideoHub auslagern und mit Bild-vor-Text-Hierarchie/Video-Lichtwelt versehen; Equipment-/Kollaborationszeilen für große Schrift adaptieren, Namens-/Highlightschrumpfung entfernen. Geräte-/Linkabnahme offen. video-context-details-2026-10-16.md.

- [x] Video-Fokusdetails aus Playeroverlay in lesbaren separaten Baustein verschieben; Beschreibung nur einmal aufklappbar, Lade-/Leerzustände unterscheiden. Provider-/Geräteabnahme offen. video-focus-details-2026-10-16.md.

- [x] Öffentliche Videoseite um kompakte aufklappbare Clip-Auswahl unter dem Fokusplayer ergänzen; Auswahl von Wiedergabestart trennen und redaktionellen Einstieg vereinfachen. Provider-/Scroll-/Geräteabnahme offen. video-selection-experience-2026-10-16.md.

- [x] Studio-Angebot als offene nummerierte Leistungsliste statt verschachtelter Preiskarten gestalten; doppelte Bio entfernen und Music-/Studio-Wechsel adaptiv machen. Preise/Callbacks unverändert, keine Buchung ergänzt. studio-service-experience-2026-10-16.md.

- [x] Künstler-Trackzeilen in SDK-freie MusicPreviewTrackRow auslagern; fehlende Hörprobe, wartende Wiedergabe, laufendes Audio und Retry sichtbar unterscheiden. Mini-Player auf gemeinsame Paneloberfläche umstellen. Keine Pause-/Resume-Implementierung; funktionale Audioabnahme offen. music-preview-row-2026-10-16.md.

- [x] Künstlerdetailfluss verdichten: Bio als natives Disclosure, drei Songs mit Erweiterung auf geladene Liste, adaptive externe Links und Editorinfos nur für Bearbeiter. Aufklappzustand bei Künstlerwechsel zurücksetzen; Geräteabnahme offen. artist-experience-followup-2026-10-16.md.

- [x] Künstlerseiten an Musik-Lichtwelt und Markentitel anbinden; Spotlight als nativen Preview-Button mit sichtbarem fehlender-Hörprobe-Zustand statt Tippgeste darstellen. LIVE-/In-Arbeit-Pauschallabels korrigieren; Audio-/Geräteabnahme offen. artist-experience-followup-2026-10-16.md.

- [x] Musik-Einstieg kompositorisch überarbeiten: sichtbarer Masthead, fotografische Künstlerbühne, horizontale Auswahl statt wiederholter Aktionskarten; direkte Suchergebnisse erhalten. Zwei SDK-freie Präsentationsmodule ergänzen und alte lokale Kartendarstellung entfernen. Visuelle/Funktionsabnahme und neue Installation offen; music-editorial-experience-2026-10-16.md.

- [x] Settings-Aboübersicht/-Produktkonfiguration und Accountheader modularisieren und branden; adaptive Aktions-/Statusgruppen, technische ID-Felder und gemeinsame Fehlerkarten ergänzen. Kauf-/Restore-/Rollenlogik unverändert. Settings-Rootgrenze auf 6.000 Zeilen senken; Geräte-/Storeabnahme offen. membership-account-branding-2026-10-16.md.

- [x] Fünf Settings-Detailkomponenten für Zahlungsanbieter, Backend-Secrets, Bankdaten und Artistpflege auslagern und branden; adaptive Status-/Aktionsgruppen, gemeinsame Namensfelder und lesbare Editorauswahl ergänzen. Admin-Workspace-Lichtwelt und Locked-Hinweise vereinheitlichen. Settings-Rootgrenze auf 6.300 Zeilen senken; funktionale/visuelle Abnahme offen. settings-detail-branding-2026-10-16.md.

- [x] Breiten iOS-Markenpass über Auth/Profil/Settings, Owner-Hub, KI-Hub/Composer/Chatverwaltung, Musik-/Videodetails, Produkt-/Bestelldetails, Shopverwaltung sowie Anfrage-/Erfassungssheets integrieren. Gemeinsame lokale Screen-Lichtwelt ergänzen; native Mengen-/Preisdarstellung und Zugriffsgates erhalten. Detailabnahme und Android-Parität offen; screen-branding-coverage-2026-10-16.md.

- [x] Screenübergreifende Markenhierarchie um wiederverwendbare Screenüberschrift erweitern; SectionCard/StatePanel auf Markentypografie und kontrastfähige Flächen abstimmen. Rechtliches, Video-Kollaborationen/-Ladefehler und Shop-Featured konkret integrieren. Gesamtabdeckung bleibt offen: screen-branding-coverage-2026-10-16.md.

- [x] Agent-Notizeditor in fokussierte View und SDK-freien Draft-Store zerlegen: Schreibfehler sichtbar, Schließen erst nach Erfolg, Mehrfachaufrufsperre, Lösch-/Verwerfbestätigung. Kontogebundene Editoraktionen und veraltete NoteStore-Leseantworten absichern. Funktionale Offline-/Kontowechselabnahme bleibt offen; siehe agent-note-editor-2026-10-16.md.

- [x] Manus-Key-Validierung in SDK-freien Vertrag, injizierbaren Firebase-Adapter und MainActor-Store trennen. Direkten Callable-Zugriff aus Settings entfernen; laufende Ergebnisse bei Konto-/Keywechsel und Verlassen invalidieren, Provider-Rohmeldungen nicht anzeigen. Funktionale Abnahme offen; settings-manus-modularity-2026-10-15.md.
- [x] Sieben Settings-Präsentationsmodule aus der Großdatei lösen: Eingaben, Profil, Hero, Owner-Kommandos, Oberflächen, Status/Aktionen und Admin-Navigation. Passive Badges von echten Buttons unterscheiden; VoiceOver-Namen und große Schrift verbessern. Statischen Settings-Guard in Hygiene-CI ergänzen; Restdatei mit ca. 6.800 Zeilen bleibt Migrationsarbeit. settings-component-modularity-2026-10-15.md.
- [x] Home-UI nach Verantwortung zerlegen: Produktivitätsübersicht/-zeilen/-aktionen, Owner-Bereich, Mediensektionen, Vollbildvideo sowie Erfassungs-/Verwaltungssheets. Home-Einstieg unter 650 Zeilen; Budget-/Layerguard in Hygiene-CI verdrahtet. Sheet-Mutationszustand getrennt, Speicherfehler sichtbar statt stillschweigendem Schließen; funktionale Abnahme offen. Siehe home-component-modularity-2026-10-15.md.
- [x] Home-Briefing-Zustand in injizierbaren MainActor-Store auslagern: Request-Token, Claims-Retry, Ergebnis/Fehler und Invalidierung bei Konto-/Ownerwechsel. Home bindet Zustand und delegiert Aktionen. Funktionale Sitzungs-/Retryabnahme bleibt offen; briefing-state-modularity-2026-10-15.md.
- [x] Home-Briefing-Transport/Claims-Retryklassifizierung in injizierbaren Firebase-Adapter, Antwortauswertung in SDK-freien Parser und typisierten Vertrag auslagern; direkte FirebaseFunctions-/JSON-Auswertung aus Home entfernen. Stateholder anschließend umgesetzt; funktionale Responseabnahme offen; briefing-service-modularity-2026-10-15.md.
- [x] Launch-Altimplementierung entfernen, Intro-UIKit-Brücke separieren und Home-Briefing-Wertmodell/Ergebnisdarstellung herauslösen; fokussierten statischen Boundaryguard ergänzen. Home-Orchestrierung/weitere Großdateien bleiben offen; code-modularity-research-2026-10-15.md.
- [x] iOS-Shopverwaltung in zwölf Module aufteilen.
- [x] Manuellen Fulfillment-Handler aus Functions-Einstieg auslagern, Infrastruktur injizieren.
- [x] Shopify-Settings, Listener, Collection-/Sync-Aufrufe und sechs ungenutzte native Providerdateien entfernen.
- [x] Statische Modulgrenzen, CI-Berechtigungen und Job-Zeitlimits ergänzen.
- [x] Nicht mehr aufgerufene Shopify-Netzwerk-/Import-/Bestellerstellungshelfer und Token-/Konfigurationsabrufe entfernen; allgemeine Helfer und historische Datenleser erhalten.
- [ ] Verbleibende Legacy-Schemafelder, Kompatibilitätsendpunkte und produktive Altinstanzen gesondert inventarisieren/stilllegen.
- [ ] Produkt-/Warenkorbmodell auf eigene stabile Varianten-IDs prüfen; Legacy-Felder gezielt aus aktiven Entscheidungen lösen.
- [x] Bestelllisten-Datenzugriff in eigenen Observable Store auslagern; Kontowechsel/Stale-Responses im Quelltext absichern.
- [x] Fulfillment-Editor-Datenzugriff und Zustand in separaten Store auslagern; Kontowechsel invalidiert den Editor.
- [ ] Weitere Großdateien strukturiert zerlegen und Repository-Schnittstellen für Stores einführen.
- [x] Bestelllisten-Repository injizierbar machen; Firestore-Abfragen/Mapping aus dem Store entfernen, SDK-freie Page-/Cursor-Modelle ergänzen.
- [x] Fulfillment-Repository injizieren; Serverzugriff, Historie und Benachrichtigungsabruf aus Editor-Store lösen.
- [x] Katalog-Schreibzugriffe über injizierbaren Adapter abwickeln; Produkt-/Kosten-Transaktion und Kategorie-/Sortier-/Archivoperationen aus dem Store lösen.
- [x] Echtzeit-Katalogleser und Finanz-/Kosten-Mapping aus dem Store lösen; Kontowechsel und veraltete Listenerantworten im Quelltext absichern. Serverdaten-Vollständigkeit vor Produktbearbeitung prüfen; funktionale Abnahme bleibt offen.
- [x] Vollständige Dokumentstände von Produkt und privaten Kosten beim Speichern transaktional vergleichen; Kategorieänderung/-löschung und Archivierung gegen veraltete Dokumentstände absichern. Funktionale Konfliktabnahme bleibt offen.
- [ ] Kategorien-Referenzen serverseitig absichern, damit gleichzeitiges Löschen und neue Produktzuordnung nicht auseinanderlaufen.
- [ ] Shopify-bezogene Übersetzungen/Testfixtures/Dokumentation nachziehen.
- [ ] Secrets und deployte alte Funktionen separat inventarisieren und nach Freigabe stilllegen.

## B. Katalog und manuelle Auftragsbearbeitung

- [x] Eigene Pieces/Kategorien, Bilder, Varianten, Entwürfe, Duplizieren, Reihenfolge und Basisprüfungen.
- [x] Interne deutsche EUR-/19-%-Preisvorschau, ausdrücklich keine endgültige Gewinnberechnung.
- [x] Bestellliste mit Serverpagination, lokaler Suche und strukturierter Adressdarstellung.
- [x] Owner-Callable für PODpartner-Referenz, Ist-Kosten, Tracking, Revision und History.
- [x] Öffentliche Trackingdaten und lokale Kundenstatusanzeige ohne Lieferantenkosten.
- [x] Letzte 25 Bearbeitungsrevisionen im iOS-Admin anzeigen; Status, Bearbeiter-ID, Zeit und Referenzen, getrennte Ladefehler.
- [ ] Archivieren/Entfernen, ungespeicherte Änderungen und Upload-Orphans konsistent behandeln.
- [ ] Android-Adminpflege an iOS angleichen.
- [x] Android-Editor für manuelle Abwicklung mit privaten Ist-Kosten, Referenz, Tracking, Revision, Historie und Zustellprotokoll ergänzen; funktionale Abnahme offen.
- [x] Android-Bestellliste bei Konto-/Rollenwechsel leeren und verspätete Antworten aus altem Kontext verwerfen; funktionale Abnahme offen.
- [x] Alte direkte Abschluss-/Zahlungs-/Löschbuttons aus Bestellkarten entfernen; direkte Repositoryschreibwege sperren und Order-Clientupdates in Rules untersagen.
- [ ] Separate verifizierte Zahlungsbearbeitung für Bank-/Offlinefälle samt Belegabgleich umsetzen, bevor solche Zahlmethoden freigegeben werden.
- [ ] Admin-Mail/Push und Kundenbenachrichtigungen mit Zustell-/Fehlerstatus anschließen.
- [ ] Rechnungen, Lieferantenbelege, Erstattungen, tatsächliche Gebühren und Nachkalkulation verbinden.
- [ ] Finanzexport um echten Belegabgleich erweitern; keine DATEV-/Steuerkonformitätsbehauptung ohne Nachweis.

## C. Gesamte App und Kosten

- [x] Screenübergreifendes Paket für Profil/Galerie, Musik-/Video-Leerzustände, Bot/Agent-Nutzungshinweise/Membership, Support und Produktionsanfrage integrieren; Premium-Eingabefelder in Login/Registrierung/Checkout/Profil erben gemeinsame Field-Tokens. Vier Profilmodule, Lead-Sheet/Formmodule und gemeinsames Abo-Sheet getrennt. Sechster statischer Screen-Guard in Hygiene-CI. Detail-/Composer-/Adminzustände, Android und gesamte Geräte-/Funktionsabnahme offen; remaining-screens-integration-2026-10-16.md.
- [x] Kundenbestellansicht in Root/Karte/Overview-/Metabausteine und SDK-freie Statusformatierung zerlegen; gemeinsame StatePanel-/Section-/Badge-/Disclosurelayouts integrieren. Checkout-Rückkehr neutral statt pauschalem Erfolgssymbol, mit explizitem Zahlungsprüfungshinweis. Status-/Währungs-/Listener-/Geräteabnahme offen; customer-orders-design-integration-2026-10-16.md.
- [x] Bestellübersicht in wertbasierte Orderkarte und Listenkomposition trennen, gemeinsame Disclosure-/Status-/Aktionskomponenten nutzen. Leere Suche erklärt und löschbar; Retry nach Folgeseitenfehler erhält Cursor/geladene Einträge statt Initialreload. Geräte-/Pagination-/Kontowechselabnahme offen; order-list-design-integration-2026-10-16.md.
- [x] Manuelle Abwicklung auf gemeinsame Felder, Statuskarten und adaptive Aktionen integrieren; Historie separiert, Kostenparser zwischen Feldhinweisen/Store geteilt, Feedback explizit typisiert und parallele Zustellstatusabfragen gesperrt. Keine Preis-/Zahlungs-/öffentliche Datenvertragsänderung. Geräte-/Server-/Konfliktabnahme offen; fulfillment-design-integration-2026-10-16.md.
- [x] Shop-Produkt-/Kategoriepflege auf gemeinsame Felder/Schalter/Statuskarte integrieren, Variantendarstellung mit Bindings separieren, direkte numerische Feldhinweise ergänzen und lokale Save-Mehrfachaufrufe sperren. Preis-/Steuer-/Persistenzlogik unverändert; Geräte-/CRUD-/Konfliktabnahme offen. shop-admin-design-integration-2026-10-16.md.
- [x] Gemeinsame adaptive Aktionsgruppe in Home-Erfassen/Kennzahlen/Ownerbriefing und Settings-Shortcuts/Owner-Kommandos einsetzen. Home-Schnellaktionsbutton auf vorhandenen Markenbutton konsolidiert; Kennzahlenchips mit Mindesttouchhöhe/Textumbruch. Aktions-/Geräte-/Lokalisierungsabnahme offen; design-system-component-plan.md.
- [x] Gemeinsame Toggle-Zeile/-Tokens mit großer Schrift, Disabled-Umgebung und nativer Accessibility-Repräsentation ergänzen. Settings, Home-Fälligkeit und Katalogfilter migriert; bestehenden PremiumToggleStyle modularisiert und Reduce-Motion-konforme Mikroanimation integriert. Funktions-/VoiceOver-/Geräteabnahme offen; design-system-component-plan.md.
- [x] Vorhandene Panel-Oberfläche modularisieren und um quiet/Accessibility-Fallback erweitern; Panel-Tokens und generische SectionCard ergänzen, Settings-Sektionen und Musik-/Video-Disclosure migriert. Keine zweite globale Oberflächenimplementation. Appweite visuelle Kontrast-/Reduce-Transparency-Abnahme offen; design-system-component-plan.md.
- [x] Gemeinsame Disclosure-Komponente mit semantischen Tokens, nativer Aufklappsemantik, Kontrastrand und Reduce-Motion-Verhalten ergänzen; drei Musik-/Videoabschnitte migriert, Bindings und Scrollanker erhalten. Geräte-/VoiceOver-/Medienabnahme offen; design-system-component-plan.md.
- [x] Echte gemeinsame Text-/Secure-/Editor-Komponenten auf Feld-Tokens aufbauen; Settings-Kompatibilitätshüllen und fünf Home-Erfassungsfelder anbinden. Fokus-/Keyboardaktionen zentral, technische Eingaben ohne Autokorrektur. Keine Fach-/Persistenzlogik im Designsystem; statische Guard-Erweiterung. Geräte-/Keyboard-/VoiceOver-Abnahme offen; design-system-component-plan.md.
- [x] Gemeinsame Feld-Tokens/-Oberfläche für Fokus/Fehler/Disabled und Kontrast ergänzen; alle drei Settings-Eingabetypen migriert, optionale Feature-Fehlermeldung und Reduce-Motion-konforme Fokusanimation. Feldvalidierung je Feature und visuelle/VoiceOver-Abnahme offen; design-system-component-plan.md.
- [x] Wiederverwendbare Statuskarte/-Badge mit semantischen Tokens auf vorhandenen Grundlagen ergänzen; beide Settings-Statuskarten und Badge migriert. Skalierende Texte, Heading-/Icon-Semantik und erhöhter Kontrastrand; keine automatische Animation. Statischer Designguard ergänzt. Visuelle/VoiceOver-/Kontrastabnahme und weitere Featuremigration offen; design-system-component-plan.md.
- [x] Gemeinsame Auswahlkarte mit semantischen Komponenten-Tokens auf bestehenden Farb-/Layout-/Motiongrundlagen beginnen; Settings-Erscheinungsauswahl migriert. Zustandsanimation mit Reduce-Motion-Fallback, Kontrastrand und Selected-Semantik. Appweite Migration/Android/visuelle Kontrastabnahme offen; design-system-component-plan.md.
- [x] iOS-Start-Landing modernisieren: lokale Logomaske, Hell/Dunkel nach Einstellung, ein Home-CTA und klare Bereichsziele, scrollbar/große Schrift, Intro freiwillig statt automatischem Tonstart. OS-Launchscreen/Android und Geräte-/Analyticsabnahme offen; launch-modernization-2026-10-15.md.
- [x] Zusammenhängendes iOS-Admin-UI-Paket: adaptive Katalogzeilen/-Bereichswahl, lesbare Quellenfehler, Lade-/Fehler-/Leerzustände in Bestellungen, Upload-/Speicherfeedback und Tastaturbedienung in Piece/Kategorie/Abwicklung. Datenlogik unverändert; Geräte-/Lokalisierungs-/Androidabnahme offen. Siehe admin-ui-workflow-2026-10-15.md.
- [x] iOS Profil/Settings: adaptive Identitäts-/Meta-/Linklayouts, skalierender Profilname, lesbare Bio/Uploadanzeige, korrekte Linkzählung und adaptive Settings-Shortcuts. Headeroverlays, Editierflows/Adminlisten, Android und visuelle Abnahme offen.
- [x] iOS-Checkoutlayout fortsetzen: Zahlmethoden einspaltig bei großer Schrift mit ausgewählter Semantik und ungekürzten Erklärungen; Variantbadges/Mengenaktionen und Bestätigungszeilen adaptiv. Zahlungs-/Mengenlogik unverändert, Geräte-/Funktionsabnahme offen.
- [x] iOS-Produktfooter/Warenkorb: adaptive Summen-/Artikelübersicht, ungekappter Titel bei großer Schrift, scrollbare Bestellbestätigung und gestapelte Aktionen. Finanzlogik unverändert; übrige Checkoutlayouts/visuelle Abnahme offen.
- [x] Inhaltsflächenpaket iOS: Tracklayout/-aktionen bei großer Schrift stapeln, Videothek-Laden/Fehler auf StatePanel, Produktvarianten mit Touch-/Auswahlsemantik und Mengenbuttons mit Grenzsperren/Labels. Weitere Player-/Detail-/Checkoutzustände und visuelle Abnahme offen; media-product-quality-2026-10-15.md.
- [x] iOS-KI-/Agent-Einstiege mit semantischen skalierenden Titeln; KI-Header bei großer Schrift stapeln, unbelegtes Live-Badge entfernen und Composer-Tiefenerklärung ungekürzt anzeigen. Restliche Chips/Composer/Android und Geräteabnahme offen.
- [x] iOS-Agentfehler auf gemeinsamen StatePanel migrieren (Retry/Upgrade erhalten, keine Textkappung); Shop-Statuskarten mit Body-Schrift und Mindestaktionshöhe verbessern. Visuelle/Action-Abnahme offen, keine Zahlungslogikänderung.
- [x] Gemeinsame Zustandsanzeigen beginnen: iOS-StatePanel in Shopladen/Profilgalerie integrieren; vorhandenes Android-StatePanel mit Body-Schrift, Heading-Semantik und Ladesperre verbessern. Vollständige Fehler-/Offline-/KI-Migration und visuelle Abnahme offen.
- [x] Plattformübergreifendes Grundlagenpaket: Android-Lichtwelten für Musik/Video/Shop/KI/Agent anschließen und Interface-Metadaten auf Systemschrift bringen; iOS-Videoatmosphäre explizit integrieren. Zustands-/Accessibilityparität und visuelle Abnahme offen; siehe app-wide-foundations-2026-10-15.md.
- [x] iOS-Entdecken-Karten mit lokalisierten Zielbeschreibungen, umbrechendem Untertitel und Screenreader-Hinweis ergänzen; kompakte Portal-Chips auf Mindest-Touchfläche bringen. Geräte-/Layoutabnahme und Android offen.
- [x] Briefing-UI bereinigen: doppelte Root-Exportwege entfernen, Kopierfeedback, semantische Überschriften, zusätzliche Listenformate und eigener Hinweis für wartende Runs. Kein Polling, keine Geräte-/Funktionsabnahme.
- [x] iOS-Ownerbriefing mit UUID-Anfragegeneration und Invalidierung bei Konto-/Ownerwechsel absichern; alte Ergebnisse, Retrypfade und Completion-Status verwerfen, vorbereitete Exportdaten leeren. Keine serverseitige Run-Stornierung, Funktionsabnahme offen.
- [x] Serverquelltext: direkte Privat-zu-Team-Kopien in Webhook-Parsing und Fallbackwegen entfernt; iOS prüft Konto/Ownerstatus erneut vor Briefingdarstellung. Nicht deployt, keine Run-/Inhaltsabnahme; Sessiongeneration und explizite Inhaltsfreigabe bleiben offen.
- [x] iOS-Briefing-Lesbarkeit und Export überarbeiten: Body-Schrift/Textauswahl, adaptives Aktionslayout, privater Export mit Bestätigung, lokale Share-Sheet-Präsentation und kodierte WhatsApp-URL/Fallback. Backend-Privat-/Gruppenfallback und Geräteabnahme ausdrücklich offen; siehe briefing-sharing-handoff-2026-10-15.md.
- [x] Erstes iOS-Wolkenlicht-Fundament mit semantischen Bereichs-/Zustandsrollen, Hell/Dunkel-Intensitäten und Accessibility-Fallbacks. Home/Music/Shop und Hauptnavigation angebunden; übrige Zustandsintegration, visuelle Abnahme und Android offen. Details in atmosphere-worlds-2026-10-15.md.
- [x] Produktive Home-Entdecken-/Hero-Aktionen für Musik/Video an Hauptnavigation anbinden statt nicht mehr vorhandene Scrollanker anzusteuern; Video-Nebenbereiche und Musik-Einleitung aufklappbar machen. Funktions-/Geräteabnahme noch offen; Android unverändert.
- [x] iOS-Atmosphärenlogo proportional innerhalb der verfügbaren Fläche zentrieren und schwarzen Assetgrund per Helligkeitsmaske entfernen. Betrifft gemeinsame Hintergründe; separate Hero-Markenkacheln und Android noch offen. Vollständiger iOS-Debugbuild am 15.10.2026 erfolgreich, keine visuelle Geräteabnahme/Installation dieses Pakets.
- [x] Erste Typografie-Trennung im Quelltext: iOS-Interface nutzt semantische Systemschrift, Android-Body/Labels und kompakte Titel nutzen Default-Familie; Marken-Displayrollen bleiben erhalten. Swift-Syntax und statische Shopgrenzen geprüft, kein vollständiger Build/keine Geräteabnahme dieses Pakets. Individuelle Font-Overrides noch inventarisieren.
- [ ] Home/Music/Video/Galerie/Profile/Settings gegen einheitliche Komponenten- und Accessibilityregeln abschließen.
- [x] Native Standard-Textpfade an Server-Streaming mit Autorisierung vor Generierung anbinden; direkten Modell-Fallback entfernen.
- [ ] Verifizierte EUR-Kostenschätzungen, Modell-/Fallbackkosten, übrige KI-Routen und tatsächliche Abrechnung gegen das 15-EUR-Owner-Budget abnehmen. Kein garantierter Rechnungsdeckel.
- [ ] Security-/Lifecycle-Lücken und Aufbewahrung aus dem Risiko-Register schließen.
- [ ] CI-Spending/Branch-Schutz und getrennten Releaseprozess auf GitHub konfigurieren (nicht lokal simulierbar).

## D. Sicherung, Geräte und Veröffentlichung

- [x] Full-Zip auf ausdrücklichen Wunsch tatsächlich in Firebase vervollständigen: 18 eigene SKU-/Größen-/Farbvarianten und 89,90 EUR per updateTime-geschütztem Commit; keine Verkaufsflags geändert. Gesamtkatalog 149 SKUs ohne fehlende/globale Duplikate geprüft; signiert gebaut und auf Yangs iPhone installiert. Full-Zip-Budget/Checkout-Scope weiterhin getrennt offen; main-fullzip-three-colorways-2026-10-16.md.

- [x] Owner-Freigabeweg ergänzen: Varianten gesammelt nach lokaler Prüfung/Bestätigung im Entwurf schalten, getrennte ausdrückliche Owner-Kosten-/Liefer-/Zahlungsprüfbestätigung in Shopsteuerung, danach bestehender Öffnungsschalter mit Configprüfung. Signierter Build/Shopguard bestanden, keine Funktionsabnahme/Livefreigabe; owner-variant-release-flow-2026-10-16.md.

- [x] iOS-Owner-Schalter absichern: unbekannter Status geschlossen, parallele Toggleaktionen verhindern; Öffnen mit veröffentlichtem Piece und transaktionaler Config-/Stripe-/Kostenfreigabeprüfung, konkrete Fehlermeldungen; Schließen ohne Freigabehürden. Nur lokaler Quelltext, keine Liveöffnung oder Widerruf bestehender Stripe-Sessions; owner-store-switch-2026-10-16.md.

- [x] MAIN Full-Zip auf Owner-bestätigte Light Gray/Grey Blue/Red planen; einmalige Editoraktion für 18 gesperrte Größen-/Farbvarianten und 89,90-EUR-Basis/Variantenpreis ergänzen. Signiert gebaut und auf Yangs iPhone installiert. Speicherung durch Owner im Editor noch auszuführen; keine Livevarianten-/Startscopefreigabe. main-fullzip-three-colorways-2026-10-16.md.

- [x] Konsolidierten neuesten iOS-UI-Stand auf ausdrücklichen Wunsch signiert bauen und auf iPhone von Yang D. Nash installieren: BUILD SUCCEEDED, devicectl bestätigt com.skydown.ios. Keine Datenrücksetzung, kein automatischer Appstart/Shopöffnung/Kauf; manuelle Gesamt-Abnahme weiterhin offen. yang-iphone-installation-2026-10-16.md.

- [x] Fünftes lokales Doomscrolling-Paket: Shopkonfiguration in drei Aufgaben mit gepinntem Picker, FAQ-/Inspirationspflege kompakt aufklappbar bei erhaltenen Parent-Entwürfen; keine Autosaves/Cloudänderung. Statische Shop-/Settingsgrenzen bestanden, manuelle Geräteabnahme/Android und weitere Ownerbereiche offen; bounded-app-navigation-2026-10-16.md.

- [x] Viertes lokales Doomscrolling-Paket: Einstellungen-Bereichsmenü gepinnt, KI-Sessionauswahl mit Suche/acht Einträgen pro Seite, Streaming folgt nur nahe dem unteren Rand; manuelle Neueste-Nachricht-Aktion. Vorhandener KI-Chat, kein Nutzerchat. Statische Shop-/Settingsgrenzen bestanden, Funktions-/Geräteabnahme und Android offen; bounded-app-navigation-2026-10-16.md.

- [x] Drittes lokales Doomscrolling-Paket: Shop sechs Pieces/Seite plus Suche/keine-Treffer-Zustand und optionale kuratierte Auswahl; Profilgalerie acht Bilder/Seite; Bestellungen sechs/Seite. Gemeinsame Seitensteuerung, Reset bei Inhalts-/Filterwechsel; keine Checkout-/Cloudänderung. Android, übrige Screens und Geräteabnahme offen; bounded-app-navigation-2026-10-16.md.

- [x] Zweites lokales Doomscrolling-Paket: Musik-Suche/Künstlerrail auf sechs Einträge pro Seite, bewusste gemeinsame Seitensteuerung mit Video, Reset bei Suche/Katalogänderung; Home-Servicekapitel standardmäßig geschlossen. Keine Daten-/Abfragebegrenzung behauptet, keine Funktions-/Geräteabnahme, Installation oder Cloudänderung; bounded-app-navigation-2026-10-16.md.

- [x] Erstes Doomscrolling-UI-Paket lokal umsetzen: Piece-Editor in sechs gezielt anwählbare Bereiche mit gepinntem Picker trennen, Varianten kompakt aufklappen; Video-Filmauswahl auf sechs Clips pro Seite begrenzen. Keine Zoom-/Accessibilitysperre, keine Cloudänderung; appweite/Android-Fortsetzung und Geräteabnahme offen. bounded-app-navigation-2026-10-16.md.

- [x] Betreiberfreigegebene DE-/Stripe-Planbudgets live übernehmen: sieben Schutzfelder maskiert zurückgelesen, 15 private Stückkostenbudgets und 10-EUR-Mindestbeitrag je Piece gespeichert. Originalreferenzen/Annahmen erhalten; Tank und MAIN Full-Zip zurückgestellt. 15er-Policy erfolgreich deployt und Scope de-stripe-15-v1 live; Shop/Kostenfreigabe weiterhin false. merch-approved-budget-15-2026-10-16.md.

- [x] DE-Standardversand im angemeldeten PODpartner-Konto erneut lesen und aktuelle öffentliche Stripe-Kartenpreise recherchieren; konkrete 16-Piece-Planung mit 5,5%+0,35 EUR Payment, 7,50/4,50 EUR POD-Versandbudgets und getrennten Reserven rechnen. Nur Vorschlag, kein bestätigter Vertragstarif; Tank unterschreitet 5-EUR-Ziel nach Reserven knapp. Keine Livekonfiguration/Verkaufsfreigabe; merch-launch-cost-envelope-2026-10-16.md.

- [x] Mehrstück-Margenschutz ergänzen und gezielt in submitMerchOrder/startMerchCheckout erfolgreich deployen (beide Updates/Deploy complete bestätigt): echte Stückzahl und ausdrückliche POD-Zusatzversandkosten je Lieferzone; fehlender Ansatz sperrt bei aktiviertem Schutz. Centarithmetik/Safe-Integer-Prüfung, Syntax/Shopguard bestanden, keine Funktionstests; merch-multi-shipping-2026-10-16.md.

- [x] Gezielter Backendrollout nur submitMerchOrder/startMerchCheckout (us-central1, Node22) erfolgreich, Firebase CLI bestätigt beide Updates und Deploy complete. Startpolicy / Kostenkonfigurationsprüfung / falsche Shopify-Sync-Sperre in diesen Routen veröffentlicht. launchScope DE/Stripe/16 live, isOpen=false und launchCostsReviewed=false bestätigt. Kein Rules-/Webhook-/KI-Rollout, keine Variantenfreigabe/Zahlungsabnahme. merch-germany-launch-2026-10-16.md.

- [x] Betreiberentscheidung DE / Stripe / 16 Pieces ohne MAIN Full-Zip in fokussierter serverseitiger Startpolicy vorbereiten; exakte IDs und ausdrückliches Kostenfreigabe-Gate. Syntax/Shopguard bestanden. Noch nicht deployt/konfiguriert; fehlender CLI-Deploymentzugang und vollständige Gebühren-/Mehrstückversandkalkulation verhindern seriöse Verkaufsfreigabe. merch-germany-launch-2026-10-16.md.

- [x] Restliche drei private Kostendokumente MAIN Full-Zip / HORIZON Tank / Sweatshirt mit datierter Angebotsquelle und EUR-Basiskosten über Firebase Console anlegen; damit 17/17 Basis-Stückkosten vorhanden. Keine öffentlichen Kosten, Preis-/Verkaufsflags oder Tarife geändert. Vollständige Kalkulation und Release bleiben offen.

- [x] Fehlende private Basiskosten als Ursache der Adminmeldung identifizieren und 14 von 17 über angemeldete Firebase Console ergänzen, inklusive privater Quellenhinweise. Nach Verbindungsfehler vier Einträge erfolgreich erneut durchgeführt. Drei fehlende Kostendokumente/volle Preispläne offen. Quellenhinweis im iOS-Editor anbinden, Build/statische Grenzen bestanden; nicht installiert. private-cost-backfill-2026-10-16.md.

- [x] Aktuellen iOS-Stand mit privatem Preisplaner und Preisvorschlägen für alle 17 Pieces signiert bauen und auf iPhone von Yang D. Nash installieren (devicectl bestätigt). Keine Appdatenrücksetzung, kein Start/Funktionstest, keine automatische Firebasepreisänderung oder Verkaufsfreigabe; yang-iphone-installation-2026-10-16.md.

- [x] Preisvorschläge von vier auf sämtliche 17 eigenen Pieces ausdehnen (MAIN 8 / HORIZON 7 / HENTAI 2); bestehende vier Owner-Bestätigungen von 13 neuen Planungsvorschlägen unterscheiden. Statische ID-Abdeckung, getrennte interne Kostenbasis und Versand-/Gebührenannahmen dokumentiert; keine Livepreis-/Verkaufsfreigabe. collection-price-proposals-2026-10-16.md.

- [x] Vier freigegebene HORIZON-Kundenpreise in den iOS-Piece-Editor integrieren: exakte Katalog-IDs, EUR, nur gesperrte Entwürfe; bestätigte Übernahme auf Basis/Varianten mit normalem Speichern. Keine privaten Einkaufskosten eingebettet, keine Verkaufsflags/Versandtarife geändert. Noch nicht installiert oder in Firebase übernommen.

- [x] Auf Betreiber-bestätigten Original-Stückpreisen eine unveröffentlichte HORIZON-Preisstaffel für vier belegte Modelle rechnen; Gebühren-/FX-/Beschaffungs-/Retourenannahmen und Szenario-Deckungsbeiträge getrennt dokumentieren. Keine Garantie oder Liveübernahme; horizon-price-proposal-2026-10-16.md.

- [x] Drei vorhandene PODpartner-Bestellungen nur lesend als Kostenreferenz prüfen; aktuelle HORIZON-Variantenpreise und historische separate Brandingkosten dokumentieren. EUR-Anzeige nach USD-Vergleich wiederhergestellt. Widersprüchliche 0%-Differenzzeile in allen drei Bestellungen ungeklärt; keine Preis-/Kostenübernahme oder Verkaufsfreigabe daraus. Siehe podpartner-order-cost-audit-2026-10-16.md.

- [x] Private iOS-Preisplanung mit vollständigen Kostenansätzen, DE/EUR/19%-Einzelstückrechnung, konservativer Preisuntergrenze und rundem Vorschlag implementieren; nur in merchandiseCosts speichern, keine automatische Verkaufsfreigabe. Siehe merch-pricing-readiness-2026-10-16.md. Neue Preisplanung noch nicht installiert; reale Kosten/Gebühren und Server-Margenschutz offen.
- [x] Backend-Quelltext: bei aktiviertem Margenschutz fehlende explizite Payment-/Lieferkostenkonfiguration ablehnen statt Defaults als verifiziert zu verwenden. Syntax/statische Prüfung bestanden; nicht deployt, keine Funktionsabnahme. Liveconfig und Anbietergebühren noch einzutragen.

- [x] Owner-Sammelimport auf dem iPhone am 16.10.2026 tatsächlich ausgeführt und serverseitig lesend bestätigt: 17 neue ausgeblendete Produktentwürfe, 34 Bilder, 17 cm-Größentabellen, 131 gesperrte Varianten; alle 58 Shopify-Altimporte archiviert. Keine Löschung/Verkaufsfreigabe. Kalkulation, Lieferfreigabe und Backendrollout weiterhin offen.

- [x] Aktuellen signierten iOS-Importstand am 16.10.2026 auf „iPhone von Yang D. Nash“ installieren (`com.skydown.ios`, Installer bestätigt). Kein Appdaten-Reset, Start oder Funktionstest. Tatsächlicher Owner-Sammelimport und Backendrollout bleiben offen.

- [x] Lokaler iOS-Sammelimport für den geprüften PODpartner-Bestand: 17 ausgeblendete Piece-Entwürfe / drei Kollektionen, 34 echte Front-/Rückvorschauen mit wiederverwendbaren Storage-Uploads, atomare Create-only-Katalogübernahme mit stabilen IDs. TANGAJOE bis Designkorrektur ausgeschlossen; keine Provider-API oder Veröffentlichung. Siehe podpartner-app-draft-import-2026-10-16.md.
- [x] 11 modellbezogene Zentimeter-Größentabellen für 17 Pieces übernehmen, persistieren, in iOS/Android-Produktdetails anzeigen und bestehende Tabellen im iOS-Admineditor bearbeitbar machen. 131 gesperrte Größen-/Farbkandidaten vorbereiten; keine Lieferbestätigung. Quellen: podpartner-size-guides-2026-10-16.md. Geräte-/Funktionsabnahme offen.
- [x] Alten Shopify-Testkatalog im Owner-Sammelimport zur revisionsgeprüften, wiederherstellbaren Archivierung vorsehen; Sichtbarkeit/Verkauf/Sync deaktivieren, Bestellungen/Kosten erhalten. Tatsächliche Cloudbereinigung nicht ausgeführt. Unzulässige Abhängigkeit des manuellen Checkouts/Owner-Briefings vom alten Sync-Schalter im Quelltext entfernt; Backendrollout offen.
- [ ] Nach tatsächlich erfolgtem Owner-Import weitere Colorway-Fotos / reale Varianten / private Lieferantenzuordnung und vollständige Preiskalkulation ergänzen; HORIZON schwarz mit blauem Motiv, HENTAI hell/dunkel, Rest maximal drei verfügbare Farben abnehmen. MAIN-Full-Zip-Farbwahl offen; Sweatshirts nur Faded Black.

- [ ] Gesamten aktuellen Diff konsolidieren und nächsten nachvollziehbaren Git-Snapshot erstellen.
- [ ] GitHub-main erst mit bewusstem CI-Verhalten aktualisieren; vorhandene Testjobs bleiben erhalten.
- [x] Modularen iOS-Debugstand bauen und Android-Kotlinquellen kompilieren (keine Tests); Nachweis in consolidation-2026-10-15.md.
- [x] Signierten iOS-Debugstand auf Betreiber-iPhone installieren (2026-10-15, Yang D. Nash, com.skydown.ios). Nicht gestartet; Backendabhängigkeiten bleiben bis separatem Rollout unaktiviert. Kein Nachweis funktionaler Abnahme.
- [x] Konkrete Betreiber-Abnahmeliste in manual-release-acceptance.md für CRUD, Zahlungsabbrüche, Doppelklicks, Kontowechsel, Versand und Erstattung vorbereiten; nicht ausgeführt.
- [ ] Cloudfunktionen und Rules gemeinsam nach separater Freigabe veröffentlichen.
- [ ] App-Store-Update erst nach bewusster Betreiberfreigabe; keine unbelegte Fehlerfreiheits-/Gewinnzusage.

Aktuelles Paket: verbleibende Release-Risiken schrittweise schließen. Bestell-/Katalogdatenzugriff ist separiert. Variantenauflösung nutzt eigene gespeicherte IDs; fehlende/doppelte IDs und alte Shopify-Referenzen werden abgelehnt. Plattformübergreifende Funktionsabnahme und die offenen Punkte oben bleiben erforderlich. Keine neue Storeplattform, keine automatische PODpartner-Produktion.

## Ergänzung 2026-10-23 – Android Medien und Checkout-Sitzung

- [x] 2026-10-24: Alle zwölf Collabos gegen den 88-Einträge-Videokatalog geprüft. Jojee/Directa mit Inlitore-Arbeiten und Artist-/BTS-Metadaten ergänzt; Phils Spotify-URL-als-ID korrigiert. Native Spotify-Zielauflösung und umbrechende Android-Aktionen ergänzt. Vollständige Abdeckung/Lücken in collaboration-system-audit-2026-10-24.md; sieben Video-Zuordnungen ohne Beleg weiterhin offen. Keine unbelegte Vollständigkeitszusage.

- [x] 2026-10-24: Collabo-Aktionen direkt mit Arbeiten verknüpft: Toprack941 → Mama/Annem; Adnan und J3r-ry → gemeinsames Done Enough. Firebase versionsgeprüft geändert und vollständig nachgelesen; andere Collabos/Seiten/Videos unverändert. Adnans Artist-Page-Kanal bleibt erhalten, kein Kanal für J3r-ry. Keine App-Neuveröffentlichung nötig für diese vorhandenen Linkfelder; Geräteprüfung offen.

- [x] 2026-10-24: Owner-bestätigten Adnan-Kanal geprüft und verknüpft; „Jerry X Adnan (Done Enough)“ plus zugehörigen Short create-only in Firebase ergänzt. Release-/Artist-Credits Adnan + J3r-ry, Kanal ausschließlich Adnan. Nachgelesen; bestehende Videos/Collabos nicht überschrieben. Keine Medien in Firebase Storage, kein Store-Upload. Geräte-/neue Client-Zuordnungsabnahme offen.

- [x] 2026-10-24: Adnan und J3r-ry als Firebase-Artist-Pages und Collabos ergänzt, bestehende Einträge unverändert nachgelesen. iOS-/Android-/Shared-ID-Auflösung und Credit-Aliasse ergänzt. Android kompiliert, Swift-Syntax und statische Prüfungen erfolgreich. YouTube-Links noch beim Owner angefragt; keine geratenen Videolinks. Details: artist-pages-adnan-j3r-ry-2026-10-24.md. Kein neuer Store-Build/Upload.

- [x] Käuferauswahl: Farbe/Größe mit Menü-Pfeil und markierter aktueller Option; offene Menüs werden bei geändertem Optionssatz geschlossen. Mengenwahl als eigener wertbasierter `MerchQuantityStepper` (1–10) mit 48-dp-Iconaktionen, zugänglichen Aktionsnamen, stabiler Kennung und umbrechendem Layout aus dem Shop-Root extrahiert. Preise, Varianten-/Bildauflösung und Kaufberechtigung unverändert. Statische Prüfungen und Release-Kotlin-Kompilation erfolgreich, Geräte-/Kaufabnahme nicht durchgeführt.

- [x] Android-Systembereich wie iOS mit Systemsprache und eigenem Benachrichtigungsstatus gegliedert. Pauschale, nicht belegte „Reminder + Push: fully active“-Anzeige samt Workflow-Behauptungen entfernt. Statusfläche mit erlaubtem/deaktiviertem Icon, zugänglicher Statusänderung und Systemverwaltungsaktion; Bereichsmenü markiert aktuelle Auswahl visuell und semantisch. Keine neue Push-Funktion oder Berechtigung zugesagt; Android-Systemdialog bleibt plattformspezifisch. Geräteabnahme offen.

- [x] Musik-/Videosuche mit gemeinsamem SDK-freien Suchvertrag: Wörter unabhängig von Reihenfolge, Großschreibung und diakritischen Zeichen. Songgruppen enthalten nach der Suche nur passende Clips statt aller Clips einer teilweise passenden Gruppe. Hörprobenzeilen mit expliziten zugänglichen Aktionen, korrektem Lade-/Fehlersymbol und iOS-ähnlichen Zeilengrenzen außerhalb großer Schrift. Statische Prüfungen/Release-Kotlin-Kompilation separat geprüft; funktionale und visuelle Abnahme offen.

- [x] Video-Aufklappflächen mit Pfeil-Icons und zugänglichem Aufklappzustand; ausgewählter Clip mit Check-Icon statt Textsymbol. Seitennavigation kann umbrechen. Allgemeine Disclosure-Bewegung berücksichtigt reduzierte Bewegung; Clipauswahl öffnet/schließt unmittelbar.
- [x] Musik-Fokuskarte mit iOS-Notensymbol und mystischer Kontrast-Farbebene ergänzt; bestehende kompakte Höhe bleibt gemäß iOS-Aufruf `compact: true` erhalten.
- [x] Videofilter wie iOS als adaptives Raster statt horizontal versteckter Leiste: Kanal, Format, Artist, Song, Kategorie; bei großer Schrift einspaltig. Nur vorhandene Formate und optionale Metadatengruppen anzeigen. Treffer/Reset vor dem Player; Reset nur bei aktiven Filtern. Musik-Katalog nutzt den gemeinsamen Texteingabebaustein, zeigt Treffer/Leerzustand-Reset und verwirft den offenen Videodialog beim Künstlerwechsel.
- [x] Checkout-Antworten und Wiederaufnahme an Warenkorb-Sitzungsgeneration gebunden, nicht nur UID. Sitzungswechsel setzen Checkout-UI erneut auf den gespeicherten Zustand. Keine neue Zahlungsautorität und keine Backendänderung.
- [x] Gerätefreie statische Prüfungen und Android `compileReleaseKotlin` erfolgreich; keine funktionalen Tests ausgeführt.
- [ ] Ab-/Anmelden desselben Kontos während laufender Anfrage sowie visuelle Medienzustände am Gerät abnehmen. Gesamte App weiterhin nicht als 1:1 bestätigt. Keine Installation, Cloudbereitstellung oder Storeeinreichung in diesem Paket.

### Eingebettete Player und zugänglicher Videodialog 2026-10-24

- [x] Android ManagedAndroidWebView verwendet per-View onRelease für Freigabe und entfernt Hintergrund-WebViews unter STARTED aus der Composition. Globale pauseTimers-Aufrufe entfernt, damit andere WebViews nicht mitpausiert werden. Medien benötigen explizite User Gesture. Nach Rückkehr frischer Embed statt Hintergrundfortsetzung; Playerposition/Browserhistory können dabei verloren gehen und sind nicht als wiederhergestellt zugesichert.
- [x] Android YouTube-Dialog an verfügbare Höhe gebunden und scrollbar; Aktionen untereinander in voller Breite, Schließen-Icon 48 dp. Externes Öffnen schließt den internen Dialog zuerst. iOS fordert über bestehenden Coordinator Pause vor externer YouTube-Übergabe an.
- [ ] Native Abnahme für geringe Höhe/Querformat/große Schrift, Appwechsel, mehrere WebViews, Spotify-/YouTube-Provider, Fokus und Wiedergabeposition. Kein vollständiger WebView-Sicherheitsaudit, kein unterbrechungsfreies Resume zugesagt. Providerbeschränkungen nicht umgangen. Statische Guards/Swift-Parsing geprüft, Android-Kompilation separat; keine funktionalen Tests, Installation oder Liveänderung.

### Medien: Audiofokus und Unterbrechungen 2026-10-24

- [x] Android: gemeinsame Media3-Factory mit explizitem Musik-/Video-/SilentVideo-Vertrag an neun Player-Erzeugungen in Home, Artistprofil, Songkatalog, Video/Reels, Originaldialog und Agent eingesetzt. Hörbare Medien mit Plattform-Audiofokus und Becoming-Noisy-Pause; stummes Hero-Video ohne Fokusübernahme und mit Lautstärke null. Factory startet nicht selbst; bestehende explizite Aufrufoptionen bleiben erhalten. Intro behält eigenen Fokusvertrag und erhält Becoming-Noisy-Schutz.
- [x] iOS-Hörproben: kein mixWithOthers; fehlgeschlagene Sessionaktivierung startet keinen Player und meldet Fehler. Aktuelle Playerinstanz wird bei beginnender Unterbrechung und oldDeviceUnavailable gestoppt, ohne automatische Wiederaufnahme. Observer beim Stop/Deinit entfernt, verspätete Notifications durch Instanzvergleich abgegrenzt. Nicht pauschal auf alle AVPlayer-/WebView-Komponenten ausgedehnt.
- [x] Bestehenden statischen Playback-Guard um die neuen Quellverträge erweitert. Android compileReleaseKotlin, Swift-Parsing und Guards erfolgreich. Kein vollständiger iOS-Build, keine funktionalen Tests, Fokus-/Anruf-/Bluetoothmessung, Installation oder Liveänderung. Android-native Fokuswiederaufnahme und iOS-Stop unterscheiden sich; diese Policy ist noch nativ abzustimmen. WebView-Audio bleibt eigener Restpunkt.

### Musik-Songkatalog und Medienwechsel 2026-10-24

- [x] iOS-Musikfokus nicht länger auf vier Songs ohne Erweiterung begrenzt: zunächst vier, danach je sechs weitere; separate Rückkehr zu vier. Android ArtistMusicVideoCatalog ersetzt sofortiges Alle-Aufklappen durch denselben schrittweisen Umfang. Neue Aktionen DE/EN lokalisiert. Nur bereits geladene Songs, keine zusätzliche Netzwerkpaginierung behauptet.
- [x] iOS stoppt Hörprobe ausdrücklich beim Künstlerwechsel, vor zugehörigem Video und vor externem Songoriginal. Android-Menü für zugehörige Videos verwirft offenen Zustand bei geänderter Video-ID-Liste. Android-Video-ViewModel verwirft alte Listenerantworten nach Reload/Cleared über Generation; vorhandener iOS-Generationsschutz bleibt unverändert.
- [ ] End-to-End-Abnahme: Künstler → Song → mehrere zugehörige Clips → zurück, externe Provider, Hintergrund, Reload während Antwort, Auswahlwechsel während Streaming sowie überarbeitete Layouts. Keine neue Zuordnung aus unbekannten Song-IDs erfunden; vorhandener Titel-Fallback und dessen Grenzen bleiben eigenständiger Restpunkt.

### Gesamtabschluss und Home-Medienziele 2026-10-24

- [x] Bestehenden Gesamtplan `app-parity-master-plan-2026-10-22.md` um verbindliche Fortschreibung erweitert: High-End-Gestaltung zusätzlich zur Parität, 16 Abnahmebereiche, gemeinsame Qualitätsgates und konkrete bekannte Lücken. Kein Gesamtabschluss behauptet. Quellenindex 142 Swift-/27 Kotlin-Dateien separat; keine Gleichsetzung Datei = Screen oder indexiert = vollständig auditiert.
- [x] Android Home-Hero/Utility/People-Fallback öffnet echte music-/video-Shellziele statt bei beiden Aktionen nur denselben Mediencluster anzuscrollen. Beide Home-Player vor Navigation gestoppt, aktive Kennungen zurückgesetzt. Optionaler lokaler Fallback bleibt für nicht verdrahtete Standalone-Verwendungen.
- [x] Statische Gesamtchecks und Android compileReleaseKotlin erfolgreich. iOS-Referenz nur lesend verglichen, kein neuer iOS-Build. Keine funktionale/visuelle Abnahme, Geräteinstallation, Daten-/Backendänderung oder Veröffentlichung.

### Künstler entdecken: durchgehende horizontale Leiste 2026-10-24

- [x] Normale Musik-Discovery auf iOS/Android zeigt alle gefilterten Künstler im bestehenden Lazy-Horizontal-Layout statt zusätzlich auf Sechser-Seiten begrenzt zu sein. Suchergebnisse bleiben paginiert und zugänglich; keine Künstler-/Profil-/Wiedergabefunktion entfernt. DE/EN-Hinweis benennt horizontales Entdecken.
- [x] iOS-Scrollposition als Künstler-ID im Screen-State, auch bei Auswahl aus Suchergebnissen aktualisiert. Android erhält vorhandenen LazyListState statt bei jeder Liste auf Index 0 zu springen; echte Auswahl außerhalb des sichtbaren Ausschnitts wird eingeblendet, bei Reduce Motion ohne animiertes Scrollen. Kein Autoplay oder automatischer Künstlerwechsel beim Wischen.
- [ ] Native Abnahme: lange Listen, VoiceOver/TalkBack, große Schrift, Suche öffnen/schließen, Profil öffnen/zurück, Live-Reordering und Screen-Neuerstellung. Keine Zusicherung prozessübergreifender Positionserhaltung oder visuell identischer Zentrierung. Neue Künstler werden weiterhin über bestehende Datenquellen geladen, nicht durch neue Listener pro Karte.

### Scrollrichtung und Orientierung 2026-10-24

- [x] Bestehende Orientierung geprüft: iPhone Portrait, iPad alle Richtungen, Android ohne Lock. Keine pauschale Querformatfreigabe oder Activity-configChanges-Umgehung. Entscheidungen und offene Zustands-/Gestenabsicherung in `docs/spatial-navigation-and-orientation-2026-10-24.md`.
- [x] Einzelne Künstleraktion im Android-Musik-Hero nicht mehr horizontal versteckt. Gemeinsame BrandPills mit Textumbruch und ausreichender Mindesthöhe (iOS bestehender Touch-Token, Android interaktiv 48 dp). Statische Gesamtchecks, Swift-Parsing und Android compileReleaseKotlin erfolgreich.
- [ ] Drehung, große Schrift, schmale Fenster, Tastatur und Rückkehrzustände funktional/visuell abnehmen. Kein vollständiger iOS-Build oder Performance-/Sicherheitsnachweis, keine Installation/Veröffentlichung.

### Gemeinsame Mikrointeraktion 2026-10-24

- [x] Bestehende Druckreaktion weitergeführt statt neues Animationssystem eingeführt. iOS-Tactile-Style und Android-Pressable unterdrücken Skalierung/Versatz bei Reduce Motion. iOS-Style/Modifier ohne animierte Schatten, Sättigung und Helligkeitsfilter. Android: ein gemeinsamer Fortschritt statt drei unabhängiger Animationszustände; vertikaler Versatz in dp statt geräteabhängigen Pixeln.
- [x] iOS SkydownBrandActionButton und BrandHeroPill verwenden nativen ButtonStyle statt zusätzlicher Zero-Duration-Long-Press-Geste. Zusätzliche lokale Selection-Haptik im ActionButton entfernt; Press-Haptik bleibt. Keine verzögerte Aktionsausführung, Timer, Netzwerk-/Firebase-Zugriffe oder dauerlaufende Animation ergänzt.
- [x] Statische Gesamtprüfung, Swift-Parsing und Android compileReleaseKotlin erfolgreich. Keine funktionalen Tests, Performance-/Energie-/Scrollmessung, vollständiger iOS-Build oder Geräteinstallation. Andere Verwendungen des bisherigen Gesture-Modifiers sind noch nicht vollständig umgestellt; Haptik in aufrufenden Aktionen nicht global dedupliziert. Keine pauschale Leistungs- oder 1:1-Zusage.

### Home: Dramaturgie, Metapher und Fakten 2026-10-24

- [x] Bestehenden Home-Hero statt Fremdentwurf weitergeführt: DE/EN „Zwischen Straße und Horizont“ und verständlicher Einstieg über Musik, Filme, Pieces und Menschen. Owner-Overrides bleiben maßgeblich und können die neuen Fallback-Texte weiterhin ersetzen.
- [x] Kapitelintro erklärt ZweiZwei/Skydown als gemeinsamen Kontext. Android-Intro/Headline aus direktem deutschen Text in Ressourcen überführt; übrige Kapiteltexte sind noch nicht vollständig lokalisiert.
- [x] Standardmäßig geschlossene Entdeckung „Hinter dem Horizont“ in beiden bestehenden Kapitelkomponenten: eigener poetischer Entwurf ausdrücklich als Metapher, separat erklärter Luftspiegelungs-Fakt mit externer englischer WMO-Quelle. Keine Behauptung zu viralen China-Clips, numerologischer Wissenschaft oder psychologischer Wirkung. Keine Medienuploads oder neuen Datenlistener. Reduzierte Bewegung und zugängliche Aufklappsteuerung berücksichtigt.
- [x] Statische Guards und Swift-Parsing erfolgreich; Android Release-Kotlin kompiliert. Kein vollständiger iOS-Build, keine funktionale/visuelle Abnahme, keine Installation oder Veröffentlichung. Diese begrenzte Home-Änderung ist keine vollständige High-End-Überarbeitung von Musik, Film oder Gesamt-App.

### Medienwelt: native Hero-Grundlage 2026-10-24

- [x] iOS BrandHeroSurface/Android BrandHeroCard unterstützen optionale lokale Bildquellen als Hintergrund/Fallback. Vorhandene Owner-URL hat Vorrang; bei Laden/Fehler lokales Motiv, andernfalls dunkle Grundfläche. Helle Schrift bleibt nicht mehr auf einer hellen leeren Bildfläche stehen. Bild-Scrim auf beiden Plattformen verstärkt; dekorative Bilder ohne zusätzliche Screenreader-Ausgabe.
- [ ] Yotta-Entwürfe noch nicht als Standardbilder eingebunden. Rechte-/Motivfreigabe, Ausschnitt, tatsächliche Kontraste, Hell/Dunkel und visuelle Abnahme bleiben offen. Keine Behauptung, eine feste Deckkraft garantiere WCAG-Kontrast für jedes Foto. Keine neuen Downloads, Listener oder Hintergrundvideos durch die optionale lokale API.
- [x] Statische Gesamtguards und Swift-Frontend-Parsing erfolgreich; Android compileReleaseKotlin erfolgreich. Kein vollständiger iOS-Build, keine funktionalen Tests, keine Installation oder Veröffentlichung.

### Fotobasierte Markenflächen 2026-10-24

- [x] Lichtwelten erweitert: eigene Hauptlichtquelle/Position/Streuung je Home, Musik, Film, Shop, KI, Verwaltung, je Hell/Dunkel; sechs numerisch gleiche Profile auf beiden Plattformen. Endliche Kontexttransition/Reduce-Motion berücksichtigt, keine Loop/Downloads. Bestehende Screen-Zuordnungen genutzt, keine universelle Status-/Chat-Parität behauptet. Statische Checks, iOS-Simulator-Build und Android-Kotlin bestanden. Neue visuelle Weltenabnahme/Installation offen. Siehe `docs/light-worlds-2026-10-24.md`.

- [x] Home-Markenkomposition: frei gesetzte DE/EN-Horizont-Aussage statt weiterer Karte, doppelte Musik-/Videokarten unter dem Hero entfernt (Ziele in Hero/Tabbar erhalten). Native iOS-Hellmodus-Sichtung durchgeführt; Aussage und vorhandene Wolken-/Logowelt lesbar zusammen. Beide Builds/Checks erfolgreich, Android-/Dunkel-Sichtung offen. Nur Simulator installiert, keine physische Installation oder Cloudänderung.

- [x] Erste native Home-Screenshot-Sichtung im iOS-Simulator: fehlerhafte Wortumbrüche in schmalen Entdecken-Karten erkannt, adaptive Mindestbreite 260 auf beiden Plattformen umgesetzt. Nachher-Screenshot auf iOS angesehen: Titel lesbar, dafür mehr vertikaler Platz. Simulator-Build, Android-Kotlin und Gesamtcheck bestanden. Physisches Gerät, Dunkelmodus, kleine Breiten und Android-Sichtprüfung offen. Siehe `docs/home-native-visual-review-2026-10-24.md`.

- [x] Visuelle Signatur: skalierende Home-Markentypografie auf beiden Plattformen auf 52 angehoben, cinematische Untertitel verstärkt, statische obere Sucher-Ecken für Home-/Film-Fotos. Keine Utility-Titel vergrößert, keine neuen Downloads/Loops. Gesamtcheck, iOS-Debug-Build und Android-Release-Kotlin bestanden (`/tmp/skyos-visual-signature-*.log`). Noch keine native Screenshot-/Geräteabnahme, keine Installation; kein kompletter visueller Relaunch behauptet.

- [x] iOS-KI-Recovery korrigiert: bestätigter Server-Snapshot räumt alten Listener-Fehler auf, Cache nicht; gezieltes Seiten-Retry erhält Cursor/Readlimits, Listenerfehler verbindet explizit neu. Doppelter Reload bei Fehler entfernt. Gesamtcheck und iOS-Build bestanden; Android unverändert, keine Installation/Cloudänderung. Geräteabnahme offen.

- [x] iOS-Chat-Eingabe modularisiert: Entwurf/Sendecallback getrennt von Präsentation, Zeichenlimit/Zähler/Fehler sichtbar, kein stilles Abschneiden, Busy-Rückmeldung, interaktives Tastaturdismiss. iOS-KI-Verlaufsfehler mit explizitem Retry über bestehende Cursor-/Reload-Pfade. Gesamtcheck und iOS-Debug-Build bestanden. Keine Cloudänderung/Installation. Android-Nutzerchat-Oberfläche und funktionale Abnahme weiterhin offen; keine 1:1-Parität behauptet. Siehe `docs/chat-composer-recovery-2026-10-24.md`.

- [x] Merch-Produktauswahl: vorhandene Farben/Größen als direkt sichtbare benannte Optionen statt Dropdowns, Auswahlhäkchen/Selected-Semantics, bei großer Schrift einspaltig. Mengensteuerung, Variantenauflösung, Preise und Checkout unverändert; keine erfundenen Swatches. Gesamtcheck, iOS-Debug-Build und Android-Release-Kotlin bestanden. Keine Datenänderung/Installation/Kauffreigabe; echte Varianten-/Bildwechsel-Abnahme offen. Siehe `docs/merch-visible-options-2026-10-24.md`.

- [x] Settings-Einstieg: adaptive sichtbare Bereichskarten statt Menü, Icons/volle Titel/Auswahlhäkchen, bei Accessibility-Schrift einspaltig. Rollenbedingungen und Callbacks unverändert, iOS-Bereichserklärungen DE/EN lokalisiert. Benachrichtigungs-Systemaktion klarer gestaltet, keine neue Berechtigungslogik. Gesamtcheck/Modulguard sowie iOS-Debug-Build und Android-Release-Kotlin bestanden. Keine Installation; Geräteabnahme, Zustandsmodell-Parität und übrige Settings offen. Siehe `docs/settings-area-cards-2026-10-24.md`.

- [x] Film-Discovery: Kategorien mit geladenen Kataloganzahlen und Auswahlhäkchen direkt sichtbar; Detailfilter für Kanal/Format/Artist/Song aufklappbar mit Aktivzähler. Bestehende Suche, Reset, Pagination und Player erhalten. Eigene native Kategoriekomponenten, statische Modulgrenzen erweitert. Gesamtcheck, iOS-Debug-Build und Android-Release-Kotlin bestanden. Keine Datenänderung/Installation; Geräteprüfung, unbekannte Kategorie-Parität und restliche Android-Lokalisierung offen. Siehe `docs/video-discovery-categories-2026-10-24.md`.

- [x] Collabo-Portfolio auf beiden Plattformen mit modularen Werk-Karten: Thumbnail/Platzhalter, umbrechender Titel, getrennte Open-/Share-Aktionen, Thumbnail bei großer Schrift verborgen. Share enthält nur kanonischen öffentlichen Videolink und Titel; Android-Adapter mit Fehlerbehandlung. Einklappen setzt das Viererlimit zurück. Statische Gesamtprüfung und erweiterte Guards bestanden, iOS-Debug-Build und Android-Release-Kotlin erfolgreich. Keine Datenänderung/Installation; Geräteprüfung und Film-Kategorien offen. Siehe `docs/portfolio-work-cards-2026-10-24.md`.

- [x] Musik-/Artist-Verknüpfungen sichtbarer: wiederverwendbare native Clip-Auswahl mit Thumbnail, Titel, Play-Aktion und progressiver Offenlegung (drei Zeilen, Erweiterung in Dreierschritten). Dropdown-/textlastige Mehrfachauswahl in Song-/Artist-Flächen ersetzt; ID-Wechsel setzt Zustand zurück, Reduce Motion respektiert. Statischer Gesamtcheck, iOS-Debug-Build und Android-Release-Kotlin-Kompilierung bestanden. Keine Datenänderung/Installation; Geräteabnahme und Detail-Parität offen. Siehe `docs/music-film-discovery-2026-10-24.md`.

- [x] Gemeinsame Cinema-Präsentationsschicht für Home-/Film-Bühnen und Musik-Fokus auf beiden Plattformen: neun abgeglichene Tokens, gerichteter Textkontrast, zusätzlicher Bildraum mit Accessibility-Reduktion. Android-Cinema-Texte wachsen statt ein-/zweizeilig abzuschneiden; Musik-Crossfade/Inhaltshöhe nutzen Reduce-Motion-Helfer. Ankunft um 80 Punkte/dp reinen Abstand bei Normalschrift verdichtet. Gerätefreier Gesamtcheck, iOS-Debug-Build und Android-Release-Kotlin-Kompilierung erfolgreich. Keine Installation, keine Cloudänderung. Vollständige Screen-/Zustandsmatrix und verbleibende Grenzen: `docs/experience-universe-2026-10-24.md`. Keine Gesamt-App- oder visuelle Abnahme behauptet.

- [x] Nach Sichtung von 98 weiteren Studio-Vorschauen DSC01739 als dekorativen Musik-Fokus-Fallback auf iOS/Android eingebunden. Remote-Artist-Bild bleibt vorrangig; lokale Fläche auch während Laden/Fehler sichtbar. Keine neue individuelle Zuordnung oder Firebase-Änderung. Vier byte-identische Fotos, insgesamt 762.768 Bytes je Plattform. Statische Gesamtprüfung, Android-Release-Kotlin-Kompilierung und unsignierter iOS-Debug-Build erfolgreich; keine Funktionstests, visuelle Geräteabnahme weiterhin offen.

- [x] Vorauswahl aller 49 Fotos in den zwei Shooting-Serien abgeschlossen; drei stärkste bereits eingebundene Flächenmotive beibehalten, keine weiteren fast identischen Gruppenbilder ergänzt. Drei engere Individualkandidaten bleiben mangels Zuordnung unveröffentlicht. Zusätzliche beschriftete Adnan-Referenzen wegen Bildqualität nicht übernommen. Beide Builds des bereinigten Bildpakets erfolgreich; Einzelporträts weiterhin offen.

- [x] Nicht mehr verwendetes Inlitore-Asset aus beiden App-Paketen entfernt, im lokalen Review-Cache gesichert und über Git wiederherstellbar. Aktiver Paketvertrag: drei Shooting-Fotos, 684.537 Bytes je Plattform. Keine Yotta-Originale gelöscht. Frühere Drei-/Vier-Datei-Zahlen in den Durchgangsnotizen sind historische Zwischenstände.

- [x] Film-Fallback nach erneuter Fotosichtung durch echtes Live-Shooting-Foto DSC_0181 ersetzt (146.508 Bytes, beide Plattformen identisch). Balkonmotiv ausdrücklich ausgeschlossen, Phil-Zuordnung separat von Bildfreigabe dokumentiert. `docs/media/photo-editorial-decisions-2026-10-24.md` nennt tatsächlich gesichtete Bilder und Ausschlussgründe; kein vollständiger 49-Bilder-Audit behauptet.

- [x] Musik-Fokusbild auf beiden Plattformen oben ausgerichtet, mittlere Abdunklung reduziert; Film-Hero mit vorhandenem Inlitore-Produktionsmotiv als lokalem Fallback. Drei Bilddateien zusammen 765.300 Bytes je Plattform im statischen Integritäts-/Budgetvertrag. Individuelle Artist-Fotoauswahl und native Sichtprüfung weiterhin offen.

- [x] Zwei echte Yotta-Shooting-Fotos in bestätigter kühl/warm-Farbrichtung nicht-generativ in Adobe bearbeitet, auf 1.600 px begrenzt und in Home/Einstieg beider nativer Clients als lokale Assets eingebunden. Owner-Home-URL bleibt vorrangig. Keine personenbezogene Zuordnung aus Gesichtern und kein Cloud-Upload.
- [x] Beide eingebundenen Fotos als JPEG auf zusammen 538.029 Bytes je Plattform verkleinert (rund 91 % weniger als PNG-Arbeitsstände), komprimierte Bilder angesehen. Herkunft/Hash/Budget-Manifest und statischer Plattform-/Dateigrößen-Guard in den gerätefreien Gesamtcheck aufgenommen. PNG-Arbeitsstände außerhalb der App gesichert.
- [ ] Vollständige Fotoarchivsichtung und individuelle Artist-/Musik-/Film-Motive offen, ebenso Geräteabnahme. Siehe `docs/media/photo-selection-2026-10-24.md`. Die frühere Aussage „Yotta-Entwürfe noch nicht als Standardbilder eingebunden“ ist für Home/Einstieg durch diesen Schritt überholt, nicht für alle anderen Screens.

### Instagram-Portfolio-Abgleich 2026-10-24

- [x] Native Lichtarchitektur differenziert: gebogener warmer Home-Horizont, seitliches Musiklicht und diagonaler Film-Projektionskegel; ruhigere Owner-/Shop-Flächen. Standard-Wasserzeichen iOS aus, globale Android-Skyline entfernt. iOS-Debug-Simulatorbuild und Android-Debug-Kotlin-Kompilierung erfolgreich, gezielte statische Guards bestanden. Interaktive lokale Raumstudie gerendert und drei Dunkelansichten gesichtet. Kein nativer visueller Paritätsnachweis, keine Funktionstests/Installation/Cloudänderung. Siehe `docs/universe-art-direction-v2.md`.
- [ ] Lichtwelt hinter tatsächlichen nativen Inhalten in Hell/Dunkel, großer Schrift und Accessibility-Modi visuell prüfen; Android-Kontrast-/Transparenzparität und vollständiger Screen-Umbau bleiben offen.

- [x] Beide sichtbaren Profilraster geprüft: 24 Nash-/14 Skydown-Positionen, 36 unterschiedliche Beitragsseiten plus ein zusätzliches Reel. Kein vollständiger Archiv-/Story-Audit behauptet.
- [x] Firebase: Kazzal und Benji7 ergänzt; Adnan-/J3r-ry-Instagram-Links und drei Live-Clip-Credits korrigiert. Cop nach Owner-Bestätigung ausschließlich Adnan zugeordnet. Vier Dokumente atomar geändert und zurückgelesen; erneuter Dry-Run ohne Änderungen.
- [ ] Weitere Festival-Auftritts-Credits von direkten Partnerschaften unterscheiden; Blank ist inzwischen als Anzeigename vom Owner bestätigt, öffentliche Erfassung noch offen; mehrere Werke pro Collaborator zugänglich machen. Details und Quellen: `docs/instagram-portfolio-audit-2026-10-24.md`.
