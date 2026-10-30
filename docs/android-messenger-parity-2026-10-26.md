# Android ↔ iOS: erster gemeinsamer Nutzerchat-Kern

## Auftrag und tatsächlicher Umfang

Owner bestätigt, Android und iOS auf denselben Produktstand zu bringen. Dieses Paket schließt die bisher ganz fehlende Android-Nutzerchatbasis, nicht die gesamte appweite Parität. Funktionierende KI-Textserverrevision bleibt unverändert. Alle Änderungen lokal auf main; kein Gitcommit/-push, keine Installation, Cloud-/Rulesbereitstellung oder Storeeinreichung in diesem Paket.

## Abgeglichener Quellumfang

| Ablauf | iOS | Android |
| --- | --- | --- |
| Home-Einstieg | vorhandenes Toolbaricon und Chatkarte | neuer Toolbar- und Karteneinstieg, identische Bedeutung |
| Navigation/Konto | accountgebundener Store/Service | Route chats, UID-gebundene VM/Repository und Compose-key; Anmeldung erforderlich |
| Profil | Chatname/Anzeigename erstellen, Handle teilen | dieselben Serverfelder und Aktionen, System-Teilen |
| Inbox | Suche, Anfrage/aktiv/gesendet/blockiert, Cursor | dieselbe Gruppierung, lokale Suche, Cursor |
| Gespräch | Bestätigung bei eingehender Anfrage, Block/Melden | dieselben Aktionen und Freigabeschritte, Meldegrundbestätigung |
| Schreiben | 2000 UTF-16-Einheiten, stabile ID bis Fehlerwiederholung | gleicher Serververtrag, Wiederverwendung der unbestätigten ID |
| Senderückmeldung | nach Serverbestätigung lokal anzeigen, kein zusätzlicher Nachrichtenabruf | ebenso; keine erfundenen Zustell-/Lesebestätigungen |
| Verlauf | jüngstes Fenster, ältere Seiten, unten beginnen | reverse LazyColumn, ältere Seiten, unten beginnen |
| Echtzeit | eigene Inbox <=30, offener Thread <=40 | identische Firebasefenster, keine direkten Writes |
| Lebenszyklus | View-/Scenewechsel beendet Listener, Kontoprüfung | Navigation/ON_PAUSE beendet Collector, Authlistener/Kontoprüfung |
| FAQ | vorhandener lokaler App-FAQ-Helfer | vorhandener lokaler App-FAQ-Dialog wiederverwendet |

Die Farb-/Typografiesysteme bleiben die vorhandenen nativen SwiftUI-/Compose-Systeme. Gleiche Zustände/Aktionen sind kein Beleg pixelidentischen Aussehens. Medien, Shop, Settings und andere Bereiche werden hier nicht pauschal als identisch markiert.

## Module und Sicherheit

Android: SDK-freie Records/Repositoryschnittstelle unter `model/chat`; Firebaseadapter unter `data/repository`; UI-State/Orchestrierung in eigener ViewModel; Chatdarstellung, Nachrichtenbubble und Homekarte getrennt. Composition Root verdrahtet nur Route/Factory; keine neue Chatlogik in SkydownApp. Settings/Home erhalten Callbacks statt Datenbankzugriff.

Servercallable directChat bleibt Autorität für Setup, Anfrage, Accept, Send, Block und Report. Keine Regeln auf dem Gerät umgangen, kein direktes Schreiben in Firestore. Livefenster verwenden weiterhin die noch nicht bereitgestellten, standardmäßig geschlossenen Read-Rules aus dem iOS-Paket. Rollen erlauben keine allgemeine Einsicht in fremde Nachrichten. Listener stoppen/ignorieren Daten nach Kontowechsel, Cache-Snapshots werden nicht als serverbestätigte Liveantwort ausgegeben.

Gemeinsamer Ladefix: Listener beider Plattformen aktivieren MetadataChanges. Ohne diesen Schalter kann ein initialer Cache-Snapshot ignoriert werden, während die nur metadatenbasierte Serverbestätigung nie im UI ankommt. Die Änderung beseitigt diese konkrete Quellursache; keine gemessene Gerätestartzeit daraus ableiten.

iOS-Composercounter auf UTF-16 ausgerichtet: Swift String.count zählt anders als JavaScript/Kotlin; Emoji-Nachrichten dürfen nicht im UI gültig erscheinen, obwohl der Server die 2000-Einheiten-Grenze ablehnt. Das ist eine gemeinsame Protokollgrenze, kein zusätzliches Kundenlimit.

## Verifikation

- Android-Kotlin-Kompilation erfolgreich, vollständiger assembleDebug inklusive DEX/APK erfolgreich. Neue Homeicons zunächst mit nicht verfügbarer AutoMirrored-Chevron-Variante fehlgeschlagen; auf vorhandene ArrowForward-Variante korrigiert. Finale assembleDebug-Wiederholung nach MetadataChanges erfolgreich (Exit 0, 58 Tasks). Artefakt: `androidApp/build/outputs/apk/debug/androidApp-debug.apk`; Debugbuild, kein Store-Release.
- Vollständiger unsignierter iOS-Debug-Gerätebuild nach UTF-16-/MetadataChanges-Anpassung erfolgreich (Exit 0).
- Chat-Schichtenguard auf Android-Domain/VM/Views und Transportlebenszyklus erweitert; Chat-/Shop-/Settingsgrenzen und Whitespaceprüfung bestanden.
- Keine neuen nativen funktionalen Tests, keine echten Nachrichten, kein Gerätestart. Vorherige 13 lokale Backend-/Rulesfälle sind kein Nachweis des neuen Kotlin-/Compose-Ablaufs. Keine neue Server-/Modelländerung.

## Konkrete Restpunkte vor Paritäts-/Releasefreigabe

1. Android Support-Tickets/Support-Arbeitsplatz, Owner-Moderation und Chatoperationskonsole haben noch kein natives Gegenstück zu iOS. Nicht durch Mailto oder leere Icons ersetzt.
2. Live-Read-/Session-/Reconnectkosten und App Check für direkte Firestorezugriffe prüfen. Callable-Aktionskontingente zählen diese Listenerreads nicht; keine Eurodeckelbehauptung. Gemeinsamer gezielter Rules-/Runtime-Rollout offen.
3. Gerätevergleich beider Plattformen: Gast/Login/Logout/gleiche UID erneut, abgelehnte Profile, Netzwechsel, Background, Nachricht während offenen alten Verlaufs, gleichzeitiger Sendestatus, Block/Meldung/Kontolöschung und UI-Rückwege.
4. Tastatur-/große-Schrift-/Querformat-/Screenreader-/Farbstimmung und vollständige Lokalisierung vergleichen; harte deutsche neue Copy ist kein englischer Paritätsnachweis. Keine Pixelidentität bestätigt.
5. Kein Tippindikator, Push, Ungelesenzähler, Ende-zu-Ende-Verschlüsselung oder persistente Offline-Outbox versprochen. Reconnect-/Zeitstempel-/Inboxpaging-Snapshots und abgebrochene Sends weiter funktional abnehmen.
6. Gesamte übrige App weiter entlang `app-parity-master-plan-2026-10-22.md` prüfen; Owner-Katalog-/Commerce-/Supportlücken bleiben ausdrücklich offen.

Die neuen Builds wurden nicht installiert. Bestehende Storeapps zeigen diese Änderungen deshalb noch nicht.
