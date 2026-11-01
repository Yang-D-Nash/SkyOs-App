# Skydown: räumliche Gestaltung und klare Verbraucherwege

Stand 01.11.2026. Der erste Stand wurde auf ausdrücklichen Wunsch auf „Yang D. Nash“ installiert und gestartet. Der unten dokumentierte Folgepass bleibt wieder ausschließlich lokal; keine erneute Installation oder Veröffentlichung. Visuelle Abnahme bleibt offen.

## Ziel

Wertiger und zusammenhängender wirken, ohne die Bedienung mit weiteren großen Komponenten zu überladen. Tiefe liegt in Bühne, Licht und Material; Eingaben, Chats und Kaufentscheidungen bleiben klar. Die bestehende Merch-Farbgestaltung wird nicht durch eine neue Palette ersetzt.

## Konkret umgesetzt

| Bereich | Änderung | Erhaltene Verantwortung |
| --- | --- | --- |
| Persönlicher Home-Bereich | Drei kurze beschriftete Iconaktionen; kompakte Bereichszähler mit eigenen Symbolen statt langer mehrfach umbrechender Beschriftungen | Vorhandene Erinnerungs-/Aufgaben-/Notizcomposer, Manager, Entwürfe und Speicherregeln |
| Künstlerkatalog | Studiozugang wieder vor Künstler-/Musikinhalt auf beiden Plattformen | Vorhandene getrennte Studio- und Artistziele, Musikauswahl und Playerverantwortung |
| Studio | Eine ungerahmte Foto-/Lichtbühne mit Perspektivlinien, redaktionelle Services statt weiterer gestapelter Preisboxen, kompakte Musik-/Studioauswahl | Echte vorhandene Preise und Kontaktwege; kein automatischer Auftrag. Recording: Yang D. Nash; Mixing/Mastering: Nicma |
| Merchandise | Optische Produktbühne mit Bodenschatten und Lichtwechsel um die unveränderten Bilder; Vergrößern/Verschieben/Reset in der Vollbildansicht | Tatsächliche gewählte Farb-/Bildvariante, Preis, Warenkorb und Checkout unverändert |
| KI | Kompakte Modusauswahl, beschrifteter Workflowzugang, Hilfe/Chatverwaltung als kleine Aktionen, optionale Startideen | Composer, Stop, Verlauf, Agent-/Workflowziele und Touranker |
| KI-Nutzung | Normale Kontingentdetails auf Wunsch; Ausnahmewarnungen, Gründe und Wiederhol-/Resetinformationen bleiben beim Composer sichtbar | Bestehender serverseitiger Kostenschutz; kein neuer Tarif, keine neue Kostenquelle, keine Null-Schätzung |
| Einstellungen | Fünf kurze Iconziele: Profil, Abo, Mitteilungen, Darstellung, Hilfe. Kontoverwaltung optional, Administration getrennt | Profil, Abmelden/Wechsel/Löschbestätigung, rechtliche Inhalte, Support, Bestellungen, Zahlungsmittel und Ownerwerkzeuge |

Neue UI-Texte werden in den zehn vorhandenen Ressourcensprachen gepflegt. Neue Blätter bleiben gezielte native Komponenten; keine zusätzliche Effekt-/3D-/Chatplattform.

## Bewegungs- und Materialregeln

- Schimmer ist kein permanent laufender Effekt: Die Merch-Bühne verschiebt ihr Licht bei einem Bildwechsel in einem endlichen 280-ms-Übergang. Die Produktpixel werden nicht eingefärbt und es werden keine Rückseiten generiert.
- Die Studio-Perspektive ist statische Dekoration hinter dem Inhalt, kein kostenintensiver 3D-Raum oder zusätzlicher Videoplayer.
- Vergrößerung bleibt auf 1–4× begrenzt. Bei Originalgröße gehört horizontales Wischen weiter der Galerie. Bild-/Seitenwechsel und geänderte Ansichtsgröße setzen den Zoom zurück; Schließen und Zoomaktionen selbst werden nicht mittransformiert.
- Native Bewegungseinstellungen werden berücksichtigt. Abnahme von Framezeiten, Gestenkonkurrenz, Lesbarkeit und großer Schrift ist noch erforderlich; Quellcode und Compiler sind kein Messersatz.

## Schutz gegen versteckte Kosten-/Kontofehler

Die entschlackte KI darf Kontingentinformationen nicht entfernen: Die vorhandenen Usage-Cards sind tatsächlich über eine Aktion erreichbar; Ausnahmehinweise bleiben zusätzlich sichtbar. Neue Mitgliedschaftsübergaben werden auf iOS synchron an die ursprüngliche Sitzungs-UUID gebunden, auf Android an Kontorevision, UID und Sitzungsgeneration. Ein verspätetes Schließen einer Ansicht darf keinen alten Mitgliedschaftsintent in einem neuen Konto ausführen. Bestehende Backendautorität und VM-Publikationsgrenzen werden nicht durch die UI ersetzt.

Gesprächslöschung bleibt bestätigt und gegen einen Wechsel der aktuellen Conversation/Sitzung gebunden. Neue Kosten, Preise, Berechtigungen oder Abos werden durch dieses UI-Paket nicht aktiviert.

## Echtes Merch-3D: bewusst noch nicht eingebaut

Die aktuellen Bilder erlauben Bildinspektion und räumliche Inszenierung, aber kein korrektes frei drehbares Kleidungsmodell. Im Projekt wurden keine USDZ-/GLB-/glTF-Modelle gefunden. Apples Quick Look kann echte USDZ-Objekte darstellen; dafür wären geeignete Produktmodelle oder eine zusätzliche Erfassung nötig. Eine Bildserie aus mehreren Winkeln wäre eine weitere Option, aber nicht dasselbe wie ein 3D-Modell. Die neue Bühne behauptet keine Materialbeschaffenheit, Passform oder unsichtbare Produktseite. [Apple Quick Look](https://developer.apple.com/quick-look-gallery/)

Modelfotos können über die bestehenden Produktbilder eingefügt werden. Die aktuelle Bildinspektion erzeugt selbst keine zusätzlichen Downloads oder kostenpflichtige Bildverarbeitung; die bisherigen Bildladewege behalten ihre normalen Infrastrukturkosten.

## Gruppenchats: eigenes Funktionspaket, nicht freigeschaltet

Der bestehende `DirectChat` besitzt einen einzelnen Peer. Handler und Kontolöschungsbereinigung gehen ausdrücklich von zwei Mitgliedern aus. Ein Gruppenbutton ohne neue Verträge würde deshalb unvollständige Nachrichten-, Rechte- und Löschwege anbieten.

Für den nächsten Ausbau sind gemeinsam nötig:

1. Eigene Gruppenidentität, Mitgliedschaften mit nachvollziehbaren Eintritts-/Austrittsrechten und klarer historischer Sichtbarkeit.
2. Begrenzte Teilnehmerzahl und Nachrichtenabfragen, Rollen für Gruppenverwaltung, Einladungen statt stiller Fremdaufnahme.
3. Kosten-/Versandkontingente für Empfänger-Fanout, Deduplizierung, Stummschaltung und Benachrichtigungspräferenzen.
4. Meldung/Blockierung, Verlassen/Entfernen und Kontolöschung ohne Umdeuten des bestehenden Zweierchat-Vertrags.
5. Beide native Oberflächen plus gezielt genehmigte lokale Rules-/Emulatortests vor einer gesonderten Serverfreigabe.

Echtzeit-Listener können pro Dokumentänderung Lesevorgänge verursachen. Viele aktive Gruppenmitglieder verändern daher das Kostenprofil; ein aktueller kleiner Nutzerkreis ist kein garantierter Eurodeckel. Dieser Pass erweitert keine Chatlimits und aktiviert keinen Gruppenversand. [Firestore-Abrechnung](https://firebase.google.com/docs/firestore/pricing)

## Quellen und Einordnung

- [Apple Motion](https://developer.apple.com/design/human-interface-guidelines/motion): kurzes, verständliches, abbrechbares Feedback statt Warteanimationen.
- [Apple Materials](https://developer.apple.com/design/human-interface-guidelines/materials): Material zur visuellen Hierarchie, nicht als Dekor vor allen Inhalten.
- [Android Grafikmodifikatoren](https://developer.android.com/develop/ui/compose/graphics/draw/modifiers): native Zeichenebenen und gecachte Zeichenobjekte; kein Bedarf an einer neuen Effektplattform.
- [Android Mehrfingergesten](https://developer.android.com/develop/ui/compose/touch-input/pointer-input/multi-touch): Transformationen des Bildes, nicht des gesamten Dialogs.

Die konkrete Skydown-Art-Direction ist eine eigene Gestaltungsentscheidung, keine wissenschaftlich belegte Wirkungszusage oder ein erfundener 2027-Standard.

## Abnahme

Source-Gegencheck und Kompilierung werden im Ausführungsprotokoll dokumentiert. Neue funktionale Tests benötigen gemäß Repositoryvertrag erneute passende Zustimmung. Noch offen: native Hell-/Dunkel- und Großschriftansichten, Zoom vs. Seitenwischen/Rotation, Tastatur/Fokus, reale Sitzungswechsel und tatsächliche Kontofunktionen. Der erste Stand dieses Pakets `1.0.7 (10059)` wurde auf „Yang D. Nash“ zur Nutzerabnahme installiert und gestartet; kein Git-Push, Storeupload oder Serverdeployment. Der nachfolgende lokale Folgepass ist darin noch nicht enthalten.

## Folgepass: klare nächste Schritte und Bildinspektion

Dieser Folgepass wurde nach der Geräteübergabe erstellt und noch nicht installiert.

- Studio: Bühne → echte Kontaktwege → Leistungen. Titel und vorhandene Preise bleiben sichtbar; jeweils eine Leistungsbeschreibung lässt sich aufklappen. Lange Biografien starten kompakt und bleiben vollständig über Mehr/Weniger lesbar. Kontakte lösen bestehende Links bzw. die vorhandene YouTube-Ansicht aus, keine Buchung oder Nachricht im Hintergrund.
- KI: Inline-Senden wird während einer Antwort an gleicher Stelle zu Stoppen. Ein nächster Entwurf bleibt editierbar; bestehende ViewModels erfassen/leeren den gesendeten Text zu Beginn und erhalten einen inzwischen neuen Entwurf. Optionen sind während des laufenden Requests gesperrt. Schmale Ansichten/große Schrift erhalten ein breites Eingabefeld mit eigener Aktionszeile. Der erweiterte Editor erklärt seinen bestehenden Neuchat-Pfad ausdrücklich, statt ihn mit dem Fortsetzen des aktuellen Gesprächs zu verwechseln.
- Einstellungen: Bereichsauswahl auch in der App-Bar; Kontexttitel und kurze Erklärung vor dem gewählten Inhalt. Wiederwahl eines Bereichs führt gezielt dorthin. Root-/Rollenwechsel führt auf beiden Plattformen zum Anfang; Rückkehr aus Unteransichten erzwingt nicht mehr ungefragt „Mein Konto“. Die Android-Scrolladressierung hängt zusätzlich an der Sitzungsgeneration und verwirft damit alte Kontopositionen.
- Merch: tatsächlicher Zoomfaktor als Prozentwert, Verkleinern, Vergrößern und Reset mit sinnvollen Zuständen an 1×/4×. Der Wert beschreibt Bildvergrößerung, keinen Ladefortschritt. Das iOS-Elastic-Zoom ist zur gleichen harten Grenze wie auf Android abgeschaltet. Explizite Vorheriges-/Nächstes-Bild-Aktionen stehen außerhalb der transformierten Bildfläche; sie erscheinen nur bei mehreren Bildern. Android übernimmt beim Schließen die betrachtete Bildposition in die Produktgalerie zurück. Die dunkle Android-Galerie verwendet passende helle Texte statt einer möglicherweise dunklen `onPrimary`-Farbe. Nicht geladene/fehlende Bilder werden benannt; Android-Zoomaktionen sind ohne geladenes Bild gesperrt.

Alle neuen Texte sind in den zehn vorhandenen Sprachen enthalten. Kleine neue Controls und Kontextansichten haben eigene Quellenbudgets. Der 200-ms-Bildwechsel respektiert reduzierte Bewegung; Studio-Reveals bleiben auf die betroffenen Inhalte begrenzt. Preise, Varianten, Warenkorb, Budget-/Aboautorität und Backendverträge wurden nicht geändert.

Unabhängiger Source-Gegencheck: Draft-/Stop-Wege, Bildnavigation außerhalb des Zooms und Rückgabe der Bildposition geprüft; dabei erkannte alte Android-Scrollposition und Root-Rückkehrabweichung korrigiert. Das ist kein ausgeführter nativer Interaktions- oder Sicherheitstest.

Prüfungen und Restabnahme: Builds/Detekt/gerätefreie Strukturprüfungen unter `interaction-ux-*` auf der SSD; keine neuen funktionalen Tests ohne erneute passende Zustimmung. Am Gerät noch zu prüfen: Tastatur bei Streaming und nächstem Entwurf, Rotation/Großschrift, Galerie-Paging beim Zoom, Rückkehr zur betrachteten Farbe/Bildposition, Bereichswiederwahl und Kontowechsel. Kein Commit, Git-Push, Deployment oder erneute Installation dieses Folgepasses.
