# Prüfbeleg: Rollout- und Anbieter-Abnahmevorbereitung

Nachfolger: [Stripe-Periodenadapter lokal korrigiert](stripe-period-adapter-2026-11-06.md).
Dieser Prüfbeleg bleibt die damalige Vorbereitung samt damaligem Fingerprint und offenen Befunden;
sein neuerer Quellenstand wird im Nachfolger separat dokumentiert, nicht rückwirkend eingetragen.

Stand 06.11.2026. Ausschließlich lokale Vorbereitung auf der SSD, keine Deployment- oder
Anbieterabnahme. **Entscheidung NO-GO** für den neuen Zahlungsrelease. Weder Gitpush,
Installation, Storeaktion, Provideraufruf, Cloudwrite noch Budgetänderung ausgeführt.

## Gegenstand und Identität

- [Rollout-Arbeitsfolge](compatible-server-rollout-runbook-2026-11-06.md): zehn Funktionen, vier abhängige Gruppen.
- [Planmanifest](payment-rollout-plan.json): 13 noch offene Freigabe-/Nachweisgates.
- [Anbieter-Abnahme](payment-provider-acceptance-2026-11-06.md): 37 vorbereitete Fälle, 0 ausgeführt.
- Basiscommit `78b2a29275e2a63de4ac06e35c7755ed6d644fd6`, Branch `main`, umfangreicher uncommitteter Änderungsstand.

| Identität | SHA256 |
| --- | --- |
| Lokaler Runtime-/Metadaten-Fingerprint, 144 Dateien | `64dc04429319505dc98aeedaa3aedb666a4707415ed0b3c09588e7d3c75eb6af` |
| Planmanifest | `332e95f7795eb5ed8a55b0312eae944ab505b0eddb27e54f3735932822dc0801` |
| Unausgefüllte Abnahmevorlage | `35e976a39a71b1a4b2bb1f70db7c071cd76db538556969e5e5b94f1d305374d0` |
| Offline-Prüfer | `f77555384cb31ed9f0b1be7dfc8c1a0a37390e61b1cf0c13b791f9cb5d7372c8` |
| Original-IPA 1.0.8/10060 | `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9` |
| Original-AAB 1.0.8/10060 | `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5` |

Der Runtime-Fingerprint umfasst vorhandene versionierte und nicht ignorierte neue Runtimequellen
sowie lokale Projekt-/Rulesmetadaten, nicht alle Arbeitsdateien, Dokumentation, Secrets, ignorierte
Konfiguration, installierte Pakete oder den tatsächlich später hochgeladenen Firebase-Bundleumfang.
Weder Cloudrevision noch vollständiger Quellencommit werden dadurch ersetzt.

## Tatsächlich ausgeführte Prüfungen dieses Vorbereitungsschritts

| Prüfung | Ergebnis / Grenze |
| --- | --- |
| `node --check scripts/prepare_payment_rollout.mjs` | Erfolgreich, Syntax dieses neuen Prüfers |
| `node scripts/prepare_payment_rollout.mjs --json` | Erfolgreich, begrenzter Plan und lokale Exportoptionen konsistent; `releaseDecision: NO_GO`, keine echten Anbieterfälle |
| `node scripts/prepare_payment_rollout.mjs --apply` | Erwartet mit Exit 2 abgewiesen; kein Apply-/Deploypfad vorhanden |
| `node scripts/check_shop_boundaries.mjs` | Erfolgreich; statische Modulgrenzen, kein Laufzeit-/Sicherheitsnachweis |
| Lokale Markdownziele der sieben aktualisierten/verknüpften Einstiegs-/Arbeitsdokumente | 295 relative Verweisziele vorhanden; keine Aussage über aktuelle Erreichbarkeit externer URLs |
| `git diff --check` | Erfolgreich; kein umfassendes Code- oder Entwurfsreview |
| SHA256 der zwei Originalpakete | Unverändert, Werte oben |

Maschinenbericht und begrenzte CLI-/Guardlogs lokal unter
`/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/payment-rollout-preparation/`.
Keine Credentials oder Belege in diesen Logs. Kein neuer nativer Build und keine erneuten
funktionalen oder Emulatorfälle in diesem Vorbereitungsschritt. Die 162 Node-/34 Emulatorfälle
aus dem [vorherigen Zahlungsnachfolger](payment-compatibility-2026-11-06.md) bleiben ein eigener
begrenzter Checkpoint, keine 37 bestandenen Providerfälle.

## Wesentliche offene Voraussetzungen

1. Stripe-Abo-Periodenadapter liest noch ältere Felder auf Aboebene. Tatsächliche Event-/API-Version
   bestätigen und gegebenenfalls den Itemvertrag samt lokalen Tests korrigieren. Nicht ungefragt
   eine Webhookversion umstellen; die konkrete produktive Version wurde jetzt nicht gelesen.
2. Aktuelle Apple-Status-/Widerrufsquelle und Sandbox-/Produktionspolitik abnehmen; offline
   signierte Transaktionen allein sind keine vollständige aktuelle Lifecyclequelle.
3. Isoliertes Testziel und Mail-/Push-Sinks fehlen als bestätigte Voraussetzung. Testzahlungen
   dürfen nicht ungewollt reale Firebase-Daten, Nachrichten, KI-Leistungen oder Lieferungen auslösen.
4. Tatsächliche Konfiguration, Altclientverträglichkeit, Kosten-/Runtimegrenzen und verantwortliche
   Rechts-/Rechnungs-/Kandidatenfreigabe bleiben offen. Vorbereitung schließt diese Gates nicht.

Die [Gate-Matrix](compatible-server-rollout-runbook-2026-11-06.md#gateabschluss-welcher-konkrete-beleg-fehlt)
benennt die jeweiligen Belege und Verantwortlichkeiten. Keine automatische Aktivierung aus dieser Akte.
