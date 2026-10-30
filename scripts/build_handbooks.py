"""Reproducible local PDF guides. No cloud access; public help has no account data."""
import json
from pathlib import Path
from xml.sax.saxutils import escape
from reportlab.platypus import SimpleDocTemplate, Paragraph, PageBreak
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.colors import HexColor
from reportlab.lib.pagesizes import A4

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "output/pdf"
FAQ = json.loads((ROOT / "functions/src/help/app-faq.json").read_text())
ENTRIES = {item["id"]: item for item in FAQ["entries"]}
styles = getSampleStyleSheet()
styles.add(ParagraphStyle(name="BookTitle", fontName="Helvetica-Bold", fontSize=28, leading=33, textColor=HexColor("#112938"), spaceAfter=18))
styles.add(ParagraphStyle(name="Chapter", fontName="Helvetica-Bold", fontSize=17, leading=22, textColor=HexColor("#146C75"), spaceBefore=14, spaceAfter=12))
styles.add(ParagraphStyle(name="Copy", fontName="Helvetica", fontSize=11, leading=16, spaceAfter=12))
styles.add(ParagraphStyle(name="Eyebrow", fontName="Helvetica-Bold", fontSize=9, leading=14, textColor=HexColor("#146C75"), spaceAfter=12))

def faq(ids):
    return [(ENTRIES[key]["question"], ENTRIES[key]["answer"]) for key in ids]

BOOKS = {
 "22kydwn-nutzerhandbuch.pdf": ("Dein Einstieg", "NUTZERHANDBUCH", [
  ("Eine Welt. Mehrere Wege.", faq(["world", "music", "login"])),
  ("Ideen und Alltag", faq(["ai_start", "planning", "ai_limits"])),
  ("Kontakt und Hinweise", faq(["chat", "push", "chat_privacy"])),
  ("Merch und Hilfe", faq(["shop", "tracking", "orders"]) + [("Hilfe wiederfinden", "App kennenlernen ist unter Einstellungen und in der App-Hilfe aufrufbar. Die Tour und FAQ funktionieren offline, ohne KI-Aufruf. Support: skydownent@gmail.com. Keine Passwörter oder Zugangscodes senden.")])
 ]),
 "22kydwn-owner-handbuch.pdf": ("Dein Betrieb", "OWNER-HANDBUCH - INTERN", [
  ("Verantwortung und Freigabe", [
   ("Was du steuerst", "Katalog, angebotene Varianten und Shopöffnung liegen beim berechtigten Owner. Änderungen an Preis, Bild oder Verfügbarkeit erst nach gespeicherter Serverbestätigung als übernommen behandeln. Archivieren ist sicherer als blindes Löschen bestehender Referenzen."),
   ("Was nicht automatisch passiert", "Das Geschäftsmodell ist eigener Firebase-Shop plus manuelle PODpartner-Bestellung. Ein Kundenkauf bestellt nicht automatisch beim Lieferanten. Auch der Statuspicker bezahlt oder produziert nichts."),
   ("Vor dem Öffnen", "Verkaufsfähige Varianten, tatsächliche Einkaufskosten, Versand, Zahlungsgebühren, Rückerstattungsreserve und rechtliche Pflichtangaben kontrollieren. Dieses Handbuch erklärt Bedienung; es bestätigt keine steuerliche oder rechtliche Vollständigkeit.")]),
  ("Eine bezahlte Bestellung bearbeiten", [
   ("1 - Zahlung zuerst prüfen", "Die bestätigte Serverzahlung ist maßgeblich, nicht ein Browser-Erfolgsbild. Bei unklarer Zahlung nicht erneut kassieren oder vorschnell produzieren. Bestellreferenz für Rückfragen festhalten."),
   ("2 - Extern bestellen", "Die gewählten Varianten bei PODpartner prüfen und selbst bestellen. Danach dessen eindeutige Bestellnummer in der manuellen Abwicklung dokumentieren. Die vorhandene Zuordnung nicht für eine andere Bestellung wiederverwenden."),
   ("3 - Fortschritt speichern", "Vorbereitung > Produktion veranlasst > Versandt > Abgeschlossen. Nur aktuelle oder nächste Stufe sind auswählbar. Entwurf prüfen und explizit speichern. Ein Revisionskonflikt erfordert Neuladen statt Überschreiben.")]),
  ("Versand und private Kosten", [
   ("Sendung pflegen", "Versanddienstleister optional auswählen, Sendungsnummer und optionalen HTTPS-Link eintragen. Versand und Abschluss benötigen eine Sendungsnummer. Erst Speichern verändert den Kundenstand. Die Tracking-Website ist extern; es gibt keinen automatischen Carrierabgleich."),
   ("Kosten bleiben intern", "Private Kostenfelder lassen sich aufklappen. Leer bedeutet unbekannt, 0 ausdrücklich keine Kosten. Lieferantenwährung erhalten; keine unbestätigte Währungsumrechnung. Diese Daten und die Lieferantenreferenz gehören nicht in kundenlesbare Dokumente."),
   ("Abgeschlossen ist kein Zustellbeweis", "Der manuell gepflegte Bearbeitungsabschluss ersetzt keine Zustellbestätigung. Bei falschen Versanddaten vorhandenen Stand korrigieren, nicht eine zweite Bestellung erzeugen.")]),
  ("Hinweise und Störungen", [
   ("Push und Rechnung trennen", "Bestellhinweise ergänzen den Fachverlauf; Bestätigung und Rechnung sind separate Prozesse. Providerannahme beweist keinen Geräteempfang. Neue Kollektionen senden keine automatische Werbung."),
   ("Keine klare Speicherantwort", "Zuerst den gespeicherten Serverstand neu laden und Historie vergleichen. Keinen neuen POD-Auftrag und keine zweite Zahlung aus einem Netzwerkfehler ableiten."),
   ("Briefing und Teilen", "Privates Briefing enthält Betriebsinformationen. Teamtexte nur ausdrücklich freigegeben teilen. WhatsApp-Text bleibt eine Momentaufnahme. Fehlende Billingdaten sind unbekannt, nicht 0 Euro. Zustellfehler und volle Kontingente brauchen einen Betreiberprozess.")])
 ]),
 "22kydwn-technik-handbuch.pdf": ("System und Rollout", "ENTWICKLERHANDBUCH - INTERN", [
  ("Architektur statt Zusatzplattform", [
   ("Schichten", "Native SwiftUI- und Compose-Oberflächen binden State. Repositories und Plattformadapter besitzen Firebase- und OSzugriff. Backendmodule trennen Ereignisse, Zugriffsprüfung, API, Versand und Bereinigung. Keine neue Geschäftslogik in index.js."),
   ("Ein Inhaltskatalog", "functions/src/help/app-faq.json ist die gepflegte Hilfequelle. generate_app_faq.mjs erzeugt beide nativen Kataloge; quickStart referenziert deren IDs. Die Tour verwendet dieselben Antworten statt eigener Textkopien."),
   ("Bewegung", "Native Übergänge statt neuer Animationsbibliothek. iOS berücksichtigt Reduce Motion; Compose nutzt Plattform-Animationsskalierung. Keine automatisch startenden Videos, Permissiondialoge oder KI-Anfragen im Onboarding.")]),
  ("Vertrauensgrenzen", [
   ("Serverautorität", "Zahlungszustand und fachlicher Fortschritt stammen vom autorisierten Server. Versionsgebundene Präferenzen, Eigentümerprüfung, App Check und kontogebundene Antworten bleiben maßgeblich."),
   ("Dispatch", "Stabile Ereignis-ID, atomare Inbox/Jobanlage, transaktionaler Claim und begrenzter Fanout reduzieren Duplikate. Genau-einmal-Zustellung über Firestore und Provider wird nicht garantiert. Unklare Providerantworten nicht blind wiederholen."),
   ("Token und Privatsphäre", "Installation und Generation schützen Kontowechsel/Logout; maximal drei aktive Geräte je Konto. Alte Reminder müssen die neue Tokenautorität beachten. Lockscreen bleibt neutral; der Chat ist nicht Ende-zu-Ende-verschlüsselt.")]),
  ("Gezielt veröffentlichen", [
   ("Vorbereitung", "Nur dokumentierten Commitumfang veröffentlichen. Im Arbeitsverzeichnis können ältere KI- und Versionsänderungen liegen. Targetliste, Projekt, Region, env- und Runtimegate vor dem Schreiben prüfen; keine blinde Gesamtauslieferung."),
   ("Server vor Client", "Notificationexports, manuelle Versandfunktion, erforderliche bestehende Reminder-/Löschpfade und benötigten Index gezielt abgleichen. Neue Carrierfelder benötigen den neuen Server. Appcode kommt erst mit gesondertem Storeupdate auf Geräte."),
   ("Betrieb", "Beide Freigaben NOTIFICATIONS_V1_ENABLED und notificationsV1.enabled sowie Kategorien/Limits gelten. Bei Problemen Versand pausieren, Jobs nicht blind replayen. Keine Billing-Abschaltung als vermeintlich harmlose Rücknahme.")]),
  ("Nachweise richtig lesen", [
   ("Vorhandene Belege", "Checkpoint d26d234: 8 lokale und 27 Emulatorprüfungen bestanden. Native Builds und statische Grenzen sind separat dokumentiert. Ein grüner Emulator ist kein Live-IAM- oder Zahlungsnachweis."),
   ("Abnahme", "Die Geräteabnahme übernimmt der Owner. Frühere eigene Tests sind kein technischer Nachweis für später hinzugefügte UI oder Providerzustände. Nicht als 1:1- oder Fehlerfreiheitsgarantie verkaufen."),
   ("Reproduzieren", "node scripts/check_device_free_quality.mjs; node scripts/generate_app_faq.mjs --check. Funktionale Tests nur im freigegebenen Umfang. PDFs: scripts/build_handbooks.py. Backend-/Storestand getrennt im Rolloutprotokoll festhalten.")])
 ]),
 "22kydwn-kosten-handbuch.pdf": ("Kosten ohne Nebel", "KOSTEN & FIREBASE - INTERN", [
  ("Deine Kostenlandkarte", [
   ("Nicht alles ist KI", "Firestore liest und schreibt Dokumente; Listener, Regelprüfungen, Indexabfragen, Speicherung und Löschungen können abrechnungsrelevant sein. Storage betrifft gespeicherte Medien, Abrufe, Operationen und Datenübertragung. Functions/Cloud Run betreffen Aufrufe, CPU, Arbeitsspeicher und Laufzeit."),
   ("Weitere Dienste", "Cloud Build und Artifact Registry entstehen beim Bauen/Bereitstellen; Logging, Eventarc und Scheduler sind eigene Positionen. Auth kann je nach Anmeldeart und Tarif relevant sein, insbesondere SMS. Realtime Database ist ein anderes Produkt als Firestore - nicht pauschal doppelt addieren, sondern tatsächliche Nutzung prüfen."),
   ("Zusätzliche Anbieter", "Modellaufrufe, Maildienst, Zahlungsgebühren, Storegebühren und Activepieces sind nicht automatisch in Firebase enthalten. FCM-Transport ist kostenlos; seine Funktions-, Datenbank- und Logwege sind dadurch nicht kostenlos. Quellen: firebase.google.com/pricing.")]),
  ("Nutzung verstehen", [
   ("Chats", "Ein Gesprächsfenster und eine neue Nachricht können mehrere DBzugriffe verursachen: Nachricht, Chatmetadaten, Rechte, Inbox, Job, Geräte und Kontingente. Mehrere Geräte erhöhen den Fanout. Listener-Neuverbindungen können erneut Reads verursachen. Wenige Nachrichten sind deshalb nicht gleich wenige Datenbankoperationen."),
   ("Medien und Shop", "Ein kleines Thumbnail ist günstiger zu übertragen als ein großes Original. Wiederholtes Laden, lange Feeds und unnötige Livebeobachter vermeiden. Beim Shop entstehen Katalog-/Bestellzugriffe, private Abwicklungswrites und optional Benachrichtigungsjobs. Private Kostenänderungen schreiben nicht unnötig das öffentliche Bestelldokument."),
   ("Rechenbeispiel, keine Europrognose", "100 Personen laden je 20 Dokumente: mindestens 2.000 dokumentbezogene Lesevorgänge in diesem vereinfachten Beispiel. Weitere Regeln, Indexreads und Listenerereignisse fehlen darin. Euro erst aus Region, Tarif, Freikontingent und echtem Verbrauch berechnen. Quelle: firebase.google.com/docs/firestore/pricing.")]),
  ("KI-Budget ist keine Rechnungssperre", [
   ("Reservierung", "Die dokumentierte KI-Textroute reserviert gemeinsam 2 Euro monatlich und 0,03 Euro pro angenommenem Request. Das ergibt höchstens 66 Reservierungen, nicht unbegrenzte KI für jedes Konto. Owner und Team sind eingeschlossen. Andere KI-Routen und Firebasekosten sind damit nicht automatisch gedeckelt."),
   ("Fünf Euro als Ziel", "Der gewünschte Eigenzuschuss von ungefähr 5 Euro ist ein Betreiberziel. Budgetalarme, Schätzungen und Funktionslimits garantieren keine Gesamt-Rechnungsobergrenze. Keine automatische Erhöhung aus Bruttoumsatz. Rückerstattungen, Steuern und Betriebsmittel vor Entwicklungsbudget berücksichtigen."),
   ("Skalierung", "20 oder 10.000 Nutzer sagen allein wenig: aktive Minuten, geladene Medien, Nachrichten, Gerätezahl und KI-Antwortlänge bestimmen den Verbrauch. Zuerst messen, danach Kontingente kontrolliert ändern. Keine falsche Zusage kostenloser unbegrenzter Nutzung.")]),
  ("Warum im Briefing Kosten fehlen", [
   ("Beobachtung am 30.10.2026", "Die reine Metadatenprüfung zeigte: Projektabrechnung aktiv, aber keine BigQuery-Datasets im geprüften Projekt sichtbar. Das beweist nicht, dass es in keinem anderen Projekt einen Export gibt. Der Briefingcode erwartet systemMetrics/projectBilling_YYYY-MM oder adminConfig/projectBillingSnapshot, einschließlich EUR, Zeitraum, Herkunft und Aktualisierungsstand."),
   ("Datenpipeline statt Scraping", "Eine Firebasekonsole ist keine verlässliche Abrechnungs-API. Der belastbare Weg ist ein autorisierter Billingexport oder ein bewusst gepflegter belegter Snapshot, danach begrenzter Import und serverseitiges Briefing. Activepieces kann einen Ablauf auslösen, ersetzt aber keine fehlende Datenquelle. Kein neuer Export wurde ungefragt eingerichtet."),
   ("Verzögerung und Freigabe", "Cloud-Billing-Daten sind verzögert; ein minütlich erzeugtes Briefing macht sie nicht live. BigQuery-Speicher/Abfragen können Kosten verursachen. Vor Einrichtung vorhandenes Exportprojekt, Rechte, Datenmenge und Abfragelimit klären. Quellen: docs.cloud.google.com/billing/docs/how-to/export-data-bigquery und export-data-bigquery-setup. Fehlend bleibt unbekannt, niemals 0 Euro.")])
 ])
}

def text(value):
    return escape(value.replace("—", "-").replace("–", "-").replace("‑", "-"))

def furniture(canvas, doc):
    w, h = A4
    canvas.setFillColor(HexColor("#112938")); canvas.rect(0, h-43, w, 43, fill=1, stroke=0)
    canvas.setFont("Helvetica-Bold", 11); canvas.setFillColor(HexColor("#FFFFFF")); canvas.drawString(46, h-27, "22KYDWN  /  SKYOS")
    canvas.setFillColor(HexColor("#526571")); canvas.setFont("Helvetica", 8)
    canvas.drawString(46, 28, "30.10.2026  |  Dokumentierter Stand, kein Livebericht")
    canvas.drawRightString(w-46, 28, str(doc.page))

def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for filename, (title, audience, chapters) in BOOKS.items():
        story = []
        for index, (heading, sections) in enumerate(chapters):
            if index: story.append(PageBreak())
            story.append(Paragraph(text(audience + "  /  " + str(index+1).zfill(2)), styles["Eyebrow"]))
            story.append(Paragraph(text(title if index == 0 else heading), styles["BookTitle"]))
            if index == 0: story.append(Paragraph(text(heading), styles["Chapter"]))
            for label, body in sections:
                story.append(Paragraph(text(label), styles["Chapter"]))
                story.append(Paragraph(text(body), styles["Copy"]))
        doc = SimpleDocTemplate(str(OUT/filename), pagesize=A4, rightMargin=46, leftMargin=46, topMargin=68, bottomMargin=52,
            title=title, author="22kydwn", subject=audience)
        doc.build(story, onFirstPage=furniture, onLaterPages=furniture)
        print(filename)

if __name__ == "__main__": main()
