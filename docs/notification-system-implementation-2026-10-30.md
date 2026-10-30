# Benachrichtigungssystem V1: lokaler Implementierungsstand

Stand: 30.10.2026. Quelltext auf main, nicht committed/gepusht, nicht deployt, nicht installiert, keine echte FCM/APNs-Zustellung. Bestehende fremde Änderungen im Arbeitsstand wurden erhalten. Dieses Dokument ergänzt den [Recherche-/Produktplan](notification-system-plan-2026-10-30.md); es ist keine Freigabe aller dort beschriebenen Ausbaustufen.

## Implementierter Umfang

### Fortsetzung: Verlauf und Bestellabschluss

Der Verlauf hat auf beiden Plattformen die Filter Alle, Ungelesen, Chats, Bestellungen und Support. Diese filtern ausschließlich bereits geladene Einträge; Zähler nennen ausdrücklich den geladenen Ausschnitt, nicht eine angebliche globale Ungelesenzahl. Weitere Seiten bleiben auch bei leerem Filterergebnis erreichbar. Kein neuer Listener, Poller oder zusätzlicher Filter-Backendrequest.

Ein sichtbares Checkmark-Icon markiert einen Eintrag als gelesen, ohne sein Fachziel öffnen zu müssen (iOS zusätzlich Kontextmenü). So bleiben Hinweise auf inzwischen gelöschte Ziele quittierbar. Der Server prüft weiterhin Auth/App Check, Kontokontext und eigene Inbox; ein bereits gelesenes Dokument wird bei einer erneuten seriellen Quittierung nicht nochmals beschrieben. Ratelimit-/Lebenszyklusprüfung läuft weiterhin. Keine Bestell-, Zahlungs- oder Chatmutation durch Quittieren. Noch kein automatisches Gelesen-Setzen beim bloßen Anzeigen oder globales Alle-gelesen.

Kategorieentwürfe werden beim Aktualisieren nicht still überschrieben: Solange sie vom geladenen Stand abweichen, muss gespeichert oder explizit verworfen werden. Pagination lässt den Entwurf unberührt; unveränderte Präferenzen können nicht unnötig gespeichert werden. Bei Server-Revisionskonflikt bleibt der Entwurf erhalten; Verwerfen → Aktualisieren lädt den neuen Stand. Es gibt noch keine geräteübergreifende Entwurfssynchronisierung oder vollständige Schließ-/Prozessende-Wiederherstellung.

Zusätzlich zu Versandkorrekturen ist der bestätigte Übergang auf manual_completed als order_completed verdrahtet. Copy nennt den manuell markierten Bearbeitungsabschluss ausdrücklich **keinen Zustellnachweis**. Trackingnummer bleibt Voraussetzung für dieses Quellereignis; Refund-/Dispute-/Cancelunterdrückung und Stufenprüfung gelten weiterhin. Ein später bearbeitetes/storniertes Ziel macht eine historische Inboxmeldung nicht zu einer aktuellen Zahlungsbehauptung. Kein neuer Carrier-/PODabgleich und keine Kundenmail ausgelöst.

Finale fokussierte Backendprüfung dieser Fortsetzung: vier lokale und **20 Emulatorfälle bestanden**, einschließlich dedupliziertem Abschluss, unterdrücktem alten Versandhinweis und Quittierung eines eigenen fehlenden Ziels ohne zusätzliche Dispatchjobs. Die zwei neuen Emulatorfälle erweitern die unten dokumentierten ursprünglichen 18 Fälle. Native UI-Filtersichtbarkeit/Interaktionen und Präferenzentwürfe sind kompiliert, nicht funktional am Gerät abgenommen. Sämtliche Freigaben bleiben unverändert; weiterhin kein echter Push, Deploy, Storeupdate, Commit/Push oder Installation.

### Backend

Eigenständige Module in `functions/src/notifications`: Policy/Copy, Zugriff/Quellauflösung, API, Ereignisse, Versand, Geräte-/Accountbereinigung und Legacytokenfilter; index.js verdrahtet nur die neue Exportfactory und delegiert bestehende Schnittstellen.

Neue Exporte: `notificationsV1` (App Check-pflichtiger Callable), `notificationChatMessage`, `notificationChatState`, `notificationOrderState`, `notificationSupportMessage`, `notificationDispatch`. MinInstances 0, MaxInstances 1 je Export. Trigger sind auch bei deaktivierter Verarbeitung nach einem Deploy nicht infrastrukturell kostenlos; hier wurde kein Export veröffentlicht.

Erzeugte Ereignisse: neue private Chatnachricht, erstmalige Kontaktanfrage, Annahme, serverbestätigter Zahlungseingang, manuelle Bearbeitung/Produktionsveranlassung/Versand und Supportantwort an den Antragsteller. Keinerlei Checkout-Erfolgsbehauptung durch einen Client. Bestehende Zahlungs-, Bestätigungs-, Rechnungs- und PODabläufe werden weder aufgerufen noch verdoppelt. Keine erfundenen Refund-/Stornoereignisse; bestätigte Zahlungen mit Refund-/Dispute-/Cancelhinweisen und überholte Fulfillmentstufen sind für Push nicht zustellbar.

Stabile Ereignis-ID aus Nutzer, Art, Referenz und Quellrevision; Inbox und Dispatchauftrag werden zusammen angelegt. Die Chronologie verwendet den verfügbaren Fach-/Firestore-Ereigniszeitpunkt statt allein der späteren Triggerbearbeitung. Milisekundengleiche Inboxeinträge werden mit Zeit+Dokument-ID-Cursor lückenfrei paginiert. Trigger sind keine globale Exactly-once- oder Reihenfolgegarantie.

Geräte liegen exklusiv tokengebunden unter `notificationDevices`; Installation und Generation verhindern ein späteres Zurücksetzen durch veraltete Registrierungs-/Abmeldeanfragen. Maximal drei aktive Geräte je Konto, Lease sieben Tage; native Registrierung wird nach Erfolg maximal alle sechs Stunden bei Sitzungs-/Foregroundaktivität erneuert, keine neue Pollingschleife. Explizite Abmeldung ist nach Authlogout über App Check und den privaten Token-/Installationsbesitz möglich, liefert keine Kontodaten. Besitzer-/Generationsprüfung schützt das inzwischen neu angemeldete Konto. Fehlgeschlagene native Abmeldungen bleiben lokal für den nächsten Foreground-/Sitzungsabgleich gespeichert.

Revocation-/Rotationstombstones verhindern, dass alte `users/.../pushTokens` den neueren Gerätebesitz im bestehenden Reminder-Versand umgehen. Pre-Migration-Token ohne neue Zuordnung behalten zunächst ihr altes Verhalten; vor einem Rollout Migration und bestehende Reminder-Sender gemeinsam prüfen, nicht nur neue Trigger deployen. Bereits beim Provider/OS wartende Meldungen lassen sich durch Logout nicht garantiert zurückholen. Sperrbildschirminhalt ist deshalb vollständig neutral.

Vor jedem Geräteversand werden Gerätebesitz/Lease, Kategorien, aktuelle Freigabe, Konto-/Lösch-/Blockzustand und Quellziel erneut geprüft. Eine Sperre nach dem letzten Check kann einen bereits begonnenen Provideraufruf nicht atomar stoppen. Versand wird vor Provideraufruf transaktional beansprucht und mit globalem/per-user Tageskontingent reserviert. Höchstens drei Geräteversuche pro Ereignis, keine automatischen Transportwiederholungen; begrenzt damit Wiederholungen, garantiert aber keine alleinige Providerzustellung. Status `provider_accepted` bedeutet nur Providerannahme, nicht Geräteempfang oder Lesen. Unklare Antwort wird `delivery_unknown`; ein Prozessabbruch kann einen alten sending-Claim zur manuellen Prüfung stehenlassen. Jobs protokollieren Geräteversuche und Providerannahmen ohne Roh-Tokenkopie im Job. Kein Scheduler/automatischer Replay aktiviert.

Private Datensammlungen sind in den vorhandenen lokalen Rules durch den Default-Deny geschlossen; Apps verwenden ausschließlich den Callable, kein direkter Clientwrite in Event-, Geräte-, Capacity- oder Präferenzdaten. Ein neuer zusammengesetzter uid/expiresAt-Index liegt nur als lokale Indexdefinition vor. Die bestehende verifizierte Kontolöschoperation bereinigt neue Kontodaten mit derselben Operationsbarriere und erneuter Gerätebesitzprüfung; sie löscht keine Bestell-/Finanzbelege.

### iOS und Android

Unter Einstellungen → Benachrichtigungen ist ein eigener Verlauf mit den drei getrennten Kategorien **Chats & Kontaktanfragen**, **Bestellungen & Zahlungen**, **Support-Antworten** erreichbar. V1-Kategorien sind zunächst Opt-in. Änderungen sind explizit speicherbar und revisionsgeschützt; alte/fremde Antworten werden im accountgebundenen Transport verworfen. Systemberechtigung wird weiterhin vom OS bestimmt, keine lokale Scheinautorisierung. Android fragt erstmals im passenden Kontext, danach öffnet der Einstieg die Systemeinstellungen. iOS verwendet die vorhandene PermissionStore-Anfrage. Texte sind zunächst DE, Datumsformatierung ist nativ; vollständige Lokalisierung ist offen.

Beide Plattformen verarbeiten versionierte, validierte Event-IDs statt beliebiger URLs/Datenbankpfade. Die FCM/APNs-Anzeige lautet neutral „Es gibt Neuigkeiten in deiner App.“; weder Name, Nachrichtentext, Artikel, Betrag noch Adresse werden im Lockscreenpayload offengelegt. UID/Ereignis-/Gruppierungsreferenzen sind dennoch private technische Metadaten, kein Ende-zu-Ende-Verschlüsselungsnachweis.

Beim Antippen muss das richtige Konto angemeldet sein. Der Server löst das Ziel erneut auf und autorisiert es: Chat öffnet das konkrete Gespräch, Support das konkrete Anliegen, Bestellung die vorhandene Bestellansicht mit Fokus auf die passende Seite/Listenposition. Konto-/Zielwechsel und gelöschte Ziele können die Auflösung ablehnen. Ein persistierter Checkout-/Zahlungszustand wird dadurch nicht verändert. Kalt-/Warmstart und onNewIntent/didReceive sind verdrahtet, aber noch nicht am Gerät abgenommen. iOS verwendet die bestehende modale Queue, statt gleichzeitig konkurrierende Rootsheets zu öffnen.

Im Vordergrund werden neue V1-Pushbanner unterdrückt; laufender Chat und ein lokaler Hinweis am Benachrichtigungseinstieg liefern die Orientierung. Aktuell ist dieser Hinweis vor allem im Einstellungsbereich sichtbar – keine fertig abgenommene globale In-App-Banner-/Unreadlösung. Android hat eigene Channels und ein monochromes Statusicon, IDs/Tags gruppieren pro Fachreferenz. OS-Systemoberflächen sind bewusst nicht pixelidentisch.

## Freischaltung und Kosten: alles weiterhin aus

Für Ereignisanlage/Dispatch sind **beide** Freigaben erforderlich: Umgebungswert `NOTIFICATIONS_V1_ENABLED=true` und `system/runtimeConfig.notificationsV1.enabled=true`. Außerdem muss die jeweilige Kategorie explizit true sein, Lockdown aus und userWritesEnabled nicht false. Unbekannte/fehlende Tageskontingente führen zu capacity_paused, nicht unbegrenztem Versand. Eigene Registrierung/Präferenzen sind nach gezieltem Backenddeploy schon vor Versandfreigabe vorbereitbar.

Dokumentationsbeispiel, kein geschriebener Livewert:

```json
{"notificationsV1":{"enabled":false,"chats":false,"orders":false,"support":false,"globalDaily":500,"userDaily":50}}
```

Dies ist ein Vorschlag für eine spätere kontrollierte Aktivierung, kein aktuell bestätigter Betreiberwert. V1 API hat 30 Aktionen/Minute und 300/Tag pro Konto; Sicherheitsabmeldung bleibt als gerätebegrenzte Capability erreichbar. Globale Dispatchkontingente zählen logische Versandreservierungen, nicht Euro oder sämtliche API-/Trigger-/Firestorekosten. FCM-Transport ist kein Firebase-Gesamtpreisdeckel. Datenbank, Logs, Prüfzugriffe, Triggerinvokationen und bestehende Reminder/Maildienste können weiterhin Kosten erzeugen. Billingexport und KIbudgets wurden nicht verändert.

## Prüfungen und Reproduktion

- Android: finale Kotlin-Kompilation erfolgreich; kein APK installiert/signiertes Release erzeugt. Bestehende Warnungen zu AppCartStore-Kopiersichtbarkeit und alten OpenInNew-Icons sind keine neue Fehlerfreiheitserklärung.
- iOS: vollständiger unsignierter Debugbuild erfolgreich (Exit 0), keine Geräteinstallation.
- Gesamte gerätefreie statische Qualitätsprüfung inkl. neuem Notificationguard/Backendsyntax, JSON und git diff --check erfolgreich.
- Finale fokussierte Tests: vier lokale Policy-/Exportprüfungen und 18 Firestore-Emulatorfälle, jeweils vollständig bestanden (Exit 0), auch nach der finalen Transportzählungsänderung. Provider und Kontoexistenzdienst sind im Emulator injizierte lokale Stubs; kein echtes Modell, Kauf, Authkonto oder FCM-Aufruf. Emulatorhost muss localhost/127.0.0.1 sein und Projektnamen beginnen mit demo-.
- Fälle: App Check/Auth/Kontokontext, Generation/Logout/Tokenrotation/Gerätelimit, fremde Ziele/Rules, Legacytokenfilter, Präferenzkonflikt, Cursor, Replay, Freischaltung, parallele Claims/Capacity, Block/Löschung/Kategorie, Providerunsicherheit, Zahlungsereignis ohne Mailmutation, konkrete Supportauflösung ohne Staffdaten, überholte/refundierte Bestellung, Kontobereinigung.

Kommandos aus functions mit lokalem JDK/Emulator: `npm run test:notifications:local` und `npm run test:notifications:emulator`. Keine umfassende neue Repo-Testsuite ausgeführt. `node scripts/check_device_free_quality.mjs` bleibt rein statisch; die Exportliste erkennt die neue Factory ebenfalls ohne Providerinitialisierung.

## Noch nicht als fertig ausgeben / vor Live entscheiden

1. Echte iOS/APNs- und Android/GMS-Zustellung, Fokus/Erlaubnis, Prozessende, Offline/Logout, Multi-Gerät, modale Navigation und Reaktivität am Gerät; auch verbleibende generische queued-OS-Hinweise nach Logout. Devicecap-/Index-/Coldstartverhalten im später autorisierten Staging prüfen.
2. Globale In-App-Banner, einzelne Chats stummschalten, sichere OS-Direktantworten, native MessagingStyle/Communication-Intents und echte Unread-Badges sind separate Ausbauschritte. Es gibt keine neuen kosmetischen Platzhalter dafür.
3. Owner-Versandpanel/Alarmierung, Deviceverwaltung über die drei registrierten Geräte hinaus und kontrollierter Prozess für sending/delivery_unknown/ausgeschöpfte Kapazität sind noch nicht fertig. Freischalter/Limits sind serverseitig vorbereitet, keine vollständige Owner-Appoberfläche behauptet.
4. Langfristige Aufbewahrungs-/TTLentscheidung für Inbox/Jobs/Tombstones, Detail-Lokalisierung und rechtliche Produkttexte. expiresAt steuert hier Versand/Geräteleases, keine heimlich aktivierte Firestore-TTL oder automatische Löschung. Kontolöschung ist integriert, keine allgemeine Datenbankbereinigung ausgelöst.
5. Refund/Storno/Dispute-Push, Betreiberwarnungen, Release-/Merch-Marketing und Reminder-Doppelauslösung zwischen lokalem Alarm und Legacyremote bleiben eigene Adapter-/Produktarbeit. Marketing wird nicht still aktiviert.
6. Zielgerichtete Veröffentlichung der neuen Exporte **und** der betroffenen bestehenden Reminder-/Löschfunktionen sowie Index; kein blinder Deploy aller übrigen uncommitteten Functions-/Rulesänderungen. Storeupdate für neue native Clients separat freigeben. Keine Garantie fehlerfreier Zustellung oder weltweiter/pixelidentischer Plattformparität aus Kompilierung/Emulator ableiten.
