# Briefing: bestätigte Inhaltsprobleme und begrenzte Korrekturen

Nachtrag 25.10.2026: frühere Datenkorrekturen und neuer kanonischer App-Router gezielt live bereitgestellt. Historische „nicht deployed“-Aussagen unten beschreiben den 24.10.-Stand. Aktueller Nachweis und verbleibende Grenzen: [briefing-and-badmen-live-fix-2026-10-25.md](briefing-and-badmen-live-fix-2026-10-25.md).

Owner meldet am 24.10.2026 insgesamt fehlerhaftes Briefing, darunter Künstler mit
gleichen Namen, die nicht zum Appkatalog gehören. Originalausgabe/Screenshot liegt
noch nicht vor. Keine Aussage, dass bereits alle falschen Inhalte identifiziert sind.

## Tatsächliche Codebefunde

1. briefing-enrichment konnte bei enableExternalMusicLookup=true die iTunes-Suche
   mit Artistnamen aufrufen. Exakter Name schützt nicht vor gleichnamigen Personen.
   Externe Namenssuche ist jetzt unabhängig von Altconfig deaktiviert. Noch keine
   neue ID-basierte Releaseanbindung; vorhandene Künstlernamen bleiben Kontext,
   aber werden nicht als verifizierte externe Releaseidentität ausgegeben.
2. sync-daily-kpis verwendete Number(value): null, Leerstring oder Boolean konnten
   als numerischer Billingwert durchgehen. Gezielte Betragsvalidierung lehnt sie nun
   ab. Projekt-Billing-Snapshots benötigen ausdrücklich currency=EUR. Unbekannte oder
   andere Währung wird nicht umgerechnet oder als Euro etikettiert.
3. Android erlaubte bei fehlendem Teamtext den allgemeinen/privateText-Fallback.
   Das ist entfernt. Nicht als Team markierter Resultattext ist kein Gruppenexport.
   queued/running/pending werden nicht als fertiges Briefing dargestellt.

## Noch offen

### Ergänzung nach Originalbericht des Owners

Originalausgabe bestätigt: fremde MAVE:/Dân Gû-Treffer, null-Umsatz ohne vollständige
Abrechnungsbasis, Auth-Anmeldung als Aktivität, rohe Einzelkonten sowie „ungedrosselt“
ohne Zustandsnachweis. Zusätzlich korrigiert:
- Auth-Anmeldungen separat; active_users_24h wird ohne Analytics gelöscht/als unbekannt behandelt.
- Umsatzfelder aus begrenztem Orderauszug nicht mehr als voller Tages-/Monatsumsatz.
- Allgemeines numberOrMissing lehnt null/Leertext/Boolean ab.
- Offene Aufgaben schließen completed/done/cancelled/archived aus.
- Rollenanzeige als begrenzter Rohdatenauszug, keine einzelnen Namen/Pläne und keine
  Behauptung validierter zahlender Abos aus einem Statusfeld.
- Leerer Merch-Auszug bedeutet nicht leeren Shop; fehlende Runtimehinweise bedeuten
  nicht verfügbaren oder ungedrosselten Betrieb.
- Kanonisches Firebase-Briefing überschreibt längeren externen Text: Textlänge darf
  keine fachliche Quellenpriorität entscheiden. Zugehörige Resultate werden erneuert.

Keine Daten wurden gelöscht; nur die künftige Berechnung/Anzeige geändert.
Produktiver Bericht bleibt bis gezieltem Deployment unverändert. Flowinterner Alttext
und Fehlerrückfälle müssen vor vollständiger Freigabe weiterhin geprüft werden.

- Originalbriefing und konkrete Eingangsquellen/veröffentlichte Flowversion lesen.
- Auth-Anmeldungen sind keine vollständige Appaktivitätsmessung; Abo-Rohstatus ist
  kein validierter Umsatz oder Nachweis einer aktiven Storeberechtigung.
- Die bisherige 200-User-Stichprobe darf nicht als vollständige Plattformzählung
  ausgegeben werden; tatsächliche Datenqualität/Aggregation bleibt zu korrigieren.
- Teamdatengrenze serverseitig erlaubnislisten. Aktueller Teamgenerator enthält
  unter anderem Kosten/Umsatz: keinen automatischen Versand freigeben.
- Doppelte KPI-Syncs und unkontrollierte externe Textpräferenz bleiben im Legacy-
  Gateway zu entfernen. Lokale Änderungen sind nicht gleich veröffentlichte Flows.
- Identitätsverknüpfung anhand bestätigter Provider-IDs, aktuelle Metadaten und
  Herkunft je Aussage; keine weitere freie Namenssuche als Identitätsersatz.
- Weiteren Zahlen-/Zeitzonen-/Reconciliation-Audit und produktive Abnahme durchführen.

Keine neue Automation/KI ausgelöst. Functionslogs rein lesend angefordert; gelieferte
Zeilen betrafen ältere Oktoberläufe und beweisen nicht den heutigen Fehlerpfad.
Keine Livekonfiguration/Firestorewerte geändert, kein Deploy, keine Installation.
Chatbereitstellung während des Inhaltsaudits angehalten.
