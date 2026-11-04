# Skydown: Chat-/KI-Aktionen und Orientierung — 04.11.2026

## Umfang

Lokaler Folgepass auf Yotta und `main`, nach der
[Verlaufs-/Navigationsrunde](skydown-conversation-navigation-2026-11-04.md).
Keine Installation, Git-Sicherung, Push, Store-/Serveränderung, reale Nachricht,
Umbenennung, Löschung oder KI-Anfrage ausgelöst. Vorhandene lokale Änderungen erhalten.

Dieser Pass verbessert konkrete verbleibende Unterschiede, ist aber kein Nachweis,
dass sämtliche Chat-/KI-Funktionen oder die gesamte App bereits nativ 1:1 abgenommen sind.

## Nutzerperspektive

| Situation | Verhalten auf beiden Plattformen |
| --- | --- |
| Chatübersicht noch nicht bestätigt geladen | Vorhandene Verbindungs-/Fehleransicht, keine voreilige Leerzustandsbehauptung |
| Geladene Ansicht ohne sichtbaren Chat | Laufender Vorgang vor Fehler, danach Suchtreffer oder Leerzustand; passende Pending-/Attention-/Guidance-Cues |
| Kein Treffer | Suche beschreibt nur bereits geladene Chats; „Suchtext löschen“ verändert keine Nachrichten |
| Noch kein Gespräch | Chatnamen erklären und vorhandene Anfrage öffnen; nur freigegebenes Profil, kein laufender Vorgang/Fehler |
| Anfrage senden | Ein stabiler 22-Punkte-Cueslot, vorhandene Namensvalidierung und explizite Busy-Sperren; kein Close/Back/Outside-Dismiss während der Verarbeitung |
| Anfrage erhalten/gesendet | Endliche Guidance; nur tatsächlich laufende Operationen nutzen Pending. Annehmen/Blockieren bleiben ausdrücklich ausgelöste bestehende Aktionen |
| Chatverbindung | Fehler, Verbindungsaufbau und aktive App-Verbindung klar getrennt; „Verbinden“ nur beim Fehler. Keine Aussage über den Online-Status des Kontakts oder Zustellung |
| KI-Verlauf auswählen | Nur noch vorhandene geladene Session akzeptieren. Abgelehnte Auswahl schließt den Editor nicht |
| KI-/Agent-Titel bearbeiten | Unfertigen Entwurf bei Metadatenupdates erhalten. Titeländerung bleibt im Editor und bestätigt nur die lokale Ansicht |
| KI-/Agent-Verlauf löschen | Bestätigung auf Kontoepoch und Session-ID begrenzt; veraltete/beschäftigte Ziele beim tatsächlichen Bestätigen erneut ablehnen |

Die Leeransicht des geöffneten Nutzerchats spricht bei `busy` neutral von einem laufenden
Vorgang: Derselbe Zustand kann beim Lesen oder Senden gesetzt sein. Er wird nicht pauschal
als neuer Historyabruf ausgegeben. Suchtext wird für den lokalen Vergleich an den Rändern
bereinigt, nicht ungefragt im Eingabefeld überschrieben.

Lottie bleibt Orientierung, nicht Geschäftsbestätigung: keine erfundenen Prozentwerte,
Lesebestätigungen, Typing-/Präsenzanzeigen, Zahlungs- oder Cloud-Speichererfolge. Die aktive
Chatverbindung und eine lokal angewandte Titeländerung erhalten keinen Erfolgsloop.

## Entwicklerperspektive

### Fokussierte Komponenten

- `DirectChatConversationView` aus dem iOS-Inbox-Root herausgelöst, ohne die Timeline-ID-,
  Index-, Scroll- oder Store-Ownership-Struktur zu ändern.
- Gleichnamige Swift-/Kotlin-`DirectChatInboxPresentation` als SDK-freie
  Prioritätspolicy; EmptyState- und LiveStatus-Leaves nutzen vorhandene Tokens/Statepanels.
- Kleine feste Cueslots, direkte Zustandswechsel statt überblendeter zweiter bedienbarer
  Oberfläche. Endliche Inbox-Cues an den Modus gebunden, nicht an jedes Suchzeichen.
- Bestehende Lottie-Adapter behalten ihre Sichtbarkeits-/Vordergrund-/Reduce-Motion-/
  Energiesparregeln. Native Text-/Buttonsemantik bleibt maßgeblich.
- Neue Policy-/Leafbudgets registriert; keine bestehenden Grenzwerte erhöht.

### KI-/Agent-Aktionsgrenzen

Alle vier ViewModels prüfen Busyphase und geladene aktive Ziel-ID erneut vor Umbenennen
oder Löschen. Öffnen prüft zusätzlich aktuelle lokale Storemetadaten; derselbe aktive Chat
ist eine akzeptierte No-op-Auswahl, eine veraltete ID dagegen nicht. Die Rückgabewerte
bestätigen nur lokale Annahme bzw. Metadatenangleichung, **keinen dauerhaften oder entfernten
Speichererfolg**. Bestehende Store-/Synchronisierungspfade und Provider bleiben erhalten.

`AIConversationActionContext` / `AiConversationActionContext` tragen Kontoepoch und Session-ID;
auch Rückkehr A→B→A unterscheidet sich vom alten A-Kontext. Nicht nur Kontoname oder Titel
verwenden. Android liest beim Bestätigen zusätzlich den neuesten ViewModel-Snapshot.
UI-Gates ersetzen keine Serverautorisierung.

`AIConversationRenameDraft` / `AiConversationRenameDraft` unterscheiden zuletzt gesehenen
Metadatentitel und Eingabe. Metadaten ersetzen nur einen unberührten Entwurf. Eine lokale
Rückmeldung übernimmt nur denselben Kontext und denselben abgesendeten Text. Kontextwechsel
löscht private Altentwürfe vor Anzeige/Schreiben. Android bewahrt die vorhandene
SavedInstanceState-Funktion mit typ-/schema-/blank-geprüftem Saver; alte oder ungültige
Formate fallen sicher auf aktuelle Metadaten zurück. Das ist keine neue Datenbank oder
Cloudpersistenz.

Das iOS-Meldefeld begrenzt den vorhandenen 500er-Rahmen jetzt wie Android in UTF-16 und
bleibt während Busy gesperrt. Keine echte Meldung gesendet, keine Moderationsfreigabe behauptet.

### Quellverträge

`check_conversation_navigation.mjs` sichert zusätzlich geladenes Inbox-Gating, lokale Suche,
modegebundene Cues, Anfrage-/Dismissgates, ehrliche Verbindungstexte, aktuelle Aktionskontexte
und die vier ViewModel-Gates ab. Der ältere Consumer-Guard wurde auf den stärkeren
epochgebundenen Kontext statt einer bloßen Session-ID aktualisiert, nicht entfernt.
Quellverträge beweisen keine native Ausführungsreihenfolge oder Sicherheit.

## Ownerperspektive: Betrieb und Kosten

Dieselben sechs lokalen Vektorassets mit 21.617 Bytes Artwork pro Plattform und denselben
gepinnten Runtimes. Keine neue Abhängigkeit, bezahlte LottieFiles-Funktion, Remoteanimation,
Hintergrundaufgabe, Telemetrie oder API aktiviert. Such-/Darstellungspolicies und Cues lösen
keine Firestore-/KI-Aufrufe aus. Explizite bestehende Wiederverbinden-, Anfrage-, Rename-
und Löschaktionen behalten ihre bisherigen Services und Kostenbedingungen.

Keine neue Kostenmessung und kein garantierter Gesamt-Eurodeckel Bestandteil dieses Passes.

## Lokale Nachweise

- Swift-Produktionspolicy für Inbox: acht Flagkombinationen plus Aktions-/Retryfolge bestanden;
  Empfängernormalisierung, zehn Validierungsbeispiele und Eigenkontaktabwehr bestanden.
- Swift-KI-Aktionspolicy: Busy/ungültiger Kontext, A→B→A, Metadaten-/Entwurfserhalt und
  lokale Ergebnisübernahme bestanden; nur tatsächliche SDK-freie Produktionspolicies.
- Swift-Lottiepolicy: 64 Zustandskombinationen und Lebenszyklusfolgen bestanden.
- **41/41 Android-JVM-Tests** in neun Klassen, keine Fehler/Skips: Inboxpolicy 3,
  Empfängerpolicy 3, KI-Kontext/Entwurf 5, SavedInstanceState-Saver 2, Sessionfenster 5,
  KI-Reset 4, Chatkontoepoch 3, Chatabbruch/Listener 9 und Lottiepolicy 7. Neue
  Policy-/Saverfälle und vorhandene relevante Speicher-/Lifecycle-Regressionen;
  keine echten Provider oder Konten. Keine native Compose-Ausführungsabnahme.
- Vollständiger unsigned iOS-Debugbuild erfolgreich. Bestehender AppIntents-
  Metadatenhinweis ohne Frameworkabhängigkeit bleibt nicht blockierend.
- Abschließender Android-Kotlin-/Ressourcen-/Asset-Merge-/Detekt-Lauf erfolgreich,
  auch nach Bereinigung der zwei neu eingeführten Compilerhinweise.
- Alle 59 Quellguards einschließlich Apple-Ressourcensyntax erfolgreich.
- Unabhängiger lesender Review ohne neue konkrete P1/P2; keine native Abnahme daraus abgeleitet.

Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/chat-ki-actions/`, insbesondere
`inbox-policy.log`, `ai-actions.log`, `lottie-policy.log`, `source-final.log`,
`android-tests-build-clean.log` und `ios-build.log`. Der erste Androidaufruf brach wegen
eines falsch qualifizierten Tasknamens vor Durchführung ab; mit der bestehenden
Root-Task `detektAll` korrigiert. Maßgeblich ist der erfolgreiche abschließende Lauf.

## Verbleibende Abnahmegrenzen

Native Tastatur-/Dialog-/Scroll-/SavedState-Reihenfolge, Extremtextgrößen, Querformat,
VoiceOver/TalkBack, Framepacing/Energie und echte Unterbrechungs-/Mehrgeräte-/Offlinefälle
bleiben separat. Keine gemessene Latenzverbesserung oder bildgenaue Plattformgleichheit.
KI-Verlaufspaginierung/Cloud-Speicherbestätigung und vollständige Unicode-Suchparität sind
durch diese lokalen Policies nicht gelöst. Keine echten Rename-/Delete-/Send-/Modell-
oder Billingvorgänge und keine Backend-/Rulesänderungen dieses Durchgangs.
