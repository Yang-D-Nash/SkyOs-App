"""Build the local Skydown offer book. Photos remain in their original locations."""
from io import BytesIO
from pathlib import Path
from xml.sax.saxutils import escape
from PIL import Image, ImageOps
from reportlab.lib.colors import HexColor
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.utils import ImageReader
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen import canvas
from reportlab.platypus import Paragraph

root = Path(__file__).resolve().parents[1]
media = Path.home() / ".cache/skyos-media-review-20261024"
fonts = Path("/System/Library/Fonts/Supplemental")
for name, filename in [("Display", "Georgia.ttf"), ("Text", "Arial.ttf"), ("Label", "Arial Bold.ttf")]:
    pdfmetrics.registerFont(TTFont(name, str(fonts / filename)))
out = root / "output/pdf/Skydown-Angebotsbuch.pdf"
out.parent.mkdir(parents=True, exist_ok=True)
w, h = 595.28, 841.89
c = canvas.Canvas(str(out), pagesize=(w, h), pageCompression=1)
c.setTitle("SKYDOWN | Angebotsbuch")
c.setAuthor("Skydown")
ink, paper, night, light, gold, muted = map(HexColor, ["#191A1B", "#F2EEE6", "#111619", "#F6F1E8", "#D1AB7B", "#55514D"])
pg = 0
chapters = []


def line(s, x, y, size=10, color=ink, font="Text"):
    c.setFont(font, size)
    c.setFillColor(color)
    c.drawString(x, h-y, s)


def para(s, x, y, width, size=12, color=ink, leading=None):
    p = Paragraph(escape(s), ParagraphStyle("copy", fontName="Text", fontSize=size,
                  leading=leading or size*1.42, textColor=color))
    _, height = p.wrap(width, h)
    p.drawOn(c, x, h-y-height)
    return y+height


def rule(y, color=muted):
    c.setStrokeColor(color)
    c.setLineWidth(.45)
    c.line(48, h-y, w-48, h-y)


def photo(file, x, y, width, height, center=(.5,.5)):
    with Image.open(media / file) as source:
        pic = ImageOps.fit(source.convert("RGB"), (round(width*2.6), round(height*2.6)),
                           Image.Resampling.LANCZOS, centering=center)
    encoded = BytesIO()
    pic.save(encoded, format="JPEG", quality=91, optimize=True)
    encoded.seek(0)
    c.drawImage(ImageReader(encoded), x, h-y-height, width, height)


def start(chapter, dark=False):
    global pg
    pg += 1
    c.setFillColor(night if dark else paper)
    c.rect(0, 0, w, h, fill=1, stroke=0)
    if pg > 1:
        key = f"p{pg}"
        c.bookmarkPage(key)
        if chapter not in chapters:
            c.addOutlineEntry(chapter, key)
            chapters.append(chapter)
        fg = gold if dark else muted
        line("SKYDOWN   /   PRODUKTIONEN", 48, 47, 9, fg, "Label")
        line(chapter, 325, 47, 9, fg, "Label")
        rule(61, fg)


def end(dark=False):
    fg = gold if dark else muted
    rule(784, fg)
    line("HAMBURG   /   ANGEBOTSBUCH   /   DEZEMBER 2026", 48, 804, 8, fg, "Label")
    line(f"{pg:02d}", w-64, 804, 9, fg, "Label")
    c.showPage()


def title(s, sub, dark=False):
    size = min(41, 41*(w-96)/pdfmetrics.stringWidth(s, "Display", 41))
    line(s, 48, 124, size, light if dark else ink, "Display")
    para(sub, 49, 146, 487, 12, light if dark else muted)


def offers(rows, y):
    for name, price, description in rows:
        rule(y)
        line(name, 48, y+28, 19, ink, "Display")
        c.setFont("Label", 11)
        c.setFillColor(ink)
        c.drawRightString(w-48, h-y-27, price)
        y = para(description, 48, y+42, w-96, 11) + 22
    assert y <= 776, (pg, y)


def note(label, copy, y, dark=False):
    line(label, 48, y, 10, gold if dark else muted, "Label")
    return para(copy, 48, y+12, w-96, 12, light if dark else ink)


def blocks(items, y, dark=False):
    for label, copy in items:
        y = note(label, copy, y, dark)+34
    assert y-34 < 773, (pg, y)


def palette(colors, y):
    for i, color in enumerate(colors):
        c.setFillColor(HexColor(color))
        c.rect(48+i*62, h-y-32, 54, 32, fill=1, stroke=0)


start("", True)
photo("inlitore-home-draft.jpg", 0, 231, w, 410, (.5,.55))
logo = Path("/Volumes/Yotta/skydown_white_transparent.png")
if logo.is_file():
    with Image.open(logo) as im:
        c.drawImage(ImageReader(im), 48, h-70, 83, 27, preserveAspectRatio=True,
                    anchor="w", mask="auto")
line("SKYDOWN", 45, 154, 78, light, "Label")
line("Angebotsbuch", 49, 208, 38, gold, "Display")
line("PRODUKTIONSSTANDBILD   /   INLITORE", 48, 661, 8, gold, "Label")
line("Hamburg. Vor Ort und auf Distanz.", 48, 707, 24, light, "Display")
para("Musikvideos, Filme für Marken und Postproduktion.", 48, 728, 475, 12, light)
end(True)

start("01   /   LEISTUNGEN")
title("Zwei Wege zum Film", "Ob du noch jemanden für den Dreh brauchst oder dein Material schon fertig ist: Du siehst vorab, welche Leistung du buchst und was du geliefert bekommst.")
photo("embedded-DSC01525.jpg", 48, 223, w-96, 264)
line("AUS DEM SKYDOWN-PRODUKTIONSARCHIV   /   HINTER DEN KULISSEN", 48, 504, 8, muted, "Label")
note("01   DREH VOR ORT", "Skydown kommt mit eigenem Equipment. Gedreht wird bei dir, am Veranstaltungsort oder an einer abgestimmten Wunschlocation. Schnitt und Farbe sind je nach Paket enthalten.", 551)
note("02   SCHNITT & GRADING", "Du oder dein Team filmt. Skydown übernimmt Schnitt, Grading oder beides. Kein Drehtermin, keine Anreise. Die Dateien werden digital übergeben.", 658)
end()

start("02   /   MUSIKVIDEO")
title("Musikvideo", "Vom Performance-Video mit kompaktem Dreh bis zur visuellen Idee mit eigenen Clips für Social Media.")
photo("gtfu-janno-12.jpg", 48, 201, w-96, 207)
line("PRODUKTIONSSTANDBILD   /   SKYDOWN-ARCHIV", 48, 424, 8, muted, "Label")
offers([
    ("Essentials", "990 € brutto", "Bis 3 Std. am Set, ein Drehort. Eine Hauptfassung: Hook, Part, mehrere vereinbarte Parts in einem Clip oder ein komplettes Musikvideo. Beat-Schnitt, abgestimmte Farbe, eine Korrekturrunde."),
    ("Musikvideo + Social", "ab 1.690 € brutto", "Bis 6 Std. am Set, ein Drehort. Ein Musikvideo plus zwei eigenständige Reels, kreatives Grading und zwei Korrekturrunden."),
    ("Konzept", "ab 2.490 € brutto", "Bis 8 Std. am Set, ein Drehort. Bildidee und Shotlist, ein Musikvideo plus zwei Reels, kreatives Grading und zwei Korrekturrunden."),
], 449)
end()

start("02   /   FORMATWAHL", True)
line("Was willst du zeigen?", 48, 131, 43, light, "Display")
para("Bei Essentials wählst du zuerst den Ausschnitt, dann das Format. Die kürzere Laufzeit kann bedeuten, dass mehr Drehzeit für verschiedene Blickwinkel derselben Performance bleibt.", 48, 151, w-96, 12, light)
photo("gtfu-mave-12.jpg", 0, 226, w, 257, (.5,.48))
line("PRODUKTIONSSTANDBILD   /   SKYDOWN-ARCHIV", 48, 502, 8, gold, "Label")
choices = [
    ("HOOK", "Ein Refrain oder eine kurze Schlüsselszene. Gut für einen Release-Teaser oder einen einzelnen Social Clip."),
    ("EIN PART", "Eine zusammenhängende Strophe oder ausgewählte Passage, geschnitten auf die vereinbarte Tonspur."),
    ("MEHRERE PARTS", "Mehrere vorher festgelegte Passagen, auch von verschiedenen Artists. Lieferung als ein gemeinsamer Clip."),
    ("GANZER TRACK", "Ein komplettes Musikvideo mit einem kompakten Performance-Konzept. Keine aufwendige Handlung im Basispaket."),
]
for i, (label, copy) in enumerate(choices):
    x = 48 + (i % 2)*258
    y = 538 + (i // 2)*95
    line(label, x, y, 10, gold, "Label")
    para(copy, x, y+10, 227, 11, light)
para("Eine Hauptfassung: 9:16 für Social oder 16:9 für YouTube. Mehrere Einzelexporte und zweite Formate nach Angebot.", 48, 728, w-96, 11, light)
end(True)

start("02   /   DREHPLAN")
title("Drei Stunden am Set", "Beispiel für einen vorbereiteten Performance-Dreh an einem Ort. Aufbau und Abbau zählen mit. Die Verteilung ist ein Richtwert, keine Take-Garantie.")
schedule = [
    ("00:00–00:25", "Ankommen, Kamera, Licht und Playback einrichten"),
    ("00:25–01:40", "Hauptaufnahmen: vereinbarte Parts und gemeinsame Takes"),
    ("01:40–02:25", "Zweite Perspektive, Details und ergänzende Bilder"),
    ("02:25–03:00", "Puffer für Wiederholungen und Abbau"),
]
for i, (time, action) in enumerate(schedule):
    y = 218 + i*45
    rule(y)
    line(time, 48, y+26, 13, ink, "Label")
    para(action, 154, y+14, 390, 11)
note("MEHRERE ARTISTS SIND MÖGLICH", "Zwei bis drei vorbereitete Artists können in einem einfachen gemeinsamen Setup gut planbar sein. Alle vorab bestätigten Artists werden im selben Drehblock eingeplant, nicht mit drei Stunden pro Person. Teilnehmerzahl, Parts und Reihenfolge stehen vor der Zusage fest.", 433)
note("WAS ZEIT SPART", "Finaler Track mit Zeitmarken, sichere Performance zum Playback, pünktliche Crew, freier Zugang und ein Look, den alle kennen. Wer seinen Part sitzt und synchron performt, lässt mehr Raum für Varianten.", 546)
note("WANN EIN GRÖSSERES PAKET SINNVOLL IST", "Eigene Sets pro Artist, weitere Locations, viele Outfit- oder Lichtwechsel und zusätzliche Einzelexporte werden vorher besprochen. Wenn der Plan nicht in drei Stunden passt, kürzen wir gemeinsam den Umfang oder bieten einen längeren Dreh an.", 648)
end()

start("03   /   VOR ORT")
title("Für Marken und Menschen", "Abgestimmte Drehzeit und klare Ergebnisse: vom Produktclip bis zur Reportage.")
offers([
    ("Produkt-Clip", "ab 990 € netto · B2B", "Bis 3 Std. Dreh, ein Produkt, ein Ort. Ein Spot bis 30 Sek. in einem Format, eine Korrekturrunde."),
    ("Social Ads", "ab 1.790 € netto · B2B", "Bis 5 Std. Dreh, ein Produkt, ein Ort. Drei vertikale Varianten bis 30 Sek., zwei Korrekturrunden."),
    ("Recruiting kompakt", "ab 1.990 € netto · B2B", "Bis 4 Std. an einem Standort. Ein Interview mit ergänzenden Aufnahmen, Film bis 120 Sek., deutsche Untertitel, eine Korrekturrunde."),
    ("Recruiting + Social", "ab 2.990 € netto · B2B", "Bis 8 Std. an einem Standort, bis zwei Interviews. Film bis 120 Sek. plus drei Hochkantclips, deutsche Untertitel, zwei Korrekturrunden."),
    ("Hochzeit: Highlightfilm", "ab 1.990 € brutto", "Bis 6 Std. Solo-Videoreportage, Highlightfilm von 3–5 Min. Keine vollständige Aufzeichnung der Zeremonie."),
    ("Fotografie", "ab 249 € brutto", "Artist-Porträt: 60 Min., fünf bearbeitete Bilder. Standesamt: ab 490 € brutto, bis 2 Std., 40 bearbeitete Bilder. Team: ab 490 € netto (B2B), bis 2 Std., zehn bearbeitete Bilder."),
], 192)
end()

start("04   /   POSTPRODUKTION")
title("Du filmst. Wir schneiden.", "Für Creator, Artists und Unternehmen mit vorhandenem Material. Schnitt und Grading sind auch einzeln anfragbar.")
offers([
    ("Reel / Reel-Paket", "ab 190 / 490 € netto · B2B", "Ein oder drei Reels aus vorsortiertem Material. Länge, Rohmaterialumfang und Korrekturen werden im Angebot festgelegt."),
    ("Interviewfilm", "ab 790 € netto · B2B", "Ein fertiger Film bis 120 Sek. aus zugeschicktem Material. Materialumfang, Ton und Untertitel werden vorab abgestimmt."),
    ("Creator Edit", "390 € netto · B2B", "Bis 12 Min. fertig, bis 45 Min. vorsortiertes Material, eine Kamera. Schnitt, Grundton, Grundfarbe, einfache Titel, eine Korrekturrunde."),
    ("Creator Story", "ab 690 € netto · B2B", "Bis 12 Min. fertig, bis 90 Min. Rohmaterial. Redaktionelle Verdichtung, angelieferte B-Roll, Ton, Farblook, einfache Grafiken und zwei Korrekturrunden."),
    ("Creator Story + Shorts", "ab 890 € netto · B2B", "Creator Story plus zwei eigenständige Hochkantclips bis 45 Sek. aus demselben Material."),
    ("Creator Serie", "1.480 € netto · B2B", "Vier Creator Edits in einem vereinbarten Monat. Nach einem bezahlten Pilotprojekt, ohne automatische Verlängerung."),
], 202)
end()

start("05   /   HANDWERK", True)
title("Hinter der Kamera", "FX3 und FX30 waren meine ersten Kameras. Ich habe sie gewählt, weil mich neben dem Bild auch das Handwerk dahinter interessiert.", True)
photo("skydown_live_production.jpg", 48, 188, w-96, 220) if (media / "skydown_live_production.jpg").exists() else photo("embedded-DSC00912.jpg", 48, 188, w-96, 220)
line("SKYDOWN-PRODUKTIONSARCHIV", 48, 425, 8, gold, "Label")
note("SONY FX3   /   VOLLFORMAT", "Eine Option für Nachtmotive und Bilder, in denen sich die Person vom Hintergrund abheben soll. Objektiv, Licht und Abstand entscheiden mit; die Kamera allein erzeugt den Look nicht.", 463, True)
note("SONY FX30   /   SUPER 35", "Je nach Projekt Haupt- oder zweite Kamera. Mit passender Optik liefert sie eine eigenständige Perspektive oder ergänzt die FX3. Belichtung, Weißabgleich und Farbe werden für den gemeinsamen Schnitt abgestimmt.", 560, True)
note("WAS IM PAKET STECKT", "Eigenes Kamera-Equipment ist Teil des vereinbarten Drehs. Entscheidend ist, welche Einstellungen der Film braucht, nicht wie viele Geräte am Set stehen.", 681, True)
end(True)

start("05   /   KAMERAFÜHRUNG")
title("Wie das Bild sich bewegt", "Ein Schritt auf die Kamera zu kann härter wirken als jede weiche Fahrt. Die Bewegung entscheidet mit, wie sich die Szene anfühlt.")
photo("gtfu-mave-12.jpg", 48, 204, w-96, 164)
line("PERFORMANCE-STANDBILD   /   KEIN GERÄTE- ODER FLUGNACHWEIS", 48, 384, 8, muted, "Label")
blocks([
    ("HANDKAMERA   /   NAH AN DER PERFORMANCE", "Mein häufigster Ansatz. Gut für Nähe, spontane Reaktionen und Rhythmus. Bewegung bleibt bewusst sichtbar; Körperhaltung, Abstand und Bildausschnitt halten sie kontrolliert."),
    ("GIMBAL   /   KONTROLLIERTE FAHRT", "Wenn die Bewegung selbst das Motiv zeigen soll: etwa ein ruhiger Einstieg, eine Begleitung oder eine Produktenthüllung. Balancieren, Laufweg und Wiederholbarkeit kosten Vorbereitungszeit."),
    ("STATISCHER WINKEL   /   RUHE UND ORIENTIERUNG", "Für ein Interview, eine ununterbrochene Totale oder als zweiter Winkel. Die Ruhe lässt einen späteren Schnitt auf nahe, bewegte Bilder stärker wirken."),
    ("DJI AVATA 2   /   FPV ALS OPTION", "Für einen räumlichen Einstieg oder eine abgestimmte Flugperspektive. Nur wenn Ort, Wetter, Sicherheit und erforderliche Freigaben passen. Ohne Freigabe planen wir eine Bodenalternative."),
], 416)
end()

start("05   /   LUFTBILD", True)
title("Wenn der Raum mitspielt", "Luftbilder sind sinnvoll, wenn der Ort zur Geschichte gehört. Nicht jeder Film braucht eine Drohne.", True)
photo("inlitore-home-draft.jpg", 0, 202, w, 320, (.5,.55))
line("INLITORE   /   ERHÖHTE ARCHIVPERSPEKTIVE, KEIN AVATA-2-NACHWEIS", 48, 544, 8, gold, "Label")
blocks([
    ("WAS EIN LUFTBILD ERZÄHLEN KANN", "Wo spielt der Film? Wie groß ist das Gelände? Wie gelangt man von einem Raum zum nächsten? Eine Avata-2-FPV-Passage ist als Option anfragbar, nicht als fester Bestandteil eines Pakets."),
    ("WAS VORAB GEKLÄRT WIRD", "Motiv, mögliche Flugstrecke und Ausweichbild besprechen. Ob geflogen werden kann, hängt von den Bedingungen am Drehort, der Sicherheit und den nötigen Freigaben ab."),
], 584, True)
end(True)

start("05   /   MULTICAM", True)
title("Ein Moment, zwei Blickwinkel", "Multicam heißt: Zwei Kameras können dieselbe Performance gleichzeitig aufnehmen. Das unterscheidet sich von mehreren Wiederholungen mit einer Kamera.", True)
photo("gtfu-janno-12.jpg", 48, 214, 242, 151)
photo("gtfu-mave-12.jpg", 305, 214, 242, 151)
line("MONTAGE AUS ARCHIVSTILLS   /   KEIN SYNCHRONES MULTICAM-BEISPIEL", 48, 383, 8, gold, "Label")
blocks([
    ("WANN ES SICH LOHNT", "Bei einem einmaligen Live-Moment, Interviews oder wenn die Totale und die Reaktion für denselben Moment gebraucht werden. Für wiederholbare Performance kann eine bewegliche Kamera sinnvoller sein."),
    ("AM SET", "Beispiel: Eine Kamera hält den Raum und die Performance, die andere fängt Ausdruck und Details ein. Bildrate, Weißabgleich, Sichtachsen und ein gemeinsamer Audio- oder Playback-Bezug werden vorab geplant."),
    ("IM SCHNITT", "Material synchronisieren, Perspektiven wählen, Farben angleichen und den Hauptton über die Schnitte hinweg konsistent halten. Mehr Winkel bedeuten auch mehr Material zum Sichten."),
    ("SOLO ODER MIT CREW?", "Solo kann ein Winkel fest stehen und der andere aktiv geführt werden. Zwei gleichzeitig aktiv geführte Kameras brauchen eine zusätzliche Person; Umfang und Preis werden vorher vereinbart."),
], 417, True)
end(True)

start("05   /   PRODUKTIONSABLAUF")
title("Was rund um den Dreh passiert", "Die Drehstunden sind die Zeit am Set. Das fertige Video entsteht auch davor und danach.")
blocks([
    ("01   BRIEFING UND VORBEREITUNG", "Ziel, Publikum, Referenzen, Format und Lieferumfang klären. Beim Musikvideo: finaler Track, Parts, Artists und Bildidee. Bei gebuchtem Konzept entsteht daraus eine Shotlist. Location, Zugang und Zeitfenster vorab bestätigen."),
    ("02   LICHT, KAMERA UND TON", "Hintergrund, Licht, Bildrate, Belichtungszeit, Weißabgleich und Fokus werden auf die Szene abgestimmt. Ein Musikvideo nutzt meist die fertige Tonspur als Playback; bei Interview und Live-Formaten muss der Originalton gesondert geplant werden."),
    ("03   DREH UND SICHERUNG", "Hauptaufnahmen zuerst, dann Details und Übergänge. Material sichern und sichten, bevor der Schnitt beginnt. Bei zugeschicktem Material zuerst prüfen, ob Dateien, Tonspuren und Referenzen vollständig und verwendbar sind."),
    ("04   SCHNITT UND FEEDBACK", "Erst Aufbau und beste Takes, dann Feinschnitt, Beat- oder Sprachsynchronität und vereinbarte Grafik oder Untertitel. Feedback gesammelt pro vereinbarter Runde. Ein neues Konzept nach dem Rohschnitt ist kein kleiner Korrekturwunsch."),
    ("05   QUALITÄTSPRÜFUNG UND LIEFERUNG", "Ton, Synchronität, Farbe, lesbare Titel und die vereinbarten Formate prüfen. Hauptfilm und gebuchte Hochkantfassungen fertig exportieren. Rohmaterial und Projektdateien sind nicht Teil der Lieferung."),
], 214)
end()

start("05   /   FARBE", True)
title("Drei Tiefen von Farbe", "In DaVinci Resolve stimme ich einzelne Clips ab, bevor die Timeline ihren gemeinsamen Look bekommt. Ein Farbprofil allein ersetzt kein Grading.", True)
palette(["#28353B","#5F6A66","#89928A","#A3A29C","#B4A999","#BBAA98","#D3C3AB","#E4DDD0"], 211)
line("FARBPALETTE   /   ILLUSTRATION, KEIN VORHER-NACHHER", 48, 261, 8, gold, "Label")
blocks([
    ("01   BASISFARBE   /   KLAR UND KONSISTENT", "Log-Material wie S-Log3 bei Bedarf in den vorgesehenen Arbeitsfarbraum überführen. Belichtung, Weißabgleich und Kontrast korrigieren; offensichtliche Unterschiede zwischen Aufnahmen ausgleichen. Sinnvoll, wenn das Bild natürlich bleiben soll."),
    ("02   KREATIVES GRADING   /   EIN LOOK FÜR DEN FILM", "Nach der Clip-Korrektur bekommt die Timeline eine gestalterische Richtung. Nacht kann kühl bleiben, ohne dass Hauttöne kippen. Bei Mischlicht oder zwei Kameras werden einzelne Einstellungen nachgezogen, damit Schnitte nicht auffallen."),
    ("03   DETAIL-FINISH   /   NACH SICHTUNG ANBIETEN", "Gezielte lokale Korrekturen, getrackte Masken oder selektive Rauschreduktion können bei schwierigem Material helfen. Aufwand hängt von der Anzahl und Qualität der Shots ab. Stark überbelichtete Stellen oder verlorener Fokus sind nicht zuverlässig reparierbar."),
    ("WAS BEI DIR ANKOMMT", "Eine fertig abgestimmte Fassung für die vereinbarte Plattform. Bei Remote-Material klären wir vorab, ob nur der Look, ein schnittfertiger Zwischenstand oder der komplette fertige Film gebraucht wird."),
], 307, True)
end(True)

start("05   /   PRODUKTIONSWERT")
title("Wofür du bezahlst", "Der Einstieg bleibt bezahlbar, weil der Umfang klar ist. Weniger Motive oder eine kürzere Fassung können das Budget schonen, ohne am Handwerk zu sparen.")
blocks([
    ("BUDGET GEZIELT EINSETZEN", "Für einen ersten Release kann ein starker Part in einer guten Location besser passen als ein ganzer Track mit zu vielen Motiven. Für eine Kampagne kann ein Hauptfilm mit zwei eigenen Hochkantfassungen mehr leisten als ein einzelner langer Export."),
    ("WAS DEN AUFWAND VERÄNDERT", "Mehr Locations oder Lichtwechsel verlängern den Dreh. Mehrere Kameras vergrößern Sichtung, Synchronisation und Farbabgleich. Extra-Versionen brauchen eigene Schnitt- oder Exportprüfungen. Nicht jedes Projekt braucht all das."),
    ("WAS VORAB IM ANGEBOT STEHT", "Drehort und Drehfenster, vereinbarte Perspektiven, Schnitt- und Farbstufe, Anzahl der fertigen Dateien, Formate, Korrekturrunden, Liefertermin und Endpreis. Reise, Fremdleistungen und Zusatzumfang werden gesondert ausgewiesen, bevor du zusagst."),
    ("TECHNIK ZUM NACHLESEN", "Herstellerreferenzen zu den eingesetzten Werkzeugen. Die Links beschreiben technische Möglichkeiten, nicht den automatisch enthaltenen Paketumfang."),
], 229)
links = [
    ("Sony FX3", "https://www.sony.de/electronics/support/camcorders-and-video-cameras-interchangeable-lens-camcorders/ilme-fx3"),
    ("Sony FX30", "https://www.sony.de/electronics/wechselobjektivkameras/ilme-fx30"),
    ("DJI Avata 2", "https://www.dji.com/avata-2/specs"),
    ("DaVinci Resolve Color", "https://www.blackmagicdesign.com/products/davinciresolve/color"),
]
for i, (label, url) in enumerate(links):
    x, y = 48+(i%2)*252, 704+(i//2)*25
    line(label, x, y, 11, ink, "Label")
    c.linkURL(url, (x, h-y-3, x+210, h-y+12), relative=0)
end()

start("06   /   PROJEKTBEISPIELE")
title("Welcher Aufwand passt?", "Drei illustrative Anfragen. Sie zeigen, wie sich ein Projekt sinnvoll eingrenzen lässt, bevor Geld und Drehzeit eingeplant werden.")
blocks([
    ("MUSIK   /   DREI ARTISTS, EIN GEMEINSAMER CLIP", "Ihr habt einen fertigen Track, drei klar abgegrenzte Parts und einen Drehort. Anfrage: Essentials, ein gemeinsames Setup, eine fertige Hauptfassung. Wenn jede Person zusätzlich einen eigenen Hochkantclip möchte, werden diese einzeln mit angeboten."),
    ("UNTERNEHMEN   /   INTERVIEW MIT ECHTEN EINBLICKEN", "Eine Person spricht, dazu kommen Bilder aus dem Betrieb. Anfrage: ein Standort, Zeit für Ton und Aufbau, ein fertiger Film mit vereinbarten Untertiteln. Eine zweite Kamera lohnt sich, wenn zwei Perspektiven desselben Gesprächs gebraucht werden."),
    ("CREATOR   /   MATERIAL SCHON GEDREHT", "Du schickst vorsortiertes Material für ein YouTube-Video. Anfrage: Ziellänge, Rohminuten, Kamerazahl und gewünschte Shorts angeben. Anreise und Dreh entfallen; Schnitt, Farbe und gegebenenfalls Hochkantfassungen bilden den Preis."),
    ("WENN DAS BUDGET FESTSTEHT", "Vorab sagen, was unbedingt bleiben soll: zum Beispiel die Hook, ein sauberer Interviewton oder zwei fertige Formate. Dann lassen sich Zusatzwünsche so priorisieren, dass das Wesentliche nicht unter Zeitdruck gerät."),
], 223)
end()

start("06   /   ANFRAGE")
title("Von der Idee zur Zusage", "Der geplante Buchungsablauf in der App. Du kannst dein Projekt anfragen, ohne direkt zu zahlen.")
note("01   ANSEHEN UND WÄHLEN", "Sieh dir Projektbeispiele an und wähle Dreh vor Ort oder Schnitt & Grading. Jedes Paket zeigt fertige Dateien, Laufzeit, Formate, Korrekturen und enthaltene Leistungen.", 223)
note("02   ANFRAGEN", "Für einen Dreh: Ort, Termin und gewünschte Ergebnisse angeben. Für Schnitt: Rohmaterialdauer, gewünschter Look und Liefertermin. Eine Location ist kein Muss für die Anfrage.", 320)
note("03   ANGEBOT PRÜFEN", "Skydown bestätigt Umfang, Termin und Endpreis. Eventuelle Reisekosten, Mietlocation und Zusatzleistungen stehen vor der Zusage fest. Buchung und Zahlung folgen erst nach Annahme des Angebots.", 419)
note("04   FILM ERHALTEN", "Nach dem vereinbarten Schnitt- und Feedbackprozess erhältst du die fertigen Exporte. Rohmaterial, Projektdateien und nicht vereinbarte Formate gehören nicht zur Lieferung.", 519)
rule(634)
note("ZUM PREIS", "Preisorientierung für den Angebotsentwurf, kein verbindliches Angebot. Nettopreise richten sich an Geschäftskunden. Liefertermin, Nutzungsumfang und konkret enthaltene Leistungen stehen im individuellen Angebot.", 660)
end()
c.save()
print(out)
