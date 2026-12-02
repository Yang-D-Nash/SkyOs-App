# Einstieg, Handbücher und gezielter Serverrollout

Historischer Checkpoint vom 30.10.2026. Die frühere Vier-Bücher-Ausgabe wurde durch
[sieben neue Ausgaben, Edition 2026.11-D01](handbooks/README.md), ersetzt. Aktueller
[Releasebefund und offene Freigaben](release/company-release-dossier-2026-11-06.md).
Die nachfolgenden Zahlen und damaligen Freigaben gelten nicht automatisch für den neuen Stand.

## Umfang und Freigabe

Owner übernimmt die Geräteabnahme. Keine weitere Installation oder Storeveröffentlichung in diesem Schritt. Commit/Push und gezielte Serverfreigabe für Chat/Bestellhinweise wurden am 30.10.2026 ausdrücklich angefordert. Geräteabnahme ist Betreiberaufgabe, kein automatisch abgeleiteter Beleg für neu hinzugefügte Tour/Pushfunktionen.

## Optionaler Einstieg statt neuer Appfläche

Einstellungen und App-Hilfe enthalten „App kennenlernen“. Eine schließbare Tour mit acht Schritten erklärt Welt/Medien, KI, Planung, Chat, Hinweise, Shop und Versand. Kein Zwangsstart, kein neuer Haupttab, keine neue Plattform und keine KI-/Analytics-/Berechtigungsanfrage durch die Tour. Native Übergänge, scrollbare Texte, explizite Weiter-/Zurückaktionen. iOS beachtet Reduce Motion, Compose verwendet die native Animationsskalierung. Visuelle Gleichheit wurde nicht behauptet.

Eine Quelle: `functions/src/help/app-faq.json`, inklusive quickStart-Referenzen. `generate_app_faq.mjs` erzeugt beide nativen Kataloge und prüft deren Gleichstand. Keine manuell duplizierte Onboardingcopy. Der alte Hilfetext „Echtzeit noch nicht vorhanden“ wurde präzisiert, ohne für alte Storefassungen neue Funktionalität zu versprechen. Veraltete Supportbehauptung ersetzt. `check_quickstart_boundaries.mjs` prüft SDKfreiheit und Katalogparität im bestehenden statischen Qualitätspfad.

Recherchegrundlage: [Apple Onboarding](https://developer.apple.com/design/human-interface-guidelines/onboarding), [Apple Motion](https://developer.apple.com/design/human-interface-guidelines/motion), [Android Pager](https://developer.android.com/develop/ui/compose/layouts/pager). Entscheidung: bestehende native Bausteine statt Zusatzframework; keine Behauptung eines künftigen „2027-Standards“.

## Vier kompakte PDF-Handbücher

Unter output/pdf liegen je vier Seiten für Nutzer, Owner, Entwickler und Kosten/Betrieb. Sie erklären den dokumentierten Sourceumfang und unterscheiden ihn vom tatsächlichen Rollout. Nur das Nutzerhandbuch ist zur allgemeinen Weitergabe gedacht; interne Bücher sind keine öffentliche Kundenhilfe, auch wenn sie keine Kontotoken enthalten. PDFs sind nicht automatisch in App/Hosting eingebaut.

`scripts/build_handbooks.py` erzeugt alle vier lokal mit ReportLab. 16 Seiten wurden gerendert und visuell geprüft; Text-/Seitenprüfung ergänzend. Nutzerinhalte stammen soweit passend aus dem kanonischen Hilfekatalog. Der Generator wird versioniert; keine PDF-Zwischenbilder oder Umgebungsdateien committen. Der feste Berichtsstand bleibt als Momentaufnahme erkennbar.

## Tatsächlicher Befund zum Ownerbriefing

Reine Metadaten-/Snapshotprüfung im Projekt skydown-a6add: Billing aktiv, keine BigQuery-Datasets im geprüften Projekt sichtbar; andere Exportprojekte damit nicht ausgeschlossen. `systemMetrics/projectBilling_2026-10` fehlt. `adminConfig/projectBillingSnapshot` existiert, enthält aber 4,68 EUR für 2026-04 mit Stand 30.04.2026 und Quelle firebase_console_manual_snapshot. Diese Aprilzahl ist kein Oktoberwert und darf nicht als solcher erscheinen.

Die Synchronisation speichert bei fehlendem aktuellen Snapshot nun period_mismatch und den vorhandenen Zeitraum. Der private Bericht erklärt den Zeitraumfehler statt einen allgemein fehlenden Snapshot zu suggerieren. Keine erfundene 0, keine Umbuchung des Aprilbetrags, keine Hochrechnung und kein Scraping der Konsole. Neue Berichtserstellung allein aktualisiert keine Abrechnungsquelle. Die Änderung bringt eine ehrliche Diagnose, noch keine automatische Kostenintegration.

Activepieces ist nicht nötig, um einen fehlenden Billing-Snapshot zu erklären. Ein externer Flow ersetzt keine Datenquelle. Teamexport bleibt ausdrücklich kuratiert, keine automatischen privaten Kosten-/Kontodaten in WhatsApp.

## Kostenimport: konkret vorbereitet, nicht aktiviert

Der Owner hat die Planung, nicht die kostenpflichtige Einrichtung freigegeben. Vorschlag: zuerst Exportprojekt am Billingkonto feststellen; falls keiner vorhanden, Standardexport in ein regional passend gewähltes Dataset. Bestehende Daten nicht mit einem zweiten parallelen Export duplizieren. Ein begrenzter Import liest nur das Appprojekt, EUR, den aktuellen Abrechnungszeitraum und aggregierte Dienste; keine Kundennamen oder Zahlungsbelege.

Startentwurf: höchstens zwei Importläufe pro Tag, partitionierte Abfrage, maxBytesBilled zunächst 10 MiB pro Abfrage. Ist der notwendige Scan größer, Import abbrechen und Bedarf melden, statt das Limit automatisch zu erhöhen. So können kleine Quellen unter dem kostenlosen BigQuery-Kontingent bleiben, sofern dieses nicht anderweitig verbraucht wird; dies ist keine Zusage von 0 EUR. Export-/Speicherdatenmenge, Standort, bestehende Abfragen und Rechte müssen zuvor gemessen werden. Billingdaten bleiben verzögert und nachträglich korrigierbar. Präzise Europrognose aus aktuellen Regionstarifen erst nach dieser Prüfung.

Der Import soll den privaten Monatssnapshot mit Zeitraum, EUR-Mikrobetrag, Dienstaufschlüsselung, Source und tatsächlichem Datenzeitpunkt schreiben. Transaktional gegen ältere Snapshots absichern; Importfehler dürfen letzte bestätigte Werte nicht als frisch ausgeben. Kein neuer Scheduler/Dataset/Export in diesem Schritt.

Primärquellen: [Firestore-Abrechnung](https://firebase.google.com/docs/firestore/pricing), [Firebase-Preise](https://firebase.google.com/pricing), [Billingexport](https://docs.cloud.google.com/billing/docs/how-to/export-data-bigquery), [Exporteinrichtung und Verzögerungen](https://docs.cloud.google.com/billing/docs/how-to/export-data-bigquery-setup).

## Rolloutvertrag

Aus einem expliziten Gitstand, nicht dem gemischten Arbeitsverzeichnis deployen. Neue Notificationexports sowie erforderliche manuelle Abwicklung, Reminder-/Kontolöschpfade, Chat-FAQ und betroffene Briefingexports gezielt auswählen. Kein Rules-, Hosting-, Storage-, Billing- oder Store-Gesamtdeploy. Vorbestehende KI-/Versionsänderungen bleiben getrennt erhalten.

`inspect_notification_rollout.mjs` gibt ausschließlich erlaubte Metadaten aus; keine vollständigen Authobjekte oder Env-Maps. `activate_notifications.mjs --apply` verlangt aktive Funktionen, fertigen spezifischen uid/expiresAt-Index, aktive Chat-Voraussetzungen und unveränderte Runtimeversion. Env-Flags werden einzeln gelesen, ergänzt und zurückgelesen. Runtime wird erst zuletzt aktiviert. Startkapazität 500 logische Versandreservierungen/Tag global und 50 je Konto, maximal drei Geräte pro Konto; niedrigere vorhandene gültige Werte bleiben erhalten. Kein garantierter Eurodeckel.

Rücknahme: `activate_notifications.mjs --pause` pausiert nur den Runtimeversand, ohne Nachrichten/Finanzdaten zu löschen. Bereits beim OS wartende neutrale Hinweise lassen sich nicht garantiert zurückholen. Keine automatischen Replayjobs und keine echten Provider-Testnachrichten. Tatsächliche Deploy-/Readbackresultate separat protokollieren; dieser Vertrag ist kein Erfolgsnachweis.

## Tatsächlich ausgeführter Serverumfang

Sourcecheckpoint 6562071 wurde isoliert aus Git archiviert; nicht aus dem gemischten Arbeitsverzeichnis deployed. Erfolgreich bereitgestellt: notificationsV1, notificationChatMessage, notificationChatState, notificationOrderState, notificationSupportMessage, notificationDispatch, saveManualMerchFulfillment, deleteCurrentUserAccount, processDueReminders, directChat, syncFounderDailyKpis, refreshFounderDailyKpis, createFounderBriefing, createFounderBriefingFromWorkflow und triggerWorkflowAutomation. Die gezielte Deploymentoperation endete erfolgreich. Keine KI-Text-/Bildfunktion oder Preise bereitgestellt.

Zusätzlich fehlte im aktiven Ruleset der private Ownerlesepfad für manuelle Abwicklung. `rollout_manual_read_rules.mjs` hat exakt die bisherige Livequelle plus zwei Ownerleseblöcke verwendet; keine übrige lokale Rulesmigration. 15 Emulatorassertionen bestanden: Owner darf Abwicklung/Historie/Adminzustellstatus lesen; Kunde, normaler Admin und Gast nicht; Owner darf diese Dokumente nicht direkt schreiben. Danach gezielt veröffentlicht und rückgelesen: Ruleset 3859961b-a415-49c4-af96-243dd382207d, SHA-256 76b9a0d57ea71bb2611357264ca018aa5587d0219b9269c8d3916dbd8aac5b67. Vorgänger 10563515-7dad-4481-8681-48b56b844da6. Das ist keine Freigabe des gesamten lokalen firestore.rules-Standes.

Der benötigte notificationDevices-Index uid/expiresAt wurde gezielt angelegt und READY beobachtet. Die Env-/Runtimefreigabe ist inzwischen vollständig erfolgreich rückgelesen: alle sechs Notificationexports ACTIVE und NOTIFICATIONS_V1_ENABLED=true; notificationsV1.enabled/chats/orders/support=true, globalDaily=500 und userDaily=50. Chat-/Realtime-/Moderations-/Löschgates waren bereits aktiv und bleiben aktiv. Keine Provider-Testnachricht, kein automatisches Replay, keine neuen Billingdienste. Private Daten, Regelnachweise und Bereitstellungsmetadaten nicht mit einem echten Gerät-/FCM-Zustelltest verwechseln. Alte Storeclients erhalten neue native Tour-/Einstellungs-/Routingoberflächen erst durch das gesonderte Appupdate.

## Hygiene und CI: konkrete Grenzen

Ein mehrfach implementierter Gelesen-Übergang wurde in jedem nativen Notification-State auf einen gemeinsamen lokalen acknowledge-Pfad reduziert. Unbenutzte PDFgenerator-Imports entfernt. PDFdateien sind in Git als binär markiert; temporäre Renderbilder werden nicht versioniert. Der neue Hilfeinhalt wird ausschließlich an seiner kanonischen Quelle gepflegt. Keine pauschale Löschung vermeintlich unreferenzierter Exporte oder älterer Nutzerdaten.

GitHub Code hygiene scheiterte zunächst an AppColors.swift statt dem tatsächlich versionierten Appcolors.swift auf dem case-sensitiven Linuxrunner. Der Prüfer wurde auf den echten Pfad korrigiert, nicht abgeschaltet. Auf Commit 3ea2559 ist dieser GitHub-Hygienelauf erfolgreich. Die Gesamt-CI zeigte zusätzlich 147 Android-Detekt-Befunde und veraltete Rollen-Testmocks (firestore.collection fehlt). Das waren teils neue, teils ältere Befunde, keine pauschal als fremd erklärten Altlasten.

Die 147 Androidbefunde sind im abschließenden lokalen Stand vollständig beseitigt: 136 Wildcard-Imports wurden in 59 Dateien mechanisch in explizite Imports überführt und anschließend gegen den Compiler geprüft; die verbliebenen elf Befunde gezielt bearbeitet. Leere/kompakte Kontrollflussstellen wurden entflochten, wiederholte Kontobindungsprüfung im Notificationadapter zentralisiert, Cancellation unverändert weitergeworfen, gleichwertige Kotlin-Fehlersignalisierung verwendet. Lokale Warenkorbspeicherfehler protokollieren nur die Fehlerklasse, keine Rohmeldungen, Adressen, UIDs oder Zahlungsdaten. Die bestehenden nutzerverständlichen Fehlermeldungen und Sperrzustände bleiben bestehen. SessionLease verwendet die zur internen Konstruktorvisibilität passende Copyvisibilität; keine Warnungsunterdrückung oder öffentliche Kopierschnittstelle ergänzt.

Android compileDebugKotlin und Detekt sind danach erfolgreich, ebenso die gesamten gerätefreien statischen Prüfungen. Kein Detektcheck wurde deaktiviert und keine Baseline aufgefüllt. `expand_kotlin_imports.mjs` ist ein explizit aufzurufendes mechanisches Wartungswerkzeug, kein automatisch laufender Importresolver oder neuer Runtimecode; Compilerprüfung bleibt zwingend.

Nach der zusätzlichen Testfreigabe wurden ausschließlich die lokalen Rollen-Testmocks korrigiert: collection().doc(), vorgemerkte Transaktionswrites erst nach erfolgreichem Callback und frische SDKbindungen je Fixture. Die produktive Rollenlogik und Lifecycleprüfungen bleiben unverändert. Acht lokale Rollentests bestanden, inklusive zweier ergänzender Prüfungen zur Löschsperre/Fixtureisolation und zum Mockrollback. Das ist kein Nachweis atomarer Transaktionen zwischen Firebase Auth und Firestore; der Mock bildet insbesondere keine echte parallele Datenbank oder SDKwiederholungen ab.

Der zuvor beobachtete CI-Fehler der Rollenfixtures ist damit lokal behoben. Die Gesamt-CI wird dennoch erst nach tatsächlichem GitHub-Ergebnis als grün bezeichnet. Lokale Android-/iOS-Kompilation, gezielte Tests und tatsächliche GitHub-Jobs separat bewerten. Die Geräteabnahme verbleibt beim Owner. Uncommittete ältere KI-/Kosten-/Versionsänderungen bleiben erhalten und werden nicht durch den Notificationrollout als veröffentlicht ausgegeben.

Die drei neuen lokalen Briefingtests bestanden; sie prüfen Zeitraumfehler, falsche Währung/fehlende Daten und unverändert altes Quelldatum trotz Neuerstellung. Hinzu kommt der frühere Checkpoint mit 35 gezielten Notification-/Abwicklungsfällen. Der vollständige Repo-Testbestand wurde in diesem Arbeitsschritt nicht lokal als grün ausgegeben.
