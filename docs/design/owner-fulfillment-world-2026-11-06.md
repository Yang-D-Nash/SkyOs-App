# Owner-Bestellpflege und Versand — lokaler Stand 06.11.2026

## Ziel und tatsächlicher Umfang

Die bestehende manuelle PODpartner-Abwicklung wird als ruhiger Arbeitsbereich der
Skydown-Shopwelt angeglichen. Keine neue Einkaufs-/Zahlungsintegration, kein Providerauftrag,
keine Installation, kein Commit/Push und keine Liveänderung. Build 10060 bleibt unverändert.

### Für Owner

1. In der gemeinsamen Bestellansicht liegt „Versand pflegen“ jetzt innerhalb der passenden
   Karte, vor den Details. Der Android-Button war zuvor außerhalb der Karte. Bestehende Gates
   bleiben: Verwaltungsrecht, manueller Provider, bestätigte Zahlung, nichtleere Bestell-ID.
2. Die Abwicklung zeigt auf beiden Plattformen dieselbe Lesereihenfolge:
   Bestellkontext → Abwicklungsübersicht → Bearbeitung/Bestellnummer → Versand → Kundenvorschau
   → optionale private Ist-Kosten → Rückmeldung/Speichern/Neuladen → optionale Protokolle.
3. Vorbereitung, Produktion veranlasst, Versandt und Abgeschlossen dienen nur der Orientierung.
   Nur der exakte gespeicherte Zustand bekommt eine gespeicherte Markierung; ein anderer
   ausgewählter Zustand wird ausdrücklich als nicht dokumentierter Entwurf benannt. Frühere
   Schritte werden nicht automatisch als erledigt markiert. Unbekannte/nicht geladene Zustände
   geben keine vermeintliche Freigabe. Die Auswahlmöglichkeiten kommen weiter aus der alten Policy.
4. Dienstleister, Sendungsnummer und HTTPS-Link bleiben gemeinsam in „Versand“. Private
   Lieferantenkosten stehen danach eingeklappt bereit. Leer bleibt unbekannt, nicht null Euro.
5. Historie und Zustellprotokoll sind auf beiden Plattformen optional aufklappbar. Aufklappen
   löst selbst keine neue Abfrage/Nachsendung aus; bestehende explizite Refreshaktionen bleiben.
   Die vorhandenen automatischen Metadatenabfragen nach Laden/Speichern wurden nicht verändert.
6. Android verwendet jetzt typisierte Informations-/Erfolgs-/Fehlerrückmeldungen statt einer
   pauschal neutralen Meldung. Eine alte erfolgreiche Speicherantwort wird bei neuen Änderungen
   nicht mehr als Bestätigung dieses neuen Entwurfs angezeigt, wie bereits auf iOS.

### Für Kunden

Keine neue Bestell-/Zahlungs-/Benachrichtigungsautorität. Die bestehende Kundenvorschau erhält
weiterhin nur Lieferstatus und Sendungsnummer, keine Lieferantenreferenzen oder privaten Kosten.
Die tatsächliche Veröffentlichung/Zustellung bleibt Aufgabe der bestehenden Serverkonfiguration.
Ein Versandentwurf ist keine gespeicherte Versandmeldung; ein Abwicklungsstatus bestätigt keine Zahlung.

## Architektur und Gestaltung

- Gepaarte SDK-freie `FulfillmentJourneyPresentation`-Werte entscheiden ausschließlich über
  Orientierung und Hinweisschlüssel, nicht über gültige Statusübergänge oder Schreibrechte.
- Gepaarte native `FulfillmentJourneyCard`-Blätter verwenden vorhandene Typografie, ruhige
  Panelrollen und Statussymbole. Der vorhandene Workspaceheader bleibt, ergänzt durch dieselbe
  Shop-Horizontnaht und beschriftete kopierbare Bestellreferenz.
- Android `FulfillmentEditorSection` komponiert die bestehenden Panels/Abstände. SwiftUI
  behält native Form-Sections. Keine neue Renderbibliothek, Animation-Datei oder Daueranimation.
  Die bestehenden Disclosureübergänge respektieren reduzierte Bewegung auf Android; iOS nutzt
  native Disclosures und für private Kosten die bisherige reduzierte Bewegung berücksichtigende Transition.
- Bestellkarten erhalten/verwenden bestehende Navigation und Callbacks. IO, Revision/CAS,
  Account-/Rechteprüfung und Entwurfshoheit bleiben bei Store/ViewModel/Repository.
- Keine Backend-, Rules-, Zahlungs-, Kostenberechnungs- oder Journaländerung in diesem Schritt.
  Neue Orientierungstexte sind DE/EN; vorhandene Editor-/Servertexte sind teils weiterhin deutsch.

## Lokale Prüfung

Autorisierte Tests ausschließlich mit erfundenen Daten und Speicheradaptern:

- Swift-Orientierung: 589 Assertions über alle Kombinationen von bekannten/unbekannten/leeren
  und fehlenden gespeicherten Zuständen, Entwürfen und Ladefreigabe.
- Android: 18 gezielte JVM-Tests (1 Orientierungs-Matrix, 12 bestehende/ergänzte ViewModelfälle,
  5 Bestätigungs-/Kontextfälle). Enthalten: keine Speicherung bei ungültigem Tracking-Link,
  Entwurfserhalt, explizite Rückmeldungen, unklare Speicherantwort, alte Antworten und A→B→A.
- Swift: tatsächlicher FulfillmentStore gegen Speicherrepository/Auth-Shim; primäre Bestätigung
  unabhängig von Metadaten, verspätete Antworten, Entwurfserhalt, Abbruch, Doppelspeichern,
  Ownerreset und Berechtigungsentzug. Kein Firebase-SDK-Aufruf.
- 85 registrierte Quellguards inklusive neuem `check_owner_fulfillment_world.mjs` sowie
  Whitespaceprüfung. Quellguards sind keine funktionale oder Sicherheitsabnahme.
- Android Debug-/Release-Kotlin und unsigned iOS-Debugbuild erfolgreich, final separat im
  Evidenzordner protokolliert. iOS meldet weiterhin die nicht blockierende übersprungene
  AppIntents-Metadatenextraktion ohne AppIntents-Abhängigkeit. Keine Archive/Storeexporte
  oder realen Bestellungen für diese Prüfung.

Evidenz: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/owner-fulfillment-world/`.
Reproduzierbare Swift-Speicherprüfungen:

```sh
bash scripts/tests/run-fulfillment-journey-local.sh /Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/owner-fulfillment-world/journey
bash scripts/tests/run-fulfillment-store-local.sh /Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/owner-fulfillment-world/store
```

## Offene Abnahme und Grenzen

Native Sicht-/Tastatur-/VoiceOver-/TalkBack-/Großschrift-/Disclosure-/Navigationsabnahme bleibt
offen. Form und Compose haben weiterhin native unterschiedliche Geometrie; dieser Schritt ist
kein Beleg für Pixelidentität. Die separate iOS-Manuelliste und die gemeinsame Android-Bestellliste
behalten ihre bisherigen Datenquellen und Such-/Pagingverträge. Keine neue vollständige
Listenfunktionsparität oder Rollen-/Backendabnahme wird daraus abgeleitet.

Keine echten Trackingaufrufe, Zahlungen, Versandmeldungen, Kostenimporte oder Pushs wurden
ausgelöst. Ob vorhandene Serverfunktionen aktuell live sind, ist hier nicht erneut geprüft.
Externe Produktion/Bezahlung bei PODpartner erfolgt weiterhin manuell und muss vor dem
Dokumentieren unabhängig geprüft werden. Eine App-Änderung oder ein Häkchen ersetzt das nicht.
