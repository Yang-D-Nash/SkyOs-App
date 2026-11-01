# Skydown: Gesamtumfang statt isolierter Detailpässe

Stand: 01.11.2026. Verbindlicher Arbeitsumfang, keine Fertig- oder Releasefreigabe.

## Ergebnis

Die gesamte App gehört zum Auftrag: Marke, Bedienung, Zustände, Rückwege, Barrierefreiheit und Wartbarkeit auf beiden Plattformen. Kleine Komponentenpakete sind Umsetzungsschritte, keine abgeschlossene Modernisierung. Der Experience-Masterplan bleibt die Gestaltungsgrundlage; diese Liste macht die verbleibende Lieferung explizit.

## Acht zusammenhängende Pakete

| Paket | Umfasst | Noch erforderliche Abnahme |
| --- | --- | --- |
| Ankommen | Launch, Einstieg, Home, Anmeldung/Registrierung, Hauptnavigation, optionale Tour | Nutzbare erste Aktion, Gast-/Kontofluss, kein erzwungener Film, keine überdeckten Steuerelemente, sinnvolle Rückkehr |
| Musik | Einstieg, Suche, Künstler, Werk, kompakte Wiedergabe | Auswahl und Hörposition erhalten; Pause, Fehler und Laden unterscheiden; keine konkurrierenden Player |
| Film und Netzwerk | Videoauswahl, Kategorien, Player, Credits, Kollaborationen | Entfernte Inhalte ehrlich behandeln; Kontext und Filter beim Zurück erhalten; keine falschen Künstlerzuordnungen |
| Pieces und Kauf | Katalog, Varianten, Größenhilfe, Menge, Warenkorb, Checkout, Bestellungen | Jede angebotene Variante bedienbar; passende Bilder oder ehrlicher Hinweis; Abbruch und unklare Zahlung sicher fortsetzen |
| Kommunikation | Chatliste, Gespräch, Support, Meldung/Blockierung, Benachrichtigungen | Entwurf und Verlauf bei Reconnect; zugänglicher Composer; keine erfundene Online-/Push-/Zustellbestätigung |
| KI und Aufgaben | Chat, Verlauf, Agent, Workflows, Kontingente und Hilfe | Klarer Nutzen statt Technikmenü; Vorschlag, Bestätigung und tatsächliche Ausführung trennen; Budgetfehler verständlich |
| Studio und Kontakt | Leistungen, NICMA, Arbeiten, Kalkulator, Anfragen, Socialziele | Verantwortlichkeiten und nächster Schritt erkennbar; Kalkulation transparent; Anfrage nicht als gebuchten Termin ausgeben |
| Konto und Betrieb | Profil/Galerie, Einstellungen, Datenschutz/Impressum, Ownereditoren, Rollen, Abos/Restore, Briefing, Kosten | Rechte-/Kontowechsel absichern; private Kosten privat halten; Konflikt und fehlende Messwerte sichtbar statt falschem Erfolg/Null |

Alle Pakete sind offen, bis ihre jeweiligen Nachweise vorliegen. Bereits kompilierte Einzelverbesserungen sind in der Umsetzungsliste dokumentiert, ersetzen diese Abnahme aber nicht.

## Gemeinsame Grundlage für alle Pakete

1. **Drei Flächenrollen:** Filmische Bühne für Marke und tatsächliche Arbeiten; ruhige Leseflächen für Nachrichten/Zustände; präzise Arbeitsflächen für Eingabe und Ownerpflege. Nicht jeder Screen wird zur gleichen Fotokarte.
2. **Interaktionen:** Erkennbarer Hauptzweck, native Berührung und Abbruch, eindeutige Auswahl, keine zusätzliche Geste über vorhandenem Button. Bewegung erklärt Übergänge, nicht eine künstliche Aktivität.
3. **Zustandsvertrag:** Start, Laden, leer, Inhalt, Fehler, Wiederholung, gesperrt, Erfolg und Rückkehr nach Unterbrechung je Fähigkeit prüfen. Erfolg erst nach fachlicher Bestätigung.
4. **Lesbarkeit:** Skalierende Schrift, umbrochene Labels, ausreichende Touchflächen, Tastatur-/Screenreaderbedienung, Hell/Dunkel sowie reduzierte Bewegung/Transparenz prüfen. Farbton allein erklärt keinen Status.
5. **Technik:** Bestehende SwiftUI-/Compose-/KMP-Grenzen; gemeinsame Tokens statt Kopien von Geschäftsregeln. Kein neuer Player/Listener/Modellaufruf für Dekoration. Keine kostenpflichtige Infrastruktur durch Designarbeit.

## In diesem Gesamtpaket tatsächlich geändert

- Android bekommt eine explizite ruhige Panelrolle neben der bisherigen filmischen Rolle. Standard bleibt filmisch; öffentliche Szenen werden nicht pauschal entkräftet.
- Die gemeinsame Android-Statuskomponente nutzt jetzt ruhige Leseflächen wie ihr iOS-Gegenstück. Die Quellsuche findet 79 Vorkommen inklusive Definition, verteilt u. a. auf Profil, Support, KI, Shop, Mitteilungen und Ownereditoren. Das ist Reichweite einer gemeinsamen Komponente, keine Abnahme von 79 Bildschirmzuständen.
- Gemeinsame Android-Eingaben erhalten ruhige Flächen, durchgehende Fokus-/Fehlerkontur statt einer teilweise farbigen Dekorkante und umbrechende Standardlabels. Native Editable-Text-Semantik bleibt erhalten; vorhandener Labeltext und tatsächlicher Fehlertext werden zusätzlich zugänglich gemacht. Die Komponente kommt in 28 UI-Quelldateien inklusive Definition vor.
- Supportanfragen werden auf beiden Plattformen als ruhige Arbeitsflächen behandelt; die lokale Kontakt-/Adresssicherung im Android-Warenkorb ebenfalls. Fachaktionen und Speicherung bleiben unverändert.

## Was noch nicht nachgewiesen ist

Keine neue Vollsichtung jeder einzelnen View, kein visueller Vollabgleich aller Screens, keine neue native End-to-End-, Screenreader-, Kontrast- oder GPU-Messung. Androids neue Quiet-Rolle implementiert nicht automatisch das iOS-Systemverhalten für erhöhten Kontrast/Reduce Transparency. Hartcodierte Texte und Legacy-Wurzeln bleiben eigene Arbeitspakete. Diese Punkte werden nicht durch einen grünen Quellguard geschlossen.

## Arbeits- und Freigaberegel

Lokal auf Yotta/main, Änderungen des Owners erhalten. Pro Paket tatsächliche Änderungen, Kompilierung, erlaubte statische Prüfungen und Restpunkte dokumentieren. Neue funktionale Tests nur nach entsprechender Freigabe. Installation, Commit/Push, Store- und Serveränderungen bleiben außerhalb dieses Auftragsstands.

Nachweise und aktueller Gerätestand: [Umsetzungsliste](../modernization-execution-checklist.md). Gestaltungsgrundlage: [Experience-Masterplan](SKYDOWN_EXPERIENCE_MASTERPLAN_2026-11-01.md).
