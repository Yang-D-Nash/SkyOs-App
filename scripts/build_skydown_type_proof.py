"""A4 type proof using original SKYDOWN artworks and real offer copy."""
from io import BytesIO
from pathlib import Path
from PIL import Image, ImageOps
from reportlab.lib.colors import HexColor
from reportlab.lib.pagesizes import A4, landscape
from reportlab.lib.utils import ImageReader
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen.canvas import Canvas

root = Path(__file__).resolve().parents[1]
yotta = Path("/Volumes/Yotta")
art = yotta/"22 MAIN/Plaza/Cover_Archiv/Finale_5_Cover"
petrol = art/"Doppeltes Kaliber  Petrol Cinema.png"
silver = art/" Doppeltes Kaliber Silver Contrast.png"
zwei = root/"tmp/pdfs/skydown-type/zwei-finger.jpg"
film = root/"tmp/pdfs/skydown-grade/jeden-tag-mave-final.jpg"
sysfont = Path("/System/Library/Fonts")
for name, path, index in (
    ("Bodoni","Supplemental/Bodoni 72.ttc",2),
    ("Bask","Supplemental/Baskerville.ttc",5),
    ("HNB","HelveticaNeue.ttc",1),
    ("HNL","HelveticaNeue.ttc",7),
    ("Body","Avenir Next.ttc",5),
    ("Label","Avenir Next.ttc",2),
):
    pdfmetrics.registerFont(TTFont(name,str(sysfont/path),subfontIndex=index))

w,h = landscape(A4)
night, snow, cream, coal, blue, red = [HexColor(x) for x in
    ("#0A1117","#F5F5EE","#EEE9DF","#20211F","#B1CAD8","#6B272D")]
out = root/"output/pdf/SKYDOWN-Typografie-3-Richtungen.pdf"
out.parent.mkdir(parents=True,exist_ok=True)
c = Canvas(str(out),pagesize=(w,h),pageCompression=1)
c.setTitle("SKYDOWN | Drei typografische Richtungen")
c.setAuthor("SKYDOWN")
with Image.open(yotta/"skydown_white_transparent.png") as original:
    mark = ImageReader(original.copy())


def rect(x,y,a,b,color):
    c.setFillColor(color)
    c.rect(x,h-y-b,a,b,fill=1,stroke=0)


def text(s,x,y,size,color=coal,font="Body"):
    c.setFillColor(color)
    c.setFont(font,size)
    c.drawString(x,h-y,s)


def tags(s,x,y,color=coal,tracking=2):
    c.saveState()
    t=c.beginText(x,h-y)
    t.setFillColor(color)
    t.setFont("Label",9)
    t.setCharSpace(tracking)
    t.textOut(s)
    c.drawText(t)
    c.restoreState()


def logo(x,y,width,dark=False):
    if dark:
        rect(x-12,y-8,width+24,width*188/891+16,night)
    c.drawImage(mark,x,h-y-width*188/891,width,width*188/891,mask="auto")


def image(path,x,y,a,b,center=(.5,.5)):
    with Image.open(path) as src:
        im=ImageOps.fit(src.convert("RGB"),(round(a*3),round(b*3)),
                        Image.Resampling.LANCZOS,centering=center)
    stream=BytesIO()
    im.save(stream,format="JPEG",quality=94,optimize=True)
    stream.seek(0)
    c.drawImage(ImageReader(stream),x,h-y-b,a,b)


def page(bg,key,title):
    rect(0,0,w,h,bg)
    if key:
        c.bookmarkPage(key)
        c.addOutlineEntry(title,key)


def sample_copy(x,y,fg):
    for i, line in enumerate((
        "Ein Drehort. Bis zu drei Stunden am Set.",
        "Eine fertige Fassung: Hook, Part oder ganzer Track.",
        "9:16 oder 16:9. Schnitt, abgestimmte Farbe,",
        "eine Korrekturrunde.",
    )):
        text(line,x,y+i*20,13,fg)


page(night,"a","A / Kinoplakat")
image(petrol,350,0,492,595,(.5,.42))
rect(0,0,350,595,night)
logo(42,43,173)
tags("A / KINOPLAKAT",45,163,blue)
text("Filme",39,284,103,snow,"Bodoni")
text("für",41,368,93,snow,"Bodoni")
text("Musik.",39,453,101,snow,"Bodoni")
tags("PRODUKTION / POST",45,528,blue)
text("Doppeltes Kaliber / Cover: Petrol Cinema",45,553,9,snow)
c.showPage()

page(cream,None,None)
logo(45,34,93,True)
tags("A / DER ANGEBOTSSATZ",178,55)
image(petrol,42,128,337,337)
text("Doppeltes Kaliber / Original-Artwork",42,487,10,coal)
tags("MUSIKVIDEO / ESSENTIALS",433,165)
text("Ein Track.",426,248,62,coal,"Bodoni")
text("Ein Film.",426,313,62,coal,"Bodoni")
sample_copy(433,360,coal)
rect(433,459,340,1,coal)
text("990 € brutto",433,500,26,coal,"Bodoni")
c.showPage()

page(night,"b","B / Title Sequence")
image(zwei,0,0,385,595,(.5,.48))
rect(380,0,462,595,night)
logo(435,42,161)
tags("B / TITLE SEQUENCE",438,157,blue,3)
text("AUS",428,274,111,snow,"HNB")
text("DEM",428,375,111,snow,"HNB")
text("TAKT.",428,486,111,snow,"HNB")
tags("ZWEI FINGER / FILMSTILL",437,544,blue)
c.showPage()

page(night,None,None)
logo(51,37,106)
tags("B / DER ANGEBOTSSATZ",211,59,blue,3)
image(film,572,106,210,374)
tags("01 / MUSIKVIDEO",51,153,blue,3)
text("PART",45,272,112,snow,"HNB")
text("ODER TRACK.",48,334,55,snow,"HNB")
sample_copy(51,382,snow)
rect(51,479,413,1,blue)
text("990 € brutto",51,524,29,snow,"Label")
text("Jeden Tag / Frame aus dem fertigen Part",572,505,9,snow)
c.showPage()

page(cream,"c","C / Independent Press")
logo(57,49,139,True)
tags("C / INDEPENDENT PRESS",58,155,red,2.4)
image(silver,397,59,372,372)
text("Kino fürs",50,268,67,red,"Bask")
text("Ohr.",51,339,85,red,"Bask")
rect(57,455,712,1,red)
tags("SKYDOWN / HAMBURG",57,491,red,3)
text("MUSIKVIDEO  /  KAMPAGNE  /  POSTPRODUKTION",57,529,13,coal,"Label")
text("Doppeltes Kaliber / Cover: Silver Contrast",57,551,9,coal)
c.showPage()

page(cream,None,None)
logo(57,41,98,True)
tags("C / DER ANGEBOTSSATZ",204,62,red,2.4)
image(zwei,568,123,185,329)
tags("ESSENTIALS / MUSIKVIDEO",57,161,red)
text("Was dein Track",52,241,61,red,"Bask")
text("zu sehen gibt.",52,308,61,red,"Bask")
sample_copy(58,358,coal)
rect(58,453,429,1,red)
text("990 € brutto",58,500,27,red,"Label")
text("Zwei Finger / Filmstill aus der Sichtungsfassung",509,486,9,coal)
c.showPage()
c.save()
print(out)
