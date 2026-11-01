# Codehygiene vor dem nächsten Update

Stand: 01.11.2026, lokal auf der SSD in `/Volumes/SkyOS-Workspace/SkyOs-App`, Branch `main`.
Keine Veröffentlichung, Installation, Serverfreigabe oder Git-Übertragung durch diesen Hygieneauftrag.

## Ergebnis für Nutzer und Product Owner

Die neuen Ansichten und ihre Funktionswege bleiben erhalten. Dieser Pass entfernt ungenutzte Alt-UI und verbessert die Entwicklungsprüfung; er fügt keine neuen Produkte, Abopreise, Zahlungswege oder KI-Aufrufe hinzu. Keine Nutzer-, Bestell-, Simulator- oder Clouddaten wurden gelöscht.

„Code bereinigt“ bedeutet nicht „alle Funktionen und Sicherheitsgrenzen vollständig abgenommen“. Das Update bleibt von einer bewussten Freigabe getrennt.

## Bereinigung im Quellcode

- Android: 31 nach repositoryweiter Referenzsuche nicht verwendete private UI-/Beschriftungsfunktionen entfernt. Dazu gehören frühere KI-Hero-/Dashboard-/FAB-Flächen, alte Home-Betriebsleisten und abgelöste Shop-/Profil-/Adminansichten. Keine Preview-Einstiegspunkte entfernt.
- Android: zunächst 86, anschließend weitere elf nachweislich unbenutzte Imports bereinigt. Zwei wirkungslose Effekte und ihre ungenutzte `immersiveInTools`-Verdrahtung entfernt; echte Playerfreigabe und Navigation bleiben bestehen.
- iOS: unreferenzierte alte KI-Preview-/Deck-/FAB-/Badge-Ansichten und unbenutzte Layoutgetter entfernt. Ungelesene Merch-Confidence-Strings, eine alte Variantenpille/Confidence-Leiste und ungenutzte Home-Signalhelfer entfernt. Aktive Composer-, Usage-, Varianten-, Warenkorb-, Bestätigungs- und Sitzungswege bleiben erhalten.
- Die erste iOS-Kontrollkompilierung fand eine versehentlich mit entfernte lebende `navigationContent`-Extension. Diese wurde exakt aus dem vorherigen Löschpatch wiederhergestellt; die übrigen Löschgrenzen erneut geprüft. Der anschließende Build ist die maßgebliche Evidenz, nicht allein die Referenzsuche.
- Elf konkrete Android-Lintbefunde gezielt bearbeitet: tatsächliche Fensterhöhe, Modifier-Parameterkonvention bei überprüften benannten Aufrufen, primitive Snapshotzustände, animierter Offset in der Platzierungsphase und explizite bereits wirkungslose Media3-Zustände. Keine Warnunterdrückungen ergänzt.

## Sicherere und vollständigere Prüfwerkzeuge

1. Der gemeinsame statische Prüflauf umfasst nun 57 eindeutige Guards. Vorhandene FAQ-, Betriebskostenpolicy- und Reminder-Delivery-Prüfungen waren bisher nicht eingebunden und sind jetzt enthalten. Doppelte Registrierung wird abgewiesen.
2. Eine Foto-Designprüfung folgte noch einem unbenutzten Android-Musik-Hero. Sie prüft jetzt die reale Kette `MusicScreen → MusicListeningStage → SkydownWorldPhoto`, statt Alt-UI nur für einen Texttreffer zu behalten. Schutzprüfungen wurden nicht ersatzlos entfernt.
3. `ci_local_gate.sh --help` bleibt rein lesend; unbekannte/mehrfache Modi scheitern vor weiteren Aktionen. Der neue Modus `--static-only` führt keine Tests, Builds oder Paketinstallation aus. Die bisherigen Standard-/Teilmodi behalten ihre Test-/`npm ci`-Bedeutung und benötigen die entsprechende Autorisierung.
4. Der lokale Android-Vollmodus nennt jetzt auch beide App-/AndroidTest-Kompilierziele. Ein optionales `SKYOS_GRADLE` erlaubt den vorhandenen SSD-Wrapper, ohne einen Arbeitsplatzpfad in GitHub-CI festzuschreiben. Lokaler Erfolg wird nicht mehr als identische Remote-CI-Abnahme bezeichnet.
5. Backend-`build`/`lint` parsen nicht länger nur `index.js`, sondern alle 80 Produktionsmodule. Eine gemeinsame Implementierung liegt unter `functions/scripts/check-syntax.mjs`, damit sie auch im Firebase-Quellpaket vorhanden ist. Der Repo-Wrapper delegiert dorthin. Das ist Syntaxprüfung, kein ESLint oder Laufzeit-/Sicherheitsnachweis; keine Abhängigkeit wurde dafür installiert.
6. Der Abo-Readiness-Reader unterscheidet jetzt 404 von nicht lesbaren Daten: `exists:false` nur bei 404, sonst `exists:null` plus maskiertem Status. Keine Rohfehlermeldungen/Token werden ausgegeben. Der Reader wurde nicht live ausgeführt.
7. `.gitignore` schützt zusätzlich Apple-API-Schlüssel mit Endung `.p8`. Die gezielte Dateinamen-/Privatschlüsselmarkerprüfung ergab keinen passenden Schlüssel-/Buildartefaktfund im für Git sichtbaren Umfang; das ist kein vollständiger Secretscanner oder Zertifikatsaudit. Die Beispielkonfiguration `.env.example` bleibt absichtlich sichtbar.

## Prüfungen und Evidenz

Die Logs liegen außerhalb des Repos auf der SSD unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/`:

| Prüfung | Evidenz / Abgrenzung |
| --- | --- |
| iOS Debug, generisches Gerät | Erfolgreich: `preupdate-hygiene-ios.log`; kein Archiv, keine Installation und keine UI-Ausführung |
| Android-Kompilierung und statische Analyse | Erfolgreich: `preupdate-hygiene-android.log`; frischer XML-Lintbericht mit 0 Befunden, `detektAll`, Debug-/AndroidTest-Kotlin und Shared-Host-/Metadatenkompilierung. Testquellen werden kompiliert/analysiert, nicht als Testsuite ausgeführt |
| Statische Gesamtprüfung | Erfolgreich: `preupdate-hygiene-static.log`; 57 Guards, Backendsyntax, Ressourcen-/Plist-Prüfungen |
| Backend-Paketentry | `npm run build --prefix functions`: 80 Produktionsmodule syntaktisch geprüft, keine Firebase-/Providerinitialisierung |
| Shell-/Diagnosesyntax und Diff | `bash -n`, `node --check`, `git diff --check`; Hilfeausgabe separat kontrolliert |
| Lokale Änderungsinventur | `preupdate-hygiene-inventory.txt`; Dateipfade, keine Rohgeheimnisse oder Nutzerdatensnapshots |

Zwischenlauf: Detekt meldete einmal einen internen IntelliJ-`AsyncExecutionService`-Fehler. Der isolierte Wiederholungslauf bei unveränderter Detekt-Konfiguration und der abschließende kombinierte Lauf waren erfolgreich. Weder Regeln noch Parallelitäts-/Versionsparameter wurden zur Umgehung abgeschaltet.

SwiftLint und ShellCheck waren im lokalen Pfad nicht verfügbar; sie wurden nicht nachinstalliert. Vorhandene Compiler-/Detekt-/Android-Lint-/Shellsyntaxprüfungen sind keine Behauptung, diese beiden Werkzeuge ausgeführt zu haben.

## Noch offen vor einer öffentlichen Updatefreigabe

- Funktionale, native und sicherheitsrelevante Abnahme getrennt durchführen: Chat/Realtime, Konto-/Rechtewechsel, Checkout-Rückkehr, tatsächliche Benachrichtigungen sowie neue Tastatur-/Zoomwege. In diesem Auftrag wurden keine funktionalen Tests, Emulatoren, echten Zahlungen, Nachrichten oder Modellaufrufe gestartet.
- Bereits vorhandene Änderungen an Backendrollen, Uploadschutz und Privilegprojektion sind keine kosmetische Hygiene und benötigen ihre eigene passende Sicherheitsprüfung vor einem Deployment. Der Syntaxlauf kann diese nicht ersetzen.
- Ein SDK-Metadatenhinweis (`SDK XML v3/v4`) erschien im Android-Vollauf. SDK-Dateien/Versionen wurden nicht zur Unterdrückung verändert; die Ursache/Toolkombination bleibt separat zu klären. Der Hinweis ist von App-Code-Lintbefunden zu unterscheiden.
- Große Legacywurzeln bleiben: iOS Settings rund 5.900, Android Settings rund 7.300, Android Home rund 3.500 Zeilen. Ein umfassendes Architekturrefactoring unmittelbar vor einem Update wurde nicht als neutrale Hygiene getarnt.
- Der private `AgentRevenueUsageCard` ist noch unreferenziert. Ob Agent-Kontingentdetails im Produkt vollständig erreichbar sind, ist ein eigener UI-/Funktionsprüfpunkt; daraus folgt keine Aussage über die serverseitigen Limits.
- Lokalisierung ist nicht vollständig: die gezielte Schlüsselprüfung fand keine Doppeldefinitionen, aber EN/DE enthalten mehr Einträge als die übrigen acht Sprachen. Syntax-/Build-Erfolg ersetzt keine Übersetzungs- oder Großschriftabnahme. Bestehende Lint-Ausnahmen wurden nicht verbreitert.
- Der Arbeitsbaum enthält mehrere hundert bestehende Änderungen und neue, noch unversionierte Module aus früheren Aufgaben. Kein pauschales Reset, Staging oder Commit vorgenommen. Vor dem Update einen bewusst geprüften Commit bilden; GitHub-Push/Remote-CI und Storeupload separat freigeben. Der aktuelle Hygiene-Stand ist nicht als auf GitHub gesichert zu bezeichnen.
- Beim Commit neue Module und ihre Aufrufer gemeinsam aufnehmen: insbesondere `functions/package.json` mit `functions/scripts/check-syntax.mjs` und die neuen statischen Guards mit ihrem Runner. Nur bereits getrackte Dateien zu committen würde diesen Arbeitsstand unvollständig machen.

Bestell-/Nutzerdaten, Kostenlimits, SDKs, Abhängigkeiten und Simulator-Testdaten wurden nicht zurückgesetzt. Es wurde keine kostenpflichtige GitHub-/Cloudoption aktiviert.
