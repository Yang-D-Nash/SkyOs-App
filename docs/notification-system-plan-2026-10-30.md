# Benachrichtigungssystem: Recherche, Iststand und Umsetzungsplan

Stand: 30.10.2026. Quellen- und Codeaudit, kein implementierter Push-Rollout. „2027“ bezeichnet den Qualitätsanspruch, keinen bereits verifizierbaren künftigen Standard. Kein Gerät installiert, keine Cloudkonfiguration, Versandprobe oder Storeversion verändert.

Fortsetzung am selben Tag: Der lokale V1-Quelltext ist inzwischen implementiert. [Umfang, bestandene Prüfungen und verbleibende Grenzen](notification-system-implementation-2026-10-30.md). Die folgende Recherche und offene Produkt-Roadmap sind nicht mit einer Livefreigabe gleichzusetzen.

## 1. Historischer Ausgangsstand vor V1 (nicht der aktuelle Implementierungsstand)

- iOS: `Services/App/NotificationPermissionStore.swift` bildet tatsächliche Systemberechtigung ab; Autorisierung erfolgt explizit. `Services/App/AppServices.swift` enthält FCM/APNs-Tokenregistrierung über upsertPushToken. `SkydownApp.swift` übernimmt APNs-Gerätetoken. Ein vollständiger UserNotifications-Delegate für Vordergrunddarstellung und Tipprouting ist in diesen Pfaden nicht vorhanden.
- Android: POST_NOTIFICATIONS im Manifest, PermissionCoordinator, TokenRegistry und PushTokenSyncClient vorhanden. `data/SkyOsFirebaseMessagingService.kt` verarbeitet in onMessageReceived ausschließlich type=reminder. Das ist kein vollständiger Chat-/Bestellrenderer; Betriebssystemdarstellung von Hintergrund-Notificationpayloads ist davon zu unterscheiden.
- Native Settings zeigen überwiegend den Systemstatus, keine vollständige kontogebundene Kategorien-/Vorschau-/Chatmute-Verwaltung.
- Backend: bestehende Registrierung und Reminder-Versand liegen noch in `functions/index.js`; Versand lädt dort bis zu 500 Nutzer-Token, verwendet reminder-Payload und durchgehend hohe Androidpriorität. Dieses Legacyformat nicht als universellen Chat-/Commercevertrag wiederverwenden.
- Commerce: `src/payments/customer-order-outbox.js` hat getrennte Jobs für Bestätigung/Rechnung sowie Zahlungsprüfung und Transportzustände. `customer-order-confirmation.js` beschriftet Bestätigung ausdrücklich nicht als Rechnung. Neue Pushereignisse dürfen diese Fachprozesse nicht doppelt anlegen oder Zahlung bestätigen.
- Chat: Nachrichten-, Annahme-, Blockier- und Moderationspfade vorhanden, aber kein vollständiger Pushanschluss in den geprüften Chatmodulen.
- In den geprüften Tokenpfaden fehlt ein vollständiger Gerätebesitz-/Abmeldevertrag. Ein unter users gespeicherter Token plus uid-Payload beweist keine exklusive Zuordnung nach einem Kontowechsel. Kein Nachweis aktueller Live-APNs-Schlüssel, Pushflags, Zustellung oder vollständiger Logoutbereinigung aus diesem Sourceaudit.

## 2. Ereignisse und Nutzererlebnis

| Bereich | Ereignis | Verhalten / Ziel |
| --- | --- | --- |
| Chat | Neue Nachricht | Standardvorschau neutral „Du hast eine neue Nachricht“, Gespräch öffnen; eigene Nachricht nie an dasselbe Konto zurückpushen |
| Kontakt | Anfrage / Annahme | Anfrage öffnen bzw. Gespräch erreichbar machen; wiederholte identische Anfrage ist kein neues Ereignis |
| Bestellung | Zahlung bestätigt | Nur kanonischer serverbestätigter Zahlungsübergang; Bestelldetail öffnen, nicht Browser-Checkout-Erfolg vertrauen |
| Bestellung | Bearbeitung / Produktion | Nur tatsächlich gespeicherter Owner-/Fulfillmentfortschritt. Zahlung alleine bedeutet bei manueller PODbestellung keine bereits gestartete Produktion |
| Bestellung | Versand / Erstattung / Storno | Nur belegte Zustände, bei Versand vorhandene Trackingdaten; Nachricht ist keine Rechnung und kein Zustellnachweis |
| Support | Antwort / Übernahme / Abschluss | Eigenes Anliegen öffnen, keine internen Support-/Ownernotizen veröffentlichen |
| Erinnerung | Nutzerbestimmte Fälligkeit | Bestehende lokale und entfernte Wege gegen doppelte Auslösung abgleichen |
| Inhalte | Release / Drop / gefolgter Artist | Gesondertes Opt-in, keine automatische Werbung für alle Konten; spätere Ausbaustufe |
| Owner | Bezahlte Bestellung / Zustellfehler / Betriebsrisiko | Getrennte berechtigte Betreiberansicht, keine privaten Kosten im Kundenpayload; Kostenwarnung nur mit bekannter Datenbasis |

In-App-Inbox und Fachzustand bleiben maßgeblich, wenn Push abgelehnt, verspätet, unterdrückt oder verloren ist. Push ist ein Hinweis, keine garantierte Echtzeittransaktion. Identische Inhalte, Präferenzsemantik und Ziele in beiden Apps; Lockscreen, Systemdialoge, Fokus/Channels und Schriften bleiben OS-nativ.

## 3. Architektur und Grenzen

1. Domainereignis aus kanonischer erfolgreicher Mutation erzeugen; stabile eventId aus Ereignisart, Fachreferenz und Revision. Keine Nachricht aufgrund eines beliebigen Clientpayloads versenden.
2. Gezielte Outbox/Dispatchmodule unter `functions/src/notifications`, nur Verdrahtung im Compositionroot. Ereignisanlage möglichst mit Fachmutation atomar; falls ein Firestoretrigger verwendet wird, Wiederholungen und Reihenfolgevertauschung berücksichtigen. Kein Exactly-once-Versprechen über DB und FCM hinweg.
3. Kontogebundene, private Benachrichtigungseinträge mit erlaubtem Typ, opaque Referenz, Zeitpunkt und Bearbeitungszustand; keine Kopie des gesamten Chats oder privater Lieferanten-/Kostenbelege. Initial begrenztes Fenster mit explizitem Nachladen. Aufbewahrung/Löschung separat festlegen, nicht Finanzbelege aus einer Inboxbereinigung löschen.
4. Geräte-/Installationsbesitz atomar und eindeutig binden; Tokenrotation, Konto-/Gerätewechsel, Logout, Kontolöschung, Berechtigungsentzug und ungültige Providerantworten behandeln. Bestehende Reminder nicht durch einen stillen Schemawechsel zerstören. Neue FCM/FID-Dokumentation nur nach Prüfung der konkret gepinnten SDKs übernehmen, keine blinde APIumstellung.
5. Vor Versand aktuellen Konto-/Lösch-/Block-/Präferenzstatus prüfen. Private Chats nicht über öffentliche Topics verteilen. Im Push standardmäßig weder Nachrichtentext noch Name/Artikel/Adresse/Betrag, sondern neutraler Hinweis und minimales versioniertes Ziel. Technische Referenzen sind ebenfalls private Metadaten.
6. Strikter Payloadparser mit Allowlist für Typ/Version/Referenz; keine frei eingebbaren URLs oder Firestorepfade. Tap nach Kaltstart/gesperrter App/Logout zunächst bis zum passenden angemeldeten Konto zurückhalten; Ziel erneut autorisieren und Fachzustand laden. Gelöschte, blockierte, fremde oder veraltete Ziele erhalten eine verständliche Rückfallseite, niemals ungeprüfte Detailansicht.
7. Vordergrund: offenes eigenes Gespräch bekommt kein zusätzliches störendes Banner. Anderes Gespräch kann dezent angekündigt werden. Lokaler Bildschirmstatus ersetzt keinen serverweiten Lesebeweis. Gruppierung nach Gespräch/Bestellung und begrenzte TTL; Zusammenfassung darf Inbox/Fachzustand nicht ersetzen.
8. Fehler-/Transportzustände unterscheiden: queued, provider_accepted, retryable, expired, disabled, failed und gegebenenfalls delivery_unknown. FCM-Annahme ist weder Geräteempfang noch menschliches Lesen. Bounded Retry/Lease/Backoff, keine Endlosschleife oder pauschale Wiederholung finanzieller Aktionen.

## 4. Einstellungen und Plattformqualität

Gemeinsame In-App-Kategorien: Chats, Kontaktanfragen, Bestellungen, Support, Erinnerungen; Inhalte/Marketing separat. Systemberechtigung ist kein frei simulierbarer Appschalter. Vorschauen zunächst neutral; spätere Inhaltsvorschau bewusst freigeben. Einzelne Chats stummschalten, keine gefälschten Badge-Zähler. System-Fokus und Nutzerprioritäten nicht mit Critical-/Time-Sensitive-Flags umgehen.

Erlaubnis kontextbezogen anbieten, etwa nach Chatprofil-/Anfrageeinrichtung oder einer Bestellung, nicht pauschal als Startsperre. Ablehnung lässt App und Bestellverlauf nutzbar. Android benutzt verständliche Channels; echte MessagingStyle-/Conversationintegration gesondert prüfen. iOS Communication Notifications/Intentintegration sind eigene Erweiterungen mit Capability-/Privacyprüfung, nicht durch ein normales Banner bereits erfüllt. Direktantworten aus dem Lockscreen erst nach Auth-/Block-/Budget-/Wiederholungsprüfung integrieren; kein Platzhalterbutton.

## 5. Kosten und Ownerkontrolle

FCM ist laut Firebasepreisübersicht kostenlos. Firestore, Functions/Run, Logs, Trigger, Scheduler, Egress und optionaler Mailversand können zusätzliche Kosten verursachen. Kostenfreiheit von FCM ist kein Firebase-Gesamtdeckel; bestehendes gemeinsames KIbudget gilt nicht automatisch für Push.

Vorgeschlagene Startstrategie, noch nicht aktiviert: Ereignisgesteuert statt Polling/regelmäßiger leerer Scheduler, Wiederverwendung vorhandener Fachereignisse, höchstens drei aktive Geräte je Konto als zu bestätigendes Fanoutlimit, konfigurierbare globale/per-account Tageskontingente und getrennte Schalter je Kategorie. Aktivität/Kosten nicht durch hochfrequente Presencewrites messen. Pro Ereignis höchstens eine logische Nutzerbenachrichtigung, gebündelte Oberflächen und beschränkte Transportversuche; tatsächliche Provider-/Netzwerkduplikate können dennoch vorkommen.

Berechnungsmodell: Ereignisse × DBoperationen + Dispatchläufe × Laufzeit + aktive Geräte × Providerdispatch + Speicher/Logs. Konkrete Monats-Euros erst mit Region, vorhandener Free-Tier-Nutzung und Messung ausweisen. Nicht behaupten, 1 € oder 5 € für das ganze Projekt technisch garantieren zu können. Bei pausiertem Push bleibt Bestellen/Chat/Fachverlauf nutzbar; Owner kann Versandlimits/Fehlerstände lesen, aber keine private Chatleseberechtigung daraus ableiten. Keine neue Billingexportaktivierung.

## 6. Reihenfolge und Abnahme

- [x] P0 Quelltext: Geräte-/Logout-/Kontowechselgenerationen, Präferenzen und versionierter Payload-/Eventvertrag; vorhandene Mail-/Reminderpfade abgeglichen.
- [x] P1 Quelltext: Modulare standardmäßig geschlossene Outbox für Chatnachrichten und serverbestätigte Zahlung; keine automatische Produktionsbehauptung.
- [x] P2 Quelltext: Native Empfangs-/Foreground-/Taprouter, kontextbezogene Erlaubnis und Kategorienoberfläche mit In-App-Verlauf. Kompiliert, keine Geräteabnahme.
- [x] P3 Teilumfang Quelltext: Annahme-/Supportantwort-/Fulfillmentereignisse und Gruppierungsreferenzen.
- [ ] P3 Ausbau: einzelne Chats stummschalten, OS-Kommunikationsintegration, Unread-Badges, Inhalts-Opt-in und vollständige Owneroberfläche.
- [x] Gezielte lokale und Firestore-Emulatortests separat erlaubt und ausgeführt: vier lokale und inzwischen 20 Emulatorfälle bestanden; keine echten Provider/Käufe/Livekonten. Hinzu kommen vier lokale und sieben Emulatorprüfungen der manuellen Abwicklung, siehe [Bestellfortschritt](merch-order-progress-2026-10-30.md).
- [ ] Vor Live: reale Sandboxprovider-/Geräteabnahme und Betriebs-/Aufbewahrungsprozess gesondert abstimmen.
- [ ] Geräteabnahme: Vordergrund, Hintergrund, terminierter Prozess, Offline, Fokus, abgelehnte Erlaubnis, Logout/Kontowechsel, Tokenrotation, Multi-Gerät, Tap auf gelöschtes Ziel, Bestellung bezahlt/erstattet und mehrfaches Ereignis.
- [ ] Nur nach eigener Freigabe deployen und begrenzt aktivieren; Storeupdate für neue native Empfangs-/Routing-/Einstellungen erforderlich. Bestehende Storeapp erhält fehlenden nativen Code nicht durch alleinigen Firebase-Deploy.

## Primärquellen

- [Apple: Notifications](https://developer.apple.com/design/human-interface-guidelines/notifications) – vertrauliche Inhalte vermeiden, Vordergrund nicht doppelt stören.
- [Apple: Managing notifications](https://developer.apple.com/design/human-interface-guidelines/managing-notifications) – Kategorienentscheidungen, Fokus und ausdrückliches Marketing-Opt-in.
- [Apple: Asking permission](https://developer.apple.com/documentation/usernotifications/asking-permission-to-use-notifications) – Erlaubnis im sinnvollen Kontext.
- [Android: Notifications and conversations](https://developer.android.com/social-and-messaging/guides/communication/notifications-conversations) – Channels, MessagingStyle, native Gesprächsintegration.
- [Android: Runtime permission](https://developer.android.com/develop/ui/compose/notifications/notification-permission) – POST_NOTIFICATIONS und kontextbezogene Anfrage.
- [Firebase: Pricing](https://firebase.google.com/pricing) – FCM kostenlos, weitere Produkte separat.
- [Firebase: Message types](https://firebase.google.com/docs/cloud-messaging/customize-messages/set-message-type) – Vorder-/Hintergrund und fehlende eingebaute E2EE des Transports.
- [Firebase: Registration management](https://firebase.google.com/docs/cloud-messaging/manage-tokens) – Frische, Rotation und ungültige Registrierungen, neue FID-APIs nur versionsgeprüft übernehmen.
- [Firebase: Firestore triggers](https://firebase.google.com/docs/functions/firestore-events) – mindestens einmal, Reihenfolge nicht garantiert.
- [Firebase: Message lifespan](https://firebase.google.com/docs/cloud-messaging/customize-messages/setting-message-lifespan) – Verfall und verzögerte Zustellung.
