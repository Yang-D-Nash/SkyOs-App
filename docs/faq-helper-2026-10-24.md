# FAQ-Helfer und gemeinsamer Bot-Wissenskern

Stand 24.10.2026. 15 kuratierte deutsche Fragen, Einstieg/Konto/Chat/Planung/KI & Abo/
Shop/Musik/Film/Teilen. Keine rechtliche oder vollständige inhaltliche Freigabe.
Keine Installation, kein Deploy, keine Firebase-/Activepieces-/KI-Anfrage zum Antworten.

## Warum nicht ein weiterer bezahlter Bot?

Ein bestehender FAQ-Kern ist bereits im generativen Bot vorhanden, aber seine
Standardtexte waren historisch, teilweise mit ungeprüften Betreiber-/Produktangaben.
Der Default ist durch einen gemeinsamen versionierten Katalog ersetzt. Neue
FAQ-Oberfläche ruft kein Modell auf: lokale Suche schlägt Fragen vor; der Nutzer
öffnet bewusst eine passende Antwort. Das ist ein transparenter FAQ-Helfer, keine
vorgetäuschte generative Unterhaltung und kein persönlicher Kontoagent.

## Nutzersicht

iOS: KI → App-Hilfe, Chats → FAQ-Helfer und vorhandene Support-E-Mail-Anfrage →
App-Hilfe. Android: KI-Oberfläche/App-Hilfe inklusive eingebettetem Sessionkopf.
Kein zusätzliches Abo und kein zusätzlicher Modellverbrauch für diese lokale Hilfe.
Vorgelagerte Zugangsgrenzen der KI-Ansicht bleiben unverändert; alternative
Hilfe-/Supporteinstiege sind deshalb wichtig. Suche wird nicht hochgeladen.

Antworten aufklappbar, gut umbrechend, selektierbar. iOS erlaubt Teilen des Texts mit
Wissensstand; Android bietet ebenfalls Systemteilen, selektierbaren Text und E-Mail-Übergabe. Kein
vollständiger Share-/Lokalisierungsparitätsnachweis. Fehlender Treffer bietet Kontakt
statt eine erfundene Antwort. Suchtreffer sind Stichwortvorschläge, keine semantisch
gesicherte Interpretation der Nutzerfrage.

FAQ erklärt insbesondere, dass privater Chat kein KI-Abo braucht, derzeit nicht E2EE
ist und manuell aktualisiert; erinnert an Kontingente, Mitteilungsberechtigungen und
Bestell-/Abo-Support. Supporttickets sind noch nicht freigeschaltet; kein 24/7-
Liveversprechen. Keine Versand-/Erstattungs-/Zahlungs- oder Preisbestätigung.
Keine Zuordnung fremder Artists aus Namensgleichheit. Keine Blank-Zivilidentität.

## Technischer Vertrag

Kanonisch: functions/src/help/app-faq.json, Version 2026-10-24.1. Geprüfte Einträge
mit stabiler ID, Kategorie, Frage, Antwort, Suchwörtern. Native Ausgaben werden durch
scripts/generate_app_faq.mjs mechanisch generiert (Swift/Kotlin), --check erkennt Drift.
Native UI bleibt getrennt von Daten. Keine neuen Abhängigkeiten oder Cloudlistener.

functions/src/help/faq-knowledge.js baut denselben Katalog in den Default-KI-FAQ-
Kontext. Bestehende gespeicherte Prompt-/Ownerknowledge-Einstellungen können den
Default weiterhin überschreiben und müssen separat geprüft werden. Eine Frage im
generativen KI-Chat verbraucht weiterhin KI; nur die explizite App-Hilfe ist lokal.
Die FAQ ändert weder Abos noch Berechtigungen oder persönliche Datensätze.

Die Offlinefassung aktualisiert sich aktuell mit einem nativen Appupdate; Backend-
Default mit separatem Functionsrollout. Bestehende Owner-Promptverwaltung ist kein
CRUD für diesen neuen Offlinekatalog. Für späteres redaktionelles Livewissen braucht
es einen öffentlichen erlaubnisbegrenzten Katalog, Ownerrevision/Freigabe, Cache,
Gültigkeits-/Quellprüfung und klaren Aktualitätsstatus. Kein pauschales Ausliefern
privaten Ownerwissens an alle Nutzer.

## Verifikation

Generator-Driftprüfung, eigener statischer Offline-/Quellenvertrag, Backendsyntax
und native Kompilierungen. Keine zusätzlichen funktionalen FAQ-Tests ohne neue
Betreiberfreigabe; die frühere Testfreigabe betraf gezielt Chat/Support. Keine echte
KI/Provider-/Nachrichtenaktivität. Visuelle Geräteabnahme/große Schrift/Tastatur und
Mehrsprachigkeit bleiben offen; deutsche Erstfassung ehrlich ausweisen.

iOS-Debug-Gerätebuild und Android-Debug-Kotlin-Kompilierung erfolgreich. Kein
Nachweis der Darstellung aus einem bloß erfolgreichen Build.
