# Skydown entwickeln und sicher ausliefern

Internes Entwicklerhandbuch · aktualisiert am 26.12.2026. Quellcode, statische Prüfung,
Build, Laufzeitabnahme und öffentliche Storeversion sind unterschiedliche Zustände.

## 1. Übernahme und Arbeitsumgebung

### Verbindlicher Start

1. Lies AGENTS.md, docs/architecture.md und docs/module-boundaries.md.
2. Prüfe Arbeitsverzeichnis, Branch und Änderungsbestand ohne Mutation.
3. Ordne den Auftrag einem Feature und dessen Daten-/Berechtigungsgrenzen zu.
4. Bestimme zugelassene Prüfungen und ausdrücklich ausgeschlossene Aktionen.
5. Lies den aktuellen Releasebefund statt alte Build-/Statusangaben zu übernehmen.

Arbeite aus dem tatsächlichen Git-Checkout des App-Projekts, normalerweise auf Yotta.
`git rev-parse --show-toplevel` ermittelt den Arbeitsort; kein Mountname ist ein Projektvertrag.
Hauptbranch ist `main`. Lokale Änderungen aus anderen Aufträgen nicht stillschweigend mitnehmen oder zurücksetzen.

### Lokale Voraussetzungen

Native Clients: SwiftUI/iOS sowie Kotlin/Compose/Android, ergänzt um ausgewählte KMP-Verträge. Backend: Firebase Functions mit Node 22. Die versionierten Builddateien, Lockfiles und Plattformguides sind maßgeblich. Keine Versionsnummer aus diesem Handbuch als Upgradeauftrag interpretieren.

Der vorhandene SSD-Gradlestarter verwendet einen passenden JDK-21-Pfad und SSD-Caches. Der JVM-Zielbytecode ist davon getrennt und im Projekt auf 17 gesetzt. SDK-Pfade und Signing bleiben umgebungsspezifisch. Fehlt eine Voraussetzung, zuerst feststellen statt automatisch SDKs, Pakete oder kostenpflichtige Dienste nachzuinstallieren.

### Sicherer Lesestart

```sh
git status --short
git branch --show-current
git log -1 --format='%h %s'
git diff --check
```

Diese Befehle sichern keinen Änderungsstand. Ein lokales Archiv, ein Commit und ein erfolgreicher Push sind getrennte Nachweise. Buildarchive, Keystores, Serviceaccountschlüssel, rohe private Billingantworten und personenbezogene Exporte gehören nicht in einen Dokumentationscommit.

## 2. Architektur und Zuständigkeiten

### Abhängigkeitsrichtung

Präsentation bindet Featurezustand; Featurezustand orchestriert Anwendungsfälle; Repositories und Adapter besitzen Firebase-, Provider- und Plattformzugriff. SDK-freie Regeln erzeugen keine Netz- oder Datenbankclients. Composition Roots verdrahten, statt neue Geschäftslogik aufzunehmen.

- iOS: Views unter Skydown App/Views; Zustand in ViewModels bzw. bestehenden Featurestores; IO in Services.
- Android: ui/screen und ui/component; Zustand in ui/viewmodel; Adapter in data bzw. data/repository.
- Shared: plattformunabhängige Modelle/Verträge, keine gemeinsame SwiftUI-/Compose-Schicht.
- Backend: fokussierte Module unter functions/src; functions/index.js bleibt Verdrahtung und noch vorhandene Legacywurzel.

### Komponenten und Tokens

Vor einer neuen UI-Fläche bestehende Skydown-Komponenten, Typografie, Farbrollen, Abstände und Zustandsflächen suchen. Filmische Markenflächen und ruhige Leseflächen sind unterschiedliche Rollen. Keine Finanz-, Rollen- oder Kaufberechtigung aus einer Farbe oder Animation ableiten. Barrierefreiheit, reduzierte Bewegung, Tastatur und lesbare Fehlerrückmeldung gehören zum Vertrag.

Die angestrebte Android-/iOS-Parität beschreibt gleiche Aktionen, Informationen und Rückwege. Ein gemeinsamer Token oder erfolgreicher Build beweist keine pixelgleiche Darstellung, native Gestenqualität oder Geräteperformance. Rive-/Lottie-Piloten sind keine pauschale Freigabe für Animation auf jeder Fläche.

### Zeilenlimits sinnvoll anwenden

Die Limits stehen in den jeweiligen Quellguards. Shopgrenzen prüfen gezielt 450 native bzw. 250 Backendzeilen; weitere Module haben eigene kleinere Budgets. Große Settings-/Homewurzeln bleiben Migrationsschulden. Nicht Dateien nur zum Umgehen eines Zählers aufteilen. Eine Extraktion benötigt klare Zuständigkeit, passende Aufrufer, Zustandslebensdauer und Nachweise.

### Kontowechsel als Pflichtfall

Private asynchrone Arbeit an Konto und Sitzungsgeneration binden. Vor IO, vor Commit und vor Veröffentlichung prüfen, soweit der jeweilige Vertrag dies verlangt. A→B→A darf alte Antworten aus dem ersten A nicht übernehmen. Coroutine-/Taskabbruch allein reicht nicht als Identitätsprüfung. Wiederverwendete ViewModels müssen private Daten, Entwürfe und Listener gezielt behandeln.

## 3. Fachverträge mit hohem Risiko

### Commerce

Eigener Firebasekatalog plus manuelle PODpartner-Bestellung ist das gewählte Modell. Keine Shopify-Rückkehr und keine automatische Produktion ohne Produktentscheidung. Produkt-/Variantenwahl im Client ist keine Preisautorität. Der Server normalisiert und prüft; eigene und private Daten bleiben getrennt.

Filmproduktion ist davon getrennt: Die Paketanfrage ist kein Warenkorb und kein Checkout.
Der [SKYDOWN-Angebotsbetrieb](../../skydown-angebotsbetrieb.md) dokumentiert den Datenvertrag,
die Abweichung zwischen Web-Mailentwurf und nativer Anfrage sowie den Abgleich aller Katalogkopien.

Der V2-Checkout bindet Konto, stabile UUID, Auswahlfingerprint, Providerparameter und ursprünglichen Auftrag. Atomare Persistenz umfasst Auftrag, privaten Finanzsnapshot, Bestandsreservierung und Anfragezuordnung. Provider-IO liegt außerhalb der Transaktion; Wiederholung verwendet denselben Providerkey und gespeicherte Parameter. Eine leere Recoveryantwort erlaubt keinen zweiten Auftrag. Terminaler Abschluss prüft denselben Request und die Abwesenheit von Auftrag/Finanzdaten atomar.

Direktbestellungen haben einen eigenen dauerhaften Vorgangsvertrag. Dessen Keychain-/Androidspeicher, Quittungsbindung und kontrollierte Freigabe nicht mit einem beliebigen neuen Request ersetzen. Customer-sichtbare Daten enthalten keine Einkaufskosten oder internen Lieferantenreferenzen.

### Abo und KI-Finanzierung

Reservierung eines Storekaufs, verifizierte Berechtigung, Kundenkontingent, geschätzte Kostenreservierung und echte Nettofinanzierung sind fünf verschiedene Dinge. Der gemeinsame Admissionvertrag reduziert parallele Appkäufe über Providergrenzen, macht unabhängige externe Anbieter aber nicht global atomar.

Vorbereitete Paid-AI-Finanzierung bleibt standardmäßig aus. Kostenlose/Team-Nutzung darf nicht stillschweigend aus Kundenmitteln oder umgekehrt subventioniert werden. Keine Gutschrift allein aus Bruttoumsatz oder Aboaktivität. Jahresberechtigung bedeutet nicht sofort verfügbares Jahresbudget. Fehlende Policy-/Finanzdaten sind kein erlaubter Nullwert.

### Chat und Benachrichtigungen

Persönlicher Chat und KI-Verlauf sind getrennte Verträge. Eigentümer-/Mitgliedschaftsprüfung, Kontaktannahme, Blockierung und Löschbarrieren bleiben serverseitig. Der Cloudchat ist nicht Ende-zu-Ende-verschlüsselt. Kein unbeschränkter Ownerzugriff auf alle privaten Gespräche ergänzen.

Push: stabile Ereignisse, begrenzte Jobs und Gerätebindung dienen Deduplikation und Datenschutz. Providerannahme ist kein Zustellbeweis. Kontowechsel-/Logoutgeneration und Neutralität auf dem Lockscreen beachten. Keine Exactly-once-Garantie über Firestore und Pushprovider behaupten. Bestell- und Zahlungsereignisse kommen aus bestätigtem Serverzustand.

### Medien

Stabile Artist-/Werk-/Quellenidentität von sichtbaren Namen trennen. Umbenennungen dürfen Links nicht durch bloßes Textmatching verlieren. Rückwege erhalten Auswahl; Wiedergabeposition bleibt an Quelle/Konto/Lease gebunden. Keine automatische Wiedergabe bei bloßer Rückkehr. Nach WebView-Renderertermination die konkrete Instanz entfernen/zerstören und niemals wiederverwenden; Fehler sichtbar halten.

## 4. Lokal prüfen und Beweise lesen

### Statisch ist nicht funktional

```sh
node scripts/check_device_free_quality.mjs
node functions/scripts/check-syntax.mjs
git diff --check
```

Quellguards prüfen gezielte Text-/Schichtverträge. Backendsyntax initialisiert keine Functions und ist kein ESLint. Tests kompilieren heißt nicht Tests ausführen. Nur tatsächlich gelaufene Prüfungen mit Zeitpunkt, Ausgang und Grenzen dokumentieren.

### Gezielte Backendprüfungen

Aus functions/ mit bereits vorhandenen Abhängigkeiten:

```sh
npm run test:commerce-entrypoints:local
JAVA_HOME='/Applications/Android Studio.app/Contents/jbr/Contents/Home' \
  npm run test:commerce-entrypoints:emulator
```

Der Emulatorbefehl verwendet ausschließlich demo-skydown-catalog, localhost:8187 und serielle Dateien. Provider werden simuliert. Keine echten Nachrichten, Zahlungen, Modellanfragen oder Livekonten in Testfixtures verwenden. Andere Prüfungen nur im passenden Auftrag; keine pauschale Vollsuite gegen beliebige Zugangsdaten.

### Aktuelle und historische Nachweise

Für den am 26.12.2026 gesicherten Stand sind statische Checks der KI-Kostenreservierung,
Komponentenstruktur und aller zehn Sprachressourcen belegt. Details in der [CI-Doku](../../ci.md)
und im [Sprachaudit](../../localization-audit.md). Build und Laufzeitprüfung des nächsten Kandidaten
sind davon getrennt. Das Sprachaudit prüft Ressourcen, nicht sichtbare Texte und Screenreader am Gerät.

Am 06.11.2026: kombinierter Androidlauf mit Detekt, Lint, Testquellen und Sharedkompilierung erfolgreich; 475 JVM-Tests in 92 Suiten ohne Fehler/Skips. 87 gezielte Nodefälle und 20 Firestore-Emulatorfälle für Commerce-Einstiege/gekoppelte Verträge erfolgreich. 99 Quellguards sowie Syntax von 126 Backendmodulen erfolgreich.

Das ersetzt keinen neuen iOS-Archivlauf, keine echte App-Check-Attestierung, keinen Provider-Sandboxkauf oder Webhook-/Geräteabnahme. Der SDK-XML-v3/v4-Toolinghinweis bleibt offen; die beiden unnötigen Kotlin-Safe-Calls sind bereinigt. Primärnachweis: docs/release/commerce-endpoint-preparation-2026-11-06.md.

## 5. Der kontrollierte Releaseweg

### Offene Abnahme und historischer Kontext

Die Liveinventur im November-Bericht führte `aiSubscriptionPurchaseGate`, `startMerchCheckoutV2`
und `recoverMerchCheckoutRequest` noch nicht auf. Das ist keine neue Inventur. Vor einer Freigabe den
tatsächlichen Serverstand, kompatible Client-/Serververträge und die Apple-/Google-Zahlungswege
mit der [Release-Checkliste](../../release-checklist.md) abgleichen.

Produktkennungen, Paid-AI-, Nettoimport- oder RTDN-Freigaben anhand der jeweiligen Zielumgebung prüfen.
Keine Angebote anhand von Testkennungen freigeben. Storeverfügbarkeit nicht aus Dateiversionen ableiten.

Für Preisänderungen gilt der [Angebotsbetrieb](../../skydown-angebotsbetrieb.md): fachlicher
Katalog und Sprachvertrag bleiben getrennt. Server, native Kopien, Website und generierte
[Leistungsübersicht](../../skydown-leistungen-und-preise.md) gemeinsam abgleichen. Bereits gespeicherte Anfragen nicht umpreisen.

### Freigabereihenfolge

1. Geprüften Quellenumfang und eindeutigen Commitcheckpoint festlegen.
2. Zielprojekt, Server-/Rulesverträge, Secrets und gekoppelte Handler read-only abgleichen.
3. Rolloutumfang und eventuelles Umstellungsfenster ausdrücklich freigeben lassen.
4. Nur genehmigte kompatible Serverteile bereitstellen und deren tatsächliche Version prüfen.
5. Separat freigegebene Sandbox-/Geräte-/Providerabnahme mit Belegen abschließen.
6. Neue Version/Buildnummer bewusst festlegen und signierte Kandidaten bauen.
7. Stores getrennt hochladen, Reviewstatus prüfen und Veröffentlichung separat entscheiden.

Keinen dieser Schritte durch das Erstellen eines PDFs oder einen grünen lokalen Lauf abhaken. Build-10060-Originale bleiben unverändert; sie sind nicht die neu signierten WIP-Artefakte.

### GitHub und Kosten

Push und Actions sind getrennt zu betrachten. Bei ausdrücklich freigegebenem einmaligem [skip ci] keine grüne Remote-CI behaupten. Vor späteren Runs aktuelle Abrechnung und Trigger prüfen. Keine Budgets, kostenpflichtigen Runner oder Dienste automatisch aktivieren. Ungetrackte neue Module, Ressourcen und Tests bewusst in den Commitumfang aufnehmen.

## 6. Betrieb, Störung und Dokumentationspflege

### Fehler mit unklarem Schreibausgang

Erst Status und ursprüngliche Referenz prüfen. Keine zweite Zahlung, Bestellung, Gutschrift oder externe Workflowaktion aus einem Timeout ableiten. Konflikte nicht durch Reload-and-overwrite umgehen. Unbekannter Zustand führt zu begrenzter Wiederaufnahme oder Supportprüfung. Aufbewahrungs- und Finanznachweise nicht löschen, um ein technisches Problem unsichtbar zu machen.

### Incidentprotokoll

Erfasse UTC-Zeit, Plattform-/Serverrevision, betroffenen Ablauf, Korrelationsreferenz, erwarteten und tatsächlichen Zustand sowie Auswirkung. Keine Rohprompts, Tokens, Zahlungsgeheimnisse oder unnötigen personenbezogenen Daten in öffentliche Issues. Sofortmaßnahmen brauchen passenden Umfang; Billingabschaltung oder pauschales Löschen ist kein harmloser Rollback.

### Bücher reproduzierbar halten

Die gepflegten Quellen liegen in docs/handbooks/de und docs/handbooks/en. Der Generator scripts/build_handbooks.py rendert daraus die PDF-Ausgabe. Keine zweite Textkopie in Python pflegen. Die Apphilfe bleibt separat in functions/src/help/app-faq.json; bei Funktionsänderungen Hilfe, Tour und Bücher gezielt abgleichen statt die Laufzeit-FAQ ungefragt zu verändern.

Nach jeder Änderung Inhalte, Links, Sprachäquivalenz und PDFs prüfen. Öffentliche Handbücher enthalten keine Betreiberbudgets, internen Zugangswege oder privaten Bestände. Alte datierte Berichte bleiben historische Nachweise; der aktuelle Index und die Releaseakte müssen Abweichungen benennen.
