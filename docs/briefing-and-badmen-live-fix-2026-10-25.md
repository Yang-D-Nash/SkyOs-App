# BADMEN-Archivierung und kanonisches App-Briefing

## Konkreter Auftrag

Owner meldet weiterhin falsches Briefing und den entfernten „BADMEN — FULL SONG“-Upload. Keine pauschale Inhaltslöschung, keine Änderung anderer BADMEN-Clips, keine Installation oder Store-Einreichung.

## Live-Datenkorrektur

Authentifizierter, feldbegrenzter Katalogabruf: 88 Dokumente. Exakter betroffener Eintrag:
`videographyHub/youtube-3ZJETr5N7f0`, Titel `BADMEN — FULL SONG`, YouTube-ID `3ZJETr5N7f0`.
Dieser stand vor Korrektur weiterhin auf `isPublic=true`. Die frühere Linkprüfung hatte die fehlende Quelle bereits bestätigt; der Owner bestätigt ihre Entfernung erneut.

Mit Update-Time-Vorbedingung ausschließlich diesen Datensatz geändert:

- `isPublic=false`, `isHomeFeatured=false`.
- `availabilityStatus=owner_confirmed_unavailable`, begründete Archivnotiz und Serverzeit.
- Originale Quellen-ID und URLs reversibel unter `retiredSource` erhalten; die drei aktiven URL-Felder geleert.
- Dokument-ID, Quellen-ID, Titel, Credits und übrige Katalogmetadaten erhalten. Kein Dokument/Asset gelöscht.
- Abschließender Server-Readback bestätigt beide Flags, Verfügbarkeitsstatus und die drei leeren aktiven URL-Felder.

Beide vorhandenen nativen Video-Adapter verwerfen Datensätze ohne alle drei aktiven URLs, auch bei Owner-Abfragen. Öffentliche Artist-/Homeabfragen verlangen zusätzlich `isPublic=true`. Damit ist kein neuer Clientbuild nötig, um diesen Datensatz beim nächsten Serverabgleich auszublenden. Bereits geöffnete Player/alte Offlineansichten sind nicht aktiv fernsteuerbar; erneutes Laden beziehungsweise Öffnen der Seite kann nötig sein. Kein Gerätetest durchgeführt.

Das eingecheckte Operator-Skript `scripts/audit_badmen_catalog.mjs` ist standardmäßig rein lesend und auf 2.000 Katalogdokumente begrenzt. Nur `--archive-full` erlaubt die fest auf Dokument-ID, Titel, Quellen-ID und aktuelle Version begrenzte, wiederholbare Archivierung. Kein allgemeiner Löschbefehl.

## Briefing-Ursache und Änderung

Frühere Quellkorrekturen waren nicht produktiv bereitgestellt. Der App-Ownerbutton führte außerdem zuerst über Activepieces und mischte dessen Text mit dem kanonischen Bericht.

`functions/src/founder/canonical-briefing.js` routet ausschließlich Owner-Briefinganfragen direkt zum bestehenden Firebase-Berichtsgenerator, bevor externe Flowkonfiguration geladen/aufgerufen wird. Ownerprüfung, Kontoabgleich und gültiges Datum/Ziel sind zwingend. Kein stiller privater Ersatz für fehlenden Teamtext, kein Längenvergleich externer Texte, kein KI-Aufruf. Andere persönliche/Owner-Automationen bleiben auf ihrem bisherigen Workflowpfad.

Die bereits vorbereiteten Enrichment-/KPI-Korrekturen werden damit mit ausgerollt: keine externe Artist-Namenssuche, unbekannte Kosten/Umsätze/Aktivität nicht als Nullwerte darstellen, Auth-Anmeldungen nicht als echte Appaktivität ausgeben und keine einzelnen Nutzerkonten in den Bericht übernehmen.

Team-Export enthält nur Einträge mit `shareWithTeam=true` und explizitem `teamSummary`, begrenzt auf Länge/Anzahl. Keine automatische Übernahme privater Notizen, Finanzen, Kontodaten oder interner Risikobeschreibungen. Ohne kuratierte Team-Zusammenfassungen ist der Abschnitt ausdrücklich leer. Keine neue native Team-Redaktion behauptet.

## Auslieferung und Grenzen

Alle sechs gezielt ausgewählten Functions erfolgreich aktualisiert: `triggerWorkflowAutomation`, `debugTriggerWorkflowAutomation`, `createFounderBriefing`, `createFounderBriefingFromWorkflow`, `syncFounderDailyKpis`, `refreshFounderDailyKpis`. CLI bestätigt je Funktion „Successful update operation“ und abschließend „Deploy complete“. Protokoll: `/Users/yangd.nashblank/.cache/skyos-briefing-fix-20261025.log`. Kein neues Briefing stellvertretend unter einem Nutzerkonto erzeugt; Betreiberabnahme des tatsächlichen Reports bleibt offen.

Keine Rulesänderung, keine neue Planung/Schedulerfrequenz, keine neuen kostenpflichtigen KI-/YouTube-Aufrufe. Der kanonische App-Bericht benötigt keine Activepieces-Task; Firestore-/Auth-/Functions-Nutzung bleibt kostenpflichtig nach Tarif. Kein garantierter Eurodeckel.

Activepieces-Flowdefinitionen wurden nicht verändert oder als korrekt abgenommen. Separat gestartete externe Flows können weiterhin eigenen Alttext produzieren; der App-Abruf verwendet diesen nicht mehr. Billingexport, echte Analyticsaktivität und ID-basierte aktuelle Releaseanbindung fehlen weiterhin; Berichte müssen diese Lücken ehrlich benennen. Automatische Video-Verfügbarkeitsprüfung und bestätigte Reupload-Veröffentlichung sind weiterhin nicht live.

JS-Syntax, gezielte Launch-/Briefing-, Shop- und YouTube-Sourcegrenzen sowie Diff-Whitespace geprüft. Keine funktionalen Testsuites und keine Geräteabnahme gemäß Betreiberentscheidung. Cloud-Deploy und Live-Datenreadback sind nicht mit einer vollständigen Funktionsabnahme gleichzusetzen.

## Nachprüfung der gemeldeten 0-/Kostenanzeige

25.10.2026, etwa 13:58 UTC: heutiges KPI-Dokument hat `kpiCostStatus=actual_missing`; Tages-/Monatskosten, Projektkosten, Umsatz und Appaktivität fehlen. `new_users_24h=0` ist ein separates Registrierungsmaß. Weder `systemMetrics/projectBilling_2026-10` noch heutige/monatliche AI-Actual-Dokumente existieren. Der einzige Admin-Billingsnapshot ist weiterhin April 2026 (4,68 EUR), wird für Oktober korrekt verworfen.

Die anschließend direkt gelesene Firebase-Konsole zeigt für **Oktober 2026 Projektkosten 0,18 EUR** (Owner hatte zuvor 0,17 EUR gesehen), mit Hinweis auf bis zu 24 Stunden verzögerte Kostendaten. Diese Konsolenanzeige wird aktuell nicht in den Briefing-Billingsnapshot importiert. Keine Behauptung, dass die App 0 EUR kostet, und keine Umdeutung der Projekt-Monatskosten zu heutigen oder KI-spezifischen Kosten. Nicht als endgültiger Rechnungsbetrag oder Live-Echtzeitwert behandeln. Kein Kostenwert manuell geschrieben, kein Billingexport oder zusätzlicher kostenpflichtiger Dienst aktiviert. Die fehlende Billinganbindung bleibt offen; Quelle/Zeitraum und UI-Kostenanzeige müssen mit der tatsächlichen Kostenintegration zusammengeführt werden.
