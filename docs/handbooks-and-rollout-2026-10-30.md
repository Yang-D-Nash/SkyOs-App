# Einstieg, Handbücher und gezielter Serverrollout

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
