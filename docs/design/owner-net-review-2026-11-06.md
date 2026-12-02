# Owner-Prüfung und Freigabe von Nettoerlösen

Stand 06.11.2026. Lokal vorbereiteter **Apple-Poolfreigabeflow** auf iOS und Android.
Keine Installation, Veröffentlichung, Commits/Pushs, Cloudwrites oder Budgeterhöhung.
Build 10060 wird nicht verändert. Dies ist keine Aktivierung und kein Nachweis echter Erlöse.

## Für den Owner

Der Einstieg liegt auf beiden Plattformen in der Shopverwaltung bei den Finanz-/Prüfbereichen:
**Apple-Nettoerlöse**. Auf iOS folgt eine native Navigation, auf Android ein vollflächiger Dialog.
Die gleichen Inhalte und Entscheidungszustände werden mit vorhandenen Skydown-Komponenten dargestellt.
Dies behauptet keine pixelgleiche Geräteabnahme.

1. Bis zu zehn aktuelle **importierte** Berichte ausdrücklich laden. Die Liste ist kein Überblick
   über alle historischen Erlöse und führt keinen neuen Appleimport aus.
2. Einen Berichtsmonat auswählen. Der Server liest die privaten Berichts-, Gate-, Policy-,
   Quellen-/Produktkohorten- und erforderlichen Fiskalclaimdaten zusammenhängend.
3. Gemeldetes EUR-Netto, Berichtsreserve, Poollimit, bereits belegte und noch unbelegte Mittel
   getrennt ansehen. Produktwerte und Quellreferenz sind aufklappbar. Es gibt keine editierbaren
   Beträge, Nutzer-E-Mail-/UID-Zuordnung, Bankeingangsbestätigung oder Gewinnbehauptung.
4. Zwei Erklärungen bewusst bestätigen: gemeinsame Finanzierung verifizierter Käufe statt
   geratener Einzelerlöszuordnung; gemeldetes Netto ist kein bestätigter Bankeingang.
5. „Finanzierungspool freigeben“ und die native Rückfrage bestätigen. Der Auftrag trägt exakt
   Berichts-/Policyhashes und eine Vorgangs-ID; der Server prüft Owner, Lebenszyklus und aktuelle
   wirtschaftliche Regeln erneut im bestehenden atomaren Freigabevertrag.
6. Erst eine passende Serverantwort bestätigt die Poolfreigabe. **Dabei erhält kein Kunde
   Guthaben.** Vergabe an aktive verifizierte Laufzeiten bleibt ein gesonderter interner Vorgang.

Die produktiven Standardadapter sind weiterhin ausgeschaltet und ohne Transportbindung:
der neue Einstieg zeigt daher ehrlich **„Noch nicht angebunden“**, nicht Demoerlöse oder 0 €.
Die übrigen Zustände sind mit injizierten lokalen Speicherdaten/Transporten geprüft.

## Gleiche Zustände und Rückwege

| Zustand | Verhalten auf beiden Plattformen |
| --- | --- |
| Nicht angebunden | Keine SDKinitialisierung, kein Lese-/Schreibauftrag, Freigabe nicht erreichbar |
| Laden | Vorherige Freigabe/Bestätigungen verwerfen, parallele Aktionen sperren |
| Leere Abfrage | Nur nach erfolgreicher Listenantwort; keine Aussage „kein Umsatz“ |
| Ladefehler | Eigener Fehlerhinweis, keine Umdeutung zu leer/0; erneutes Laden möglich |
| Gesperrter Nachweis | Keine verteilbaren Werte erfinden; lesbarer Prüfgrund, Freigabe gesperrt |
| Prüffertig | Genau geladene Werte; beide Erklärungen und gesonderte Rückfrage nötig |
| Prüfstand abgelaufen | Nach fünf Minuten oder Quellenfrist neu prüfen; nichts übermittelt |
| Senden | Doppeltippen blockiert; gleicher eingefrorener Auftrag, keine automatische Wiederholung |
| Ausgang unklar | „Könnte gespeichert sein“; erneut prüfen statt blind erneut schreiben |
| Bestätigt / bereits freigegeben | Kein zweiter Freigabeknopf, keine Rücksetzung von Salden |
| Konto-/Rechtewechsel, Schließen | Private RAMdaten und Bestätigungen verwerfen; späte Ergebnisse ignorieren |

Die fünfminütige Frische ist eine zusätzliche Bedienungs-/Annahmegrenze, kein signierter
Prüfbeleg oder Ersatz für die serverseitige aktuelle Hash-/Rollenprüfung. Zeitabweichungen des
Geräts und echte Netzwerk-/SDK-Abbrüche benötigen weiterhin Geräte-/Cloudabnahme.

## Entwicklungsvertrag

- SDK-freie native `OwnerNetReview`-DTOs/Validierung und `OwnerNetReviewStore`-Zustände;
  Feature-Views komponieren vorhandene Workspace-/State-/Action-/Disclosurekomponenten.
- Stores halten nur RAMzustände und eine Konto-/Sitzungskennung. A→B→A braucht eine neue
  Generation; UIDgleichheit allein genügt nicht. Die iOS-Ansicht bindet die bestehende
  `OwnerSessionContext`-Invalidierung, Android die bestehende `AppSessionStore`-Generation.
- `OwnerNetReviewGateway` besitzt nur einen **injizierten** Transport und startet standardmäßig
  keine Firebaseinstanz. Der Auftrag enthält keine vom Client gewählte Actor-UID oder Nettohöhe.
- Gemeinsame Fixture `scripts/tests/fixtures/owner-net-review.json` stammt aus der echten
  lokalen Serverprojektion und wird von Node, Swift und JVM gelesen. Ganze EUR-Mikroeinheiten
  mit JS-Safe-Integer-Grenzen; Darstellung über Decimal/BigDecimal, maximal sechs Nachkommastellen.
- Neuer privater Backendhandler trennt Anfragekontext, transaktionalen Reader und reine Projektion.
  `list` liest maximal zehn Berichtszusammenfassungen mit Feldprojektion; `inspect` schreibt nichts.
  Actor kommt aus dem authentifizierten Anfragekontext, App-Check-Kontext ist erforderlich;
  Listen-/Detailzugriff prüft die aktuelle Ownerrolle und Lebenszyklusbarriere.
- `approve` delegiert an `createAppleAllocationApproval`, erhöht weder Betreiberbudget noch
  Kundenguthaben. Parallelität, unveränderliche Quellenclaims und Korrektursperren bleiben dort.
- Kein neuer Functionexport in `functions/index.js`, kein Timer, neuer Index, Regelrollout,
  Secret, kostenpflichtiger Dienst oder Anbieter-/Modellaufruf in diesem Schritt.
- DE/EN auf beiden Plattformen ergänzt. Andere Appsprachen fallen auf die englischen Texte
  zurück; keine vollständige neue Zehnsprachenübersetzung behauptet.

Google-Erlöse werden dadurch nicht zu Apple-Allokationen: ihr bestehender verifizierter
Einzelbeleg-Import bleibt separat. Diese Oberfläche führt weder Googleimporte noch Kundentop-ups aus.

## Kosten und Sicherheit

Der ausgeschaltete Standardpfad verursacht durch diese Funktion keine Cloudaufrufe.
Späteres aktives Neuladen kostet begrenzte Firestorelesevorgänge: Liste bis zu zehn Berichte
plus Owner-/Lebenszyklusprüfung; Detail bis zu 16 Produktkohorten und bei noch nicht freigegebenen
Quellen bis zu 200 Fiskalclaims. Erfolgreiche Freigaben brauchen die bereits dokumentierten
Transaktionswrites. Es gibt keine Hintergrundlistener oder automatisches Polling.

Diese Grenzen sind **kein globaler Rechnungsdeckel**. Betreiber-Textpool unverändert 2 €/Monat
insgesamt, nicht je Kunde. Echte Ausgaben, Reconciliation, Aufbewahrung, Korrekturen/Refunds und
Bank-/Steuerbehandlung sind weiterhin separat abzunehmen.

Direkte Clients einschließlich Owner erhalten weiterhin keinen Zugriff auf private Quellen-
und Finanzierungsjournale. Eine spätere Callablebindung muss echte Auth/App-Check-Verifikation,
Fehlerübersetzung, passende Region, begrenzte Laufzeit und unabhängige Rolloutfreigabe übernehmen.
Der vorbereitete Handler allein ist kein veröffentlichter oder echter getesteter Endpunkt.

## Ausgeführte lokale Prüfung

Evidenz auf SSD: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/owner-net-review/`.

- 244 lokale Nodefälle erfolgreich, davon zehn neue Owner-Prüffälle.
- 61 Firestore-Emulatorfälle erfolgreich, davon vier neue Reader-/Freigabefälle.
- 26 Swift-Assertions und sechs gezielte JVM-Tests mit simuliertem Transport erfolgreich.
- iOS-Debugbuild für generisches Ziel ohne Signierung/Installation und Android-Debugkompilierung
  einschließlich der gezielten JVM-Tests erfolgreich. Keine Archive/AAB/IPA erzeugt.
- 98 Quellguards, Backendsyntax von 126 Produktionsmodulen und Whitespaceprüfung erfolgreich.
- IPA-/AAB-SHA256 von Build 10060 unverändert. Kein Commit/Push und keine neuen Actionsläufe.

Nicht nachgewiesen sind echte Finance-/Firebaseberechtigungen, Umsatz, Bankeingang, Liveclaims,
SDK-/Mehrgeräteverhalten, visuelle Gleichheit oder Freigabe eines echten Quellenpools.
Der bekannte Android-SDK-XML-v3/v4-Toolinghinweis bleibt offen.

## Gesondert erforderlich vor Livebetrieb

1. Reale Daten und konkrete genehmigte Policies/Reserven anhand des
   [Allokationsvertrags](apple-net-allocation-contract-2026-11-06.md) abnehmen.
2. Gesicherten Callable- und Native-Transport ausdrücklich verdrahten; beide Standardadapter
   erst nach einer neuen Freigabe öffnen. Kein Clientzugriff auf private Dokumente als Abkürzung.
3. Echte Berichtskorrektur-/Refund-, Timeout-/Ergebnisprüf- und Aufbewahrungsabläufe abnehmen;
   keine Finanzclaims oder Vorgänge als „Cachebereinigung“ löschen.
4. Neue Appversion, Installation, Push/Serverrollout und Storeabgabe separat beauftragen.
   [Aktivierungscheckliste](../release/store-net-import-activation-runbook.md).
