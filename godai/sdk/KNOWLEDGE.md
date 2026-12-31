# Lokales Wissen · GODAI SDK 1.0.0-RC.1

Stand 30.12.2026. Für eine Faktenanzeige, die zwingend einen lokalen Nachweis
benötigt, ist `ground` der vorgesehene Einstieg. Bei fehlender Quelle bleibt der
Text leer. In der Oberfläche kann dann „Dazu habe ich keinen lokalen Beleg“ stehen.
Eine nachgeschaltete Modellfrage würde diese Einschränkung aufheben.

## Eingebaute Quellen

| ID | Revision | Inhalt und Herkunft |
| --- | --- | --- |
| native/reference.hpp | 2026-12-30.1 | [Lokale Kopie des GODAI-Glossars](vendor/rules/reference.hpp) mit ausgewählten Hauptstädten, Elementsymbolen und Vielecken |
| sdk/solar-system | 2026-12-30.1 | [Redaktionelle SDK-Tabelle](src/knowledge.hpp) mit acht Planeten in Reihenfolge von der Sonne aus, deutschen und englischen Namen sowie dem Beinamen Roter Planet |

Die zweite Quelle ergänzt das lokale Glossar um die zuvor beobachteten Fehler bei
Mars und Merkur. Beide Quellen sind lokale redaktionelle Angaben ohne externe
Faktenprüfung. „reference“ belegt die Übereinstimmung mit dem genannten Stand.
Es gibt keine Garantie für Aktualität oder sachliche Richtigkeit. Die Abfrage
erkennt feste Satzmuster, keine beliebigen Umschreibungen. Ein unbekanntes Muster
und eine fehlende Angabe ergeben beide noMatch.

Die [Prüfsummen](checks/knowledge.sha256) binden den lokalen Prüflauf an den
Quellstand und den Prüfkatalog. Vor einer Änderung die Werte fachlich prüfen,
Revision der Quelle erhöhen und das Manifest bewusst aktualisieren. Die Prüfsummen
sind keine digitale Signatur. Es gibt keinen Netzwerkabruf oder Update-Dienst.

## Verwendung

```swift
let answer = Godai.ground("Wie heißt der rote Planet?")
if answer.status == .ok && answer.evidence == .reference {
    // answer.text = Mars, answer.source = sdk/solar-system
    // answer.revision = 2026-12-30.1
}
```

```kotlin
val answer = Godai.ground("Which planet is closest to the Sun?")
if (answer.status == Godai.Status.NO_MATCH) {
    // Kein lokaler Beleg. Keine automatische Weiterleitung.
}
```

In Swift und Kotlin ist der direkte Aufruf die ausdrückliche Auswahl des lokalen
Glossars. In C++ benötigt Session::ground zusätzlich allowGlossary. Bei einem
Treffer in der normalen Glossarabfrage wird ebenfalls die Quellenrevision geliefert.
resolveWithEngine darf nach einem Fehltreffer bei entsprechender Freigabe zur
Engine wechseln. ask bleibt ein direkter Modellaufruf. Weder ask noch
resolveWithEngine erzwingen eine Quellenbindung.

## Mehrere lokale Tabellen vergleichen (C++)

```cpp
#include <godai/sdk.hpp>
using namespace godai::sdk;
PrivatePermissions permissions;
permissions.allowCatalog = true;
Session s(Model::chi, permissions, {
    {"manual", "r4", {{"delivery", "ProRes"}}},
    {"sheet",  "r9", {{"delivery", "DNxHR"}}}
});
auto finding = s.groundFrom({"delivery"}, {{"manual","r4"}, {"sheet","r9"}});
s.close();
// Status::conflict, Evidence::contradiction, leerer Text und zwei Quellen.
```

Der Host wählt vorab nur freigegebene öffentliche Tabellen. Das SDK übernimmt keine
Chats oder Projektdateien. Die Quelle ist pro Sitzung unveränderlich. Jede Auswahl
benennt 1 bis 16 eindeutige Tabellen samt erwarteter Revision. Die Revision ist eine
vom Host gepflegte Kennung und keine Echtheitsprüfung des Inhalts. Ein fehlender
Schlüssel in einer gültigen Tabelle zählt weder als Bestätigung noch als Widerspruch.

| Ergebnis | Bedeutung |
| --- | --- |
| ok / reference | Mindestens ein Treffer. Alle gefundenen Werte sind bytegleich. |
| noMatch / insufficient | Kein Treffer in den ausgewählten Tabellen. |
| conflict / contradiction | Verschiedene Werte, auch bei einer Mehrheit von zwei gegen eins. |
| sourceUnavailable | Mindestens eine angeforderte Tabelle oder Revision fehlt. Keine Teilantwort. |
| invalidInput | Leere oder doppelte Auswahl, ungültiger Schlüssel oder überschrittenes Auswahllimit. |
| invalidCatalog | Fehlerhafte Tabelle, zum Beispiel doppelte Schlüssel. |

Nur ok gibt einen Wert zurück. Bei ok und conflict enthält citations die Namen und
Revisionen aller passenden Tabellen. Unterschiedliche Schreibweisen, Einheiten oder
Synonyme gelten als verschiedene Werte. Konflikt ist hier ein Datenunterschied,
kein logischer Beweis, welche Angabe stimmt. Eigene Tabellen sind nur über C++
verfügbar. Der getrennte Filmprüfpfad erhält keinen Zugriff.
