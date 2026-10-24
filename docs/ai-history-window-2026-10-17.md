# KI-Verlauf: begrenzte Anzeige und explizites Nachladen

17.10.2026, lokaler Quelltext auf main. Keine Firebaseabfragen, Löschungen, Index-/Rules-Deploys,
Geräteinstallation, Modellaufrufe oder Funktionstests durch diese Arbeit.

## Warum nicht einfach ein Limit an den alten Snapshot hängen?

Der alte Vollsnapshot wurde für UI, Migration und Pruning verwendet. Nachträgliche lokale
Source-Filterung lud zusätzlich jeweils beide KI-Bereiche. Eine Teilmenge als vollständigen
Snapshot zu behandeln könnte unsichtbare lokale Einträge/Bilder verwerfen oder Pflegeentscheidungen
auf einem unvollständigen Datenbestand aufbauen. Neue Darstellung und bestehende Wartung haben
deshalb jetzt getrennte Verträge. Keine Löschentscheidung aus einem fehlenden Seiteneintrag.

## Umgesetzter Anzeigevertrag

- Ein Source-gefilterter Listener für die jüngsten **zwölf Sessionköpfe**, einer für **60 Einträge**
  pro angemeldetem Konto und KI-Bereich. Bot und Agent fragen nicht mehr gegenseitig ihren
  gesamten Bestand ab. Accumulator bleibt von beiden Listenern stark gehalten und schützt seine
  zwei Snapshotreferenzen mit einem Lock. Auf dem MainActor verwaltet ein Window den Zustand.
- Weitere Seiten nur über ausdrückliche Aktion; maximal zwölf Sessionköpfe/60 Einträge pro
  Anfrage. Ein UI-Fenster liest dabei bis 40 Sessionköpfe/360 globale Einträge. Das entspricht den
  bestehenden Quelltext-Wartungsgrößen, ist kein Beweis für eine vollständige Serverhistorie.
  Das lokale Suchfeld durchsucht ausdrücklich nur bereits geladene Chats; acht Zeilen je UI-Seite.
  Nachladen setzt eine bestehende UI-Seitenwahl nicht mehr auf Seite eins zurück.
- Beim Öffnen eines Chats werden dessen eigene letzte **30 Einträge** abgerufen. Weitere
  30er-Seiten werden ausdrücklich geladen, bis höchstens 360 Einträge in diesem Auswahlfenster
  gelesen wurden. Dafür müssen nicht zuerst sämtliche neueren Chats geladen werden.
- `source`, optional `sessionId`, Zeit DESC, Dokument-ID DESC und Limit bilden die Abfrage.
  Der SDK-freie Cursor enthält Timestamp-Sekunden **und Nanosekunden** plus Dokument-ID;
  keine Rundung durch `Date`, kein reiner Zeitcursor bei identischen Zeitstempeln.
- Accountgeneration verwirft alte Listener-/Pagingantworten, Auswahlgeneration zusätzlich
  Antworten aus zuvor geöffneten Chats. Firebaseadapter prüfen die Auth-UID vor/nach Abrufen.
  Cursor entstehen erst aus nicht gecachten Snapshots ohne Pending Writes. Weitere Seiten
  verlangen den Server; Fehler behalten den Cursor und die vorhandenen lokalen Inhalte.
- Globales und ausgewähltes Paging haben getrennte Ladesperren. Ein paralleles Listenerereignis
  gibt einen laufenden Page-Request nicht erneut frei. Gecancelte Auswahl-Tasks dürfen nicht
  versehentlich einen neuen Chat laden oder dessen Ladeaktion blockieren.
- Teilseiten werden ID-basiert zum konto-/sourcegebundenen lokalen Bestand hinzugefügt.
  Fehlende/aus dem begrenzten Listenerfenster verdrängte Zeilen gelten nicht als gelöscht.
  Lokale Bilder bleiben erhalten; im lokalen Merge wird die gewählte Zeitaufbewahrung beachtet.
  Noch nicht bestätigte jüngere lokale Sessionnamen werden nicht durch einen älteren Seitentitel
  überschrieben. Fehlende Sessionköpfe zu geladenen Einträgen erhalten lokale Fallbackköpfe.
- Stabile Zeilen-IDs aus der gespeicherten Entry-ID verhindern, dass Nachladen alle bestehenden
  Nachrichten als neue Views identifiziert. Vorhandene Scroll-/Reduce-Motion-Regeln bleiben erhalten.

## UI und Modulgrenzen

- `Models/AI/AIConversationHistoryReading.swift`: SDK-freie Seiten, Cursor, Lese-/Wartungsverträge.
- `Services/AI/AIConversationHistoryCodec.swift`: bestehende Serialisierung, getrennt vom IO.
- `Services/AI/FirestoreAIConversationHistoryReader.swift`: begrenztes Lesen/Beobachten, keine Writes.
- `ViewModels/AI/AIConversationHistoryWindow.swift`: Konto-/Auswahlzustand, Cursor, Quoten für
  dieses lokale Fenster, Lade-/Fehler-/Cachezustand und explizite Ladeaktionen.
- `AIChatViewModel`/`AgentChatViewModel`: verbinden Seiten mit dem lokalen HistoryStore und ihrer
  laufenden Unterhaltung, nicht mit Wartungssnapshots. Kontoweite Vorbereitung wird nicht mehr
  allein durch das Öffnen eines anderen Chats abgebrochen.
- `Views/AI/AIHistoryLoadingControls.swift`: gemeinsame Darstellung und Aktionen, kein SDK/IO.
  Sessionsheet zeigt Suchumfang/Cache/Fehler, explizites Nachladen und Reload. Nachrichtenansicht
  hat gezieltes älteres Nachladen. Neu DE/EN; weitere Sprachen bleiben offen.
- Anfragezahlen sind **geladene** Anfragen, keine erfundene Gesamtzahl. Ein Kopf ohne geladene
  Nachricht behauptet nicht länger „neu“ oder „keine Antwort“. Reload startet tatsächlich einen
  Abruf und meldet nicht schon vor dem Serverergebnis Erfolg.
- Eigene Löschabsichten werden während dieser Accountbindung von einlaufenden alten Seiten
  ausgeschlossen. Bei unbestätigter Löschung erscheint ein Fehler und der Verlauf wird neu
  abgefragt; das ist kein serverseitiger Lösch-Tombstone oder revisionsfester Löschprozess.

## Wartung und Kosten: bewusst getrennt

Migration prüft Remote-Leere mit höchstens einem Session- und einem Entry-Dokument je Source,
ausschließlich vom Server. Sie lädt nicht mehr dreimal einen Vollbestand für eine UI-Hydration.
Ein solcher Existenzcheck ist weiterhin **kein** atomarer Mehrgeräte-Migrations-/Create-only-Vertrag.
Bestehende Batchübernahme und deren Konfliktgrenzen sind nicht als neu abgesichert zu bezeichnen.

Pruning liest weiterhin den vollständigen Source-Bestand, jetzt serverseitig statt aus möglichem
Cachefallback. Seine bestehende Auswahl-/Löschpolicy wird nicht durch Anzeige-Limits verändert.
Ein Lock-geschütztes Gate fasst parallele und erfolgreiche Wiederholungen pro Adapterinstanz,
UID, Source und Aufbewahrung für **15 Minuten** zusammen. Fehler werden nicht als Erfolg gecacht;
eine andere Aufbewahrung hat ihren eigenen Schlüssel. Neuer Instanzstart/Gerät umgeht das Gate.
Retention-/Overflowbereinigung kann sich dadurch verzögern und ist keine zeitgenaue TTL-Garantie.
Ein großer Altbestand, Batchgrößen, revisionsfeste Löschung, parallele unterschiedliche Retention
und paginierte servereigene Wartung bleiben offene Arbeit. Keine neue Scheduler-/Cloudfunktion.

[Firebase beschreibt Cursor plus Limits](https://firebase.google.com/docs/firestore/query-data/query-cursors)
als Paginationstechnik. Nach den [Abrechnungsregeln](https://firebase.google.com/docs/firestore/pricing)
können Listeneränderungen und neue Verbindungen erneut Reads verursachen. Daraus folgt für dieses
Projekt: kleinere Livefenster und weniger Wiederholungsscans begrenzen einzelne Abrufe, sind aber
**kein 1-EUR-Limit**, kein belegter Gesamtspareffekt und kein Ersatz für Quoten/Billingmonitoring.
Explizites Reload, manuelles Weiterladen, andere Features und Geräte können weitere Kosten auslösen.
Ausgewählte Nachrichten können sowohl im globalen als auch im Threadfenster gelesen werden.

## Index-/Rolloutvertrag und verbleibende Grenzen

Rollout-Nachtrag 2026-10-24: Live-Abfrage bestätigte, dass alle drei unten genannten
History-Indexe fehlten. Nach expliziter Owner-Freigabe ausschließlich diese drei über
`scripts/ensure_ai_history_indexes.mjs --apply` additiv angefordert. Erste Rücklesung:
alle drei `CREATING`. Keine Rules, Dokumente oder anderen Indexe geändert. Der Status
`CREATING` ist noch keine Betriebsbereitschaft; Bereitschaft separat rücklesen und den
Verlauf anschließend am Gerät erneut öffnen. Kein funktionaler Erfolg aus der Erstellung ableiten.

Weitere Live-Rücklesung am 2026-10-24: alle drei Indexe nun `READY`.
Damit ist die Index-Voraussetzung bestätigt, nicht das Laden unter der konkreten
Nutzersitzung. Keine neue App-Installation erforderlich; erneutes Öffnen/Retry am Gerät offen.

Ursprünglicher Stand dieses Dokuments: im Quelltext ergänzt, noch nicht deployt:

| Collection-Scope | Indexfelder |
| --- | --- |
| aiSessions | source ASC, updatedAt DESC |
| aiEntries | source ASC, createdAt DESC |
| aiEntries | source ASC, sessionId ASC, createdAt DESC |

Firestore ergänzt die Dokument-ID mit der Richtung der letzten Sortierung; der Client sortiert
sie explizit absteigend. Grundlage: [Firestore-Indextypen](https://firebase.google.com/docs/firestore/query-data/index-overview).
Vor einer Clientfreigabe diese drei Indexe separat veröffentlichen und ihre Bereitschaft prüfen.
Ohne passende Indexe zeigt der neue Leseweg einen Fehler, keinen heimlichen unlimitierten Fallback.
Keine Rules-/Zugriffsfreigaben verändert. `orderBy` blendet Dokumente ohne Sortierfeld weiterhin
aus; keine automatische Schema-/Altdatenreparatur oder beweisbare Vollständigkeit daraus ableiten.

Limitierte Livefenster plus ältere One-shot-Seiten sind kein konsistenter Snapshot der gesamten
Historie. Gleichzeitige Änderungen können zwischen Seiten wandern; ID-Merge verhindert doppelte
Zeilen, aber nicht jede mögliche Lücke bei Fensterbewegungen. Frühere Seiten aktualisieren sich
nicht automatisch vollständig. Außerhalb der beobachteten Fenster auf einem anderen Gerät
gelöschte/geänderte Inhalte können im lokalen Cache verbleiben, bis Aufbewahrung/gezielte
Synchronisation greift. Ein serverseitiger Lösch-/Revisionsvertrag ist dafür erforderlich; Reload
der Teilfenster allein ist kein vollständiger Löschabgleich. Das ist vor öffentlichem Rollout zu
entscheiden und abzunehmen, nicht als vollständige Mehrgeräte-Synchronisation freizugeben.

Android bleibt auf seinem bestehenden Verlaufspfad. Kein Modell-/Prompt-/Owner-Kostenlimit geändert.
Gerätefreie Quelltextarbeit ist keine visuelle, Sicherheits-, Datenschutz- oder Funktionsabnahme.

## Nachweis und erforderliche Abnahme

Statische Modulguards inklusive erweiterter KI-/Reliability-Grenzen, JavaScript-Syntax,
Strings-/Privacy-Parsing bestanden. Signierter iOS-Debugbuild generic/platform=iOS erfolgreich:
`/tmp/skyos-ai-history-window-build-20261017.log`, `BUILD SUCCEEDED`. Keine Tests ausgeführt.
Android wurde in diesem Block nicht geändert oder neu kompiliert. Kein erfolgreicher CI-Lauf behauptet.

Betreiberabnahme: leere/volle/letzte Seiten, identische Nanosekundenzeiten, Source-Isolation,
Chatwechsel vor/nach Requestbeginn, A→B→A-Kontowechsel, Cache/Pending Writes, fehlender Index,
Offline/Retry, gleichzeitiger Listener-/Pagingabruf, Löschfehler, Altersgrenzen, Bilder/Umbenennung,
kein Scrollsprung beim Nachladen, aktive Generierung während Hintergrundsync, Migration sowie
Mehrgeräte-Änderungen/Löschungen und Wartungsfehler. Kein CI-/Liveerfolg aus Statik oder Build ableiten.
