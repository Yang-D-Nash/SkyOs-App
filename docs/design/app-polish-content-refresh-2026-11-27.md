# Apppolitur und laufende Inhalte · 27.11.2026

Folgedurchgang: [Gradle-Arbeitsweg, Chat-/Support-/Studiopolitur und aktuelle Nachweise](gradle-and-screen-polish-2026-11-27.md).
Die unten dokumentierten ursprünglichen Gradlefehler bleiben historische Befunde;
den aktuellen Buildstatus nicht aus diesem ersten Durchgang ableiten.

## Arbeitsentscheidung

Die Apparbeit wartet nicht auf sämtliche Kataloguploads. Aktuelle Inhalte dürfen parallel durch
den Owner ergänzt werden. Dieser Durchgang verändert lokale Präsentation, nicht Firestore,
Katalogzuordnungen, Preise, Rollen oder Veröffentlichungen. Keine Installation, kein Git-Push,
kein Deployment, keine echten Käufe/Streams/Modellaufrufe. Originalbuild 10060 bleibt geschützt.
Der aktuelle Quellbaum enthält umfangreiche ältere, uncommittete Arbeit; dieser Bericht erklärt
nicht alle vorhandenen Änderungen zu neu geprüft oder abgeschlossen.

## Konkret geändert

### Status und Bedienbarkeit

`SkydownStatePanel` und `SkydownPremiumStatePanel` platzieren Aktionen unter der Icon-/Textzeile
über die Panelbreite. Längere Beschriftungen müssen nicht mehr in die schmale Textspalte passen.
Leere Beschreibungstexte erzeugen keinen eigenen Absatz. Bestehende Callbackzuständigkeit,
Loading-Sperren, Tonsemantik, große Schrift und Bewegungspräferenzen bleiben erhalten.
Der iOS-Außenabstand verwendet wie Android den vorhandenen 20-Punkt-Paneltoken.
Diese Änderung wirkt auch auf bestehende KI-, Support- und Admin-Aufrufer; sie ist keine
vollständige Überarbeitung sämtlicher individueller Formulare.

Die Android-Chatliste erhält auch bei Entwurf, Anfrage oder blockiertem Kontakt den Handle wie
auf iOS; die Statuszeile kann bei großer Schrift umbrechen. Name und Aktivitätszeit haben einen
festen Mindestabstand. Kein neuer Online-/Ungelesen-/Zustellstatus wird daraus abgeleitet.

### Echte Bilder statt erfundener Inhalte

Die gemeinsame iOS-Musikvorschau unterscheidet aktives Laden, fertiges Bild und fehlende/defekte
Datei. Die entsprechende fokussierte Android-Komponente wird in Künstlerleiste, Songzeile,
Fokuswerk und Videovorschau verwendet. Der umgebende Screen behält Künstleridentität,
Navigation und Auswahl. Fehlendes Bildmaterial wird nicht durch ein zufälliges Porträt ersetzt.
Android verwendet dafür das vorhandene `AsyncImage` mit bildgebundenen Rückmeldungen,
nicht zusätzliche Subkomposition pro Künstler-/Songzeile. Alte Bildantworten gehören zum
jeweiligen Bildschlüssel; eine andere Auswahl erhält einen eigenen Ladezustand.

Kuratierte Shopbilder unterscheiden ebenfalls Laden und Fallback. Produktdruck und Schnitt
bleiben vollständig eingepasst, nicht filmisch abgeschnitten oder umgefärbt. Ladeindikatoren
erscheinen nur im tatsächlichen Bildladezustand; bei reduzierter Bewegung stattdessen ein
statisches Symbol. Keine neuen Bilder, Downloads zur Medienproduktion, Speicheruploads,
Bildgenerierung oder Bildrechtefreigabe in diesem Schritt. Das bestehende Bildladesystem bleibt
erhalten; kein zusätzlicher Dienst, Poller, Abo oder Hintergrundabgleich wurde eingeführt.
Das ist keine Garantie unveränderter Bandbreite oder gemessener Bildladeperformance.

Die vier vorhandenen gebündelten Fotomotive wurden zwischen den Plattformen per SHA-256
verglichen: Collective Home, Music Detail, Live Production und Street Arrival sind bytegleich.
Skydown-, Skydown-x22- und Sky22-Logo ebenfalls. Das ZweiZwei-Logo hat auf beiden Seiten
1024 × 704 Pixel ohne Alphakanal, aber abweichende Dateien und dekodierte RGB-Pixel. Beide
Dateien wurden angesehen; keine Version wurde ungeprüft ersetzt. Transparenz/korrekte
Einbettung dieses Logos und die kanonische Quelldatei bleiben ein eigener Politurpunkt.
Dieser Vergleich umfasst keine gerade hochgeladenen entfernten Künstler-/Produktbilder.

### Rechtliche Quellen konsistent, Freigabe offen

Die alte lokale `docs/legal/imprint.md` verwendete noch den vor der dokumentierten Korrektur
gültigen Namensstandard. Sie folgt nun den bereits vorhandenen nativen Defaults und bezeichnet
diese ausdrücklich als lokale Quelle, nicht als nachgewiesen veröffentlichtes Impressum.
Keine historischen Pseudonymzuordnungen oder zusätzliche Steuerkennung ergänzt.
Vor Veröffentlichung bleiben genaue behördliche Schreibweise, aktuelle Kontaktangaben,
Datenschutz-/Medien-/Chat-/KI-Texte, Verbraucherinformationen und Rechnungsfreigabe zu bestätigen.

## Gesamte App: verbindliche nächste Abnahme

Die Tabelle ist eine Arbeitsreihenfolge, kein pauschales Fertigstellungsprotokoll. Bis zur
tatsächlichen nativen Sicht- und Ablaufprüfung bleiben die Bereiche offen. Beide Plattformen
benötigen eigene Aufnahmen; gleiche Tokens sind kein Beleg identischer Darstellung.

| Bereich | Politur und Abnahmekriterium | Stand dieses Durchgangs |
| --- | --- | --- |
| Einstieg / optionales Intro / Home | Kurze Orientierung, Bild-/Logo-Leseflächen, klare Hauptaktion; Unterbrechung ohne Autoplay-Rückkehr | Bestehender Stand, neue Sichtprüfung offen |
| Musik / Künstler / Video | Echte Bilder, eindeutige Auswahl, übersichtliche Werklisten, Rückweg und Playerstatus | Gemeinsame Bildzustände bearbeitet; Ablauf-/Sichtprüfung offen |
| Studio | Studiozugang auffindbar, Angebote/Leistungsrollen verständlich, Kontaktabschluss erreichbar | Fotoraum bei fehlendem Bild, Cinema-Typografie und Lichtkante angeglichen; native Abnahme offen |
| Shop / Produkt | Farbbild und Größe passend zur Auswahl, vollständiger Druck, Preis und Verfügbarkeit verständlich | Kuratierte Bilder bearbeitet; Varianten-/Zoomprüfung offen |
| Warenkorb / Zahlung / Bestellungen | Summen, Wiederaufnahme und echter Zahlungsstatus; kein kosmetisches Erfolgsversprechen | Bestehende Zahlungsnachweise separat, Anbieterabnahme offen |
| Nutzerchat / Support | Liste direkt verständlich, echte Verbindungszustände, Entwürfe und Rückwege erhalten | Statusaktionen, Zeilen und Leer-/Suchhinweise sowie Supporttexte in DE/EN bearbeitet; native Abnahme offen |
| KI / Agent / Werkzeuge | Chat im Vordergrund, optionale Werkzeuge, klare Eingaben, verständliche Budget-/Fehlerzustände | Gemeinsame Statusaktionen verbessert; eigener Detaildurchgang offen |
| Profil / Einstellungen / Onboarding | Kontoaktionen leicht auffindbar, geführter optionaler Einstieg, große Schrift | Neue Einzelprüfung offen |
| Owner / Admin | Entwurf vs. gespeicherter Wert, Rechte-/Kontowechsel, private Kosten getrennt | Gemeinsame Statusaktionen verbessert; individuelle Editorabnahme offen |
| Store / rechtliche Angaben | Tatsächlicher Kandidat, repräsentative Inhalte, DE/EN-Copy, neue native Aufnahmen | Entwurf vorhanden, keine neuen Aufnahmen oder Veröffentlichung |

## Umgang mit den noch laufenden Uploads

1. Komponenten jetzt mit dem vorhandenen Material polieren, nicht auf einen vermeintlich
   endgültigen Katalog warten. Keine neue Bildzuordnung aus ähnlich klingenden Namen ableiten.
2. Vor Aufnahmen einen konkreten Katalogstand dokumentieren: sichtbare Kategorien, Artists,
   Titel, Varianten, Bildquellen und fehlende Dateien. Laufende/unvollständige Uploads benennen.
3. Native Darstellung mit kurzen/längeren Namen, fehlendem Bild, Hell/Dunkel, großer Schrift
   und reduzierter Bewegung abnehmen. Screens ohne ausreichendes Material nicht fingieren.
4. Nach finalen Uploads nur betroffene Ansichten und Bildauswahlen erneut prüfen. Storebilder
   erst aus dem tatsächlichen freigegebenen Kandidaten erstellen, nicht aus alten SkyOS-Aufnahmen.
5. Neue Kandidatenidentität und Installation/Uploads/Veröffentlichung separat freigeben.

## Nachweise und Grenzen

Neun gezielte Quellguards und Syntaxparsing der drei geänderten Swiftdateien liefen erfolgreich
durch. Das sind statische Nachweise, keine nativen Layout-, Accessibility-, Performance- oder
Funktionsprüfungen. Der erste Android-Compileversuch scheiterte vor dem Quellcompiler: Der
Gradle-Wrapper versuchte seine fehlende Laufzeit trotz `--offline` herunterzuladen und brach
mit `SocketException: Broken pipe` ab. Ein zweiter Versuch verwendete die vorhandene
Yotta-Gradle-Laufzeit direkt, scheiterte aber beim Configuration-Cache-Keystore vor der
Quellkompilierung. Der dritte Versuch umging nur den Configuration Cache per CLI, ohne
den Keystore oder globale Einstellungen zu ändern. Er endete nach 8 min 41 s ebenfalls vor
der Appkompilierung: `org.gradle.toolchains.foojay-resolver-convention:1.0.0` ist im
verwendeten Offline-Cache nicht verfügbar (`settings.gradle.kts:8`). Der Pluginvertrag wurde
nicht entfernt oder mit einer Attrappe ersetzt. Kein erfolgreicher Android-Build; zuerst die
lokale Werkzeug-/Abhängigkeitsbasis wiederherstellen, dann erneut kompilieren. Keine neue
Installations-, Store- oder Releasefreigabe aus diesen statischen Nachweisen ableiten.
Keine funktionalen Testsuiten, Geräte-/Simulatorläufe oder neuen Screenshots in diesem Schritt.

Weitere Unterlagen:

- [Store-Refresh](../release/store-refresh-2026-11-27.md)
- [Release-/Zahlungsnachweise](../release/local-payment-flows-2026-11-22.md)
- [Identität und Produktionsrollen](../legal-identity-and-production-boundaries-2026-10-24.md)
