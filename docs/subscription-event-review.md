# Stripe-Aboereignisse: Prüfpfad statt Profil-Wiederanlage

Stand: 14. Oktober 2026. Lokale Quelltextänderung, keine Tests/Builds/Provideraufrufe oder Veröffentlichung. Keine Aussage zur aktuell deployten Funktion.

## Verhalten

### Zahlungsumgebung filtern (ungetestet)

Beide Leseansichten bieten nun Alle/Live/Test/Unbekannt mit Standard Alle. Fehlendes oder falsch typisiertes `livemode` zählt als unbekannt, nicht als Test. Filter und Referenzsuche werden gemeinsam nur auf geladene Daten angewandt; eine sichtbare Anzahl unterscheidet angezeigte und geladene Belege. Es ist keine globale Anzahl offener Fälle. Nachladen bleibt auch bei leerer Filtertreffermenge möglich, wenn weitere Seiten verfügbar sind. Kontowechsel setzt den Filter zurück; keine zusätzlichen Backendabfragen allein durch Filterwechsel. DE/EN ergänzt. Keine Tests, Builds, Provideraufrufe oder Veröffentlichung.

### Lesbarkeit und Nachladefehler verbessert (ungetestet)

Bereits geladene Belege bleiben auf beiden Plattformen während Nachladen und bei dessen Fehler sichtbar. Lade-/Fehlerhinweise stehen zusätzlich in der Liste; ein leerer Zustand wird währenddessen nicht fälschlich angezeigt. Der explizite Neu-laden-Schritt setzt weiterhin die Liste zurück. Technische Referenzfeldnamen sind durch verständliche DE/EN-Beschriftungen ersetzt, die Referenzwerte selbst bleiben unverändert und kopierbar. Der vorangehende Paging-Abschnitt beschreibt beim Verstecken der Liste damit den früheren Zwischenstand. Keine Tests/Builds/Abfragen oder Veröffentlichung.

### Seitenweises Nachladen auf beiden Plattformen (ungetestet)

Die Leseansichten bieten jetzt explizit „Ältere Belege laden“ mit jeweils 100 Serverdatensätzen. Sortierung: receivedAt absteigend, Dokument-ID aufsteigend als eindeutiger Tie-Breaker; Fortsetzung über Dokumentcursor. Lokale Zusammenführung entfernt doppelte IDs. Neu laden setzt den Cursor und bisherigen Bestand zurück. Suche bleibt lokal über geladene Datensätze. Bei genau 100 Treffern wird eine weitere Seite angeboten, auch wenn erst deren leere Antwort das Ende bestätigt. Kein automatisches Laden aller Daten.

Fehler beim Nachladen ändern den bisherigen Cursor nicht und erlauben einen expliziten Wiederholversuch; die Liste ist während Lade-/Fehlerzustand wie bisher durch die jeweilige Statusanzeige ersetzt. Keine Live-Snapshotgarantie während Paging; neue Belege über Neu laden erfassen. Dokumente ohne receivedAt werden von dieser geordneten Abfrage nicht erfasst. Indexbedarf, gleiche Zeitstempel, leere letzte Seite, Fehler/Retry, Kontowechsel und ältere Fälle sind vor Freigabe zu prüfen. Keine Indexkonfiguration automatisch verändert; keine Tests/Builds/Cloudabfragen oder Veröffentlichung ausgeführt.

### Android-Leseübersicht nachgezogen (ungetestet)

Die Android-Shop-Ownersteuerung enthält nun ebenfalls „Zahlungs-Prüffälle“. Der separate Compose-Dialog liest ausschließlich die neuesten 100 Belege mit Serverquelle, ohne Cache-Fallback. Ladefehler und fehlende Suchtreffer sind getrennt; Suche bezieht sich nur auf geladene Referenzen. Live/Test, Datum, lokalisierter Prüfgrund und auswählbare technische Provider-/Kontoreferenzen sind sichtbar. DE/EN ergänzt, keine Bearbeitung/Erstattung/Freigabe oder Providerlinks.

Anzeigezustand wird nach Owner-UID getrennt im Arbeitsspeicher gehalten, nicht per Saveable-State persistiert. Kein Owner → Dialog schließt; Antwortübernahme prüft den aktuellen Konto-/Ownerkontext. Firestore Rules bleiben die tatsächliche Zugriffsschranke. Diese Leseparität ersetzt weder gemeinsame Geräteabnahme noch einen operativen Fallprozess. Paging, Benachrichtigungen, Vier-Augen-/Freigabeverfahren und nachvollziehbare Providerabgleiche bleiben offen. Keine Tests, Builds oder tatsächlichen Serverabfragen durch Werkzeuge ausgeführt.

### iOS-Admin-Einsicht ergänzt (ungetestet)

Unter Shop verwalten → Finanzen → Zahlungs-Prüffälle ist nun eine eigenständige lesende Owner-Ansicht im Quelltext verdrahtet. Sie lädt ausdrücklich vom Server die höchstens 100 nach `receivedAt` neuesten Belege; kein stiller Offline-Cache als vermeintlich aktueller Zustand. Suche betrifft nur geladene Referenzen. Ereignistyp, Prüfgrund, Live-/Testkennzeichnung, Zeit, technischer Status und Provider-/Kontoreferenzen sind sichtbar; Referenzwerte lassen sich auswählen/kopieren. DE/EN-Hinweise trennen Ladefehler, leere Abfrage und fehlende Suchtreffer.

Die Ansicht prüft den Ownerkontext, setzt ihren Datenstand bei Kontextwechsel/Verlassen zurück und nimmt verspätete Antworten nach Reset oder UID-Wechsel nicht an. Firestore Rules bleiben maßgeblich. Kein Rückerstattungs-, Kündigungs-, Freigabe- oder Löschbutton, keine unkontrollierten Providerlinks. Android-Parität, Paging älterer Fälle, operative Benachrichtigung und Bearbeitungsworkflow bleiben offen. Die älteren Aussagen unten zur fehlenden Adminoberfläche sind damit für eine erste iOS-Leseansicht fortgeschrieben, nicht für einen vollständigen Reviewprozess. Keine Tests, Builds oder tatsächlichen Abfragen durch Werkzeuge ausgeführt.

Die vorhandene Webhook-Signaturprüfung bleibt vorgeschaltet. Beide Stripe-Aboverarbeiter erhalten nun auch den verifizierten Ereignisumschlag. Das neue Modul `subscription-account-review.js` verlangt eine Stripe-Event-ID; ohne diese wird nicht erfolgreich weiterverarbeitet. Diese Prüfung ersetzt keine Signaturprüfung – das Modul ist ausschließlich für den bereits verifizierten Aufrufpfad vorgesehen.

Eine Firestore-Transaktion liest den eventuell vorhandenen Prüfbeleg, Lifecycle und aktuellen Nutzerbestand. Bei vorhandenem aktivem Konto schreibt sie Profilupdate und Lifecyclebarriere gemeinsam. Root-Nutzer werden ausdrücklich aktualisiert, nicht neu angelegt. Gewinnt eine parallele Kontolöschung, muss die Transaktion erneut lesen und in den Prüfpfad wechseln.

Fehlender Nutzer, nicht aktiver Lifecycle oder Konflikt zwischen Metadaten-UID und tatsächlich aufgelöstem Konto erzeugen einen Beleg in `aiSubscriptionReview`. Er enthält Event-ID/-Typ, Providerzeitpunkt, Live-/Testmodus, Konto-Zuordnungen, Objekt-/Kunden-/Abo-Referenzen, Statusangaben und Prüfgrund. Kein vollständiger Stripe-Payload, keine Adresse und keine Zahlungsgeheimnisse werden kopiert. Die Referenzen sind keine Anonymisierung; sie benötigen ein eigenes Zugriff-/Aufbewahrungskonzept.

Die Dokument-ID ist ein SHA-256-Hash der Stripe-Event-ID. Ein bereits geparkter Event bleibt geparkt: Provider-Wiederholung erzeugt keinen zweiten Prüfbeleg und aktiviert nicht nachträglich automatisch ein anderes Konto. Der Beleg ist Owner-lesbar und für alle Clients schreibgeschützt. Eine Bearbeitungs-/Freigabe-API oder Adminoberfläche existiert noch nicht.

Die HTTP-Antwort bestätigt `review_required` erst nach erfolgreichem Speichern. Datenbankfehler werden nicht als erfolgreicher Empfang verschluckt, damit Provider-Wiederholung möglich bleibt. Verifizierte Mitgliedschafts-Mirror-Events werden bei geparkten Fällen nicht zusätzlich als erfolgreicher Kauf gespiegelt.

## Grenzen

- Der Prüfbeleg ist keine vollständige Buchhaltung und keine automatische Rückerstattung, Kündigung oder Berechtigungsübertragung.
- Provider-Rohereignisse werden nicht vollständig archiviert. Referenzierter Providerabruf und dessen Verfügbarkeit/Aufbewahrung sind später zu klären; keine unbegrenzte Wiederherstellbarkeit versprechen.
- Erfolgreich angewandte Ereignisse erhalten durch diesen Baustein noch kein vollständiges globales Eventjournal. Reihenfolge verspäteter Events und allgemeine Deduplizierung aller Aboevents bleiben separat offen.
- Updates/Planableitung beruhen weiterhin teilweise auf der vor der Schreibtransaktion aufgelösten Nutzersicht. Ein aktueller autoritativer Providerabgleich und Konkurrenz mit manueller Planänderung sind nicht vollständig gelöst.
- Bereits vorher als ignoriert quittierte Ereignisse werden nicht automatisch zurückgeholt. Keine historische Migration ausgeführt.
- Keine Benachrichtigung über offene Prüfbelege und keine automatische Wiedervorlage. Der neue Weg darf nicht als fertiger operativer Aboprozess freigegeben werden.
- Kundenseitige Kontolöschung beendet ein externes Abo weiterhin nicht automatisch. Dafür fehlen fachliche Entscheidung und Anbieterprozess.

## Vor Freigabe nach erneuter Testerlaubnis

Signatur gültig/ungültig, fehlende Event-ID, aktives/fehlendes/gesperrtes Konto, UID-Konflikt, beide Commit-Reihenfolgen bei paralleler Löschung, wiederholte Zustellung, Datenbankausfall und unerlaubte Clientzugriffe prüfen. Außerdem sicherstellen, dass Merch-Webhooks und ihre Antwortpfade unverändert funktionieren. Fake-/Fixture-Aufrufe der beiden Aboverarbeiter müssen den verifizierten Eventumschlag berücksichtigen; alte Teilergebnisse sind kein Nachweis.

Für einen späteren Supportprozess: zunächst Providerereignis, Kunde, Abo und Kontoidentität verifizieren. Keine bloße Änderung des Lifecycle auf aktiv und kein blindes Abspielen alter Events. Entscheidung und Ergebnis nachvollziehbar erfassen, ohne den ursprünglichen Prüfbeleg still zu überschreiben. In dieser Etappe wurden keine solchen externen Aktionen durchgeführt.
