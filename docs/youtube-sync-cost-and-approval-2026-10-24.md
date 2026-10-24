# YouTube-Sync: Kosten- und Freigabevertrag

## Tatsächlicher Stand

Erste Backend-Schicht implementiert, **noch nicht als Funktion exportiert oder in der App bedienbar**. Fokussierte Module trennen SDK-freie Regeln, offiziellen API-Transport, Vorschauplanung, transaktionale Budgetreservierung und private Create-only-Entwürfe. Verfügbarkeits- und Reupload-Policies sind separat ergänzt: [Lebenszyklusvertrag](youtube-removal-and-reupload-lifecycle-2026-10-24.md). Keine aktive Zeitplanung, keine API-Aufrufe aus diesen neuen Modulen, kein Deploy, keine neuen Ressourcen oder Credentials angelegt.

Der gesamte Zielablauf „Upload → Entwurf in der App → Owner bestätigt → Veröffentlichung“ ist damit noch nicht fertig. Es fehlen autorisierte Serverendpunkte, Verbindung zu Runtime-/Account-Lifecycle-Sperren, persistente Orchestrierung, Freigabe-/Ersetzungstransaktionen und native Owneroberflächen auf beiden Plattformen.

## Geschlossener Start und Quelltextgrenzen

- Ohne `enabled: true` **und** serverseitiges `costPolicyReviewed: youtube-sync-v1` keine Vorschau/Providerabfrage.
- Gemeinsame tägliche Reservierung statt eigener Zähler pro Nutzer/Gerät. Ein Syncversuch pro UTC-Kalendertag, bis zu 20 Provideranfragen und 30 Entwürfe reserviert. Fehlversuche verbrauchen die Reservierung; kein automatischer Retry/Refund. Das ist kein rollierendes 24-Stunden-Limit: direkt vor/nach UTC-Mitternacht können zwei Tagesläufe nah beieinander liegen.
- Für spätere Ownerfreigaben zusätzlich maximal 30 reservierte Versuche pro UTC-Tag. Ein Provider-Recheck je Versuch muss im künftigen Handler separat durchgesetzt werden. Die reine Genehmigungsplanung führt ihn nicht aus. Noch kein Endpunkt, der diese Limits nutzt.
- Ausschließlich vier bereits bestätigte Kanal-IDs. Pro Kanal höchstens 50 aktuelle Upload-Referenzen. Ältere Seiten werden als begrenzter Scan ausgewiesen; sie werden weder als gelöscht interpretiert noch heimlich unbegrenzt eingelesen.
- Bis zu 300 vorhandene Video-IDs bzw. 300 bekannte Entwurfs-IDs pro Planung. Überschreitung stoppt; keine stille Teilinventur. Bestandsleser sind noch anzubinden und müssen diese Grenzen beim Abruf selbst durchsetzen.
- API-Transport: 8 Sekunden Timeout, 1 MiB Antwortlimit je Abruf, nur offizielle `channels`, `playlistItems`, `videos`-Leseendpunkte. Kein `search`, OAuth-Tokenzugriff, Web-Scraping, Video-/Audiodownload oder KI-Einsatz.
- Eigene Draft-Collection, maximal 30 Create-only-Schreibvorschläge pro Lauf. Bestehende Entwürfe/Reviews werden nicht überschrieben. Ownerliste auf 20 begrenzt; manuelle Weiterblätterung/Archivierung noch umzusetzen. Benötigter kombinierter Index vor Freigabe separat anlegen, nicht als bereits deployed behandeln.
- Private Konfiguration und Entwürfe sind unter den aktuellen Quelltext-Rules durch Default-Deny nicht direkt clientlesbar/-schreibbar. Künftige UI nur über verifizierte Ownerendpunkte. Default-Deny ersetzt weder deren Autorisierung noch eine Live-Rulesprüfung.

## Was die Automatik darf

Neue öffentliche, einbettbare Videos als **private Vorschläge** übernehmen, mit Quellenfingerprint und Beobachtungszeit. Keine Veröffentlichung, automatischen Artist-Zuordnungen, Accountrechte, KI-Interpretationen oder automatisches Ausblenden. Fehler/fehlende Providerantworten erzeugen nur Prüfbedarf. Bestehende Titel, Kategorien, Credits und Archivierungsentscheidungen bleiben unberührt.

Der Freigabeplan verlangt erwarteten Fingerprint, Titel, Kategorie, Format und passende Künstlerangaben. Er veraltet nach 24 Stunden und muss dann neu geprüft werden. Die Providerverfügbarkeit ist vor dem eigentlichen Commit erneut zu verifizieren. Ein Reupload darf noch nicht über den generischen Freigabeplan erfolgen; er braucht einen getrennten, bestätigten Ersetzungsweg mit stabiler Werk-/Song-ID, Konfliktprüfung und erhaltener Historie.

Kurzvideos nicht allein aus Laufzeit oder Titel als Shorts einstufen. Genre-/Künstler-/Produktionscredits nicht aus YouTube-Standardkategorien ableiten. Für die späteren nativen Entwürfe soll der Owner möglichst nur offene Angaben ergänzen, nicht alle bestätigten Metadaten neu eingeben.

## Kosten: nachvollziehbare Grenzen statt Euro-Garantie

YouTube dokumentiert für die verwendeten Methoden jeweils eine Quota-Einheit pro API-Anfrage: [channels.list](https://developers.google.com/youtube/v3/docs/channels/list), [playlistItems.list](https://developers.google.com/youtube/v3/docs/playlistItems/list), [videos.list](https://developers.google.com/youtube/v3/docs/videos/list). Quota-Einheiten sind kein Eurobetrag und kein globales Projektlimit.

Rechenannahme: 31 Tage, vier Kanäle, alle Tagesversuche aktiv. Synchronisation und Freigaben müssen später serverweit zentral laufen; neue Appnutzer dürfen sie nicht jeweils anstoßen.

| Szenario | Sync-Providergrenze/Monat | Zusätzliche Freigabe-Rechecks | Neue Draft-Schreibvorgänge |
| --- | ---: | ---: | ---: |
| Aktueller Stand, nicht verbunden/aktiviert | 0 | 0 | 0 |
| Kleine Redaktion, 10 Freigabeversuche/Monat | höchstens 620 | höchstens 10 | abhängig von tatsächlich neuen Vorschlägen, maximal 930 |
| Voll ausgeschöpfte vorgeschlagene Grenzen | höchstens 620 | höchstens 930 | höchstens 930 |
| Mehr Nutzer, unveränderte Kanäle/Redaktion | gleiche Syncgrenze | gleiche Freigabegrenze | gleiche Draftgrenze; **Nutzerlesevorgänge steigen separat** |

Vorhandene 84 Videoverweise und maximal 200 entdeckte Referenzen benötigen höchstens sechs 50er-Detailabrufe plus einen Kanalabruf und vier Playlistabrufe, also bis zu elf Syncanfragen bei vollständiger Ausschöpfung dieses Fensters. Beim vorgesehenen Bestandsmaximum 300 und 200 neuen IDs sind es bis zu 15; die reservierten 20 sind bewusst konservativ. Deduplizierung kann die Zahl senken.

Zusätzliche Firebase-Kosten bleiben gesondert: Inventur-/Draft-/Transaktionslesevorgänge, Budget-/Statusschreibvorgänge, Freigabetransaktionen, Realtime-/Listenabrufe in der App, Functions-Ausführung/Netzwerk, Logs, Build-/Artefaktspeicher und gegebenenfalls Secret Manager. Ein abgewiesener oder fehlgeschlagener Funktionsaufruf kann trotzdem Infrastrukturkosten verursachen. Transaktionswiederholungen sind nicht in einem simplen Dokumentzähler vollständig abgebildet.

Für den ergänzten Verfügbarkeits-Lebenszyklus sind maximal 30 Statusänderungsvorschläge pro Tageslauf reserviert: bei 31 Tagen bis zu 930 zusätzliche Status-Schreibvorgänge, sobald deren noch fehlender Writer angeschlossen ist. Unveränderte Zustände werden nicht erneut geschrieben; die YouTube-Prüfung nutzt bereits geladene Video-Metadaten ohne zusätzliche Provideranfragen.

Eine spätere Zeitplanung verursacht ebenfalls eigene Kosten/Kontingente. Firebase nennt derzeit 0,10 USD je Schedulerjob/Monat und drei kostenlose Jobs pro Google-Konto; die tatsächliche Verfügbarkeit dieses Freibetrags ist hier nicht geprüft. Es wurde kein neuer Job angelegt. [Scheduler-Dokumentation](https://firebase.google.com/docs/functions/schedule-functions)

Gesamtbetrag = kostenpflichtige Ausführungszeit + DB-Operationen + Netz/Logs/Storage/Build + gegebenenfalls Scheduler/Secrets, unter Berücksichtigung der **bereits von anderen Appteilen verbrauchten** Freibeträge und der tatsächlichen Region. Regionale Tarife, Währung/Steuern, Kontingentbelegung und reale Zugriffszahlen fehlen noch für eine belastbare Europrognose. [Firebase-Preisübersicht](https://firebase.google.com/pricing)

Keine Zusage „kostenlos“, „unter 1 Euro“ oder „hartes Gesamtlimit“. Das besprochene 15-Euro-KI-Budget ist weder dieses Syncbudget noch ein Firebase-Rechnungsdeckel. Budgetwarnungen sind kein automatischer globaler Kostenstopp.

## Verbindliche nächste Schritte vor Aktivierung

1. Owner-only/App-Check-Serverendpunkte, Runtime-Sperren, serverseitige Eingabevalidierung und rate-limitierte Status-/Listenabfragen; keine aufrufbaren Public-Webhooks zum Start.
2. Beschränkte Bestandsleser, dauerhafte Run-Ergebnisse und Entwurfserzeugung zusammenführen; Budgetreservierung und Zeitquelle ausschließlich serverseitig. Abbruch/Stale-Entwürfe/Backfill definieren, aktuelle Übernahmegrenze sichtbar machen.
3. Freigabe mit frischer Providerprüfung, Duplicate-/Versions-/Konfliktprüfung, unveränderten vorhandenen Credits und idempotentem Commit. Abgelehnte/alte Entwürfe verwalten; keine Rückkehr verschwundener Einträge bei Resync.
4. Ownerbereich auf iOS und Android: Vorschau, offene Zuordnungen, Bestätigen, Ignorieren, separat „ersetzt vorhandenes Video“, sichtbarer Sync-/Verbrauchsstatus. Nicht in den Kundenbereich oder Chat mischen.
5. Reale Region und Kontingente erheben; plausible Nutzer-/Ownerlast kalkulieren; Kostenwarnungen plus Feature-Killswitch konfigurieren. Billing-/Provider-/Concurrency-Abnahme und kontrollierte Freigabe vor Livebetrieb. Funktionale Tests erst nach erneuter Ownerfreigabe.

Diese Umsetzung ist eine **Backend-Grundlage**, kein schon bedienbarer oder abgenommener Sync. Keine Änderung der drei zuvor auffälligen Videolinks.

Verifikation: gerätefreie Gesamtstatik einschließlich neuem Sync-Grenzenguard erfolgreich; alle 52 Produktions-Backendmodule syntaktisch geprüft, keine SDK-/Funktionsausführung oder Testläufe. Protokoll: `/tmp/skyos-youtube-sync-foundation-static-20261024.log`. Keine nativen Änderungen in diesem Paket, daher keine erneute iOS-/Android-Kompilation als neue Evidenz behauptet.
