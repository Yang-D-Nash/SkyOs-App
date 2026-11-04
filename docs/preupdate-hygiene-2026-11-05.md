# Lokale Hygiene und Updatevorbereitung — 05.11.2026

## Ergebnis und Geltungsbereich

Lokales main-WIP bei `4e619d36`, nicht committed oder veröffentlicht. Dieser Pass prüft
den gesamten Änderungsbestand strukturell und mit den vorhandenen Quellguards. Er ist
keine vollständige manuelle Prüfung jeder Codezeile, Geräteabnahme oder Releasefreigabe.
Der Stand ist umfangreich: Inventur vor Anlage dieses Berichts: 272 geänderte versionierte
Dateien und 469 neue Einzeldateien, einschließlich bisher zusammengefasster Verzeichnisse.
Unversionierte Quellen sind Teil des lokalen Arbeitsstands, nicht automatisch auf GitHub.

## Bereinigungen dieses Passes

- Unbenutzte private `hasFinalPaymentStatus`-Hilfsfunktion im iOS OrderViewModel entfernt.
  Referenzsuche fand nur ihre Deklaration. Keine Zahlungserkennung ersetzt oder geändert.
- Erfolgszeile des Recovery-Quellguards hinter alle Assertions verschoben: kein vorzeitiges
  „OK“, bevor die späteren Quittungs- und Listenprüfungen durchgelaufen sind.
- Architektur-Einstieg auf aktuellen Belegstand verlinkt; veraltete Aussage zur noch fehlenden
  Wiederaufnahmeoberfläche im Modulbericht als historischen Zwischenstand gekennzeichnet.
- Keine großflächige Umformatierung, keine Speicher-/Medien-/Projektlöschung und kein
  spekulatives Entfernen alter Schnittstellen oder historischer Bestellfelder.

## Prüfungen

- Gesamter registrierter device-free Quellguardlauf mit Ressourcen-/Syntaxprüfungen grün.
  Log: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-05/preupdate-hygiene/static.log`.
- `git diff --check` erfolgreich; keine Mergekonfliktmarker in den durchsuchten
  nativen Quellen, Backendmodulen, Skripten und Dokumenten gefunden.
- Inventur auch rekursiv unversionierter Dateien: keine Dateien über 5 MiB, keine
  erkannten Buildcachepfade und keine auffälligen `.env`-/Signierschlüsseldateinamen.
  Zusätzlich kein erkanntes privates PEM-Schlüsselmaterial in den untersuchten Textdateien.
  Das ist kein vollständiger Secret-, Lizenz- oder Git-History-Sicherheitsaudit.
- Keine Änderung an GitHub-Workflows in diesem Diff. Kein Commit, Git-Netzwerkaufruf,
  Actions-Lauf, Installation, Deployment, echter Kauf oder kostenpflichtige Aktivierung.
- In diesem Hygienepass keine funktionalen Tests erneut ausgeführt. Die vorherigen
  lokalen 29 Androidtests, 20 Nodetests, Swiftprüfungen und nativen Builds sind separat
  [belegt](design/order-flow-final-local-2026-11-05.md); nicht als neue Geräteabnahme auslegen.

## Sicht der Nutzer

Bestellwiederaufnahme zeigt den gesicherten ursprünglichen Inhalt, fordert Bestätigung
und darf keinen anderen Warenkorb überschreiben. Quittung und Bezahlung sind getrennt.
Die Bestellübersicht ist sitzungsgebunden. Native Darstellung, Tastatur, Screenreader,
echter Neustart und Betrieb mit tatsächlichem SDK bleiben gesonderte Abnahmepunkte.

## Sicht der Entwicklung

Bestehende Modul-/Zeilenbudgets gelten unverändert. Kleine Blätter, SDK-freie Policies,
Feature-ViewModels und geschützte IOadapter bleiben die Richtung. Grüne Textguards sind
keine vollständige Duplicate-/Dead-Code- oder Abhängigkeitsanalyse des Gesamtbestands.
Große Legacydateien, insbesondere Settings und Backendwurzel, bleiben technische Schulden;
kein Behaupten einer vollständig modularisierten gesamten App. Neue Motionassets und
Quellmodule müssen bei einer späteren Git-Sicherung vollständig und bewusst aufgenommen
werden. Vorhandenes unrelated WIP bleibt unangetastet.

## Sicht des Product Owners: Reihenfolge vor Update

1. Umfang des großen lokalen Änderungsbestands und geplante Releaseinhalte festlegen.
2. Native Abnahme und tatsächliche SDK-/Provider-/Speicher-/Crashfälle separat bestätigen;
   zusätzliche Tests nur im dazu vereinbarten Rahmen. Keine echte Zahlung zum Beweis nötig.
3. Altclientmigration für verpflichtende Direktbestell-ID und kontrollierten Server-/
   Clientrollout planen. Lokaler Quellstand sagt nichts über aktuell deployte Funktionen aus.
4. Recoverylokalisierung (derzeit Deutsch zuerst), Assetlizenzen und Storeangaben prüfen.
5. Erst separat autorisiert: kohärente Git-Sicherung und Push, mit ausdrücklicher Entscheidung
   zur Actions-Kostenvermeidung; dann Build-/Storevorbereitung und spätere Veröffentlichung.

Keine Garantie für Eurodeckel, fehlerfreie Gesamtapp, vollständige Android-/iOS-1:1-Parität
oder aktuelle Storesynchronisierung. Für diese Punkte fehlen in diesem Pass Nachweise.
