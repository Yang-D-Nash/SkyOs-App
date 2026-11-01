# 22kydwn - dokumentierter Gesamtstand

Stand: 01.11.2026. Arbeitskopie auf der SSD: `/Volumes/SkyOS-Workspace/SkyOs-App`.
Dieser Bericht beschreibt den Quellcode und vorhandene Nachweise, nicht einen Livebericht.

Aktuellster Apple-Meilenstein (01.11.2026): Nach Owner-Fortsetzungsauftrag wurde iOS
1.0.7 (10059) eingereicht. App Store Connect bestätigt `Waiting for Review`, ein
eingereichtes Element und weiterhin manuelle Veröffentlichung. Noch keine öffentliche
Freigabe. Die nachfolgenden Vorbereitungs-/Uploadabsätze sind historische Zwischenstände.

## Nachfolgender Settings-/Admin-Snapshot

Die Settingsdarstellung wurde auf beiden Plattformen weiter zerlegt: Rollenübersicht,
Eingaben/Tastatur, Präsentationsziele, Funktionszuweisung und Kontingentauswahl; Android
zusätzlich Zahlungskarten, Controls, Adminnavigation und Künstlereditoren. Vorhandene Tokens
und native Komponenten bleiben maßgeblich. Die Größen-/Schichtguards wurden nachgezogen.

Künstler-Erstellen wartet nun auf den bestätigten Speichererfolg, schützt unveränderte
Fehlerentwürfe und überschreibt keine inzwischen andere Eingabe. Busy-Sperre und kontogebundene
Antwortprüfung ergänzen diesen Ablauf. Acht gezielte Swift-Assertions und eine Android-JUnit-
Methode mit acht Assertions bestanden lokal; diese Policytests sind keine vollständige native
Offline-/Navigations-/A→B→A-Abnahme. Aktuelle Belege: `artist-create-{ios,android,static}.log`.

Zum anschließenden Sicherungs-/Updateauftrag wurde der einmalige `[skip ci]`-Push erneut
ausdrücklich freigegeben. App Store Connect wurde angemeldet gelesen: iOS 1.0.6 steht auf
`Ready for Distribution`, letzter TestFlightbuild 10058; 1.0.7/10059 war bei dieser Prüfung nicht
vorhanden. Eine neue Entwicklervereinbarung wurde zunächst angezeigt und vom Owner anschließend
als akzeptiert bestätigt. Archiv-/Uploadresultate werden separat im Store-Runbook ergänzt;
Git-Sicherung ist keine Storeveröffentlichung.

Ergebnis des Update-Vorbereitungsschritts: Appquellstand `9569e7cf` auf GitHub gesichert;
signiertes Releasepaket 1.0.7 (10059) mit Push-/Apple-Anmelde-/Keychain-Berechtigungen geprüft.
App Store Connect enthält den gespeicherten 1.0.7-Entwurf mit deutschen Updatehinweisen und
manueller Veröffentlichung. Der Upload selbst ist **nicht erfolgreich**: Xcode benötigt eine
erneuerte Anmeldung mit App-Store-Connect-Zugriff für Team F3BNLG6L7P. Keine Review oder
Veröffentlichung ausgelöst. Vollständige Pfade, Hash und Wiederaufnahmebefehl im
[Store-Runbook](release/store-upload-runbook.md).

Fortsetzung nach erneuerter Xcode-Anmeldung: Upload von 1.0.7 (10059) erfolgreich;
TestFlight zeigt den Build als `Processing` (01.11.2026, 22:40 Europe/Berlin). Der frühere
Anmeldeblocker ist damit gelöst. Buildzuordnung bleibt bis zum Abschluss der Verarbeitung
offen; keine Review oder Veröffentlichung ausgelöst. Fünf Hersteller-dSYM-Warnungen
sind im Store-Runbook festgehalten.

Abschluss: TestFlight zeigt 10059 als `Ready to Submit`. Der Build ist dem Updateentwurf
1.0.7 zugeordnet und gespeichert; nach erneutem Laden sind Build/Version, deutsche Hinweise
und manuelle Veröffentlichung bestätigt. Status bleibt `Prepare for Submission`, ohne
Review-Einreichung oder öffentlichen Rollout. Anmeldeblocker und Verarbeitungswartezeit sind
gelöst; die vorstehenden Absätze dokumentieren deren damaligen Zwischenstand.

## 1. Was dieser Stand bedeutet

| Ebene | Belastbare Aussage |
| --- | --- |
| Quellcode | SwiftUI und Compose; eingetragene Identität jeweils 1.0.7 (10059). Änderungen an dieser Identität sind kein Storeupload |
| Git | Vollständiger lokaler Snapshot auf `main` einschließlich neuer Module erstellt. Der Owner hat den anschließenden einmaligen Push mit `[skip ci]` freigegeben; Workflows und Abrechnungseinstellungen unverändert. Exakte Commit-ID und erfolgten Remoteabgleich über Git bzw. Übergabebericht prüfen; Remote-CI bleibt ungeprüft |
| Lokale Prüfung | iOS Debug kompiliert; Android Debug/AndroidTest/Shared kompiliert, Detekt erfolgreich, frischer Android-Lintbericht ohne Befunde. 57 statische Guards und 80 Backendmodule syntaktisch geprüft |
| Laufzeit / Sicherheit | Diese Hygiene führt keine neuen funktionalen Tests aus. Ältere gezielte Tests gelten nur für ihren damaligen Umfang; keine pauschale Sicherheits- oder Fehlerfreiheitsgarantie |
| Gerät | Eine frühere Ansicht wurde auf Nash installiert. Spätere UX-/Hygieneänderungen sind dadurch nicht automatisch geprüft oder installiert, auch bei unveränderter Versionsnummer |
| Server / Store | Keine Bereitstellung und keine erneute Storeprüfung in diesem Dokumentationsauftrag. Historische Serverfreigaben stehen im datierten Rolloutprotokoll |

## 2. Perspektive Nutzer

- **Einstieg:** ein kompakter filmischer Zugang statt einer endlosen gleichgewichtigen Liste. Musik, Film, Pieces, Studio und Chat bleiben erreichbar. Persönliche Werkzeuge lassen sich bewusst öffnen.
- **Musik und Video:** Artist-Kontext und Auswahl sollen beim Wechsel erhalten bleiben; Video wird kategorisiert angeboten. Kein automatischer Medienstart allein durch die Tour oder die Homeansicht.
- **Studio:** sichtbar oberhalb des Künstlerkatalogs, mit Kontakt vor der Angebotsliste. Recording und Mixing/Mastering werden nicht verwechselt. Es wird keine automatische Buchung vorgetäuscht.
- **KI:** Gespräch zuerst; Agent und beschriftete Workflow-Aktion bleiben erreichbar. Optionen und Nutzungsdetails stören den Verlauf weniger, echte Sperr-/Fehlergründe bleiben sichtbar. Inline wird ein Gespräch fortgesetzt; der erweiterte Composer beginnt einen neuen Chat und erklärt dies.
- **Chat:** Direktnachrichten, angemeldetes Konto, echte Lade-/Verbindungszustände. Kein Gruppenchat und keine behauptete Ende-zu-Ende-Verschlüsselung. Push ist Zusatzinformation, keine Zustellgarantie.
- **Merch:** Farbe, Größe, Menge und Variantenverfügbarkeit müssen aus dem Katalog kommen. Die Bildansicht vergrößert vorhandene Originalfotos 1- bis 4-fach. Sie erzeugt keine weiteren Produktansichten oder 3D-Modelle.
- **Einstellungen und Hilfe:** persönliche Einstiege für Profil, Plan, Benachrichtigungen, Darstellung und Hilfe; Verwaltung getrennt. Die optionale Tour erklärt Funktionen, löst aber keine Käufe, Modellanfragen oder Automatisierungen aus.

Bedienungsdetails: [App-Anleitung](USER_GUIDE.md), [Nutzerbuch](../output/pdf/22kydwn-nutzerhandbuch.pdf).

## 3. Perspektive Product Owner

1. Katalog und Varianten bewusst pflegen, gespeicherte Serverantwort abwarten. Shopify ist nicht mehr die aktive Handelsplattform; historische Migrationsfelder können weiterhin der Kompatibilität dienen.
2. Vor Shopöffnung tatsächliche Kalkulation, Versand, Gebühren, Reserve, rechtliche Angaben und End-to-End-Abwicklung kontrollieren. Deckungsbeitrag ist nicht automatisch Nettogewinn.
3. Eine Bestellung nur nach bestätigter Serverzahlung manuell bei PODpartner auslösen. Status, Lieferantenreferenz und echte Versandnummer bewusst speichern; nicht aus einer unsicheren Antwort eine zweite Bestellung ableiten.
4. Kunden sehen ihren Bestell-/Versandstand, nicht private Lieferantenkosten. Benachrichtigung, Bestellbestätigung und Rechnung sind unterschiedliche Vorgänge.
5. Im Briefing fehlen ohne belastbare Billingquelle echte Projektkosten. Unbekannt ist nicht null. Ein neues Briefing macht alte Quelldaten nicht frisch. Activepieces ersetzt keinen Billingexport.
6. Ein Export mit begrenztem Import ist vorbereitet, nicht in diesem Auftrag aktiviert. Die 2-EUR-Textreservierung ist kein Gesamtdeckel für Firebase, andere KI-Routen oder Drittanbieter. Das gewünschte 5-EUR-Betriebsziel ist keine technische Rechnungssperre.

Betrieb: [Owner-Anleitung](owner-admin.md), [manuelle Abwicklung](manual-merch-fulfillment.md),
[Kostenbuch](../output/pdf/22kydwn-kosten-handbuch.pdf). Historischer Serverstand:
[Rollout vom 30.10.](handbooks-and-rollout-2026-10-30.md).

## 4. Perspektive Entwicklung

- Native Views binden Zustand; Stores/ViewModels orchestrieren; Adapter besitzen Plattform-/Firebasezugriff. Finanz- und Rollenentscheidungen werden nicht durch sichtbare Buttons autorisiert.
- Asynchrone Ergebnisse bleiben an Konto und Kontext gebunden. Konto A -> B -> A, verspätete Antworten und Rechteverlust sind eigenständige Prüfungen, nicht durch Kompilierung abgedeckt.
- Design-/Motionkomponenten wiederverwenden; keine zusätzliche Animationsplattform allein für einen Effekt. Bewegung hat endliche Übergänge, Rückmeldung und Reduced-Motion-Alternativen statt ständig laufender Dekoration.
- 31 unbenutzte private Androidfunktionen und 97 Imports wurden bereinigt; unreferenzierte iOS-Altflächen ebenfalls. Aktive UI wurde nach einem gefundenen Zwischenfehler wiederhergestellt und abschließend kompiliert.
- `functions/scripts/check-syntax.mjs` ist der gemeinsame deployfähige Syntaxentry. Der npm-Name `lint` bedeutet dort weiterhin Syntaxprüfung, nicht ESLint oder Securityaudit.
- `./scripts/ci_local_gate.sh --static-only` startet keine Tests, Installation oder Cloudzugriffe. Andere Modi haben einen größeren Umfang. `SKYOS_GRADLE` kann den lokalen SSD-Wrapper wählen; GitHub benötigt keinen Arbeitsplatzpfad.

Nachweis und lokale Logpfade: [Hygienebericht](preupdate-hygiene-2026-11-01.md).
Architektur: [Systemkarte](architecture.md), [Modulgrenzen](module-boundaries.md), [CI](ci.md).

## 5. Offene Freigaben und Risiken

- Aktuelle funktionale Prüfung insbesondere für Realtime/Reconnect, Kontowechsel, Checkout-Rückkehr, Push, Tastatur, Zoom und Barrierefreiheit. Der Owner übernimmt die Geräteabnahme; daraus folgt keine technische Abnahme späterer Änderungen.
- Vor einem Serverdeploy passende Sicherheitsprüfung der vorhandenen Rollen-, Upload- und Privilegprojektionen. Nicht das gesamte gemischte Ruleset blind deployen.
- Übersetzungen außerhalb EN/DE sind noch nicht auf gleichem Umfang. Große Settings-/Homewurzeln bleiben ein Modularisierungsziel; kein riskanter Komplettumbau als angebliche neutrale Hygiene.
- Android-SDK-XML-Metadatenhinweis bleibt ein Werkzeugthema. SwiftLint und ShellCheck sind lokal nicht verfügbar und wurden nicht als ausgeführt gewertet.
- GitHub Actions kann im privaten Repository Kosten verursachen. Keine Budgetanhebung, kostenpflichtige Aktivierung oder ungefragte Umgehung von Prüfungen. Ein ausdrücklich freigegebener einmaliger CI-Skip ist **kein grüner CI-Lauf**.
- Store-Versionen, neue Buildnummer, Signing, Screenshots, rechtliche Vollständigkeit und Upload erst im separaten Updateschritt bestätigen.

## 6. Pflege dieser Dokumentation

Aktuelle Einstiegspunkte sind README, Dokumentationsindex und dieser Bericht. Datierten Berichten
bleibt ihr damaliger Befund erhalten; sie werden nicht nachträglich zu Live-Nachweisen umgeschrieben.
Vier PDFs werden lokal mit `scripts/build_handbooks.py` erzeugt und visuell kontrolliert.
Belege, Grenzen und Herkunft müssen bei jeder späteren Aktualisierung erhalten bleiben.

Prüfung dieses Dokumentationspasses: alle 20 PDF-Seiten gerendert und visuell kontrolliert;
Text-/Datumsprüfung erfolgreich. 123 lokale Links in README, Dokumentationsindex, diesem Bericht,
Nutzer-/Owneranleitungen, CI und Architektur haben vorhandene Ziele. Der statische Gesamtlauf
wurde erneut erfolgreich ausgeführt (`documentation-static.log` im genannten SSD-Logordner).
Das Logo-Wartungsskript erzeugt die durch Aliase ersetzten Android-PNGs nicht mehr; es wurde
nur syntaktisch geprüft, nicht ausgeführt. Kein zusätzliches App-Asset verändert.
