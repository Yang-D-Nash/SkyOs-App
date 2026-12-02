"""SKYDOWN Angebotsbuch, Ausgabe Dezember 2026.

python3 build_book.py           -> A4 quer, ohne Beschnitt
python3 build_book.py --press   -> A4 quer Endmaß + 3 mm Beschnitt, TrimBox/BleedBox
"""
import hashlib, sys
from pathlib import Path
from PIL import Image, ImageFilter, ImageDraw, ImageOps, ImageEnhance
from reportlab.lib.colors import HexColor
from reportlab.lib.units import mm
from reportlab.lib.styles import ParagraphStyle
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen import canvas
from reportlab.platypus import Paragraph

HERE = Path(__file__).resolve().parent
SRC, CACHE, FONTS = HERE/"src", HERE/"cache", Path("/home/claude/fonts")
CACHE.mkdir(exist_ok=True)
PRESS = "--press" in sys.argv
OUT = Path(sys.argv[sys.argv.index("--out")+1]) if "--out" in sys.argv else HERE/"out.pdf"

for name, f in {"Disp": "Bodoni-Display.ttf", "DispB": "Bodoni-DisplayBold.ttf",
                "DispI": "Bodoni-DisplayItalic.ttf", "DispT": "Bodoni-Text.ttf", "DispTI": "Bodoni-TextItalic.ttf", "DispM": "Bodoni-Mid.ttf", "DispMI": "Bodoni-MidItalic.ttf",
                "Cond": "BarlowCondensed-SemiBold.ttf", "CondB": "BarlowCondensed-Bold.ttf",
                "CondM": "BarlowCondensed-Medium.ttf", "Body": "Inter-Regular.ttf",
                "BodyB": "Inter-SemiBold.ttf", "BodyL": "Inter-Light.ttf"}.items():
    pdfmetrics.registerFont(TTFont(name, str(FONTS/f)))

# ---------- Farben (BRAND_COLOR_SYSTEM.md) ----------
NIGHT, STEEL, STEELBLUE = HexColor("#07131F"), HexColor("#102332"), HexColor("#5F86A3")
ICEBLUE, ICE, CYAN, MAGENTA = HexColor("#8CB5D4"), HexColor("#E8F2FC"), HexColor("#5EEBFF"), HexColor("#D45CFF")
PAPER, INK2, MUTE_D, MUTE_L = HexColor("#EEF2F6"), HexColor("#33495C"), HexColor("#A7BCCE"), HexColor("#6C8093")
RULE_L = HexColor("#C5D2DE")

W, H = 297, 210
B = 3 if PRESS else 0          # Beschnitt
EB = 3                          # Bilder laufen immer 3 mm über die Kante (A4 schneidet sie einfach ab)
DPI_LOG = []
TOTAL = 16

c = canvas.Canvas(str(OUT), pagesize=((W+2*B)*mm, (H+2*B)*mm), pageCompression=1)
c.setTitle("SKYDOWN – Angebotsbuch | Filmproduktion und Postproduktion Hamburg")
c.setAuthor("SKYDOWN")
c.setSubject("Musikvideo, Marken und Events, Schnitt und Grading auf Distanz – Orientierungspreise")


def Y(y):
    return (H-y)*mm


def begin():
    c.translate(B*mm, B*mm)


def rect(x, y, w, h, col, stroke=None, lw=0.5, r=0):
    c.setFillColor(col)
    if stroke:
        c.setStrokeColor(stroke); c.setLineWidth(lw)
    if r:
        c.roundRect(x*mm, Y(y+h), w*mm, h*mm, r*mm, fill=1 if col else 0, stroke=1 if stroke else 0)
    else:
        c.rect(x*mm, Y(y+h), w*mm, h*mm, fill=1 if col else 0, stroke=1 if stroke else 0)


def frame(x, y, w, h, col, lw=0.5, r=0):
    c.setStrokeColor(col); c.setLineWidth(lw)
    if r:
        c.roundRect(x*mm, Y(y+h), w*mm, h*mm, r*mm, fill=0, stroke=1)
    else:
        c.rect(x*mm, Y(y+h), w*mm, h*mm, fill=0, stroke=1)


def line(x1, y1, x2, y2, col, lw=0.5):
    c.setStrokeColor(col); c.setLineWidth(lw); c.line(x1*mm, Y(y1), x2*mm, Y(y2))


import uharfbuzz as hb
FONTFILES = {"Disp": "Bodoni-Display.ttf", "DispB": "Bodoni-DisplayBold.ttf", "DispI": "Bodoni-DisplayItalic.ttf",
             "DispT": "Bodoni-Text.ttf", "DispTI": "Bodoni-TextItalic.ttf", "DispM": "Bodoni-Mid.ttf",
             "DispMI": "Bodoni-MidItalic.ttf", "Cond": "BarlowCondensed-SemiBold.ttf", "CondB": "BarlowCondensed-Bold.ttf",
             "CondM": "BarlowCondensed-Medium.ttf"}
_HB = {}


def advances(s, font, size):
    """Kerning-korrekte Vorschübe (pt) je Zeichen via HarfBuzz; None für Fließtextschriften."""
    if font not in FONTFILES:
        return None
    if font not in _HB:
        blob = hb.Blob.from_file_path(str(FONTS/FONTFILES[font]))
        face = hb.Face(blob); f = hb.Font(face)
        _HB[font] = (f, face.upem)
    f, upem = _HB[font]
    buf = hb.Buffer(); buf.add_str(s); buf.guess_segment_properties()
    hb.shape(f, buf, {"kern": True, "liga": False, "clig": False})
    adv = [0.0]*len(s)
    for info, pos in zip(buf.glyph_infos, buf.glyph_positions):
        adv[info.cluster] += pos.x_advance*size/upem
    if font.startswith("Disp"):
        # Bodoni Moda bringt kaum Kerning mit. Fehlende Paare übernehmen wir optisch aus Playfair Display
        # (gleiche Gattung, sauber gekernt), mit 85 % Stärke.
        for i in range(len(s)-1):
            adv[i] += borrowed_kern(s[i:i+2], "I" in font) * size
    return adv


_PF, _KC = {}, {}


def borrowed_kern(pair, italic):
    key = (pair, italic)
    if key in _KC:
        return _KC[key]
    if italic not in _PF:
        fn = "PlayfairDisplay-Italic[wght].ttf" if italic else "PlayfairDisplay[wght].ttf"
        face = hb.Face(hb.Blob.from_file_path(str(FONTS/fn)))
        _PF[italic] = (hb.Font(face), face.upem)
    f, upem = _PF[italic]
    def adv(t):
        b = hb.Buffer(); b.add_str(t); b.guess_segment_properties(); hb.shape(f, b, {"kern": True})
        return [p.x_advance for p in b.glyph_positions]
    k = min(0.0, (adv(pair)[0] - adv(pair[0])[0]) / upem * 0.85)   # nur engerstellen
    _KC[key] = k
    return k


def opsz(font, size):
    """Optische Größe passend zum Schriftgrad – Haarstriche bleiben im Druck stabil."""
    if font in ("Disp", "DispI"):
        it = "I" if font == "DispI" else ""
        if size < 30: return "DispT" + it
        if size < 46: return "DispM" + it
    return font


def width(s, font, size, track=0):
    font = opsz(font, size)
    a = advances(s, font, size)
    base = sum(a) if a is not None else pdfmetrics.stringWidth(s, font, size)
    return (base + track*max(len(s)-1, 0)) / mm


def T(s, x, y, font, size, col, align="l", track=0):
    """Eine Zeile, Grundlinie bei y (mm). track in pt."""
    font = opsz(font, size)
    wd = width(s, font, size, track)
    if align == "r": x -= wd
    elif align == "c": x -= wd/2
    c.saveState()
    c.setFillColor(col); c.setFont(font, size)
    a = advances(s, font, size)
    if a is None:
        t = c.beginText(x*mm, Y(y)); t.setFont(font, size); t.setFillColor(col)
        t.setCharSpace(track); t.textOut(s); c.drawText(t)
    else:
        xx = x*mm
        for ch, ad in zip(s, a):
            c.drawString(xx, Y(y), ch)
            xx += ad + track
    c.restoreState()
    return wd


def label(s, x, y, col, size=7.6, align="l"):
    return T(s.upper(), x, y, "CondM", size, col, align, track=size*0.14)


def P(html, x, y, w, size=9, col=NIGHT, font="Body", lead=1.42, limit=None, align=0, space=0):
    st = ParagraphStyle("p", fontName=font, fontSize=size, leading=size*lead, textColor=col,
                        alignment=align, spaceBefore=0, spaceAfter=space)
    p = Paragraph(html, st)
    _, hpt = p.wrap(w*mm, 500*mm)
    hm = hpt/mm
    lim = limit if limit is not None else 194
    assert y+hm <= lim+0.01, f"Text überläuft (Seite {c.getPageNumber()}): {html[:60]} {y+hm:.1f}>{lim}"
    p.drawOn(c, x*mm, Y(y+hm))
    return hm


def fit_size(s, font, size, maxw, track=0):
    while width(s, font, size, track) > maxw and size > 6:
        size -= 0.5
    return size


# ---------- Bilder ----------
def prep(name, w, h, focus=(.5, .5), shades=(), tone=None, src_box=None):
    """Zuschnitt auf Seitenformat, max. 300 dpi, Verläufe fest eingerechnet (druckstabil)."""
    key = hashlib.md5(repr((name, round(w, 2), round(h, 2), focus, shades, tone, src_box)).encode()).hexdigest()[:12]
    out = CACHE/f"{Path(name).stem}-{key}.jpg"
    im = Image.open(SRC/name).convert("RGB")
    if src_box: im = im.crop(src_box)
    iw, ih = im.size
    ar = w/h
    if iw/ih > ar:
        cw, ch = ih*ar, ih
    else:
        cw, ch = iw, iw/ar
    cx = min(max(focus[0]*iw - cw/2, 0), iw-cw)
    cy = min(max(focus[1]*ih - ch/2, 0), ih-ch)
    dpi = cw/(w/25.4)
    DPI_LOG.append((c.getPageNumber(), name, round(dpi)))
    if not out.exists():
        im = im.crop((round(cx), round(cy), round(cx+cw), round(cy+ch)))
        target = round(w/25.4*300)
        if im.width > target:
            im = im.resize((target, round(target/ar)), Image.LANCZOS)
        if tone == "paper":
            g = ImageOps.grayscale(im).convert("RGB")
            im = Image.blend(im, g, .45)
            im = Image.blend(im, Image.new("RGB", im.size, (238, 242, 246)), .50)
        for edge, depth, rgb, a0, a1 in shades:   # depth in mm
            px = max(1, round(depth/w*im.width if edge in "lr" else depth/h*im.height))
            ov = Image.new("RGB", im.size, rgb)
            mask = Image.new("L", im.size, 0)
            d = ImageDraw.Draw(mask)
            for i in range(px):
                a = round(255*(a0 + (a1-a0)*(i/px)))
                if edge == "t": d.line([(0, i), (im.width, i)], fill=a)
                if edge == "b": d.line([(0, im.height-1-i), (im.width, im.height-1-i)], fill=a)
                if edge == "l": d.line([(i, 0), (i, im.height)], fill=a)
                if edge == "r": d.line([(im.width-1-i, 0), (im.width-1-i, im.height)], fill=a)
            if a1 > 0 and edge in "tblr":
                pass
            im = Image.composite(ov, im, mask)
        im.save(out, quality=91, subsampling=0, dpi=(300, 300))
    return out


def img(name, x, y, w, h, focus=(.5, .5), shades=(), tone=None, src_box=None):
    path = prep(name, w, h, focus, shades, tone, src_box)
    c.drawImage(str(path), x*mm, Y(y+h), w*mm, h*mm)


LOGO = SRC/"logo-script.png"      # Original-Scriptlogo (skydown_white_transparent.png), unverändert
LOGO_AR = 891/188


def logo(x, y, w):
    c.drawImage(str(LOGO), x*mm, Y(y+w/LOGO_AR), w*mm, (w/LOGO_AR)*mm, mask="auto")


# ---------- wiederkehrende Elemente ----------
CHAPTERS = [("Werk", "werk"), ("Musikvideo", "musik"), ("Marken & Foto", "marken"),
            ("Distanz", "remote"), ("Farbe", "farbe"), ("Dreh", "dreh"), ("Anfrage", "anfrage")]


def chrome(no, chapter, dark=True, caption=None, caption_dark=None):
    # Logo-Reiter: immer oben links, läuft in den Beschnitt
    rect(14, -EB, 42, 19+EB, NIGHT)
    line(14, 19, 56, 19, ICEBLUE, 0.9)
    logo(18.5, 7.2, 33)
    # Kapitelnavigation, klickbar
    xs, x = [], 283
    for title, key in reversed(CHAPTERS):
        wd = width(title.upper(), "CondM", 7.4, 7.4*0.14)
        x -= wd
        xs.append((x, wd, title, key))
        x -= 5
    for x, wd, title, key in xs:
        active = key == chapter
        if dark:
            col = ICE if active else MUTE_D
        else:
            col = NIGHT if active else MUTE_L
        label(title, x, 11.5, col, 7.4)
        if active:
            line(x, 13.6, x+wd, 13.6, CYAN if dark else STEELBLUE, 1.1)
        c.linkRect("", key, (x*mm, Y(14.5), (x+wd)*mm, Y(8)), relative=0, thickness=0)
    # Fuß
    cd = dark if caption_dark is None else caption_dark
    T(f"{no:02d}", 283-width(f" / {TOTAL}", "CondM", 8.5), 200, "CondB", 8.5, ICE if dark else NIGHT, "r")
    T(f" / {TOTAL}", 283, 200, "CondM", 8.5, MUTE_D if dark else MUTE_L, "r")
    if caption:
        T(caption, 14, 200, "Body", 6.6, MUTE_D if cd else INK2)


def price(x, y, amount, tag, dark, size=26, frm=True):
    """Preisbaustein: 'ab' + Betrag + Steuer-Etikett. Gibt Unterkante zurück."""
    col = ICE if dark else NIGHT
    xx = x
    if frm:
        xx += T("ab ", x, y, "CondM", size*0.5, MUTE_D if dark else INK2) + 0.4
    wd = T(amount, xx, y, "Cond", size, col)
    tx = xx + wd + 2.6
    tw = width(tag.upper(), "CondM", 6.8, 6.8*0.14) + 3.6
    frame(tx, y-size*0.352*0.62, tw, 4.6, ICEBLUE if dark else STEELBLUE, 0.6, 0.9)
    label(tag, tx+1.8, y-size*0.352*0.62+3.3, ICEBLUE if dark else STEELBLUE, 6.8)
    return y + 2


def bullets(items, x, y, w, size=8.6, col=NIGHT, dot=STEELBLUE, gap=1.8, limit=None):
    for it in items:
        rect(x, y+size*0.352*0.55, 1.4, 1.4, dot)
        y += P(it, x+4, y, w-4, size, col, limit=limit) + gap
    return y


def bg(col):
    rect(-EB, -EB, W+2*EB, H+2*EB, col)


# =====================================================================
# 01 COVER
# =====================================================================
def cover():
    begin()
    k = 300/25.4
    CW, CH = W+2*EB, H+2*EB
    key = CACHE/"cover-v5.jpg"
    if not key.exists():
        comp = Image.new("RGB", (round(CW*k), round(CH*k)), (7, 19, 31))
        art = Image.open(SRC/"petrol.png").convert("RGB")
        side = round(CH*k)
        art = art.resize((side, side), Image.LANCZOS)
        ax = comp.width - side                       # Artwork bündig rechts, volle Höhe, unbeschnitten
        # Erweiterung links: Kante des Artworks, weich gezogen und abgedunkelt
        strip = art.crop((0, 0, round(side*.05), side)).resize((ax+round(22*k), side), Image.LANCZOS)
        strip = strip.filter(ImageFilter.GaussianBlur(60))
        strip = Image.blend(strip, Image.new("RGB", strip.size, (7, 19, 31)), .45)
        comp.paste(strip, (0, 0))
        mask = Image.new("L", art.size, 255)
        d = ImageDraw.Draw(mask)
        feather = round(20*k)
        for i in range(feather):
            d.line([(i, 0), (i, side)], fill=round(255*(i/feather)**1.4))
        comp.paste(art, (ax, 0), mask)
        # sanfte Abdunklung der Textspalte, endet vor dem Artwork-Motiv
        ov = Image.new("RGB", comp.size, (7, 19, 31))
        m2 = Image.new("L", comp.size, 0)
        d2 = ImageDraw.Draw(m2)
        x_end = ax + round(6*k)
        for i in range(x_end):
            a = 175 if i < ax - round(30*k) else round(175*((x_end-i)/round(36*k))**1.6)
            d2.line([(i, 0), (i, comp.height)], fill=max(0, min(175, a)))
        comp = Image.composite(ov, comp, m2)
        comp.save(key, quality=92, subsampling=0, dpi=(300, 300))
    DPI_LOG.append((1, "petrol.png", round(3000/((H+2*EB)/25.4))))
    c.drawImage(str(key), -EB*mm, Y(H+EB), CW*mm, CH*mm)
    # Logo groß und frei
    logo(14, 17, 66)
    label("Hamburg  ·  Filmproduktion & Postproduktion", 14, 52, ICEBLUE, 8)
    line(14, 57, 30, 57, CYAN, 1.2)
    y = 82
    for ln in ["Filme", "für", "Musik."]:
        T(ln, 13.2, y, "Disp", 50, ICE)
        y += 18.5
    P("Musikvideo vor Ort. Film und Foto für Marken und Events. "
      "Schnitt und Grading aus deinem Material.", 14, 140, 60, 9.2, HexColor("#D3E1EE"), lead=1.45)
    label("Angebotsbuch  ·  Ausgabe Dezember 2026", 14, 186, ICE, 7.6)
    T("Cover-Motiv: „Doppeltes Kaliber“", 14, 192, "Body", 6.4, MUTE_D)
    T("Original-Artwork, Fassung Petrol Cinema", 14, 195.5, "Body", 6.4, MUTE_D)
    c.bookmarkPage("cover")
    c.showPage()


# =====================================================================
# 02 WERKAUFTAKT – Triptychon
# =====================================================================
def opener():
    begin(); bg(NIGHT)
    c.bookmarkPage("werk")
    panels = [("geschichten-11.jpg", (.5, .42), "Geschichten vom Leben"),
              ("multicam-11.jpg", (.5, .45), "Jeden Tag · Gruppenszene"),
              ("allstars-10.jpg", (.45, .40), "Main Allstars Tape · Filmstill")]
    pw, gap = (W+2*EB-2*1.6)/3, 1.6
    for i, (n, f, cap) in enumerate(panels):
        x = -EB + i*(pw+gap)
        img(n, x, -EB, pw, H+2*EB, f,
            shades=(("b", 100, (7, 19, 31), .97, 0), ("t", 40, (7, 19, 31), .92, 0)))
        label(cap, x + (EB if i == 0 else 0) + (11 if i == 0 else 5), 188, MUTE_D, 6.8)
    label("01  ·  Werk", 14, 132, CYAN, 8)
    T("Erst das Bild.", 13, 158, "Disp", 54, ICE)
    T("Dann der Preis.", 14.5, 176, "DispI", 22, ICEBLUE)
    chrome(2, "werk", True)
    c.showPage()


# =====================================================================
# 03 ÜBERBLICK
# =====================================================================
def overview():
    begin(); bg(PAPER)
    label("Überblick", 14, 33, STEELBLUE, 8)
    T("Was soll entstehen?", 13.3, 50, "Disp", 38, NIGHT)
    P("Drei Wege, ein Ablauf: Du beschreibst dein Projekt, SKYDOWN bestätigt Umfang, Termin und Endpreis – "
      "erst dann nimmst du verbindlich an.", 190, 38, 93, 8.8, INK2)
    cols = [("01", "Musikvideo vor Ort", "Hook, Part oder ganzer Track – gedreht an deinem Ort, geschnitten auf den Beat.",
             [("990 €", "brutto", False)], "Essentials, Social, Konzept", "musik", 5),
            ("02", "Marken, Events & Foto", "Produkt-Clips, Social Ads, Recruiting, Highlightfilm und Fotografie.",
             [("990 €", "netto · B2B", True), ("249 €", "brutto · Foto", True)], "Film ab 990 € netto · Foto ab 249 € brutto", "marken", 10),
            ("03", "Schnitt & Grading auf Distanz", "Du drehst selbst oder mit einem anderen Team. SKYDOWN schneidet, gibt Farbe – oder beides.",
             [("190 €", "netto · B2B", True)], "Reel bis Creator-Serie", "remote", 11)]
    x0, cw, g = 14, 85, 7
    for i, (no, title, text, prices, sub, key, pg) in enumerate(cols):
        x = x0 + i*(cw+g)
        line(x, 66, x+cw, 66, NIGHT, 1.2)
        T(no, x-0.6, 96, "DispI", 46, ICEBLUE)
        T(title.upper(), x, 108, "CondB", 15.5, NIGHT, track=0.4)
        P(text, x, 112.5, cw-6, 9, INK2)
        y = 140
        for j, (amt, tag, frm) in enumerate(prices):
            price(x, y, amt, tag, False, 22, frm=(i != 0) or frm)
            y += 11
        line(x, 162, x+cw, 162, RULE_L, 0.6)
        wl = label(f"Weiter zu Seite {pg:02d}", x, 168.5, STEELBLUE, 7.6); T("→", x+wl+1.5, 168.6, "BodyB", 8, STEELBLUE)
        c.linkRect("", key, (x*mm, Y(172), (x+cw)*mm, Y(66)), relative=0, thickness=0)
    rect(14, 177, 269, 13, NIGHT)
    P("<font name='CondM' color='#8CB5D4'>PREISE</font>&nbsp;&nbsp; Entwurfs- und Orientierungspreise, keine verbindlichen Endpreise. "
      "Nettopreise gelten für Geschäftskunden (B2B), Bruttopreise wie angegeben. Zusatzleistungen nur nach Abstimmung im konkreten Angebot.",
      19, 180.2, 259, 7.8, ICE, limit=191)
    chrome(3, "werk", False)
    c.showPage()


# =====================================================================
# 04 MUSIKVIDEO – Kapitelauftakt
# =====================================================================
def music_open():
    begin(); bg(STEEL)
    c.bookmarkPage("musik")
    img("directa-1.jpg", 104, -EB, W-104+EB, 112+EB, (.55, .5), shades=(("t", 26, (7, 19, 31), .8, 0),))
    T("„DIRECTA“ · Titelstill aus dem Musikvideo", 283, 120.5, "Body", 6.6, MUTE_D, "r")
    T("02", 12, 96, "DispI", 120, HexColor("#1D3A50"))
    label("02  ·  Musikvideo", 14, 118, ICEBLUE, 8)
    T("Musikvideo", 13, 142, "Disp", 50, ICE)
    T("vor Ort.", 13.5, 160, "DispI", 50, ICE)
    P("SKYDOWN kommt zu dir: in den Proberaum, auf die Straße, an deine Wunschlocation. "
      "Gedreht wird an einem Ort, geschnitten wird auf den Beat – vom kurzen Hook bis zum kompletten Video.",
      150, 136, 105, 9.6, HexColor("#D3E1EE"), lead=1.5)
    label("Pakete ab Seite 05", 150, 174, CYAN, 7.6)
    c.linkRect("", "pakete", (150*mm, Y(176), 200*mm, Y(170)), relative=0, thickness=0)
    chrome(4, "musik", True)
    c.showPage()


# =====================================================================
# 05 MUSIKVIDEO – Pakete
# =====================================================================
def music_packages():
    begin(); bg(PAPER)
    c.bookmarkPage("pakete")
    label("02  ·  Musikvideo  ·  Pakete", 14, 33, STEELBLUE, 8)
    T("Ein Drehort. Deine Fassung.", 13.3, 50, "Disp", 34, NIGHT)
    # Essentials – Hauptkarte
    rect(14, 60, 140, 126, NIGHT)
    label("Der Einstieg", 22, 71, CYAN, 7.6)
    T("ESSENTIALS", 22, 84, "CondB", 24, ICE, track=0.8)
    price(22, 100, "990 €", "brutto", True, 30, frm=False)
    y = bullets(["Ein Drehort, bis zu drei Stunden am Set inklusive Aufbau und Abbau.",
                 "Eine fertige Hauptfassung: Hook, einzelner Part, mehrere vereinbarte Parts in einem gemeinsamen Clip "
                 "oder ein komplettes Musikvideo mit kompaktem Performance-Konzept.",
                 "9:16 oder 16:9. Beat-Schnitt, abgestimmte Farbe, eine Korrekturrunde."],
                22, 110, 124, 8.9, ICE, CYAN, 2.2, limit=160)
    line(22, 163, 146, 163, HexColor("#29445A"), 0.6)
    P("Ablauf der drei Stunden und Formatwahl: nächste Seite.", 22, 167, 124, 7.6, MUTE_D, limit=184)
    # zwei weitere Pakete
    for i, (name, amt, items) in enumerate([
        ("Musikvideo + Social", "1.690 €", "Bis sechs Stunden, ein Drehort. Ein Musikvideo plus zwei eigenständige Reels. "
                                           "Kreatives Grading, zwei Korrekturrunden."),
        ("Konzept", "2.490 €", "Bis acht Stunden, ein Drehort. Bildidee und Shotlist, ein Musikvideo plus zwei Reels. "
                               "Kreatives Grading, zwei Korrekturrunden.")]):
        y0 = 60 + i*44
        line(164, y0, 283, y0, NIGHT, 1.2)
        T(name.upper(), 164, y0+9.5, "CondB", 15, NIGHT, track=0.4)
        price(164, y0+21, amt, "brutto", False, 20)
        P(items, 164, y0+25, 119, 8.7, INK2, limit=y0+42)
    y0 = 150
    line(164, y0, 283, y0, RULE_L, 0.6)
    label("Mehrere Artists", 164, y0+7, STEELBLUE, 7.6)
    P("Alle vorab bestätigten Artists teilen sich den gebuchten Drehblock. Zwei bis drei vorbereitete Artists in einem "
      "gemeinsamen Setup sind ein Planungsbeispiel, keine Zusage. Eigenständige Exporte je Artist, weitere Formate, "
      "neue Drehorte und eigene Settings werden separat vereinbart.", 164, y0+10, 119, 7.9, INK2, limit=190)
    chrome(5, "musik", False)
    c.showPage()


# =====================================================================
# 06 FORMATWAHL + 3-Stunden-Plan
# =====================================================================
def formats():
    begin(); bg(NIGHT)
    label("02  ·  Musikvideo  ·  Formatwahl", 14, 33, ICEBLUE, 8)
    T("Was soll aus dem Track werden?", 13.3, 50, "Disp", 34, ICE)
    opts = [("Hook", (0.38, 0.12), "Ein prägnanter Refrain als eigenständiger Clip – sinnvoll für Release-Teaser oder Social, "
                                   "auch wenn kein vollständiges Musikvideo nötig ist."),
            ("Part", (0.12, 0.22), "Ein vorher festgelegter Part als eigener Film. Passt, wenn ein Artist seinen Auftritt zeigen will."),
            ("Mehrere Parts", (0.0, 0.62), "Mehrere vereinbarte Parts in einem gemeinsamen Clip. Eigenständige Exporte je Artist "
                                           "werden separat vereinbart."),
            ("Ganzer Track", (0.0, 1.0), "Ein komplettes Musikvideo mit kompaktem Performance-Konzept.")]
    cw, g = 63, 6.7
    for i, (name, (s, l), text) in enumerate(opts):
        x = 14 + i*(cw+g)
        # Track-Leiste: welcher Teil des Songs wird Film?
        for k in range(42):
            bx = x + k*1.5
            hh = 2 + 6*abs(((k*37) % 11)/11 - .5)*2
            inside = s <= k/42 < s+l
            rect(bx, 66 - hh/2, 0.9, hh, CYAN if inside else HexColor("#2A4458"))
        T(name.upper(), x, 82, "CondB", 15, ICE, track=0.4)
        P(text, x, 86, cw-3, 8.6, HexColor("#C9D8E6"), limit=122)
    # 3-Stunden-Plan
    rect(14, 128, 269, 60, STEEL)
    label("Essentials  ·  so können drei Stunden am Set aussehen", 21, 138, CYAN, 7.6)
    segs = [(25, "Aufbau & Playback", HexColor("#2F5068")), (75, "Hauptperformance", STEELBLUE),
            (45, "Details & zweite Perspektive", ICEBLUE), (35, "Puffer & Abbau", HexColor("#2F5068"))]
    x, total, bw = 21, 180, 255
    for mins, name, col in segs:
        sw = bw*mins/total
        rect(x, 144, sw-0.8, 12, col)
        T(f"{mins} Min.", x+2.2, 152.2, "Cond", 12, NIGHT if col in (ICEBLUE, STEELBLUE) else ICE)
        label(name, x, 163, HexColor("#C9D8E6"), 7)
        x += sw
    P("Eine nachvollziehbare Planung, keine Mindestzahl von Takes. Finaler Track, Zeitmarken und vorbereitete Artists "
      "helfen, den Drehblock gut zu nutzen.", 21, 169, 200, 8.2, MUTE_D, limit=186)
    chrome(6, "musik", True)
    c.showPage()


# =====================================================================
# 07 WERK: JEDEN TAG
# =====================================================================
def jeden_tag():
    begin(); bg(HexColor("#0B1424"))
    pw = 118 + EB
    img("jeden-tag.jpg", -EB, -EB, pw, H+2*EB, (.5, .5), shades=(("t", 30, (7, 19, 31), .7, 0),))
    x = 134
    label("Werkbeispiel  ·  Musikvideo", x, 40, ICEBLUE, 8)
    T("Jeden Tag", x-0.8, 62, "Disp", 50, ICE)
    T("Mave040 – ein Part als eigener Film.", x, 74, "DispI", 15, ICEBLUE)
    rows = [("Eigenständige 9:16-Fassung", "Der einzelne Part funktioniert für sich: eigener Anfang, eigenes Ende, "
                                            "gebaut fürs Hochformat statt aus einem Querformat herausgeschnitten."),
            ("Handkamera", "Nah am Artist, direkt in der Performance. Die Kamera reagiert auf Bewegung, statt sie zu verwalten."),
            ("Schnitt auf die Master-Tonspur", "Bild folgt dem finalen Song. Jede Einstellung sitzt auf dem Takt der fertigen Abmischung.")]
    y = 88
    for t, d in rows:
        line(x, y, 283, y, HexColor("#2A3C55"), 0.6)
        label(t, x, y+6.5, CYAN, 7.8)
        y += 9 + P(d, x, y+9, 140, 9, HexColor("#D3E1EE")) + 5
    rect(x, 166, 149, 18, HexColor("#16243A"))
    P("<font name='BodyB'>Für dein Projekt:</font> einzelner Part oder mehrere Parts in einem Clip. "
      "Eigenständige Exporte je Artist auf Anfrage.", x+5, 169.6, 139, 8.4, ICE, limit=184)
    chrome(7, "musik", True, "„Jeden Tag“ / Mave040 · Frame aus dem fertigen Hochkant-Export", True)
    c.showPage()


# =====================================================================
# 08 WERK: ZWEI FINGER
# =====================================================================
def zwei_finger():
    begin(); bg(NIGHT)
    px = W - 118
    img("zwei-finger.jpg", px, -EB, 118+EB, H+2*EB, (.5, .5), shades=(("t", 24, (7, 19, 31), .85, 0),))
    label("Werkbeispiel  ·  Musikvideo", 14, 40, ICEBLUE, 8)
    T("Zwei", 13, 70, "Disp", 62, ICE)
    T("Finger.", 13, 92, "Disp", 62, ICE)
    T("BLANK × ThaDude", 14, 106, "CondB", 15, CYAN, track=0.8)
    P("Titel, Licht und Stadt in einem Bild: Die Typografie gehört zum Film und steht im Frame, "
      "nicht erst auf dem Thumbnail. Ein eigenes Bildmotiv für den Hook im Hochformat.",
      14, 114, 120, 10, HexColor("#D3E1EE"), lead=1.5)
    line(14, 150, 150, 150, HexColor("#2A3C55"), 0.6)
    label("Was du daraus mitnehmen kannst", 14, 157, ICEBLUE, 7.6)
    P("Titelkarten und Grafiken werden im Schnitt mitgedacht. Welche Einblendungen dein Video braucht, "
      "klären wir im Briefing.", 14, 161, 120, 8.6, MUTE_D, limit=186)
    chrome(8, "musik", True, "„Zwei Finger“ – BLANK × ThaDude · Filmstill aus der Sichtungsfassung, kein bestätigtes Cover")
    c.showPage()


# =====================================================================
# 09 WERK: GESCHICHTEN VOM LEBEN (Filmstreifen s/w)
# =====================================================================
def geschichten():
    begin(); bg(HexColor("#0E0F11"))
    fw, fh = 76, 135
    xs = [W-14-2*fw-4, W-14-fw]
    img("geschichten-2.jpg", xs[0], 34, fw, fh, (.5, .5))
    img("geschichten-6.jpg", xs[1], 34, fw, fh, (.5, .45))
    for i, x in enumerate(xs):
        for k in range(14):  # Perforation
            rect(x + 3 + k*5.2, 29.5, 2.6, 2, HexColor("#2A2C30"))
            rect(x + 3 + k*5.2, 34+fh+2.5, 2.6, 2, HexColor("#2A2C30"))
        label(f"Frame {i+1:02d}", x, 34+fh+10, HexColor("#8A8F96"), 7)
    label("Werkbeispiel  ·  Musikvideo", 14, 40, ICEBLUE, 8)
    T("Geschichten", 13, 64, "Disp", 40, ICE)
    T("vom Leben.", 13.5, 80, "DispI", 40, ICE)
    P("Schwarzweiß als Entscheidung, nicht als Filter: Ohne Farbe bleiben Gesicht, Geste und Raum. "
      "Die Straße wird zur Bühne, die Totale zum Statement.", 14, 92, 100, 9.8, HexColor("#D9DDE2"), lead=1.5)
    line(14, 130, 114, 130, HexColor("#2E3136"), 0.6)
    label("Grading", 14, 137, ICEBLUE, 7.6)
    P("Welcher Look zu deinem Track passt, legen wir vor dem Dreh fest. Wie aus einem echten Frame "
      "verschiedene Fassungen werden, zeigt Seite 13.", 14, 141, 100, 8.6, HexColor("#9AA1AA"), limit=186)
    c.linkRect("", "farbe", (14*mm, Y(160), 126*mm, Y(140)), relative=0, thickness=0)
    chrome(9, "musik", True, "„Geschichten vom Leben“ · Filmstills aus dem Musikvideo")
    c.showPage()


# =====================================================================
# 10 MARKEN, UNTERNEHMEN, EVENTS & FOTO (Hochzeits-Symbolbild nur dezent)
# =====================================================================
def brands():
    begin(); bg(PAPER)
    c.bookmarkPage("marken")
    label("03  ·  Marken, Unternehmen, Events & Foto", 14, 33, STEELBLUE, 8)
    T("Film und Foto für Marken & Events.", 13.3, 50, "Disp", 32, NIGHT)
    films = [("Produkt-Clip", "990 €", "Bis drei Stunden, ein Produkt, ein Ort. Ein Spot bis 30 Sekunden, ein Format, eine Korrekturrunde."),
             ("Social Ads", "1.790 €", "Bis fünf Stunden, ein Produkt, ein Ort. Drei Varianten in 9:16 bis je 30 Sekunden, zwei Korrekturrunden."),
             ("Recruiting kompakt", "1.990 €", "Bis vier Stunden, ein Standort. Ein Interview plus ergänzende Aufnahmen, Film bis 120 Sekunden, "
                                             "deutsche Untertitel, eine Korrekturrunde."),
             ("Recruiting + Social", "2.990 €", "Bis acht Stunden, ein Standort, bis zu zwei Interviews. Film bis 120 Sekunden und drei "
                                                "Hochkantclips, deutsche Untertitel, zwei Korrekturrunden.")]
    cw, g = 63, 6.7
    for i, (n, a, d) in enumerate(films):
        x = 14 + i*(cw+g)
        line(x, 60, x+cw, 60, NIGHT, 1.2)
        T(n.upper(), x, 69, "CondB", 13.5, NIGHT, track=0.4)
        price(x, 80, a, "netto · B2B", False, 18)
        P(d, x, 84, cw-2, 8.2, INK2, limit=116)
    # unterer Block: Symbolbild nur als Stimmung im Hintergrund der Übersicht
    img("wedding-pexels-30232951.jpg", 150, 120, W-150+EB, 74, (.42, .55), tone="paper",
        shades=(("l", 40, (238, 242, 246), 1.0, 0),))
    # Hochzeit
    line(14, 124, 80, 124, NIGHT, 1)
    T("HOCHZEIT: HIGHLIGHTFILM", 14, 132.5, "CondB", 12.5, NIGHT, track=0.4)
    price(14, 143.5, "1.990 €", "brutto", False, 17)
    P("Bis sechs Stunden Solo-Videoreportage, Highlightfilm von drei bis fünf Minuten. "
      "Keine vollständige Aufzeichnung der Zeremonie und kein gleichzeitig zugesagtes Solo-Foto-und-Video-Paket.",
      14, 148, 66, 7.8, INK2, limit=190)
    # Foto
    line(90, 124, 172, 124, NIGHT, 1)
    T("FOTOGRAFIE", 90, 132.5, "CondB", 12.5, NIGHT, track=0.4)
    rows = [("Artist-Porträt", "249 €", "brutto", "Bis 60 Minuten, ein Ort, fünf bearbeitete Bilder."),
            ("Standesamt", "490 €", "brutto", "Bis zwei Stunden, ein Ort, 40 bearbeitete Bilder."),
            ("Team / Brand", "490 €", "netto · B2B", "Bis zwei Stunden, ein Ort, zehn bearbeitete Bilder. Teilnehmerzahl vorab abstimmen.")]
    y = 140
    for n, a, tag, d in rows:
        T(n, 90, y+3, "BodyB", 8.3, NIGHT)
        price(126, y+3.4, a, tag, False, 12.5)
        y += 5.6 + P(d, 90, y+5.4, 80, 7.5, INK2, limit=191) + 3.2
    # Events-Hinweis
    rect(196, 163, 81, 22, NIGHT)
    label("Events & weitere Varianten", 201, 170.5, CYAN, 7.2)
    P("Event-Highlights und andere Formate fragst du individuell an – Preis nach Abstimmung.", 201, 173.5, 72, 7.8, ICE, limit=184)
    T("Symbolbild: Bruno Mattos / Pexels. Keine SKYDOWN-Referenz.", 277, 127, "Body", 6.6, NIGHT, "r")
    c.linkURL("https://www.pexels.com/photo/elegant-gold-wedding-rings-on-invitation-30232951/",
              (205*mm, Y(128.5), 277*mm, Y(124)), relative=0, thickness=0)
    chrome(10, "marken", False)
    c.showPage()


# =====================================================================
# 11 SCHNITT & GRADING AUF DISTANZ
# =====================================================================
def remote():
    begin(); bg(STEEL)
    c.bookmarkPage("remote")
    label("04  ·  Schnitt und Grading auf Distanz", 14, 33, ICEBLUE, 8)
    T("Du drehst. Wir machen den Film.", 13.3, 50, "Disp", 34, ICE)
    P("Du filmst selbst oder mit einem anderen Team. SKYDOWN übernimmt Schnitt, Grading oder beides – "
      "kein Drehtermin, keine Anreise, keine Location.", 14, 56, 150, 9.2, HexColor("#D3E1EE"))
    pk = [("Reel", "190 €", "Aus vorsortiertem Material. Drei Reels ab 490 € netto. Laufzeit, Materialmenge und Korrekturen vorab festlegen.", True),
          ("Interviewfilm", "790 €", "Ein fertiger Film bis 120 Sekunden. Materialmenge, Ton und Untertitel vorher abstimmen.", True),
          ("Creator Edit", "390 €", "Bis zwölf Minuten fertiger Film aus bis zu 45 Minuten vorsortiertem Material, eine Kamera. "
                                   "Schnitt, Grundton, Grundfarbe, einfache Titel, eine Korrekturrunde.", False),
          ("Creator Story", "690 €", "Bis zwölf Minuten fertiger Film aus bis zu 90 Minuten Rohmaterial. Redaktionelle Verdichtung, "
                                    "angelieferte B-Roll, Ton, Farblook, einfache Grafiken, zwei Korrekturrunden.", True),
          ("Creator Story + Shorts", "890 €", "Creator Story plus zwei eigenständige Hochkantclips bis 45 Sekunden aus demselben Material.", True),
          ("Creator Serie", "1.480 €", "Vier Creator Edits in einem vereinbarten Monat, nach einem bezahlten Pilotprojekt, "
                                      "ohne automatische Verlängerung.", False)]
    cw, g = 85, 7
    for i, (n, a, d, frm) in enumerate(pk):
        x = 14 + (i % 3)*(cw+g)
        y = 76 + (i//3)*54
        line(x, y, x+cw, y, ICEBLUE if i < 3 else HexColor("#3B5A72"), 1)
        T(n.upper(), x, y+9, "CondB", 14, ICE, track=0.4)
        price(x, y+20.5, a, "netto · B2B", True, 19, frm=frm)
        P(d, x, y+25, cw-3, 8.2, HexColor("#C9D8E6"), limit=y+50)
    rect(14, 182, 269, 9.5, NIGHT)
    P("<font name='CondM' color='#5EEBFF'>DATEIEN</font>&nbsp;&nbsp; Große Dateien übergibst du erst nach Annahme der Anfrage "
      "über einen vereinbarten Transferweg. Rohdateien werden nicht standardmäßig in eine App hochgeladen.",
      19, 184.4, 260, 7.6, ICE, limit=191.5)
    chrome(11, "remote", True)
    c.showPage()


# =====================================================================
# 12 PREISLOGIK – Werkstatt-Einblick Multicam
# =====================================================================
def logic():
    begin(); bg(PAPER)
    iw = 100
    img("multicam-6.jpg", -EB, -EB, iw+EB, H+2*EB, (.5, .45), shades=(("t", 28, (7, 19, 31), .8, 0), ("b", 22, (7, 19, 31), .85, 0)))
    x = 114
    label("04  ·  Distanz  ·  Preislogik", x, 33, STEELBLUE, 8)
    T("Wovon der Aufwand abhängt.", x-0.7, 50, "Disp", 30, NIGHT)
    fac = [("Rohmaterialdauer", "Jede Minute wird gesichtet, bevor geschnitten wird."),
           ("Kamerazahl", "Mehr Perspektiven heißt mehr Sichtung, Synchronisation und Farbabgleich."),
           ("Tonspuren", "Mehrere Mikrofone oder getrennter Ton werden angelegt und abgemischt."),
           ("Fassungen", "Jedes weitere Format ist ein eigener Schnitt, kein Export-Knopf."),
           ("Untertitel", "Text wird erstellt, geprüft und im Bild gesetzt."),
           ("Kreative Farbe", "Grundfarbe gleicht an, kreatives Grading erzählt mit."),
           ("Korrekturen", "Die Zahl der Runden steht vorher fest.")]
    y = 60
    for i, (t, d) in enumerate(fac):
        col = i % 2
        xx = x + col*86
        yy = y + (i//2)*21
        T(f"{i+1:02d}", xx, yy+4.5, "CondB", 11, STEELBLUE)
        T(t.upper(), xx+8, yy+4.5, "CondB", 11, NIGHT, track=0.3)
        P(d, xx+8, yy+6.5, 74, 7.9, INK2, limit=yy+20)
    rect(x+86, y+3*21, 83, 19, NIGHT)
    P("<font name='BodyB'>Kürzer kann richtig sein.</font> Eine Hook statt eines kompletten Videos ist oft die "
      "passende Lösung für Release und Social.", x+91, y+3*21+3.5, 74, 7.8, ICE, limit=y+3*21+18.5)
    line(x, 147, 283, 147, RULE_L, 0.6)
    label("Mehrere Kameras", x, 154, STEELBLUE, 7.6)
    P("Links ein Blick in einen Multicam-Schnitt: Hauptkamera und weitere Perspektiven laufen parallel. "
      "Bevor ein Schnitt entsteht, werden alle Winkel gesichtet, synchronisiert und farblich aneinander angeglichen – "
      "deshalb zählt die Kamerazahl im Angebot mit.", x, 158, 169, 8.4, INK2, limit=190)
    chrome(12, "remote", False, "Werkstatt-Einblick · Multicam-Ansicht im Schnitt", True)
    c.showPage()


# =====================================================================
# 13 GRADING – ein Frame, vier Fassungen
# =====================================================================
def grading():
    begin(); bg(NIGHT)
    c.bookmarkPage("farbe")
    label("05  ·  Farbe", 14, 33, ICEBLUE, 8)
    T("Ein Frame. Vier Fassungen.", 13.3, 50, "Disp", 34, ICE)
    P("Exakt derselbe echte Frame, derselbe Ausschnitt. Vom flachen Kamerabild bis zum fertigen Look – "
      "umgesetzt mit SKYDOWN-LUTs in DaVinci Resolve.", 170, 36, 113, 8.6, HexColor("#C9D8E6"))
    frames = [("grade-source.jpg", "01", "S-Log3", "Ausgangsbild der Kamera: flach, mit viel Reserve in Lichtern und Schatten."),
              ("grade-look-0.jpg", "02", "Rec.709", "Technische Wandlung auf normalen Bildschirmkontrast."),
              ("grade-look-2.jpg", "03", "Clean Depth", "Ruhige Tiefe, natürliche Haut, kontrollierte Dunkelheit."),
              ("grade-look-1.jpg", "04", "Impact", "Mehr Kontrast und Dichte für Performance und Social.")]
    fw, fh, g = 65, 115.5, 3.5
    x0 = (W - (4*fw + 3*g))/2
    for i, (n, no, t, d) in enumerate(frames):
        x = x0 + i*(fw+g)
        img(n, x, 58, fw, fh, (.5, .5))
        T(no, x, 181.4, "CondB", 11.5, CYAN if i == 3 else ICEBLUE)
        T(t.upper(), x+7, 181.4, "CondB", 11.5, ICE, track=0.4)
        P(d, x+7, 183.4, fw-7, 6.9, MUTE_D, limit=194.5)
    chrome(13, "farbe", True, "Echter Frame aus Clip C9315 · vier reale Fassungen mit SKYDOWN-LUTs, keine Nachbildung")
    c.showPage()


# =====================================================================
# 14 DREH & TECHNIK
# =====================================================================
def craft():
    begin(); bg(STEEL)
    c.bookmarkPage("dreh")
    img("bts-2.jpg", W-118, -EB, 118+EB, H+2*EB, (.5, .5), shades=(("t", 26, (7, 19, 31), .85, 0), ("b", 20, (7, 19, 31), .7, 0)))
    label("06  ·  Dreh und Technik", 14, 33, ICEBLUE, 8)
    T("Wie die Bilder entstehen.", 13.3, 50, "Disp", 32, ICE)
    rows = [("Sony FX3 & FX30", "Die Kamera wird nach Motiv und Perspektive gewählt."),
            ("Handkamera", "Der häufigste Ansatz – unmittelbar, nah an der Performance."),
            ("Gimbal", "Für bewusst ruhige, wiederholbare Fahrten."),
            ("Statischer Winkel", "Für Ruhe, die Totale oder eine ergänzende Perspektive."),
            ("Multicam", "Zum Beispiel feste Totale plus aktiv geführte Kamera. Sollen zwei Kameras gleichzeitig aktiv "
                         "geführt werden, wird zusätzliches Personal vorab geklärt."),
            ("DJI Avata 2 · FPV", "Abgestimmte Option, abhängig von Ort, Wetter, Sicherheit und Freigaben. Kein automatischer Paketbestandteil."),
            ("DaVinci Resolve", "Erst Clips korrigieren und angleichen, dann ein gemeinsamer Look für die Timeline. "
                                "Basisfarbe, kreatives Grading oder aufwendiges Detail-Finish nach Sichtung.")]
    y = 60
    for t, d in rows:
        line(14, y, 165, y, HexColor("#2A465C"), 0.5)
        label(t, 14, y+5.3, CYAN, 7.6)
        hh = P(d, 58, y+2.1, 107, 8.2, HexColor("#D3E1EE"), limit=180)
        y += max(hh, 5) + 4.6
    rect(14, y+2, 151, 15, NIGHT)
    P("<font name='BodyB'>Kein eigenes Studio.</font> Gedreht wird bei dir, am Veranstaltungsort oder an einer abgestimmten "
      "Wunschlocation. Die Technik gehört zum vereinbarten Dreh und wird nicht separat vermietet.",
      18.5, y+4.6, 143, 7.8, ICE, limit=y+16.5)
    chrome(14, "dreh", True, "„Jeden Tag“ · am Set, Handkamera mit Monitorblick", True)
    c.showPage()


# =====================================================================
# 15 ABLAUF & LIEFERUNG
# =====================================================================
def process():
    begin(); bg(PAPER)
    label("06  ·  Ablauf", 14, 33, STEELBLUE, 8)
    T("Vom Briefing zur fertigen Datei.", 13.3, 50, "Disp", 32, NIGHT)
    steps = [("Anfrage & Briefing", "Projekt, Fassungen, Termin."),
             ("Planung oder Prüfung", "Drehplanung – oder Prüfung deines Materials."),
             ("Dreh und / oder Schnitt", "Aufnahme vor Ort, Schnitt, Ton, Farbe."),
             ("Korrekturen", "Die vereinbarten Runden."),
             ("Prüfung & Export", "Fertige Dateien in den vereinbarten Formaten.")]
    sw, g = 50, 4.75
    for i, (t, d) in enumerate(steps):
        x = 14 + i*(sw+g)
        rect(x, 64, sw, 52, NIGHT if i in (0, 4) else HexColor("#DCE5EE"))
        dark = i in (0, 4)
        T(f"{i+1:02d}", x+5, 82, "CondB", 24, CYAN if dark else STEELBLUE)
        T(t.upper(), x+5, 94, "CondB", 10.5, ICE if dark else NIGHT, track=0.3)
        P(d, x+5, 97, sw-10, 7.8, HexColor("#C9D8E6") if dark else INK2, limit=114)
        if i < 4:
            T("→", x+sw+0.3, 92, "BodyB", 9, STEELBLUE)
    line(14, 128, 140, 128, NIGHT, 1.2)
    T("DU BEKOMMST", 14, 137, "CondB", 13, NIGHT, track=0.4)
    P("Die vereinbarten fertigen Dateien – in den vereinbarten Formaten und Fassungen, nach Prüfung exportiert.",
      14, 141, 120, 9, INK2)
    line(157, 128, 283, 128, RULE_L, 1.2)
    T("NICHT IM STANDARDUMFANG", 157, 137, "CondB", 13, NIGHT, track=0.4)
    P("Rohaufnahmen und Projektdateien. Mietlocation, Anreise außerhalb des vereinbarten Bereichs und nötige "
      "Drehfreigaben werden vor der Bestätigung geklärt.", 157, 141, 126, 9, INK2)
    rect(14, 170, 269, 18, NIGHT)
    P("<font name='CondM' color='#5EEBFF'>ANFRAGE STATT SOFORTKAUF</font>&nbsp;&nbsp; Du nennst dein Projekt. SKYDOWN bestätigt "
      "Umfang, Termin und Endpreis. Erst danach nimmst du verbindlich an.", 19, 175.5, 259, 8.6, ICE, limit=188)
    chrome(15, "dreh", False)
    c.showPage()


# =====================================================================
# 16 ANFRAGE / KONTAKT
# =====================================================================
def contact():
    begin(); bg(NIGHT)
    c.bookmarkPage("anfrage")
    img("realtalk-8.jpg", W-104, -EB, 104+EB, H+2*EB, (.45, .5),
        shades=(("l", 30, (7, 19, 31), .95, 0), ("t", 52, (7, 19, 31), .98, 0)))
    label("07  ·  Anfrage", 14, 33, ICEBLUE, 8)
    T("Dein Projekt.", 13, 56, "Disp", 46, ICE)
    T("Deine Anfrage.", 13.5, 74, "DispI", 46, ICEBLUE)
    cols = [("Immer", "Was soll entstehen, welche fertigen Fassungen brauchst du, welcher Termin?"),
            ("Beim Dreh", "Ort und Beteiligte."),
            ("Bei Schnitt auf Distanz", "Rohminuten und Kamerazahl.")]
    for i, (t, d) in enumerate(cols):
        x = 14 + i*58
        line(x, 86, x+52, 86, STEELBLUE, 0.8)
        label(t, x, 92.5, CYAN, 7.6)
        P(d, x, 95.5, 52, 8.6, HexColor("#D3E1EE"), limit=118)
    P("SKYDOWN bestätigt Umfang, Termin und Endpreis, bevor du verbindlich annimmst.", 14, 118, 170, 9.4, ICE)
    mail = "skydownent@gmail.com"
    s = fit_size(mail, "Disp", 34, 170)
    T(mail, 13.3, 145, "Disp", s, ICE)
    wd = width(mail, "Disp", s)
    line(14, 148, 14+wd, 148, CYAN, 1.2)
    c.linkURL("mailto:skydownent@gmail.com", (14*mm, Y(150), (14+wd)*mm, Y(133)), relative=0, thickness=0)
    label("Arbeiten ansehen", 14, 160, ICEBLUE, 7.6)
    yt = "youtube.com/@Skydown-1337"
    wd2 = T(yt, 14, 168, "Cond", 15, ICE)
    c.linkURL("https://www.youtube.com/@Skydown-1337", (14*mm, Y(170), (14+wd2)*mm, Y(162)), relative=0, thickness=0)
    P("Alle Preise sind Entwurfs- und Orientierungspreise, kein verbindliches Angebot. Nettopreise: Geschäftskunden (B2B); "
      "Bruttopreise wie angegeben. Zusatzleistungen nur nach Abstimmung im konkreten Angebot. Geliefert werden die vereinbarten "
      "fertigen Dateien; Rohaufnahmen und Projektdateien gehören nicht zum Standardumfang.", 14, 176, 172, 6.7, MUTE_D, limit=193)
    chrome(16, "anfrage", True, None)
    T("Filmstill · SKYDOWN", W-4, 205, "Body", 6.2, MUTE_D, "r")
    c.showPage()


for fn in [cover, opener, overview, music_open, music_packages, formats, jeden_tag, zwei_finger,
           geschichten, brands, remote, logic, grading, craft, process, contact]:
    fn()
c.save()

# TrimBox/BleedBox für die Druckerei
import pikepdf
pdf = pikepdf.open(OUT, allow_overwriting_input=True)
for p in pdf.pages:
    mb = [float(v) for v in p.MediaBox]
    if PRESS:
        b = B*mm
        p.TrimBox = pikepdf.Array([b, b, mb[2]-b, mb[3]-b])
        p.BleedBox = pikepdf.Array(mb)
    else:
        p.TrimBox = pikepdf.Array(mb)
pdf.docinfo["/Title"] = "SKYDOWN – Angebotsbuch | Filmproduktion und Postproduktion Hamburg"
pdf.save(OUT)

print("Seiten:", TOTAL, "→", OUT)
low = [d for d in DPI_LOG if d[2] < 200]
print("Effektive Auflösung < 200 dpi:", low if low else "keine")
print("Alle:", sorted(set(DPI_LOG)))
