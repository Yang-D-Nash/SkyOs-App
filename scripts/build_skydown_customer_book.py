"""Client-facing Skydown offer book; run after rendering the archived LUT study."""
from io import BytesIO
from pathlib import Path
import sys
from xml.sax.saxutils import escape
from PIL import Image, ImageOps
from reportlab.lib.colors import HexColor, CMYKColor
from reportlab.lib.units import mm
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.utils import ImageReader
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen import canvas
from reportlab.platypus import Paragraph

root = Path(__file__).resolve().parents[1]
grade = root/"tmp/pdfs/skydown-grade"
current = root/"tmp/pdfs/skydown-current"
type_assets = root/"tmp/pdfs/skydown-type"
art = Path("/Volumes/Yotta/22 MAIN/Plaza/Cover_Archiv/Finale_5_Cover")
petrol = art/"Doppeltes Kaliber  Petrol Cinema.png"
fonts = Path("/System/Library/Fonts/Supplemental")
for n, f in {"Heavy":"DIN Condensed Bold.ttf", "Narrow":"DIN Alternate Bold.ttf"}.items():
    pdfmetrics.registerFont(TTFont(n, str(fonts/f)))
for n, i in [("Body",5),("Bold",2)]:
    pdfmetrics.registerFont(TTFont(n, "/System/Library/Fonts/Avenir Next.ttc", subfontIndex=i))
pdfmetrics.registerFont(TTFont("Editorial",str(fonts/"Bodoni 72.ttc"),subfontIndex=2))
w, h = 900, 900*210/297
night, steel, blue, ice, paper, ink, glacier = (
    CMYKColor(.65,.38,.20,.89), CMYKColor(.67,.44,.28,.74),
    CMYKColor(.64,.36,.19,.28), CMYKColor(.06,.02,0,0),
    CMYKColor(0,.01,.025,0), CMYKColor(0,0,0,.95), CMYKColor(.36,.17,.05,.04))
press = "--press" in sys.argv
bleed = 3*mm if press else 0
scale = 297*mm/w
edge = bleed/scale
variant = "Portfolio-Druckerei-3mm" if press else "Portfolio-A4"
out = root/f"output/pdf/SKYDOWN-Angebotsbuch-{variant}.pdf"
out.parent.mkdir(parents=True, exist_ok=True)
c = canvas.Canvas(str(out), pagesize=(297*mm+2*bleed,210*mm+2*bleed), pageCompression=1)
c.setTitle("SKYDOWN | Filmproduktion und Postproduktion")
c.setAuthor("SKYDOWN")
page = 0
light_page = False
with Image.open("/Volumes/Yotta/skydown_white_transparent.png") as original_mark:
    logo = ImageReader(original_mark.copy())


def rect(x,y,a,b,color):
    c.setFillColor(color)
    c.rect(x,h-y-b,a,b,fill=1,stroke=0)


def text(s,x,y,size=12,color=ice,font="Body"):
    c.setFillColor(color)
    c.setFont(font,size)
    c.drawString(x,h-y,s)


def typecode(s,x,y,size=10,color=glacier,space=1.25):
    c.saveState()
    t=c.beginText(x,h-y)
    t.setFont("Narrow",size)
    t.setFillColor(color)
    t.setCharSpace(space)
    t.textOut(s)
    c.drawText(t)
    c.restoreState()


def copy(s,x,y,width,size=13,color=ice):
    p = Paragraph(escape(s),ParagraphStyle("copy",fontName="Body",fontSize=size,
                  leading=size*1.38,textColor=color))
    _, length = p.wrap(width,h)
    assert y+length < 565, (page,s)
    p.drawOn(c,x,h-y-length)


def img(path,x,y,a,b,center=(.5,.5)):
    with Image.open(path) as src:
        im = ImageOps.fit(src.convert("RGB"),(round(a*2),round(b*2)),
                          Image.Resampling.LANCZOS,centering=center)
    raw = BytesIO()
    im.save(raw,format="JPEG",quality=92,optimize=True)
    raw.seek(0)
    c.drawImage(ImageReader(raw),x,h-y-b,a,b)


def still(name):
    return current/f"tone-{name}"/"look-0.jpg"


def veil(x,y,a,b,color,opacity):
    c.saveState()
    c.setFillColor(color)
    c.setFillAlpha(opacity)
    c.rect(x,h-y-b,a,b,fill=1,stroke=0)
    c.restoreState()


def fade(x,y,a,b,start,end,color=night,vertical=False):
    for i in range(72):
        t=i/71
        opacity=start+(end-start)*t
        if vertical:
            veil(x,y+b*i/72,a,b/72,color,opacity)
        else:
            veil(x+a*i/72,y,a/72,b,color,opacity)


backdrops = {
    "music":("geschichten-2",.94), "grade":("crumble-2",.95),
}


def begin(key,title,bg=night):
    global page, light_page
    page += 1
    light_page = bg == paper
    if press:
        c.setTrimBox((bleed,bleed,bleed+297*mm,bleed+210*mm))
        c.setBleedBox((0,0,303*mm,216*mm))
    c.translate(bleed,bleed)
    c.scale(scale,scale)
    rect(-edge,-edge,w+2*edge,h+2*edge,bg)
    if key in backdrops:
        name, opacity=backdrops[key]
        img(still(name),-edge,-edge,w+2*edge,h+2*edge,(.5,.42))
        veil(-edge,-edge,w+2*edge,h+2*edge,bg,opacity)
    c.bookmarkPage(key)
    c.addOutlineEntry(title,key)


def end(section,fg=glacier):
    if page != 1:
        tone = ink if light_page else glacier
        rect(42,580,816,.75,blue)
        if light_page:
            rect(42,591,139,32,night)
        c.drawImage(logo,53,h-620,116,26,preserveAspectRatio=True,anchor="c",mask="auto")
        typecode(section,209,612,10,tone)
        typecode(f"{page:02d}",830,612,10,tone)
    c.showPage()


def heading(tag,s,fg=ice):
    typecode(tag,43,44,10,glacier if fg==ice else blue)
    size=min(67,67*816/pdfmetrics.stringWidth(s,"Editorial",67))
    text(s,40,120,size,fg,"Editorial")


def link(label,x,y,dest=None,url=None,dark=False):
    text(label.replace("→","›"),x,y,15,glacier if dark else blue,"Bold")
    bounds = (x,h-y-4,x+pdfmetrics.stringWidth(label,"Bold",13)+5,h-y+15)
    if url:
        c.linkURL(url,bounds,relative=1)
    else:
        c.linkRect("",dest,bounds,relative=1,thickness=0)


def offer(name,price,details,x,y,width,fg=ink):
    rect(x,y,width,.65,blue)
    text(name,x,y+31,28,fg,"Heavy")
    text(price,x,y+51,13,glacier if fg==ice else blue,"Bold")
    copy(details,x,y+62,width,12,fg)


begin("cover","SKYDOWN")
img(petrol,355,-edge,545+edge,h+2*edge,(.46,.46))
rect(-edge,-edge,355+edge,h+2*edge,night)
c.drawImage(logo,45,h-149,254,79,preserveAspectRatio=True,anchor="w",mask="auto")
typecode("HAMBURG / ANGEBOTSBUCH",48,213,11)
text("Filme",43,311,96,ice,"Editorial")
text("für Musik.",40,403,73,ice,"Editorial")
copy("Produktion vor Ort. Schnitt und Farbe aus deinem Material.",49,450,275,16)
rect(48,530,259,1,glacier)
link("Leistungen und Preise  →",48,563,"index",dark=True)
typecode("DOPPELTES KALIBER / COVER",49,608,8)
end("ANGEBOTSBUCH")

begin("opening","Vorspann: Selected Work")
img(still("directa-1"),-edge,-edge,w+2*edge,443+edge,(.5,.51))
fade(0,254,w,190,0,.95,vertical=True)
rect(0,443,w,193,night)
typecode("AUSWAHL / SKYDOWN",43,476,10)
text("VOM MOTIV ZUM FERTIGEN FILM",42,526,51,ice,"Heavy")
link("Zu den Leistungen  →",660,526,"index",dark=True)
end("DIRECTA / TITELSTILL")

begin("index","Leistungen",paper)
heading("01 / DIE LEISTUNGEN","Was soll entstehen?",ink)
copy("SKYDOWN filmt vor Ort oder macht aus deinem Material die fertigen Fassungen.",43,143,401,15,ink)
img(still("multicam-11"),482,145,376,374,(.54,.45))
typecode("JEDEN TAG / MULTICAM",484,536,8,ink)
for i,(label,desc,key) in enumerate((
    ("Musikvideo","Von einer Hook bis zum kompletten Track.","music"),
    ("Film für Marken & Events","Kampagne, Recruiting und Reportage.","brand"),
    ("Schnitt & Grading","Postproduktion aus deinem Material.","post"),
    ("Ein Frame. Vier Fassungen.","Der Grading-Vergleich.","grade"),
)):
    yy=221+i*78
    rect(43,yy-23,399,.6,blue)
    link(label+"  →",43,yy,key)
    copy(desc,43,yy+11,349,12,ink)
end("ÜBERSICHT")

begin("music","Musikvideo")
heading("02 / MUSIKVIDEO","Von der Hook zum Film")
img(still("geschichten-2"),530,156,327,254,(.5,.52))
offer("Essentials","990 € brutto",
      "Bis 3 Std. inklusive Auf- und Abbau, ein Drehort. Eine Hauptfassung: Hook, einzelner Part, mehrere Parts in einem Clip oder ganzer Track. 9:16 oder 16:9, Beat-Schnitt, abgestimmte Farbe, eine Korrekturrunde.",42,155,446,ice)
offer("Musikvideo + Social","ab 1.690 € brutto",
      "Bis 6 Std., ein Drehort. Musikvideo und zwei eigenständige Reels, kreatives Grading, zwei Korrekturrunden.",42,304,446,ice)
offer("Konzept","ab 2.490 € brutto",
      "Bis 8 Std., ein Drehort. Bildidee und Shotlist, Musikvideo und zwei Reels, kreatives Grading, zwei Korrekturrunden.",42,421,446,ice)
typecode("MEHRERE ARTISTS",530,434)
copy("Alle bestätigten Artists teilen sich den Drehblock. Zwei bis drei vorbereitete Artists sind bei einem gemeinsamen Setup ein Planungsbeispiel. Eigene Sets oder Einzelexporte werden separat vereinbart.",530,444,327,12)
end("MUSIKVIDEO")

begin("formats","Drehplanung und Formate",paper)
heading("02 / MUSIKVIDEO", "Was soll aus dem Track werden?",ink)
for i,(name,desc) in enumerate((
    ("Hook", "Ein prägnanter Refrain als eigenständiger Clip. Sinnvoll für einen Release-Teaser oder Social."),
    ("Part", "Eine vorher festgelegte Passage. Passt für einen Artist, der seinen Auftritt separat zeigen will."),
    ("Mehrere Parts", "Mehrere Artists können in einem Clip vorkommen. Einzelne Exporte pro Artist sind zusätzlich anfragbar."),
    ("Ganzer Track", "Ein vollständiges Performance-Musikvideo. Konzept, Ortswechsel und weitere Fassungen hängen vom gebuchten Umfang ab."),
)):
    x=42+(i%2)*425
    y=163+(i//2)*103
    rect(x,y,382,.65,blue)
    text(name,x,y+34,28,ink,"Editorial")
    copy(desc,x,y+46,376,13,ink)
rect(42,393,816,147,steel)
typecode("ESSENTIALS / BEISPIEL FÜR 3 STUNDEN AM SET",61,421)
for i,(name,duration) in enumerate((
    ("Aufbau & Playback","25 Min."),("Performance","75 Min."),
    ("Details & Winkel","45 Min."),("Puffer & Abbau","35 Min."),
)):
    x=60+i*201
    text(duration,x,470,27,ice,"Editorial")
    text(name,x,492,11,ice,"Bold")
copy("Richtwert, keine Take-Garantie. Finaler Track, Zeitmarken und vorbereitete Artists helfen, den Dreh im Zeitfenster zu halten.",61,508,771,11,ice)
end("MUSIKVIDEO / FORMATWAHL")

begin("case","Werkbeispiel: Jeden Tag")
img(grade/"jeden-tag-mave-final.jpg",30,0,435,546,(.5,.52))
rect(540,0,360,590,night)
typecode("WERKBEISPIEL / MUSIKVIDEO",570,57)
text("JEDEN TAG",566,134,75,ice,"Heavy")
copy("Mave040. Ein Part als eigener Film.",571,166,284,17)
rect(572,225,279,.75,blue)
typecode("FORMAT",572,254)
copy("Ein eigenständiger 9:16-Schnitt aus einem Song mit mehreren Artists.",572,268,277,14)
typecode("SCHNITT",572,350)
copy("Für den Mave040-Part: Handkamera-Material, geschnitten auf die durchgehende Master-Tonspur.",572,364,277,14)
typecode("FÜR DEIN PROJEKT",572,450)
copy("Du kannst einen einzelnen Part oder mehrere Parts in einem Clip anfragen. Separate Fassungen je Artist werden einzeln eingeplant.",572,464,277,13)
end("WERKBEISPIEL / JEDEN TAG")

begin("two-finger","Werkbeispiel: Zwei Finger")
img(type_assets/"zwei-finger.jpg",43,46,298,492,(.5,.48))
typecode("WERKBEISPIEL / KEIN EINTRAG",390,70)
text("Zwei",384,181,90,ice,"Editorial")
text("Finger.",383,266,90,ice,"Editorial")
copy("BLANK × ThaDude. Ein eigenständiges Bildmotiv für ein Hook-Video im Hochformat.",390,303,420,17)
rect(390,379,424,.65,blue)
copy("Referenz für die Bildsprache: ein kurzer Musik-Ausschnitt kann eine eigene Gestaltung bekommen, statt nur aus dem Hauptvideo herausgeschnitten zu werden.",390,409,404,14)
typecode("FILMSTILL AUS EINER SICHTUNGSFASSUNG",390,523,9)
end("WERKBEISPIEL / ZWEI FINGER")

begin("brand","Marken, Events und Foto",paper)
heading("03 / MARKEN, EVENTS & FOTO","Film für Marken & Events",ink)
img(type_assets/"wedding-pexels-30232951.jpg",42,397,816,147,(.50,.57))
veil(42,397,816,147,paper,.87)
for i,(name,price,desc) in enumerate((
    ("Produkt-Clip","ab 990 € netto · B2B","Bis 3 Std., ein Produkt und ein Ort. Ein Spot bis 30 Sek., ein Format, eine Korrekturrunde."),
    ("Social Ads","ab 1.790 € netto · B2B","Bis 5 Std., ein Produkt und ein Ort. Drei Varianten in 9:16 bis 30 Sek., zwei Korrekturrunden."),
    ("Recruiting kompakt","ab 1.990 € netto · B2B","Bis 4 Std., ein Standort. Ein Interview plus ergänzende Bilder, Film bis 120 Sek., DE-Untertitel, eine Korrekturrunde."),
    ("Recruiting + Social","ab 2.990 € netto · B2B","Bis 8 Std., ein Standort, bis zwei Interviews. Film bis 120 Sek. plus drei Hochkantclips, DE-Untertitel, zwei Korrekturrunden."),
    ("Hochzeit: Highlightfilm","ab 1.990 € brutto","Bis 6 Std. Solo-Video. Highlightfilm 3–5 Min.; keine vollständige Zeremonieaufnahme."),
    ("Fotografie","ab 249 € brutto","Artist-Porträt: fünf Bilder. Standesamt: ab 490 € brutto, 40 Bilder. Team: ab 490 € netto (B2B), zehn Bilder."),
)):
    offer(name,price,desc,42+(i%2)*425,151+(i//2)*125,390)
text("Symbolbild: Bruno Mattos / Pexels. Keine SKYDOWN-Referenz.",473,555,8,ink)
c.linkURL("https://www.pexels.com/photo/elegant-gold-wedding-rings-on-invitation-30232951/",
          (473,h-557,827,h-544),relative=1,thickness=0)
end("VOR ORT")

begin("post","Schnitt und Grading",paper)
heading("04 / POSTPRODUKTION","Schnitt. Farbe. Finish.",ink)
rect(42,149,816,67,steel)
copy("Du lieferst das Material digital. SKYDOWN übernimmt Schnitt, Farbe oder beides. Kein Drehtermin, keine Anreise. Lieferfrist und Korrekturen werden vorab vereinbart.",61,167,761,14)
for i,(name,price,desc) in enumerate((
    ("Reel / Interviewfilm","ab 190 / 790 € netto · B2B","Ein Reel oder ein Interviewfilm bis 120 Sek. Drei Reels ab 490 € netto."),
    ("Creator Edit","390 € netto · B2B","Bis 12 Min. fertig, bis 45 Min. vorsortiertes Material. Eine Kamera und eine Korrekturrunde."),
    ("Creator Story","ab 690 € netto · B2B","Bis 12 Min. fertig, bis 90 Min. Rohmaterial. Redaktioneller Schnitt, Ton, Farblook und zwei Korrekturrunden."),
    ("Story + Shorts / Serie","ab 890 / 1.480 € netto · B2B","Story mit zwei Shorts. Alternativ vier Creator Edits im vereinbarten Monat, nach einem bezahlten Pilotprojekt."),
)):
    offer(name,price,desc,42+(i%2)*425,253+(i//2)*128,390)
end("SCHNITT & GRADING")

begin("scope","Vom Material zur Lieferung",paper)
heading("04 / POSTPRODUKTION","Vom Material zur Lieferung",ink)
for i,(label,desc) in enumerate((
    ("Vor dem Schnitt", "Du schickst die Dateien digital, dazu Referenzen, die gewünschte Laufzeit und Zielformate. Für Musikvideos gehört der finale Track dazu."),
    ("Was wir kalkulieren", "Rohmaterialdauer, Zahl der Kameras und Tonspuren, Schnittumfang, Grading, Untertitel und zusätzliche Fassungen beeinflussen den Aufwand."),
    ("Schnitt & Feedback", "Erst Aufbau und beste Takes, dann Feinschnitt, abgestimmte Farbe und die vereinbarten Korrekturen. Feedback möglichst gesammelt je Runde."),
    ("Fertige Exporte", "Du erhältst die vereinbarten Fassungen für die vorgesehenen Kanäle. Projektdateien und Rohmaterial gehören nicht zur Standardlieferung."),
)):
    x=42+(i%2)*425
    y=171+(i//2)*132
    rect(x,y,389,.65,blue)
    text(label,x,y+36,29,ink,"Editorial")
    copy(desc,x,y+50,383,14,ink)
rect(42,459,816,77,steel)
copy("Du kannst auch nur Schnitt oder nur Grading anfragen. Ob das vorhandene Material passt und welche Bearbeitung möglich ist, klären wir vor der Zusage.",61,480,769,14,ice)
end("POSTPRODUKTION / ABLAUF")

begin("grade","Grading am selben Frame")
heading("05 / SKYDOWN COLOR","Ein Frame. Vier Fassungen.")
copy("Gleicher Frame, gleicher Ausschnitt. Neben der technischen Umwandlung siehst du zwei SKYDOWN-Looks für dieselbe Szene.",42,139,747,14)
for i,(f,label,desc) in enumerate((
    ("source.jpg","01 / S-LOG3","Flaches Ausgangsbild"),
    ("look-0.jpg","02 / REC.709","Technische Wandlung"),
    ("look-2.jpg","03 / CLEAN DEPTH","Rec.709 plus SKYDOWN-Look"),
    ("look-1.jpg","04 / IMPACT","SKYDOWN-Konvertierung mit Look"),
)):
    x=42+i*206
    img(grade/"C9315_20s"/f,x,181,194,327)
    text(label,x,527,13,ice,"Bold")
    text(desc,x,544,10,ice)
end("ECHTER FRAME / SKYDOWN-LUT-STUDIE")

begin("craft","Kamera und Handwerk",steel)
heading("06 / AM SET","Wie die Bilder entstehen")
img(still("bts-6"),509,150,349,356,(.48,.46))
for i,(label,body) in enumerate((
    ("HANDKAMERA / GIMBAL","Handkamera für unmittelbare Performance. Gimbal für bewusst ruhige, wiederholbare Fahrten."),
    ("SONY FX3 / FX30 / MULTICAM","Ein Winkel hält die Szene, ein zweiter kann Ausdruck und Details auffangen. Synchronisation und Farbabgleich werden mitgeplant."),
    ("DJI AVATA 2 / FPV","Wenn ein Luftbild etwas erzählt. Nur nach Abstimmung und sofern Ort, Bedingungen und Freigaben es zulassen."),
    ("DAVINCI RESOLVE / FINISH","Clips korrigieren, Kameras angleichen und den Film mit einem durchgängigen Look ausarbeiten."),
)):
    yy=167+i*88
    typecode(label,43,yy,10)
    copy(body,43,yy+12,407,13)
typecode("JEDEN TAG / AM SET",509,525,9)
end("DREH UND POSTPRODUKTION")

begin("request","Projekt anfragen")
heading("07 / ANFRAGE","Dein Projekt anfragen")
img(still("multicam-2"),566,145,292,303,(.51,.39))
for i,(label,body) in enumerate((
    ("01 / WAS SOLL ENTSTEHEN?","Sag uns, welches Format und welche fertigen Dateien du brauchst. Eine Referenz, ein Track oder ein Sichtungslink hilft."),
    ("02 / DREH ODER MATERIAL?","Beim Dreh: Ort, Datum und Beteiligte. Beim Schnitt: Rohmaterialdauer, Kamerazahl und gewünschte Lieferung."),
    ("03 / ANGEBOT PRÜFEN","Du erhältst Umfang, Termin und Endpreis vor der Zusage. Reise, Mietlocation oder zusätzliche Exporte werden vorher geklärt."),
)):
    yy=163+i*95
    typecode(label,42,yy,10)
    copy(body,42,yy+13,475,14)
link("skydownent@gmail.com  →",42,473,url="mailto:skydownent@gmail.com?subject=SKYDOWN%20%7C%20Projektanfrage",dark=True)
link("Weitere Arbeiten ansehen  →",566,474,url="https://www.youtube.com/@Skydown-1337",dark=True)
copy("Preisorientierung, kein verbindliches Angebot. Nettopreise nur für Geschäftskunden. Fertige Exporte gemäß Angebot; kein Rohmaterial oder Projektdateien.",42,509,805,11)
end("HAMBURG / VOR ORT UND AUF DISTANZ")
c.save()
print(out)
