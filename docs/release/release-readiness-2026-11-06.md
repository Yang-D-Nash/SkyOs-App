# Releaseprüfung — 06.11.2026: NO-GO für den neuen lokalen Gesamtstand

Nachfolgeschritt: Die [72 Detektfunde und neun Lintwarnungen sind lokal bereinigt](local-hygiene-lint-2026-11-06.md).
Die unten genannten Zahlen sind die ursprünglichen Auditbefunde, keine noch offenen 72 Fehler.
Die drei fehlenden Server-Endpunkte und die weiteren Releasegates bleiben separat offen.
Die [lokale Servervorbereitung mit 87 Node-/20 Emulatorfällen](commerce-endpoint-preparation-2026-11-06.md)
ist abgeschlossen; das ist kein Deployment und kein neuer Liveinventarstand.

Geprüft wurde der lokale Änderungsstand nach der Owner-Nettoerlösprüfung, nicht ein neues
Storepaket. Keine Installation, Veröffentlichung, Funktions-/Rulesbereitstellung, Preise,
Käufe, Modellaufrufe oder GitHub Actions ausgelöst. Die drei neu fehlenden Endpunkte wurden
**nicht** durch einen unsicheren Legacy-Fallback ersetzt.

## Harte Befunde

| Priorität | Befund | Konsequenz / nächster Schritt |
| --- | --- | --- |
| P1 | `aiSubscriptionPurchaseGate` fehlt im gelesenen Live-Funktionsinventar | Neuer abgesicherter Abo-Kaufstart und Recovery sind ohne passenden Server nicht funktionsfähig. Geprüften Serververtrag gezielt freigeben/bereitstellen oder diesen Kaufumfang ausdrücklich aus dem Update nehmen. |
| P1 | `startMerchCheckoutV2` fehlt live | Neuer gehosteter Shopcheckout kann so nicht starten. Kein Rückfall auf V1, weil dessen Request-ID-Sicherheit nicht vorausgesetzt werden darf. |
| P1 | `recoverMerchCheckoutRequest` fehlt live | Checkout-Rückkehr/-Wiederaufnahme benötigt erst die kompatible Serverfunktion. |
| Gate | Android `detektAll` fehlgeschlagen: 72 Funde | 62 WildcardImport, 6 EmptyElseBlock, 4 ThrowsCount. Vor Freigabe einzeln bereinigen/prüfen; keine Regeln pauschal deaktiviert oder Businessguards entfernt. |
| Gate | Noch kein neuer Releasecheckpoint/-paket | Änderungen lokal prüfen/sichern/committen; Storeversion und Buildnummer bewusst neu festlegen, dann signierte Releasepakete. |

Das sind konkrete Befunde, keine Schätzung des Fertigstellungsprozentsatzes. Ein Rückfall
auf alte Kaufwege, automatische Aktivierung von Paid-AI oder ein Komplettdeployment wäre
keine sichere Abkürzung. Neue Livebereitstellung braucht eine gesonderte ausdrückliche Freigabe.

## Tatsächlich ausgeführte lesende Backendprüfung

Firebase CLI `functions:list --project skydown-a6add --json`, authentifiziert und read-only:
76 Funktionen gefunden. Die oben genannten drei Namen fehlen im gesamten zurückgegebenen
Inventar. Native iOS- und Androidadapter referenzieren sie konkret in `us-central1`.

Vorhanden/ACTIVE in `us-central1` sind unter anderem `directChat`, `directChatModeration`,
`directChatOperations`, `notificationsV1`, `generateAiText`, `skydownAgent`,
`syncIosAiSubscriptionStatus`, `syncAndroidAiSubscriptionStatus`, `submitMerchOrder` und
`saveManualMerchFulfillment`. **Vorhandensein beweist weder den aktuellen Codevertrag noch
funktionierende Zustellung, Kostenbegrenzung oder einen erfolgreichen echten Kauf.**
Keine dieser Funktionen wurde für die Prüfung aufgerufen. Bestehende gleichnamige
Bestell-/Kauf-/KI-Funktionen brauchen zusätzlich eine passende Versions-/Vertragsabnahme.

Vier feste Firestorekonfigurationen mit Feldmasken gelesen, keine Konten/Nachrichten/Bestellungen:

- Abo-Konfiguration vorhanden und aktiviert; iOS-Monatskennungen vorhanden.
- Android-Monatskennungen und iOS-/Android-Jahreskennungen in dieser Quelle fehlen.
- KI-Runtime vorhanden; `costGuardEnabled=true`. Das ist kein Beweis eines globalen Eurodeckels.
- `adminConfig/aiPaidPolicy` fehlt (404).
- Monatsdatensatz `aiTextRouteBudgets/2026-11` fehlt (404); **keine Behauptung tatsächlicher Nullkosten**.

Die neue Nettofinanzierung und ihr Ownertransport bleiben ausgeschaltet/ungebunden.
Das ist kein zwingender Blocker für ein bewusst begrenztes Update ohne diese Funktion;
ihre Vorbereitung darf aber nicht als verkaufsfertige Paid-AI-Finanzierung beworben werden.
Android-/Jahresangebote ohne gültige Produktkonfiguration nicht öffnen.

## Lokale Prüfung und Grenzen

- Releaseidentitätsprüfung erfolgreich: beide Quellen stehen noch auf 1.0.8 / 10060;
  korrekte App-/Firebasezuordnung. Diese Identität ist **kein neuer hochladbarer Updatebuild**.
- Vorangegangener Ownercheckpoint: beide Debugbuilds, 244 lokale Nodefälle, 61 Emulatorfälle,
  26 Swift-Assertions, sechs gezielte JVM-Tests, 98 Quellguards und Syntax von 126 Modulen grün.
  Diese Nachweise ersetzen den hier gescheiterten breiteren Detektlauf nicht.
- Breiter Androidlauf mit Lint, Detekt und Testquellen-/Sharedkompilierung scheiterte an den
  72 Detektfunden. Der separate Lintlauf fand zusätzlich einen Ressourcenlesefehler im Warenkorb:
  der Bestätigungstext wurde über `LocalContext.getString` statt Compose-Ressourcen gelesen.
- Dieser lokale UI-Zugriff wurde auf `stringResource` im gleichen Composestand wie die
  eingefrorene Auswahl umgestellt. Kein Preis-/Zahlungsalgorithmus oder Requestpayload geändert.
  Danach 23 gezielte JVM-Warenkorbtests, 98 Quellguards und Whitespaceprüfung erfolgreich.
- Separate Android-Lint-/Testquellen-/Sharedkompilierung anschließend erfolgreich;
  Lint ohne Fehler, neun Warnungen verbleiben (WebView-Feature-/Rendererprüfung).
  Daraus wird kein grünes Detekt-/Gesamtreleasegate abgeleitet.
- Neuer Kandidat noch nicht signiert/archiviert, kein Releaseartefakt gebaut oder hochgeladen.
- Keine aktuelle Storekonsolenprüfung; alter Geräte-/Storestatus zertifiziert diesen WIP nicht.
- Bekannter SDK-XML-v3/v4-Toolinghinweis weiter sichtbar; keine SDKinstallation vorgenommen.

## Lokale Sicherung — nicht mit GitHub verwechseln

Startinventur: 173 geänderte versionierte Einträge einschließlich einer bereits vorhandenen
Löschung und 278 neue Dateien. Keine Quellen entfernt; einzige neue Laufzeitänderung in diesem
Pass ist der beschriebene Ressourcenlesezugriff im Android-Warenkorb.
Keine neuen auffälligen Schlüsseldateinamen oder Dateien über 5 MiB in dieser Inventur;
das ist kein vollständiger Secret-/Lizenz-/Historyaudit.

SSD-Evidenz: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/release-readiness/`.

- `local-wip-verified.tar.gz`: 450 existierende geänderte/neue Dateien, gzip-Prüfung und
  Inhaltsverzeichnis erfolgreich; SHA256 `397e192facbbe1682b40af9797fb0e7a0207ca5d51f76ed302201b141ef51077`.
- `tracked-changes.patch`: vollständiger binärer HEAD-Diff, enthält auch die schon vorhandene
  Löschung von `AISubscriptionPricingCard.swift`; sie wurde bei der Sicherung nicht neu gelöscht.
- `worktree-files.nul` und `existing-worktree-files.nul`: Inventur und existierende Archivpfade.
- Das erste Archiv `local-wip-before-release-audit.tar.gz` ist wegen dieses Löschpfads ein
  unvollständiger Versuch. **Nur `local-wip-verified.tar.gz` plus Patch als Sicherung verwenden.**
- Basiscommit weiterhin `78b2a292` auf `main`. Das Archiv ist eine Änderungsstand-Sicherung,
  kein vollständiges Repository-/Secrets-/SDKbackup und kein neuer GitHubcheckpoint.
- Die erste Sicherung liegt vor dieser UI-Korrektur und vor dem Auditbericht. Der abschließende
  Snapshot `local-wip-final.tar.gz` plus `tracked-changes-final.patch` erfasst den späteren Stand;
  die eigene SHA256-Prüfsumme liegt daneben, nicht als selbstbezüglicher Archivinhalt hier.
- Private rohe Funktions-/Konfigurationsantworten außerhalb des Repositories mit Modus 0600;
  keine Credentials/Umgebungswerte in diesen Bericht übernommen. Sanitisiert: `backend-presence.json`.

Beide ursprünglichen Build-10060-Artefakte erneut unverändert geprüft:

- IPA: `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`
- AAB: `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`

## Freigabereihenfolge

1. Lokale Hygiene-/Detektfunde beheben, betroffene Tests/Compiler und vollständiges Gate erneut ausführen.
2. Releaseumfang entscheiden: insbesondere neue Kauf-/Recoveryverträge gegenüber den tatsächlichen
   Livefunktionen. Kein stilles Auslassen eines erwarteten Kernflows.
3. Gesondert autorisierten gezielten Backend-/gegebenenfalls Rulesrollout planen, bestehende Clients,
   Idempotenz, Rechte, Kostenflags und Rollback beachten. Keine neue Netto-Policy oder Budgets aktivieren.
4. Kompatibilität und vom Owner vorgesehene Kandidatenabnahme abschließen; keine echten Käufe nötig,
   wenn vereinbarte Test-/Sandboxwege die jeweilige Prüfung ausreichend abdecken.
5. Geprüften kohärenten Gitcheckpoint sichern; Push nur gesondert und bei Bedarf `[skip ci]`.
6. Neue Versions-/Buildidentität, signierte Releasepakete und spätere Storeabgabe getrennt vorbereiten.

**Fazit:** Releaseprüfung begonnen und belastbare Blocker gefunden. Kein GO für Veröffentlichung.
