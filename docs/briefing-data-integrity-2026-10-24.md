# Briefing: bestätigte Inhaltsprobleme und begrenzte Korrekturen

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
