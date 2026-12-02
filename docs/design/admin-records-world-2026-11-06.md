# Adminflows: Zahlungsprüfung und Projekt-Zustellprotokoll

Lokaler Präsentationsstand vom 06.11.2026. Keine Installation, kein Commit/Push,
keine Liveänderung, keine Provider- oder Finanzaktion. Build 10060 bleibt geschützt.

## Tatsächlich überarbeitete Bereiche

Dieser Schritt betrifft zwei weitere Ownerflows, nicht pauschal alle Administration:

- Zahlungsprüfungen (`aiSubscriptionReview`)
- Projekt-Benachrichtigungsprotokolle (`projectInquiryOutbox`)

Die zuvor überarbeitete manuelle Bestellpflege ist separat dokumentiert:
[Owner-Abwicklung](owner-fulfillment-world-2026-11-06.md).

## Bedienung und Skydown-Gestaltung

- Beide Plattformen verwenden die Administration-Lichtwelt, die gemeinsame Horizontnaht,
  vorhandene Workspaceheader, ruhige Leseflächen und gemeinsame Typografierollen.
- Eine Karte zeigt zunächst Anlass/Zustand, Zeitpunkt sofern vorhanden und bei Zahlungen
  Prüfgrund sowie ausdrücklich Live-, Test- oder unbekannte Umgebung. Referenzen und Details
  öffnen sich auf Anforderung. Vollständige IDs und unbekannte Originalgründe bleiben kopierbar.
- Bei Mailprotokollen bedeutet „angenommen“ nur die dokumentierte Transportannahme, nicht
  Zustellung ins Postfach. Keine grüne Zahlungs- oder Zustellbestätigung aus einem unbekannten Wert.
- Sechs geladene Datensätze pro Seite; explizite Vor-/Zurück-Kontrollen. Ältere Serverdaten
  bleiben unabhängig davon über die bisherige Nachladeaktion erreichbar.
- Suchfelder und Filter sind auf Android/iOS vereinheitlicht. Zahlungsprüfungen durchsuchen
  IDs/Referenzen einschließlich Anfrage-ID sowie Ereignistyp und Originalprüfgrund. Die
  Projektwarteschlange durchsucht Datensatz-ID, Status und Anfrage-ID; nicht andere Zahlungsfelder.
- Filteränderungen beginnen auf der ersten Ergebnisseite und behalten aufgeklappte, weiterhin
  geladene Datensätze. Abgeschlossene Ladevorgänge begrenzen die Seite und entfernen Disclosure-IDs
  nicht mehr geladener Einträge. Während eines Ladevorgangs wird nicht aus transienter Leere bereinigt.
- Neue DE/EN-Texte und Trefferzahlen benennen Treffer, nicht die nur sechs aktuell sichtbaren Karten.
  Ein Hinweis erklärt den ausschließlich geladenen Suchbereich. Keine versteckte Cloudsuche.
  Weitere Sprachen benötigen eigene Textabnahme; neue fehlende Übersetzungen nutzen den englischen Fallback.
- Native Disclosures nutzen die vorhandenen Übergänge; Android berücksichtigt darin reduzierte
  Bewegung. Keine neuen Lottie-/Rive-Dateien, Dauerschleifen, Shader oder zusätzlichen Frameworks.
  Hier steht lesbare Administration statt dekorativer Bewegung im Vordergrund.

## Architektur / Zustandsgrenzen

Neue gepaarte `OwnerReviewRecord`- und `OwnerReviewWindow`-Werte sind SDK-frei. Sie besitzen
ausschließlich Such-/Hinweisschlüssel und den flüchtigen Anzeigezustand, niemals Rechte,
Zahlungen, Zustellung oder Reconciliation. Die nativen `OwnerReviewRecordCard`-Blätter bekommen
Werte und Disclosurebindung/Callback; sie starten weder IO noch speichern sie Daten.

Die bestehenden serverlesenden Pfade, Owner-/Sessiongates, Abfragegrenzen und Cursor bleiben
erhalten. iOS setzt den Anzeigezustand beim Owner-gebundenen Einstieg zurück; Android behält
die bestehende Epochenschlüsselung und zusätzlichen UID-gebundenen RAM-Zustand. Keine neue
gespeicherte private Ansicht und kein Schreib-/Nachsende-/Providerlink werden eingeführt.

Die vorhandenen Legacy-Leser liegen weiterhin in den beiden alten Viewdateien und sind
hier **nicht** vollständig in Repository/ViewModel zerlegt oder mit realen SDK-Antworten getestet.
Die neuen Module verschieben keine neue IO-Logik in Views. Rootbudgets: Swift285 / Kotlin200;
neue SDK-freie Modelle je100 und native Karten je120 Zeilen.

## Kosten und Datenschutz

Seitenwechsel, Suche und Aufklappen arbeiten ausschließlich auf bereits geladenen Daten.
Sie erhöhen die Anzahl der Reads nicht. Die bestehenden Abfragen lesen weiterhin bis zu
100 Datensätze je ausdrücklich angeforderter Serverseite. Sechs UI-Karten bedeuten **nicht**+nur sechs Firestore-Reads und sind kein Kostenlimit. Keine Query-/Rules-/Index-/Billingänderung.

Diese privaten Protokolle bleiben Ownerflächen. Keine neuen Felder in Kundenbestellungen,
öffentlichen Katalogen oder Benachrichtigungen. Keine Daten wurden für Tests live abgerufen.

## Lokale Prüfung

Explizit autorisiert: gezielte lokale Tests, keine echten Konten/Zahlungen/Nachrichten oder
Firebase-/Provideraufrufe. Gemeinsame erfundene Eingaben:
`scripts/tests/fixtures/owner-review-presentation.json`.

- Swift: 177 Assertions, darin 16 gemeinsame Suchfälle, bekannte/unbekannte Status-/Prüfgründe,
  leere Werte, leere/schrumpfende Listen, Seitengrenzen bis Int32-Maximum und Disclosureerhalt.
- Android: drei gezielte JVM-Tests über dieselben Such-/Statusvektoren und die Fensterregeln.
- Native Debug-/Release-Kotlin-Kompilierung und unsigned iOS-Debugbuild erfolgreich; keine signierten
  Archive, App-Store-Exporte oder Installationen. Die bisherige nicht blockierende AppIntents-
  Metadatenwarnung ohne AppIntents-Abhängigkeit bleibt sichtbar.
- 86 Quellguards und Whitespaceprüfung erfolgreich. Neuer `check_admin_records_world.mjs` plus bestehende Quellguards prüfen gezielte Größen-,
  IO-, Read-only-, Kontext- und Darstellungskontrakte. Quellprüfung ist kein Sicherheitsnachweis.

Geschützte Artefakte erneut per SHA-256 verglichen, unverändert:

- 10060-IPA: `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`
- 10060-AAB: `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`

Arbeitsstand auf `main` uncommitted; letzter bestehender Commit bleibt `78b2a292`.
Keine GitHub-Actions-Ausführung oder Remote-CI-Aussage aus dieser lokalen Prüfung.

Evidenz: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/admin-records-world/`.

## Offen / nächster sinnvoller Adminblock

Native Sicht-, Großschrift-, Tastatur-, VoiceOver-/TalkBack-, Scroll- und echte Accountwechsel-
Abnahme ist offen. Keine Pixelidentität oder vollständige Backend-/Rules-/SDK-Abnahme behauptet.
Suche/Fenster sind simuliert geprüft, nicht der reale Firestore-Transport.

Moderation/Support, Katalogpflege und Rollen-/Aboeditoren benötigen ihre eigenen nächsten
Abgleichschritte; sie wurden hier nicht als erledigt ummarkiert. Die ganze Administration ist
damit nicht „100 % fertig“.

Nachfolgender lokaler Schritt: [Moderation und Support](moderation-support-world-2026-11-06.md).
Er ersetzt nicht die dort weiterhin offene native/Backendabnahme.
