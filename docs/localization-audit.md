# SKYDOWN · Sprachenprüfung

Stand: **21.12.2026** · Statische Bestandsaufnahme, kein Nachweis vollständiger Übersetzung.
Der [April-Bericht](localization-audit-2026-04-22.md) bleibt als historische Momentaufnahme erhalten.

## Was tatsächlich nachgewiesen ist

| Ebene | Befund | Grenze |
| --- | --- | --- |
| Deutscher [App Store](https://apps.apple.com/de/app/skydown/id6761268946) | **„Deutsch und 9 weitere“**: Deutsch, Englisch, Französisch, Italienisch, Japanisch, Niederländisch, Polnisch, Portugiesisch, Spanisch, Türkisch | Die Liste belegt keine vollständig übersetzten Bildschirmabläufe. Apple unterscheidet [Binärsprachen](https://developer.apple.com/library/archive/qa/qa1828/_index.html) und [Listing-Metadaten](https://developer.apple.com/help/app-store-connect/manage-app-information/localize-app-information/). |
| Verfügbares iOS-Artefakt 1.1.1 (10063) | Archivierte IPA enthält für alle zehn Codes `Localizable.strings`. Das Projekt listet ebenfalls zehn Sprachen; `Base` ist keine elfte. | Artefaktbestand wurde gelesen, nicht installiert oder in zehn Sprachen ausgeführt. |
| Android-Quellstand | Basisressourcen auf Englisch plus neun Sprachvarianten für dieselben Codes | Kein erneuter Nachweis gepackter Android-Alpha-Ressourcen, Laufzeitumschaltung oder öffentlicher Store-Freigabe. |
| Store-Textentwurf für das nächste Update | Der [Entwurf im Repository](release/skydown-next-store-metadata.json) enthält DE und EN | Keine Aussage über die Anzahl live gepflegter Varianten in App Store Connect oder Play Console. |
| Nutzerhandbücher und Website | Nutzer- und KI-Handbücher in [DE und EN](handbooks/README.md); die öffentliche Produktionsseite bleibt deutsch | Sprachressourcen der App sind weder zehn Handbücher noch zehn Website-Übersetzungen. |

Die Ressourcen verwenden `pt`, nicht `pt-BR` oder `pt-PT`. Daher **Portugiesisch**
sagen und keine Region als vollständig abgenommen ausgeben. Die eingestellte App-Sprache
ist außerdem kein Nachweis der Sprache von Katalogtexten, externen Stores oder KI-Antworten.

## Gemessene Lücken im aktuellen Quellstand

Referenz ist jeweils die Vereinigung der DE-/EN-Schlüssel, nicht die Zahl der Screens.
Ein vorhandener Schlüssel kann dennoch unpassend oder mit Englisch identisch sein.
Ein fehlender Schlüssel zeigt fehlende eigenständige Ressource, nicht zwangsläufig einen
sichtbaren Fehler (Fallback, historische Schlüssel und tatsächlich erreichbare Zustände sind getrennt zu prüfen).

| Plattform | DE/EN-Referenz | Fehlend DE | Fehlend EN | Fehlend je ES, FR, IT, JA, NL, PL, PT, TR |
| --- | ---: | ---: | ---: | ---: |
| iOS | 3.190 | 0 | 0 | 0 |
| Android | 3.564 | 0 | 0 | 0 |

Die Zählung umfasst auf iOS `.strings` und `.stringsdict`, auf Android Strings,
Plurale und String-Arrays aus den Sprachressourcen; explizit unübersetzbare Android-Einträge
sind ausgenommen. Android verwendet englische Basisressourcen, wenn eine eigene Übersetzung
fehlt. Auf iOS verwendet `AppLocalized.text` den pro Aufruf angegebenen Fallback, wenn
der Schlüssel nicht aufgelöst wird. Eine einheitliche Fallback-Sprache für jeden Text
wird nicht unterstellt. Identische Werte sind Prüfkandidaten, keine Fehlerliste:
Markennamen, Zahlen oder Symbole können bewusst gleich sein.

Der erste Nachzug ergänzt **98 iOS- und 96 Android-Einträge**. Die zehn iOS-Labels
für Konto, Bestellprüfung und Kontakt im Warenkorb sowie der Godai-Wartehinweis
stehen jetzt in allen zehn Sprachressourcen. Android ergänzt den Wartehinweis,
die neuen Paketaktionen, Ungelesen/Lesebestätigung und den Systemstatus für
Mitteilungen in den acht weiteren Sprachen, dazu acht fehlende deutsche Labels.
Android-Ressourcen wurden offline verarbeitet; der unsignierte iOS-Simulator-Build war
erfolgreich. Die zehn iOS-Lokalisierungen wurden im lokalen Bundle auf Bestellprüfung und
Wartehinweis geprüft; keine Geräteabnahme.

## Konkrete sichtbare Risiken

- **Produktion:** Der [fachliche Paketkatalog](../functions/src/requests/production-packages.json)
  bleibt unverändert. Der aktuelle native Paketablauf lädt davon getrennte Anzeigetexte
  für alle zehn Sprachen. Android-Debug-Kompilierung, Ressourcen- und Asset-Verarbeitung
  sowie der unsignierte iOS-Simulator-Build waren erfolgreich. Beide nativen Buildablagen
  enthalten denselben Sprachvertrag. Die [Abnahmefolge](localization-roadmap.md) bleibt
  für visuelle und sprachliche Prüfung pro installiertem Build erforderlich.
- **Konto, Checkout und Support:** Im Profil sind Status, Ausblenden und die
  Pflichtfeldmeldung zum Benutzernamen lokalisiert. Im Warenkorb sind die
  Ansagen für Menge und Entfernen, Bereit-/Fehlstatus und Lieferlandfehler
  erfasst. Der Supportentwurf enthält lokalisierte Pflichtfelder, Zeichenlimits,
  Hinweise für das Wiederholen und die bestätigte Anfrage mit nicht aktualisierter
  Liste. Der zweite Durchgang ergänzt die Lade-, Leer- und Wiederholzustände im
  Supportverlauf, die Anmeldehinweise bei Kontolöschung sowie die Bestellstatus für
  fehlgeschlagene Zahlungsprüfung, Bestellprüfung und Erstattung. Nicht bekannte
  Statuscodes werden für Käufer neutral angezeigt, in der Owner-Ansicht bleibt
  der technische Rückfall erhalten. Preise und Schreibpfade bleiben unverändert.
- **Externe Fehler und Zustände:** Chat, Support und Chatbetrieb wählen ihre
  Meldungen anhand klassifizierter Fehler. Godai und Agent geben in den
  bearbeiteten Antwortpfaden keine rohen Anbietertexte aus. Ein Timeout oder
  fehlender Schreibnachweis ist keine Aussage darüber, ob der Server die Aktion
  durchgeführt hat. Vor erneuten Chataktionen wird deshalb zur Aktualisierung
  geraten. Supportdetails und Live-Verbindungszustände sind sprachlich angeglichen.
- **Benachrichtigungen:** Filter, Kategorien, Screenreader-Zustände beim Aufklappen
  und der Warnhinweis bei einer nicht bestätigten Lesemarkierung sind nachgezogen.
  Die Warnung bietet weiterhin an, das bereits aufgelöste Ziel zu öffnen.
  Weitere Status-/Hinweistexte sowie serverseitige Push-Inhalte separat prüfen.
- **Checkout und Medien:** Der Checkout unterscheidet nicht bestätigten Start,
  nicht bestätigten Zahlungsstatus, bestätigte Zahlung und fehlgeschlagene lokale
  Sicherung. Ein Fehler beim Öffnen des Checkout-Links bleibt ein Browserfehler
  und bestätigt keine Zahlung. Providertexte aus Android-Bestell- und
  Konfigurationsfehlern sowie ausgewählten Medien-Editoren werden nicht angezeigt.
  Sieben Player-/Katalogtexte sind auf Android in acht Sprachen nachgezogen.
  Ein Katalog-Reload startet keine Wiedergabe. Keine Änderung an Preis-,
  Zahlungs-, Journal- oder Playersteuerung.
- **Home, Musik und Einstellungen:** Home zeigt bei pausierter oder fehlgeschlagener
  Synchronisierung App-Texte statt technischer Fehlerdetails. Die Chat-Aktion ist
  auf beiden Plattformen ausdrücklich benannt. Musik unterscheidet Laden,
  leere Auswahl und Fehler; Katalogfilter, Ergebnisplurale und Artist-Suche sind
  auf Android nachgezogen. Mitteilungseinstellungen unterscheiden das Speichern
  der Kategorien, Serverversand und die Berechtigung des Betriebssystems.
  Vorgaben zu KI-Referenzfotos sind in allen zehn Sprachressourcen vorhanden.
- **Restbestand und Bedienhilfen:** 687 iOS- und 760 Android-Einträge aus der
  vorherigen Fehlstellenliste wurden nachgezogen. VoiceOver und TalkBack erhalten
  lokalisierte Absender-, Such- und Navigationslabels im Chat; Trefferzahlen
  verwenden positionsgebundene Platzhalter. Medien- und Profilvorschauen
  benennen das Laden. Der lokalisierte Checkout-Standard „Deutschland“ bleibt
  der bisherigen Versandzone `DE` zugeordnet.
- **Bedienhilfen nachgezogen:** Co-Writer-Kopier-/Teilen-Aktionen, Code-Kopieren,
  Bibliotheksaktionen und Bildlabels im Merch-Editor verwenden Sprachressourcen.
- **Offene UI-Abnahme:** Der statische Abgleich prüft jetzt 145 identische und
  93 zugeordnete Ressourcen je Sprache, aber keine Anzeige zur Laufzeit. Auch
  ein vollständiger DE-/EN-Bestand erfasst weder fest verdrahtete Texte ohne
  Ressourcenschlüssel noch Servertexte. Vor Freigabe zehn Sprachen im Kandidaten
  umschalten und lange Texte, Vorlesereihenfolge und Fokus mit VoiceOver und TalkBack prüfen.
- **Recht, Support, Store und Godai:** Eine Übersetzung der UI beweist keine fachliche
  Übersetzung von Rechtsdokumenten und keiner externen Anbieteranzeige. Antwortsprache,
  Ablehnung, Warntexte, Systemdialoge und Diktat pro Auslieferungsweg separat prüfen.

## Wiederholen und abnehmen

```sh
python3 scripts/audit_app_localization.py
python3 scripts/audit_app_localization.py --json
python3 scripts/audit_app_localization.py --check-core-slice
python3 scripts/audit_app_localization.py --check-account-checkout-support
python3 scripts/audit_app_localization.py --check-complete-coverage
```

Der Audit liest lokale Dateien und gibt fehlende, leere und englisch identische Schlüssel aus.
Er ändert keine Ressourcen und startet keine Tests, keine Modelle und keinen Release.
Die gezielten Prüfungen sichern bekannte Ressourcen, ausgewählte Platzhalter und die
Vollständigkeit des DE-/EN-Inventars. Sie ersetzen keine sprachliche oder funktionale Abnahme.
Die [Abnahmefolge](localization-roadmap.md) definiert, wann eine Sprache als vollständig
freigegeben werden kann. Bis dahin zulässige interne Formulierung:
**„Ressourcen für zehn Sprachen vorhanden; vollständige Lokalisierung nicht abgenommen.“**
