# SKYDOWN · Auslieferung und Rollback

GitHub `main` ist der gemeinsame Quellstand. Ein Push verteilt weder Apps noch
Website oder Firebase-Funktionen. Auslieferungswege separat freigeben, durchführen und prüfen.

| Ziel | Einheit der Freigabe | Nachweis danach |
| --- | --- | --- |
| Website | Nur `site/` und die zugehörige Hosting-Konfiguration | Öffentliche Domain, betroffene Routen und statische Dateien abrufen; Beta und App Store bleiben getrennte Ziele |
| Firebase-Backend | Benannte Funktionen, gegebenenfalls Rules oder Indizes separat | Projekt, Region, selektive Ziele, rückwärtskompatible Clients, Runtimeflags und zulässiger Smoke |
| iOS | Signiertes Archiv und konkrete Buildnummer | Upload, Review und öffentliche Bereitstellung getrennt festhalten |
| Android | Signiertes AAB im beabsichtigten Track | Buildnummer, Test-/Produktionstrack und Zielgruppe nachlesen; Alpha ist keine Produktion |

## Vor der Freigabe

1. Commit, Projekt, Zielumgebung, Distributionskanal und geplante Änderungen festhalten.
   Parallel laufende lokale Änderungen nicht versehentlich mit veröffentlichen.
2. Betroffene Quelltextprüfungen und Builds ausführen. Testsuites, Installationen,
   Provider-Tests und Produktions-Smokes nur im ausdrücklich beauftragten Umfang.
   Statische Guards sind kein Nachweis wirksamer Rules oder echter Zahlungen.
3. Vor Zahlungs-, Push-, KI- oder Rollenänderungen den tatsächlichen Betriebszustand,
   Freigaben, Kostenkontrollen und alten Clientvertrag prüfen.
4. Rückweg je Oberfläche festlegen. Kein globaler Deploy aus Gewohnheit und keine
   Änderungen an IAM, Secrets, DNS, Billing oder Store-Verträgen als Nebenprodukt.

## Website separat bereitstellen

Firebase Hosting liest den Ordner `site/`, wie in [firebase.json](../firebase.json)
konfiguriert. Vor dem Hosting-Release den tatsächlich freigegebenen Diff und nicht
nur die Live-Domain vergleichen. Beispiele einer rein lokalen Vorprüfung:

```sh
git diff --check
node scripts/check_website_public.mjs
node scripts/sync_website_packages.mjs
node scripts/check_skydown_package_link_contract.mjs
```

Nur nach Freigabe für diese Zielumgebung: `firebase deploy --only hosting --project skydown-a6add`.
Das ist kein Deploy von Functions, Storage- oder Firestore-Regeln. Danach Startseite und
betroffene Pfade auf [skydown.de](https://www.skydown.de/) prüfen; bei Cache-Abweichung die
frisch abgerufene Fassung und anschließend die normale öffentliche URL verifizieren.
Anfrage- und Play-Testlinks prüfen, ohne ungeplant E-Mails zu versenden oder Testern beizutreten.

## Backend und Apps getrennt vorbereiten

- **Backend:** Den [kompatiblen Server-Rollout](release/compatible-server-rollout-runbook-2026-11-06.md)
  als Ablaufreferenz benutzen, nicht als Nachweis aktueller Freigaben. Aktuelle Exporte und
  Settings gegen Code und Zielumgebung prüfen. Mit explizitem Projekt und `--only` auf die
  freigegebenen Ressourcen eingrenzen; keine historischen Exportnamen aus alten Anleitungen kopieren.
  Aktives Handelsmodell: eigener Firebase-Katalog, manuelle PODpartner-Abwicklung, kein Shopify-Sync.
- **Apps:** [Store-Workflow](release/app-release-workflow.md), [Kandidat und Listing](release/skydown-next-store-refresh.md),
  [Mindestbuild](release/app-minimum-build.md) und [Store-Freigabecheck](release/store-build-admission.md)
  getrennt abnehmen. Die nächste Buildnummer ergibt sich aus dem Abgleich beider Konsolen,
  nicht aus einem historischen Artefakt. Eine Sperre gilt erst nach bestätigter Verfügbarkeit
  eines kompatiblen Updates im passenden Kanal.
- **Nachprüfung:** Wenn im Freigabeumfang, Session und Auth, zentrale betroffene Aktionen,
  kontrollierte Fehlersituationen und Rückkehr in den korrekten Zustand prüfen.
  Echte Sendungen, Zahlungen und Modellaufrufe gehören nicht in einen ungeplanten Smoke.

## Rückweg

Website auf den dokumentierten letzten guten Hosting-Release zurücksetzen. Backend
gezielt mit kompatiblem Stand und freigegebenen Runtimekontrollen absichern; keine alten
Datenbestände pauschal wiederherstellen. Für Store-Builds den jeweiligen Track und einen
Hotfix-Kandidaten nach [Incident-Runbook](incident-runbook.md) behandeln. Art und
Zeitpunkt der Änderung, Wirkung und offene Nachkontrolle dokumentieren.
