# KI-Chattitel: lokaler Arbeitsstand und verbleibende Grenzen

04.11.2026. Der Umbau wurde ursprünglich für die Rive-Recherche unterbrochen.
**Nachtrag zum späteren Installationswunsch:** Die iOS-Compileblocker sind geschlossen,
der vollständige signierte Debugbuild 1.0.7 (10059) wurde auf Yangs iPhone installiert.
Kein Appstart, Commit/Push, Server-/Rulesbereitstellung, echte Umbenennung oder Modellanfrage.
Der Cloudtitel-Umbau bleibt **nicht vollständig funktional abgenommen**; Android ist
noch nicht an die neue Pipeline angebunden. Die folgenden Bestandsnotizen sind nach
diesem begrenzten iOS-Buildpass aktualisiert, keine Freigabe aller offenen Cloudfälle.

## Bereits lokal vorhanden

- iOS: neue SDK-freie `AIConversationTitleWriting`-Verträge, `AIConversationTitleStore`,
  `FirestoreAIConversationTitleWriter` und `FirestoreAIConversationSessionWriter`.
  Transaktionsziel, Attempt und Lease; read-all-before-write über UUID-Aliase;
  Title-/Source-CAS, fehlende oder mehrdeutige Ziele nicht neu anlegen; Serverreadback für Receipt.
- iOS: History-Syncvertrag/-Service/-Store auf preserving Upsert und optionalen
  Erstprompt-Autotitel-CAS begonnen; Field-only-Titleapply. Zwei ViewModels teilweise auf
  asynchrone Rename-Signatur, TitleStore und Echooverlay umgestellt.
- Android: vier neue, noch unverdrahtete Dateien: `AiConversationTitleContract`,
  `AiConversationTitleCoordinator`, `AiConversationTitleOverlay`,
  `FirestoreAiConversationTitleWriter`. Bestehende Repository-/VM-/UI-Anbindung noch alt.
- Beide Plattformen: Dirty-Rename-Entwurf behält ursprünglichen Metadaten-Ausgangspunkt
  auch bei Echo New→Old; editRevision schützt vor verspäteter Übernahme nach Neu→Anders→Neu.
  Explizites `rebasing` erhält Text und Revision und ist nur für bewusste Konfliktübernahme gedacht.
- Nutzerchat: kleine gepaarte `DirectChatHistoryActivity`-Leaves ersetzen iOS-Spinner
  bzw. ergänzen fehlende Android-Rückmeldung bei echtem Nicht-Sendevorgang mit vorhandenem
  Verlauf. Android-Zeile nach Nachrichten angeordnet, bestehende Suchindizes erhalten.

## Verbindlicher Zielvertrag

Titel ändern: vorhandenes eigenes Dokument, erwarteter Roh-Titel und Source;
nur `title` und `updatedAt` patchen. Gewünschter Titel bereits vorhanden darf als
servergeprüfter No-op gelten. Kein Full-Session-Overwrite, History-Prune, Modellaufruf oder
automatischer Wiederholungsloop je Umbenennung. Vorhandenes Vierfeldschema beibehalten.

Erfolg stammt aus awaited Transaktion plus verifiziertem Serverreceipt, nie aus Cache,
Pending-Snapshot oder lokalem Store. Erfolgreicher Commit mit fehlgeschlagenem Nachlesen
ist ausdrücklich von „nichts geschrieben“ zu unterscheiden. Bereits versandte Cloudwrites
können durch lokale Cancellation nicht garantiert rückgängig gemacht werden.

Normale Header-Upserts und Migration dürfen vorhandene Titel nicht zurücksetzen.
Erstprompt-Autotitel benötigen eine explizite erwartete Ausgangsbasis; Konflikt darf
legitimen Entry-Sync nicht abbrechen. Kontoepoch, Quelle, Session, Conversationrevision
und Attempt müssen alte Ergebnisse und Busy-Freigaben ausschließen.

## iOS-Buildpass und offene Cloudarbeiten

- Für die Geräteinstallation behoben: fehlender Combine-Import; `AIView`/`AgentView`
  awaiten den Writer mit erwarteter Ausgangsbasis, verpflichtender Session-ID und
  Login-Epoch. Das Sheet erfasst den Gestenentwurf vor dem Task; Konto-/Session-/
  Attempt-/Cancel-Prüfungen und `submittedRevision` schützen die spätere Annahme.
  Pending/Receipt/Fehler/Konflikt werden getrennt angezeigt, keine automatische
  Dismiss-/Retry-/Rebase-Aktion. Bekannte Konflikt-Receipts aktualisieren ausschließlich
  den lokalen Titelfeldstand, ohne den Entwurf als gespeichert anzunehmen.
- Fehlende Pendinggates für Bot `generateVisual` und Agent `sendPrompt` ergänzt.
  Explizites Konflikt-Rebase und zusätzliche Coordinator-/Memorytests bleiben offen.
- Geänderter iOS-Syncprotokollvertrag hat nun required3arg-Upsert plus 2arg-Extension;
  zugehörige Testmocks und Quellguards auf bewahrte Semantik prüfen, nicht Guards abschwächen.
- Android: preserving Repository-Upserts/Migration, AutoTitle-SaveResult, Metadatatrust,
  Epoch-/Attempt-VM-Anbindung, await-UI, Feedback/Retry/Rebase und Tests noch ergänzen.
- Echooverlay beiderseits härten: alter vertrauenswürdiger Header mit zukünftiger Clientzeit
  darf nicht allein durch `updatedAt > serverReceipt` wieder einen bestätigten Titel ersetzen.
  Aktuell verwendet normaler Aktivitätssync weiterhin Clientzeit. Keine fertige Echo-Garantie.
- Android-Overlay verwirft Receipt bei jedem Zielwechsel; X→Y→X-Parität zu iOS herstellen.
  Neueren vertrauenswürdigen Header außerdem als neue Baseline behalten, damit altes Cacheecho
  nicht auf eine ältere Bestätigung zurückfällt.
- iOS-Receiptmap derzeit unbegrenzt: gezielt begrenzen/bei Löschen entfernen. Keine
  globale History-/Retention-/Legacy-Clientgarantie aus diesem Clientpass ableiten.
- iOS Writer/Store/UI kompilieren jetzt im vollständigen signierten Gerätebuild;
  unabhängiger begrenzter Quellreview erfolgt. Tatsächliche Produktionscoordinatoren mit
  verzögerten Memoryports sowie native/Mehrgerätefälle weiterhin separat testen.

## Tatsächlich geprüft, nicht mehr behauptet

- Swift-Draft-Produktionspolicy nach Echo-/editRevision-/Rebase-Korrektur lokal bestanden.
  Die entsprechend erweiterten neun Android-Drafttests sind vorbereitet, noch nicht ausgeführt.
- **10/10 lokale Rulesfälle** bestanden, keine Skips: eigene Bot-/Agent-Patches, fremde und
  anonyme Zugriffe, Titelgrenzen, unerlaubte Zusatzfelder, Timestamp-Typ, Lockdown/Userwrites,
  Kontolöschfence und update-only auf fehlendes Dokument.
- Ausschließlich `demo-skydown-title`, `127.0.0.1:8189`, bestehende Regeln unverändert.
  Belegt Payload/Zugriff, **nicht** native Adapter, tatsächliche CAS-Retry-Reihenfolge,
  Metadaten-/Cacheverhalten oder E2E-Cloudbestätigung.
- Nach dem Geräteauftrag: vollständiger signierter iOS-Build, strikte Signaturprüfung,
  Installation und alle 60 Quellguards erfolgreich; keine neuen funktionalen
  Cloud-/Adapter-/Mehrgerätetests. Belege `IDE/CI-2026-11-04/rive-home/device-install/`.
  Android-Detekt und unverdrahtete neue Android-Titelpipeline bleiben offen.

Logs: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/chat-ki-cloud/`,
insbesondere `rules-tests.log` und ausführbarer Draft-Policycheck unter `draft-policy/`.

Gezielte Wiederaufnahmefälle: deferred Commit versus Cacheecho; Savefehler/Offline;
dirty New→Old; neuerer Text und Edit-ABA; Konto A1→B2→A3; Ziel X→Y→X;
alte Completion versus neuer Attempt; missing/dual UUID; generic Tx-Retry nach Rename;
Commit erfolgreich/Readbackfehler; alter TrustedHeader mit Future-Clientzeit.
