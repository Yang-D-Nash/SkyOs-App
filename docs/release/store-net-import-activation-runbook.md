# Nettoimport — spätere Freigabe, hier nichts ausgeführt

Diese Checkliste ist kein Auftrag zur Aktivierung. [Vorbereitete Module, Quellformate und lokale Nachweise](../design/store-net-revenue-preparation-2026-11-06.md). Betreiberpool, Livekostenvertrag und Build 10060 sind unverändert.

## Zunächst ausschließlich kontrollieren

- Tatsächliches Firebase-/Play-Projekt und Android-Paket `com.nash.skyos` bestätigen. Ein Firebase-Login beweist keine Orders-/Finanzdatenrechte in Play.
- Tatsächlich eingerichtete Produkte, Kaufkontobindung, EUR-Preise und genehmigte Schema-2-Leistungs-/Betriebs-/Refundreserven prüfen. Die letzte Konfigurationsprüfung mit leeren Android-/Jahreskennungen ist keine aktuelle Verkaufsfreigabe.
- Apple-Vendor, Finance-/Reporting-API-Zugriff, eigene In-App-Produktkennungen und zugehörigen Fiskalmonat bestätigen. Der Vendor ist nicht die App-ID. Keine Apple-Financekeys aus Xcode-Sitzungen ableiten oder Schlüsseldateien suchen/hochladen.
- Importweg entscheiden: autorisierter einzelner Serverauftrag oder bewusst genehmigter zeitgesteuerter Betrieb. Die Module sind bewusst nicht öffentlich exportiert. Endnutzer dürfen weder UID/Tokenziele beliebig für andere Konten abfragen noch eigene Netto-Beträge einstellen.
- Mindestens Aufrufrollen, IAM, App-Check soweit zutreffend, maximale Operationsdauer, Monitoring und Log-/Finanzdatenaufbewahrung dokumentieren. Credentials nur über geprüfte serverseitige Secret-/Runtimeports, niemals im App-Bundle, Repository, Chat, Screenshot oder Fehlertext.

## Google vor tatsächlicher Gutschrift

1. Least-Privilege-Zugriff auf Subscription- und Orderdaten wirklich nachweisen; keine breiten zusätzlichen Rechte ohne Freigabe einrichten.
2. Einen bereits dem eigenen Test-/Kundenkonto zugeordneten Produktionsbeleg kontrolliert lesen: Token-/Kontohash, Produkt/Periode/Bestellreferenz, aktuell unterstützte Basispreisphase und EUR-Netto müssen zusammenpassen. Eine Sandboxantwort ohne Nettofeld ist keine Nullkosten-/Produktionsfreigabe.
3. Anbieter-Netto und tatsächlichen Bank-/Auszahlungsstatus ausdrücklich unterscheiden. Falls Finanzierung erst nach Bankeingang verlangt wird, fehlt zusätzlich eine Auszahlungskorrelation; nicht einfach `evidenceLevel` umbenennen.
4. Reale Rückzahlungs-/Korrekturabfrage und Sperrreaktion nachweisen, einschließlich neuerer/älterer Ereignisse und späteren Kontolöschungen. Kein pauschales Wiederfreigeben eingefrorener Bestände.
5. Erst mit genehmigten echten Daten den vorhandenen privaten Finanzierungsrecorder nutzen. Keine automatische Aktivierung von KI-Abos oder monatlichen Mengen durch erfolgreiche API-Erreichbarkeit.

## Apple vor irgendeiner Kundengutschrift

1. Zugelassenen `FINANCIAL`-Bericht für den geprüften Vendor/Fiskalmonat und konsolidierte Region `ZZ` lesen. Den authentifizierten Format-/Betragsabgleich und Produktscope anhand einer tatsächlichen Datei bestätigen.
2. Report-Netto, Finanzkorrektur, Fremdwährung und Auszahlung unterschiedlich anzeigen. Fehlender Bericht bleibt unbekannt, nicht Umsatz 0.
3. **Gesonderte Entscheidung zwingend:** zusätzliche geprüfte Einzelkundenzuordnung oder ein ausdrücklich genehmigter aggregierter Allokationsvertrag mit Gesamt-/Zeilensaldo und Korrektur-/Refundbehandlung. Der vorbereitete Apple-Importer verteilt nichts an Nutzer.
4. Keine heuristische Zuordnung aus Produkt, Kaufdatum, einem einzelnen Stück, Namen, E-Mail oder bloßer Anmeldung. Keine aggregierte Erlöszeile in mehrere neue angebliche Einzelnachweise aufteilen.
5. Reale Berichtsverzögerung gegenüber den versprochenen Kundenkontingenten berücksichtigen. Ein später Monatsreport darf nicht ungeprüft als sofort verfügbares Guthaben eines neuen Abomonats dienen. Etwaiges Vorfinanzierungsmodell ist eine eigene Kostenentscheidung, keine hier erteilte Budgeterhöhung.

### Vorbereitete Poolalternative — weiterhin keine Livefreigabe

Die [Owner-Prüfoberfläche auf Android und iOS](../design/owner-net-review-2026-11-06.md)
ist lokal vorbereitet, ihre Transportadapter bleiben ausgeschaltet/ungebunden. Vor Livebetrieb
braucht der interne Handler einen ausdrücklich freigegebenen gesicherten Callableexport und
beide Gateways eine echte session-/auth-/App-Check-gebundene Transportanbindung. Keinen
direkten Clientzugriff auf die privaten Finanzpfade öffnen. Die UI bestätigt nur Poolfreigaben,
keine Kundengutschrift, Auszahlung oder Steuer-/Gewinnrechnung.

Der [Apple-Allokationsvertrag](../design/apple-net-allocation-contract-2026-11-06.md) wurde jetzt
lokal implementiert/getestet. Er ersetzt keine der vorstehenden fachlichen Freigaben.

- Tatsächlichen vollständigen EUR-Bericht und Fiskalzeitraum kontrollieren: unbekannte ausgelassene
  Produkte, ungeklärte Fremdwährungs-/Auszahlungssachverhalte und Teil-/Korrekturberichte nicht übergehen.
- Poolmodell und Finanzierung bereits verifizierter aktiver Käufe ausdrücklich genehmigen;
  dabei individuelle Erlöse, berichtetes Netto und Bankeingang nicht gleichsetzen.
- Alle Felder der neuen `appleNetAllocationPolicy` bewusst festlegen; insbesondere Reserven,
  Einzel-/Gesamtsaldo, Quellenalter und Vergabeanzahl. Keine Testbeträge übernehmen.
- Privaten rollen-/lebenszyklusgesicherten Aufrufweg, aktuelle vollständige Policyhashes sowie
  beide expliziten Bestätigungen für die Ownerfreigabe bereitstellen. Es gibt noch keinen
  ausgelieferten Owner-Button oder öffentlich exportierten Allokationsendpunkt.
- Bestehende historische Berichte ohne kleines Gate bleiben gesperrt. Eine Migration braucht
  geprüfte Herkunft, vollständige Versionsgeschichte und eigene Freigabe; nicht Gates nacherfinden.
- Berichtskorrekturen müssen das Gate schließen. Alle Modellreservierungen müssen durch den
  neuen Quellenabgleich gehen; reine UI-Sperren oder nur angehaltene Importe reichen nicht.
- Gesperrte Quellen/Guthaben manuell abstimmen. Keine neue Revision zum Zählerreset nutzen,
  keine Fiskal-/Kaufclaims löschen und keine automatischen Ersatzmittel aus Betreiberbudget buchen.

## Gemeinsame Betriebseinstellungen

- Das API-Tageskontingent bewusst zwischen 2 und 60 wählen und auf allen Importinstanzen identisch konfigurieren. Keine abweichenden Werte am selben Tag; der bestehende Zähler wird nicht zurückgesetzt.
- Request-IDs stabil und zielgebunden verwenden. Google reserviert zwei, Apple einen API-Aufruf; Fehler verbrauchen die Reservierung konservativ. Keine unendliche Wiederholung bei fehlenden Rechten/Berichten.
- Keine vorzeitige Löschung von Import-/Reportversion-/Kauf-/Erlöszeilenclaims zur „Fehlerbehebung“. Ein unbekannter Endzustand muss zuerst gelesen/geprüft werden; Journalausfall nach Gutschrift kann Erfolg bei unklarem Abschluss bedeuten.
- Report-/API-/Firestorekosten vorab abschätzen und nachher messen; die Grenze ist kein globaler Eurodeckel. Keine Modellaufrufe als bloßen Konnektivitätstest starten.
- Vor KI-Freigabe weiterhin `AI_REVENUE_FUNDING_ENABLED`, Paid-Policy und Kundenkontingente bewusst abnehmen. Eine Importfactory mit `enabled: true` allein öffnet keinen Verbrauchspfad.

## Aktivierung / Rücknahme bleibt separat

Erst nach einer neuen ausdrücklichen Freigabe gezielte Aufrufanbindung, Credentials-/Rules-/Backendziele und eventuelle Cloudjobs bereitstellen. Keine pauschale Komplettbereitstellung, kein Storeupdate und keine automatische Änderung des 2-€-Betreiberpools. Ein Pausieren zukünftiger Importe löscht keine bestehenden Ansprüche, Zahlungen, Journale oder Guthaben und stoppt nicht automatisch bereits laufende externe Modellvorgänge.
