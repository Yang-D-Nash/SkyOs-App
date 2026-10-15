# Katalogpflege und Ende des alten Imports

## Schutz vor versehentlichem Verwerfen

- Gemeinsame iOS-Komponente bestätigt das Verwerfen ungespeicherter Änderungen in Piece-, Kategorie- und Fulfillment-Editoren. Unveränderte Formulare können direkt geschlossen werden.
- Katalogeditoren vergleichen lokale Modell-/Rohtexteingaben mit dem Anfangsstand; Varianten-Rohtexte sind eingeschlossen. Bloß bearbeitete und exakt zurückgesetzte Varianten-Dictionaries können konservativ weiter als geändert gelten.
- Swipe-Schließen ist bei Änderungen/Upload/Speichern gesperrt. Fulfillment verbirgt zusätzlich den Standard-Zurückbutton bei offenen Änderungen und bietet explizites Verwerfen an. Erfolgreiches Laden/Speichern setzt den dortigen Vergleichsstand neu; unbestätigte Speicherantwort nicht.
- Verwerfen in der App storniert keine extern bei PODpartner erfolgte Bestellung. Bereits hochgeladene Bilder können verwaist verbleiben. Kein automatisches Speicher-Cleanup.
- Statische Modul-/Whitespacechecks bestanden, keine Geräte-/Navigationstests oder Builds ausgeführt. Keine Garantie gegen alle übergeordneten Navigationseingriffe.

## Archiv statt Produktlöschung

- iOS-Admin archiviert Pieces nach Bestätigung statt Firestore-Dokumente zu löschen. Produkt-/Variantenreferenzen und private Kosten bleiben erhalten. Kategorien behalten vorerst ihre bestehende separate Löschprüfung.
- Archivmarker wird in beiden nativen Produktmodellen gelesen; Kundenshop filtert ihn unabhängig von Sichtbarkeits-/Verkaufsflags. Backend-Normalisierung sperrt archivierte Produkte aus alten Warenkörben nach Rollout.
- Verwaltung trennt Archiv und aktive Einträge. Wiederherstellen bleibt ausgeblendet/nicht verkäuflich; keine automatische Reaktivierung. Alte Importe werden dadurch nicht zu eigenen Produkten konvertiert. Kopien starten nicht archiviert.
- Speichervorgang eines alten Editors prüft den zwischenzeitlichen Archivstatus transaktional und bricht bei Änderung ab, statt Archivierung unbemerkt rückgängig zu machen.
- Keine echte Archivierung, Datenlöschung oder Migration ausgeführt. Statische Modul-/Diffkontrolle bestanden, keine Tests/Builds/Installation/Deployment.

## Entscheidung: eigene App, manuelle PODpartner-Abwicklung

Betreiber entscheidet sich gegen zusätzliche Commerce-Plattform und für manuelle Übergabe der in der App angenommenen Verkäufe an PODpartner. Keine Direkt-API für diesen Ablauf erforderlich. Keine Änderung von Produkt-Lieferantenmodi per Massenmigration: bisherige POD-Einträge werden nicht blind als manuell lieferbar veröffentlicht.

Erster lokaler iOS-Baustein: Navigation unter Finanzen zu einer lesenden Bestellübersicht (maximal 100, nach timestamp absteigend). Zeigt Kunde, gespeicherte Adressdarstellung, Mengen, Varianten/SKUs und Zahlungs-/Abwicklungsstatus. Fehlende Adresse und nicht bestätigte Zahlung warnen vor Lieferantenbestellung. Fehlende Werte bleiben unbekannt; keine Zahlungsbestätigung per Adminbutton. Kein Lieferantenaufruf.

Noch offen: abgesicherte CRUD-Pfade für eigene Lieferantenreferenz, Bearbeitungszustand, tatsächliche Kosten und Tracking, konkurrierende Bearbeitung, Änderungsprotokoll und Benachrichtigungen. Zahlungs-/Steuer-/Finanzsnapshots bleiben backendverwaltet. Bestellungen benötigen statt freiem Löschen nachvollziehbare Storno-/Erstattungsprozesse. Die Übersicht ist kein Nachweis gegen eine zwischenzeitliche Erstattung oder bereits manuell erfolgte Produktion.

Keine End-to-End-Qualitätszusage: nur statische Diffkontrolle, weiterhin kein Build/Test/Installation. Kein Backend-/Rules-Deploy oder echte Bestellung.

## Kategorieübersicht für die Kollektionseinrichtung

- iOS zeigt Kategoriebild, eigene Piece-Anzahl, zusätzlich zugeordnete Altimporte, Position und Sichtbarkeit. Stückzahlen zählen Zuordnungen, nicht Kaufbereitschaft oder Lagerbestand.
- Kontextmenü einer Kategorie führt in die nach Kategorie gefilterte Liste eigener Pieces. Alte Importe werden nicht dabei umklassifiziert oder eingeblendet.
- Neue Kategorien starten ausgeblendet. Editor erklärt die Sichtbarkeitsvererbung: versteckte Kategorie versteckt zugeordnete Pieces; Aktivieren der Kategorie veröffentlicht nicht automatisch die einzelnen Pieces.
- Kein Build, Test, Push, Deployment oder Live-Datenumbau; statische Diffkontrolle ohne Whitespace-Fehler.

## Eigene Pieces als Vorlage duplizieren

- Kontextmenü an eigenen iOS-Pieces öffnet eine neue ungespeicherte Kopie im Editor. Altimporte bieten diese Aktion nicht an. Kein Firestore-Schreibzugriff allein durch Duplizieren.
- Name mit Kopie-Zusatz, Bilder, Beschreibung, Kategorie und Preis dienen als Vorlage. Neue Dokument-ID erst beim Speichern; Varianten bekommen neue UUIDs. Bilder werden referenziert, nicht erneut hochgeladen.
- Sichtbarkeit, Verkauf, Verfügbarkeit und Featured sind deaktiviert. Produkt-/Varianten-SKUs, Kosten, Bestände und Mindest-Deckungsbeitrag werden geleert; Bestandsüberwachung muss neu aktiviert werden. Historische Anbieterreferenzen werden nicht übernommen.
- Der Lieferantenmodus bleibt erhalten: eine POD-Vorlage wird dadurch nicht zu einer angeblich manuell erfüllbaren Ware. POD-Veröffentlichung bleibt gesperrt. Basispreis und Kategorie müssen für das neue Piece fachlich geprüft werden.
- Bedienhinweis erklärt die zurückgesetzten Angaben. Nur statische Diffkontrolle, kein Build/Test/Push/Installation.

## Reihenfolge per Listengriff

- iOS-Verwaltung bietet „Bearbeiten“ mit Verschiebegriffen für Pieces und Kategorien. Pieces werden nur ohne Suche, Kategorie-/Sichtbarkeitsfilter und ohne Altbestandsmodus sortiert; Kategorien nur ohne Suche.
- Sortierung schreibt ausschließlich Position und Änderungszeit in einer gemeinsamen Firestore-Transaktion, maximal 400 Einträge. Vorherige Positionen und Existenz werden vor allen Schreibzugriffen geprüft. Geänderte Position oder gelöschter Eintrag bricht ab. Gleichzeitige neue Dokumente außerhalb des ausgewählten Snapshots sind nicht durch diese Prüfung abgedeckt.
- Während des Vorgangs sind Interaktion und Schließen gesperrt. Erfolgshinweis bzw. Fehler wird angezeigt. Kein optimistisches Überschreiben von Preisen, Beständen oder Kosten. Featured-Priorität bleibt bestehen.
- Sichtbare Pieces können über den iOS-Speicherpfad nicht einer fehlenden/ausgeblendeten Kategorie zugeordnet werden. Ausgeblendete Entwürfe bleiben vorbereitbar. Das ersetzt keine serverseitige Prüfung konkurrierender Kategorieänderungen.
- Nur statische Diffkontrolle, kein Build, Test, Push, Live-Datenumbau oder Installation.

## Sichtbare Veröffentlichungsprüfliste

- iOS-Liste unterscheidet Altbestand, ausgeblendeten Entwurf, Prüfbedarf, Angebot und Pause. Erste fehlende Basisangabe erscheint direkt am Piece.
- Editor zeigt lokale Prüfprobleme anhand der aktuellen Texteingaben (nicht nur des ursprünglich geladenen Produkts): Name, positiver Bruttopreis, mindestens ein HTTPS-Bildlink, Kosten, passende Kostenwährung, manuelle Abwicklung und verkäufliche Varianten. Fehlende Kategorie bzw. ausgeblendete Kategorie wird separat erklärt.
- Dieselbe Basisprüfung wird beim Speichern sichtbarer, verkäuflicher eigener Pieces verwendet. Bestandsüberwachung verlangt bekannte nichtnegative Bestände, aber 0 bleibt ein gültiger ausverkaufter Zustand. Keine automatische Bestandsreservierung durch diese UI-Prüfung.
- Die Hinweise ersetzen weder serverseitige Checkout-/Berechtigungsprüfungen noch Lieferanten-, Zahlungs- oder Steuerfreigabe. Keine Zusage einer vollständigen Live-Verkaufsbereitschaft.
- Statische Diffkontrolle; weiterhin kein Build, Test, Push oder Installation.

## Variantenpflege und Zahlenvalidierung

- iOS-Editor hält rohe Preise/Kosten/Bestände je Varianten-ID bis zur Speichervalidierung getrennt vom Datenmodell. Ungültige oder negative Eingaben werden nicht still als fehlend gespeichert; nicht endliche Preise werden abgelehnt.
- Varianten bekommen ein Bestandsfeld bei aktivierter Bestandsüberwachung. Explizite Bestände sind dann erforderlich, einschließlich 0 für ausverkauft. Leere Variantenkosten verwenden weiterhin die bestehende serverseitige Basis-Kostenrückfallebene; dies ist im Editor erläutert.
- Neue Varianten starten nicht verkäuflich und übernehmen den aktuellen gültigen Basispreis. Variantenwährungen werden beim Speichern an die Produktwährung angeglichen.
- Speicherpfad prüft doppelte nichtleere Varianten-SKUs innerhalb eines Pieces, Titel/SKU/positiven Preis für verkäufliche Varianten und erforderliche Bestände. Keine globale SKU-Eindeutigkeitsgarantie.
- Leeren des Basisbestands löscht das alte Firestore-Feld beim Speichern ausdrücklich, statt den früheren Wert unbemerkt zu erhalten.
- Keine automatische POD-Produkt-/Varianten-Zuordnung und keine Produktionsfreigabe. Nur iOS-Quelltext, statische Diffkontrolle; nicht gebaut/getestet/installiert.

## CSV zur Abstimmung der Bestellkalkulationen

- iOS-Finanzen exportiert per System-Dateidialog die aktuell geladenen, nach Bestell-ID gefilterten Treffer. Beim Antippen wird ein Snapshot erstellt; kein automatischer Cloud-Upload.
- Spalten: Bestell-ID, UTC-Datum, Währung, Zahlungs-/Kalkulationsstatus, Brutto/Steuer/Netto, Warenkosten, geschätzte Zahlungs-/Versandkosten, geschätzter Deckungsbeitrag und Abgrenzungshinweis. Keine Kundenkontakte oder Adressen.
- Bei nicht vollständig kalkulierten Fällen bleiben Geldspalten leer. Unbekannte Zeitstempel werden nicht als echtes Bestelldatum ausgegeben. Währungen werden nicht zusammenaddiert.
- UTF-8 mit BOM, Semikolon, Dezimalkomma und gequoteten Feldern; Formelpräfixe werden neutralisiert. Speicherung erfolgt erst durch den Nutzer. Exportfehler werden angezeigt.
- Dies ist kein Rechnungsarchiv, Erstattungsledger, DATEV-Export oder steuerlich vollständiger Buchhaltungsexport. Lieferantenbelege und tatsächliche Providergebühren sind weiterhin abzugleichen.
- Statische Diffkontrolle ohne Beanstandung; weiterhin kein Build, keine Tests oder Installation dieser Änderungen.

## Interne Preisvorschau und Abgrenzung zur Abrechnung

Betreiber bestätigt deutsche Regelbesteuerung mit 19 %. Im iOS-Piece-Editor wird ein ausdrücklich begrenztes EUR-/Deutschland-Beispiel für ein Stück gezeigt: gerundeter Bruttobetrag, Nettobetrag, Differenz als enthaltene Steuer und Rest nach Stückkosten. Kein pauschaler Auslandssteuersatz und keine Änderung der Checkout-/Rechnungskonfiguration. Varianten, Versand, Gebühren und weitere Kosten sind ausdrücklich nicht enthalten. Kein vollständiger Margenschutz.

Die interne Bestellübersicht kennzeichnet Gebühren/Versand und Deckungsbeitrag als Schätzung. Unvollständige oder nicht endliche numerische Snapshots werden nicht als vollständig kalkuliert aggregiert und ihre Ersatznullen nicht als Kostenabrechnung angezeigt. Tatsächlicher Belegabgleich, Erstattungsledger und Buchhaltungsexport sind weiterhin offen. Keine neuen Kostenfelder in öffentlichen Produktdokumenten; keine Steuer-/Providerkonfiguration live geändert. Nur statische Diffkontrolle, kein Build oder Test.

## Fortsetzung: Kategorien und Veröffentlichungsprüfung

- Kategorien erhalten Fotoauswahl und Bildvorschau. Pieces und Kategorien nutzen denselben Uploadhelfer; Bildnormalisierung, Konto-Prüfung und Fehlerverhalten bleiben einheitlich.
- Kategorie-Speicherung prüft Namen und Positionsbereich. Upload und Speichern blockieren das Schließen des Editors.
- Sichtbare, verkäufliche eigene Pieces benötigen im iOS-Speicherpfad ein Bild, positiven Preis, Stückkosten und manuelle Abwicklung. POD-Pieces können ausgeblendet vorbereitet, aber über diesen Pfad nicht als Verkaufsangebot veröffentlicht werden. Keine serverseitige Sicherheitsgarantie: Backend und andere Clients benötigen weiterhin ihre eigenen Prüfungen.
- Entwurf bedeutet hier ausschließlich ausgeblendeter Katalogeintrag, keine separate Versionierung. Keine automatische Produktionsfreigabe, Steuerberechnung oder verbindliche Gewinnzusage.
- Weiterhin nur statische Diffkontrolle; kein Build, Test, Push oder Deployment.

Lokaler Quelltextstand nach der iPhone-Installation vom 15. Oktober; noch nicht erneut gebaut oder installiert.

- iOS und Android schließen Produkte mit Importquelle Shopify, Produkt-ID oder Varianten-ID des Altanbieters aus der normalen Shop-Liste aus. Das gilt auch für die Owner-Shopansicht. Keine Datenmigration und keine Löschung.
- iOS zeigt eigene Pieces standardmäßig in der Verwaltung. „Alte Importe anzeigen“ öffnet die getrennte Altbestandsliste. Bestehende Referenzen und Bestellungen bleiben erhalten. Bloßes Bearbeiten konvertiert keine Altimporte in manuell abwickelbare Produkte.
- Die früheren öffentlichen Katalogclients sind jetzt reine Kompatibilitätshüllen: expliziter Fehler statt Konfigurationsabruf, GraphQL oder Netzwerk-Fallback.
- iOS-Katalogverwaltung: Kategorie-/Sichtbarkeitsfilter, Trefferzahl, Produktbilder, Positions-/Sichtbarkeitsangabe und Bildvorschau beim Bearbeiten. Neue Pieces starten ausgeblendet. Positionsfeld und Sortierhinweise ergänzt; irreführende Shopify-Abwicklungsbezeichnung entfernt.
- iOS hat jetzt eine Fotoauswahl für Pieces: maximal 20 MB Quelldaten, Bildnormalisierung auf maximal 2048 Pixel und JPEG ohne Übernahme der ursprünglichen Metadaten. Upload in den bestehenden Owner-geschützten Storage-Pfad `merchandise/images/{UUID}.jpg`; keine neue Regel oder Cloudfunktion. Uploadfehler werden angezeigt, Speichern/Abbrechen ist während des Uploads gesperrt, Konto-ID wird vor und nach dem Upload geprüft.
- Einzelne Bildzuordnungen lassen sich entfernen und als Titelbild nach vorne setzen. Entfernen löscht keine Storage-Datei, weil Bilder mehrfach genutzt sein können. Nicht gespeicherte Uploads können verwaist bleiben; der Editor weist darauf hin. Kein automatisches Storage-Cleanup.
- Drag-and-drop-Sortierung fehlt weiterhin. URLs bleiben als Alternative verfügbar. Android hat in dieser Etappe keine entsprechende neue Verwaltungsoberfläche erhalten.

Statische Diffkontrolle, keine Tests, kein Build, kein Push und kein Backend-/Rules-Deploy in dieser Etappe. Bereits installierte/veröffentlichte Versionen ändern sich dadurch nicht. Die clientseitige Ausblendung ist keine Checkout-Sicherheit für alte Warenkörbe; dafür ist die separat vorbereitete Backend-Sperre erforderlich. Die direkte PODpartner-Anbindung bleibt offen.
