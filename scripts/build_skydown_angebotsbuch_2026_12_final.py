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
SRC, CACHE, FONTS = HERE/"src", HERE/"cache5", Path("/home/claude/fonts")
CACHE.mkdir(exist_ok=True)
PRESS = "--press" in sys.argv
OUT = Path(sys.argv[sys.argv.index("--out")+1]) if "--out" in sys.argv else HERE/"out.pdf"

for name, f in {"Disp": "Bodoni-Display.ttf", "DispB": "Bodoni-DisplayBold.ttf",
                "DispI": "Bodoni-DisplayItalic.ttf", "DispT": "Bodoni-Text.ttf", "DispTI": "Bodoni-TextItalic.ttf", "DispM": "Bodoni-Mid.ttf", "DispMI": "Bodoni-MidItalic.ttf", "DispN": "Bodoni-Num.ttf",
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

c = canvas.Canvas(str(OUT), pagesize=((W+2*B)*mm, (H+2*B)*mm), pageCompression=1, initialFontName="Body", initialFontSize=9)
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
             "DispMI": "Bodoni-MidItalic.ttf", "DispN": "Bodoni-Num.ttf", "Cond": "BarlowCondensed-SemiBold.ttf", "CondB": "BarlowCondensed-Bold.ttf",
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
        if size < 60: return "DispM" + it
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
import numpy as np


def grain(im, amt=4.5, seed=7):
    """Feines, monochromes Filmkorn."""
    a = np.asarray(im).astype(np.float32)
    rng = np.random.default_rng(seed)
    n = rng.normal(0, amt, a.shape[:2]).astype(np.float32)[..., None]
    return Image.fromarray(np.clip(a + n, 0, 255).astype(np.uint8))


def ambient(name, focus=(.5, .5), dark=.40, sat=1.35, frame=None, vignette=.55, key="", blur=38):
    """Ganzseitiges Licht aus dem eigenen Frame: stark weichgezeichnet, abgedunkelt, mit Schatten
    unter dem scharfen Bild und Vignette – wie eine Leinwand im dunklen Raum."""
    out = CACHE/f"amb-{Path(name).stem}-{hashlib.md5(repr((focus, dark, sat, frame, vignette, key, blur)).encode()).hexdigest()[:10]}.jpg"
    CW, CH = W+2*EB, H+2*EB
    k = 150/25.4
    if not out.exists():
        im = Image.open(SRC/name).convert("RGB")
        tw, th = round(CW*k), round(CH*k)
        iw, ih = im.size
        s = max(tw/iw, th/ih)
        im = im.resize((round(iw*s)+2, round(ih*s)+2), Image.LANCZOS)
        cx = min(max(focus[0]*im.width - tw/2, 0), im.width-tw)
        cy = min(max(focus[1]*im.height - th/2, 0), im.height-th)
        im = im.crop((round(cx), round(cy), round(cx)+tw, round(cy)+th))
        im = im.filter(ImageFilter.GaussianBlur(blur))
        im = ImageEnhance.Color(im).enhance(sat)
        im = ImageEnhance.Brightness(im).enhance(dark)
        # Vignette
        vx = np.linspace(-1, 1, tw)[None, :]; vy = np.linspace(-1, 1, th)[:, None]
        v = 1 - vignette*np.clip((vx**2*0.8 + vy**2), 0, 1)
        a = np.asarray(im).astype(np.float32) * v[..., None]
        im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))
        if frame:   # weicher Schatten unter dem Bild
            fx, fy, fw, fh = frame
            sh = Image.new("L", (tw, th), 0)
            ImageDraw.Draw(sh).rectangle([(fx+EB+2)*k, (fy+EB+4)*k, (fx+EB+fw+2)*k, (fy+EB+fh+5)*k], fill=210)
            sh = sh.filter(ImageFilter.GaussianBlur(40))
            im = Image.composite(Image.new("RGB", (tw, th), (0, 0, 0)), im, sh)
        im = grain(im, 3.5)
        im.save(out, quality=90, dpi=(150, 150))
    c.drawImage(str(out), -EB*mm, Y(H+EB), CW*mm, CH*mm)

def prep(name, w, h, focus=(.5, .5), shades=(), tone=None, src_box=None, grain_amt=4.5):
    """Zuschnitt auf Seitenformat, max. 300 dpi, Verläufe fest eingerechnet (druckstabil)."""
    key = hashlib.md5(repr((name, round(w, 2), round(h, 2), focus, shades, tone, src_box, grain_amt, "v2")).encode()).hexdigest()[:12]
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
        if grain_amt and tone != "paper":
            im = grain(im, grain_amt)
        im.save(out, quality=91, subsampling=0, dpi=(300, 300))
    return out


def img(name, x, y, w, h, focus=(.5, .5), shades=(), tone=None, src_box=None, grain_amt=4.5):
    path = prep(name, w, h, focus, shades, tone, src_box, grain_amt)
    c.drawImage(str(path), x*mm, Y(y+h), w*mm, h*mm)


LOGO = SRC/"logo-script.png"      # Original-Scriptlogo (skydown_white_transparent.png), unverändert
LOGO_NAVY = SRC/"logo-navy.png"   # dasselbe Logo, nur Füllfarbe Night Navy für helle Seiten
LOGO_AR = 891/188


def logo(x, y, w, navy=False):
    c.drawImage(str(LOGO_NAVY if navy else LOGO), x*mm, Y(y+w/LOGO_AR), w*mm, (w/LOGO_AR)*mm, mask="auto")


# ---------- wiederkehrende Elemente ----------
CHAPTERS = [("Werk", "werk"), ("Musikvideo", "musik"), ("Marken & Foto", "marken"),
            ("Distanz", "remote"), ("Farbe", "farbe"), ("Dreh", "dreh"), ("Anfrage", "anfrage")]


def bg(col):
    rect(-EB, -EB, W+2*EB, H+2*EB, col)


# =====================================================================
# 01 COVER
# =====================================================================
def cover():
    begin()
    k = 300/25.4
    CW, CH = W+2*EB, H+2*EB
    key = CACHE/"cover-v6.jpg"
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
        comp = grain(comp, 4)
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
    for i, ln in enumerate(["Musikvideo vor Ort", "Film & Foto für Marken", "Schnitt & Grading auf Distanz"]):
        T(ln.upper(), 14, 142 + i*6.2, "CondB", 10.5, ICE if i == 0 else HexColor("#C4D6E6"), track=1.6)
    label("Angebotsbuch  ·  Ausgabe Dezember 2026", 14, 186, ICE, 7.6)
    T("Cover-Motiv: „Doppeltes Kaliber“", 14, 192, "Body", 6.4, MUTE_D)
    T("Original-Artwork, Fassung Petrol Cinema", 14, 195.5, "Body", 6.4, MUTE_D)
    c.bookmarkPage("cover")
    c.showPage()




# =====================================================================
# Wiederkehrend: nur Folio unten links und Ecklogo unten rechts – wie im Video
# =====================================================================
def chrome(no, chapter, dark=True, caption=None, y=200.5, fx=14):
    col = ICE if dark else NIGHT
    no = c.getPageNumber()
    T(f"{no:02d}", fx, y, "CondB", 9, col)
    x = fx + width(f"{no:02d}", "CondB", 9) + 3
    x += label(chapter, x, y, MUTE_D if dark else MUTE_L, 7.2) + 6
    if caption:
        T(caption, x, y, "Body", 6.4, MUTE_D if dark else INK2)
    logo(283-27, y-6.4, 27, navy=not dark)


WM_AR = 2916/3068


def watermark(x, y, h):
    """Stadt-Emblem aus dem Logo-Master, Ton in Ton – wie eine Blindprägung auf hellem Papier."""
    w = h*WM_AR
    c.drawImage(str(SRC/"wm-city.png"), x*mm, Y(y+h), w*mm, h*mm, mask="auto")


def money(x, y, amount, size, col, frm=True, align="l", sub=None, subcol=None):
    """Preis als Typografie: kleines kursives 'ab', Bodoni-Ziffern, darunter Steuerangabe in Versalien."""
    wa = width(amount, "DispN", size)
    absz = max(size*0.42, 6.6)
    wab = width("ab ", "DispI", absz) if frm else 0
    x0 = x - wa - wab if align == "r" else x
    if frm:
        T("ab", x0, y, "DispI", absz, col)
    T(amount, x0 + wab, y, "DispN", size, col)
    if sub:
        label(sub, x0 + wab + wa if align == "r" else x0 + wab, y + max(3.6, size*0.16), subcol or col, 6.6,
              "r" if align == "r" else "l")
    return wa + wab


def entry(x, y, w, name, amount, sub, desc, dark, frm=True, ns=17, ds=8.0, limit=194):
    col = ICE if dark else NIGHT
    T(name, x, y, "Disp", ns, col)
    money(x+w, y, amount, ns, col, frm, "r", sub, ICEBLUE if dark else STEELBLUE)
    h = P(desc, x, y+3.0, w-36, ds, HexColor("#C2D3E2") if dark else INK2, limit=limit)
    return y + 3 + h + 8.5


# =====================================================================
# 02 KALTSTART – Triptychon
# =====================================================================
def opener():
    begin()
    c.bookmarkPage("werk")
    fr = (150, 12, 101, 180)
    ambient("geschichten-11.jpg", (.5, .4), dark=.42, sat=0, frame=fr, key="op", blur=60)
    img("geschichten-11.jpg", *fr, (.5, .42))
    label("SKYDOWN  ·  Filmproduktion & Postproduktion", 14, 30, ICEBLUE, 8)
    T("Erst", 11, 88, "Disp", 92, ICE)
    T("das Bild.", 12, 120, "Disp", 92, ICE)
    T("Dann der Preis.", 14, 142, "DispI", 26, HexColor("#B9C2CC"))
    T("„Geschichten vom Leben“ · Filmstill", 150, 197, "Body", 6.3, HexColor("#C9CED4"))
    chrome(0, "Werk", True)
    c.showPage()


# =====================================================================
# 03 MENÜ – drei Wege
# =====================================================================
def overview():
    begin(); bg(PAPER)
    watermark(150, -30, 290)
    label("Was soll entstehen?", 14, 30, STEELBLUE, 8)
    T("Drei Wege zu deinem Film.", 13.3, 46, "Disp", 30, NIGHT)
    rows = [("01", "Musikvideo vor Ort", "Hook, Part oder ganzer Track – an deinem Ort gedreht, auf den Beat geschnitten.",
             "990 €", True, "brutto  —  Essentials 990 €", "musik", 5),
            ("02", "Marken, Events & Foto", "Produkt-Clips, Social Ads, Recruiting, Highlightfilm und Fotografie.",
             "990 €", True, "netto · B2B  —  Foto ab 249 € brutto", "marken", 13),
            ("03", "Schnitt & Grading auf Distanz", "Du drehst selbst oder mit einem anderen Team. SKYDOWN schneidet, gibt Farbe – oder beides.",
             "190 €", True, "netto · B2B", "remote", 14)]
    y = 82
    for no, t, d, amt, frm, sub, key, pg in rows:
        T(no, 14, y-19, "DispI", 13, STEELBLUE)
        size = fit_size(t, "Disp", 46, 178)
        T(t, 13, y, "Disp", size, NIGHT)
        P(d + f"&nbsp;&nbsp;<font name='CondM' color='#5F86A3'>SEITE {pg:02d}</font> <font name='Body' color='#5F86A3'>→</font>", 14, y+4, 172, 8.8, INK2)
        money(283, y, amt, 46, NIGHT, frm, "r", sub, STEELBLUE)
        c.linkRect("", key, (13*mm, Y(y+14), 283*mm, Y(y-20)), relative=0, thickness=0)
        y += 41
    P("Alle Preise sind Entwurfs- und Orientierungspreise, keine verbindlichen Endpreise. Nettopreise gelten für Geschäftskunden (B2B), "
      "Bruttopreise wie angegeben. Zusatzleistungen nur nach Abstimmung im konkreten Angebot.", 14, 185, 190, 7.0, MUTE_L, limit=195)
    wl = label("Alle Pakete mit Umfang und Lieferung: Seite 20", 283, 179, STEELBLUE, 7.4, "r")
    c.linkRect("", "pakete-alle", ((283-wl)*mm, Y(181), 283*mm, Y(175)), relative=0, thickness=0)
    chrome(3, "Überblick", False)
    c.showPage()


# =====================================================================
# 04 MUSIKVIDEO – Letterbox-Titel
# =====================================================================
def music_open():
    begin(); bg(HexColor("#040506"))
    c.bookmarkPage("musik")
    top, bot = 22, 188
    img("directa-1.jpg", -EB, top, W+2*EB, bot-top, (.56, .5),
        shades=(("l", 150, (4, 5, 6), .82, 0), ("b", 70, (4, 5, 6), .85, 0)), grain_amt=6)
    label("Musikvideo vor Ort", 14, 14, ICEBLUE, 7.6)
    label("„DIRECTA“  ·  Titelstill aus dem Musikvideo", 283, 14, MUTE_D, 7, "r")
    T("Musikvideo", 12, 160, "Disp", 72, ICE)
    T("vor Ort.", 13, 181, "DispI", 44, ICE)
    T("HOOK  ·  PART  ·  MEHRERE PARTS  ·  GANZER TRACK", 14, 197, "CondB", 9, ICE, track=1.8)
    chrome(4, "Musikvideo", True, None, y=205)
    c.showPage()


# =====================================================================
# 05 MUSIKVIDEO – Pakete als Typografie
# =====================================================================
def music_packages():
    begin(); bg(PAPER)
    watermark(-60, 40, 240)
    c.bookmarkPage("pakete")
    label("Musikvideo vor Ort  ·  Der Einstieg", 14, 30, STEELBLUE, 8)
    T("Essentials", 13, 52, "Disp", 38, NIGHT)
    T("990", 9, 118, "Disp", 170, NIGHT)
    wn = width("990", "Disp", 170)
    T("€", 9+wn+2, 86, "Disp", 44, NIGHT)
    label("brutto", 9+wn+3, 96, STEELBLUE, 8)
    y = 130
    for it in ["Ein Drehort, bis zu drei Stunden am Set inklusive Aufbau und Abbau.",
               "Eine fertige Hauptfassung: Hook, einzelner Part, mehrere vereinbarte Parts in einem gemeinsamen Clip "
               "oder ein komplettes Musikvideo mit kompaktem Performance-Konzept.",
               "9:16 oder 16:9. Beat-Schnitt, abgestimmte Farbe, eine Korrekturrunde."]:
        T("—", 14, y+3.1, "Body", 8.8, STEELBLUE)
        y += P(it, 20, y, 118, 8.8, INK2, limit=190) + 2.4
    # rechte Spalte
    x, w = 160, 123
    P("SKYDOWN kommt zu dir: in den Proberaum, auf die Straße, an deine Wunschlocation. "
      "Gedreht wird an einem Ort, geschnitten auf den Beat.", x, 40, w, 9.6, NIGHT, lead=1.5)
    y = 76
    y = entry(x, y, w, "Musikvideo + Social", "1.690 €", "brutto",
              "Bis sechs Stunden, ein Drehort. Ein Musikvideo plus zwei eigenständige Reels. Kreatives Grading, zwei Korrekturrunden.",
              False, ns=20, ds=8.4)
    y = entry(x, y+4, w, "Konzept", "2.490 €", "brutto",
              "Bis acht Stunden, ein Drehort. Bildidee und Shotlist, ein Musikvideo plus zwei Reels. Kreatives Grading, zwei Korrekturrunden.",
              False, ns=20, ds=8.4)
    T("Mehrere Artists", x, y+6, "DispI", 14, NIGHT)
    P("Alle vorab bestätigten Artists teilen sich den gebuchten Drehblock. Zwei bis drei vorbereitete Artists in einem "
      "gemeinsamen Setup sind ein Planungsbeispiel, keine Zusage. Eigenständige Exporte je Artist, weitere Formate, "
      "neue Drehorte und eigene Settings werden separat vereinbart.", x, y+9, w, 7.9, INK2, limit=192)
    chrome(5, "Musikvideo", False)
    c.showPage()


# =====================================================================
# 06 FORMATWAHL – Spuren wie im Schnittprogramm
# =====================================================================
def formats():
    begin(); bg(NIGHT)
    label("Musikvideo  ·  Formatwahl", 14, 30, ICEBLUE, 8)
    T("Was soll aus dem Track werden?", 13, 46, "Disp", 34, ICE)
    opts = [("Hook", [(.40, .52)], "Ein prägnanter Refrain als eigenständiger Clip – sinnvoll für Release-Teaser oder Social, "
                                  "auch ohne vollständiges Musikvideo."),
            ("Part", [(.12, .34)], "Ein vorher festgelegter Part als eigener Film – wenn ein Artist seinen Auftritt zeigen will."),
            ("Mehrere Parts", [(.12, .34), (.55, .77)], "Mehrere vereinbarte Parts in einem gemeinsamen Clip. Eigenständige "
                                                        "Exporte je Artist werden separat vereinbart."),
            ("Ganzer Track", [(0, 1)], "Ein komplettes Musikvideo mit kompaktem Performance-Konzept.")]
    rng = np.random.default_rng(3)
    bars = [0.25 + 0.75*abs(np.sin(k*0.37)*0.6 + rng.random()*0.4) for k in range(100)]
    for i, (name, segs, d) in enumerate(opts):
        y0 = 58 + i*23
        T(name, 14, y0+9, "Disp", 20, ICE)
        for k in range(100):
            bx = 72 + k*1.26
            t = k/100
            on = any(a <= t < b for a, b in segs)
            hh = 1.2 + 11*bars[k]
            rect(bx, y0+6 - hh/2, 0.72, hh, CYAN if on else HexColor("#23394B"))
        P(d, 204, y0+1, 79, 8.2, HexColor("#C2D3E2"), limit=y0+22)
    # Drei Stunden als Timeline
    label("Essentials  ·  so können drei Stunden am Set aussehen", 14, 158, ICEBLUE, 7.6)
    segs = [(25, "Aufbau & Playback", HexColor("#2F5068")), (75, "Hauptperformance", STEELBLUE),
            (45, "Details & zweite Perspektive", ICEBLUE), (35, "Puffer & Abbau", HexColor("#2F5068"))]
    x, bw, t = 14, 269, 0
    T("0:00", 14, 177, "CondM", 7, MUTE_D)
    for mins, name, col in segs:
        sw = bw*mins/180
        rect(x, 162, sw-0.6, 6, col)
        label(f"{mins} Min.  {name}", x, 174, ICE, 6.8)
        t += mins
        T(f"{t//60}:{t % 60:02d}", x+sw-0.6, 177, "CondM", 7, MUTE_D, "r")
        x += sw
    P("Nachvollziehbare Planung, keine Mindestzahl von Takes.", 14, 181, 200, 7.6, MUTE_D, limit=193)
    chrome(6, "Musikvideo", True)
    c.showPage()


# =====================================================================
# 07–09 WERKE – Leinwand im dunklen Raum
# =====================================================================
def jeden_tag():
    begin()
    fr = (150, 15, 99, 176)
    ambient("jeden-tag.jpg", (.5, .5), dark=.55, sat=1.4, frame=fr)
    img("jeden-tag.jpg", *fr, (.5, .5))
    label("Werkbeispiel  ·  Musikvideo", 14, 30, ICEBLUE, 8)
    T("Jeden", 11, 82, "Disp", 96, ICE)
    T("Tag.", 12, 114, "DispI", 96, ICE)
    T("Mave040 – ein Part als eigener Film.", 14, 128, "DispI", 15, HexColor("#F2D9FF"))
    T("9:16  ·  HANDKAMERA  ·  SCHNITT AUF DIE MASTER-TONSPUR", 14, 138, "CondB", 8.5, ICE, track=1.4)
    P("Ein einzelner Part als eigenständige 9:16-Fassung: gebaut fürs Hochformat, mit der Handkamera nah an der "
      "Performance gedreht und auf die Master-Tonspur geschnitten – jede Einstellung sitzt auf dem Takt der fertigen Abmischung.",
      14, 143, 124, 9, ICE, lead=1.5, limit=180)
    T("Für dein Projekt: einzelner Part oder mehrere Parts in einem Clip.", 14, 186, "DispI", 11.5, HexColor("#F2D9FF"))
    T("Frame aus dem fertigen Hochkant-Export", 150, 195, "Body", 6.3, ICE)
    chrome(7, "Musikvideo", True, "„Jeden Tag“ / Mave040")
    c.showPage()


def zwei_finger():
    begin()
    fr = (22, 15, 99, 176)
    ambient("zwei-finger.jpg", (.5, .55), dark=.5, sat=1.3, frame=fr)
    img("zwei-finger.jpg", *fr, (.5, .5))
    x = 140
    label("Werkbeispiel  ·  Musikvideo", x, 30, ICEBLUE, 8)
    T("Zwei", x-1.5, 80, "Disp", 96, ICE)
    T("Finger.", x-1, 112, "Disp", 96, ICE)
    T("BLANK × THADUDE", x, 126, "CondB", 11, HexColor("#FFC98A"), track=2.2)
    P("Titel, Licht und Stadt in einem Bild: Die Typografie gehört zum Film und steht im Frame, "
      "nicht erst auf dem Thumbnail. Ein eigenes Bildmotiv für den Hook im Hochformat.", x, 133, 135, 9.4, ICE, lead=1.5)
    T("Titelkarten und Grafiken denken wir im Schnitt mit.", x, 176, "DispI", 12, HexColor("#FFC98A"))
    chrome(8, "Musikvideo", True, "„Zwei Finger“ – BLANK × ThaDude · Filmstill aus der Sichtungsfassung")
    c.showPage()


def geschichten():
    begin()
    fr = (22, 12, 101, 180)
    ambient("geschichten-2.jpg", (.5, .5), dark=.40, sat=0, frame=fr, key="ge2", blur=60)
    img("geschichten-2.jpg", *fr, (.5, .5))
    x = 140
    label("Werkbeispiel  ·  Musikvideo", x, 30, ICEBLUE, 8)
    T("Geschichten", x-1, 72, "Disp", 62, ICE)
    T("vom Leben.", x, 96, "DispI", 62, ICE)
    T("SCHWARZWEISS  ·  STRASSE  ·  TOTALE", x, 110, "CondB", 9.5, HexColor("#D9DEE3"), track=2)
    P("Schwarzweiß als Entscheidung, nicht als Filter: Ohne Farbe bleiben Gesicht, Geste und Raum. "
      "Die Straße wird zur Bühne, die Totale zum Statement.", x, 117, 125, 9.6, HexColor("#E4E7EA"), lead=1.5)
    T("Welcher Look zu deinem Track passt, legen wir vor dem Dreh fest.", x, 176, "DispI", 11.5, HexColor("#BFC4CA"))
    chrome(0, "Musikvideo", True, "„Geschichten vom Leben“ · Filmstill aus dem Musikvideo")
    c.showPage()


# =====================================================================
# 10 MARKEN, UNTERNEHMEN, EVENTS & FOTO
# =====================================================================
def brands():
    begin(); bg(PAPER)
    c.bookmarkPage("marken")
    watermark(-40, 120, 150)
    img("wedding-pexels-30232951.jpg", 148, 112, W-148+EB, H-112+EB, (.42, .55), tone="paper",
        shades=(("l", 60, (238, 242, 246), 1.0, 0), ("t", 40, (238, 242, 246), 1.0, 0)))
    label("Marken, Unternehmen, Events & Foto", 14, 30, STEELBLUE, 8)
    T("Film und Foto für Marken & Events.", 13, 46, "Disp", 32, NIGHT)
    label("Film  ·  netto, B2B", 14, 62, STEELBLUE, 7.4)
    y = 72
    for n, a, d in [("Produkt-Clip", "990 €", "Bis drei Stunden, ein Produkt, ein Ort. Ein Spot bis 30 Sekunden, ein Format, eine Korrekturrunde."),
                    ("Social Ads", "1.790 €", "Bis fünf Stunden, ein Produkt, ein Ort. Drei Varianten in 9:16 bis je 30 Sekunden, zwei Korrekturrunden."),
                    ("Recruiting kompakt", "1.990 €", "Bis vier Stunden, ein Standort. Ein Interview plus ergänzende Aufnahmen, Film bis "
                                                     "120 Sekunden, deutsche Untertitel, eine Korrekturrunde."),
                    ("Recruiting + Social", "2.990 €", "Bis acht Stunden, ein Standort, bis zu zwei Interviews. Film bis 120 Sekunden und "
                                                      "drei Hochkantclips, deutsche Untertitel, zwei Korrekturrunden.")]:
        y = entry(14, y, 124, n, a, "netto · B2B", d, False, ns=16, ds=7.8)
    x, w = 158, 125
    label("Events & Foto", x, 62, STEELBLUE, 7.4)
    y = entry(x, 72, w, "Hochzeit: Highlightfilm", "1.990 €", "brutto",
              "Bis sechs Stunden Solo-Videoreportage, Highlightfilm von drei bis fünf Minuten. Keine vollständige "
              "Aufzeichnung der Zeremonie und kein gleichzeitig zugesagtes Solo-Foto-und-Video-Paket.", False, ns=16, ds=7.8)
    for n, a, sub, d in [("Artist-Porträt", "249 €", "brutto", "Bis 60 Minuten, ein Ort, fünf bearbeitete Bilder."),
                         ("Standesamt", "490 €", "brutto", "Bis zwei Stunden, ein Ort, 40 bearbeitete Bilder."),
                         ("Team / Brand", "490 €", "netto · B2B", "Bis zwei Stunden, ein Ort, zehn bearbeitete Bilder. Teilnehmerzahl vorab abstimmen.")]:
        y = entry(x, y, w, n, a, sub, d, False, ns=14, ds=7.8)
    T("Event-Highlights und weitere Varianten fragst du individuell an.", x, y+1, "DispI", 10.5, NIGHT)
    T("Symbolbild: Bruno Mattos / Pexels. Keine SKYDOWN-Referenz.", 283, 191.5, "Body", 6.4, NIGHT, "r")
    c.linkURL("https://www.pexels.com/photo/elegant-gold-wedding-rings-on-invitation-30232951/",
              (210*mm, Y(193), 283*mm, Y(189)), relative=0, thickness=0)
    chrome(10, "Marken & Foto", False)
    c.showPage()


# =====================================================================
# 11 SCHNITT & GRADING AUF DISTANZ – über dem Licht eines Drehs
# =====================================================================
def remote():
    begin()
    c.bookmarkPage("remote")
    ambient("bts-6.jpg", (.5, .4), dark=.30, sat=1.2, vignette=.7, blur=50)
    label("Schnitt und Grading auf Distanz", 14, 30, ICEBLUE, 8)
    T("Du drehst.", 12, 58, "Disp", 60, ICE)
    T("Wir machen den Film.", 13.5, 76, "DispI", 30, ICEBLUE)
    P("Du filmst selbst oder mit einem anderen Team. SKYDOWN übernimmt Schnitt, Grading oder beides – "
      "kein Drehtermin, keine Anreise, keine Location.", 170, 46, 113, 9, ICE, lead=1.5)
    L = [("Reel", "190 €", True, "Aus vorsortiertem Material. Drei Reels ab 490 € netto. Laufzeit, Materialmenge und Korrekturen vorab festlegen."),
         ("Interviewfilm", "790 €", True, "Ein fertiger Film bis 120 Sekunden. Materialmenge, Ton und Untertitel vorher abstimmen."),
         ("Creator Edit", "390 €", False, "Bis zwölf Minuten fertiger Film aus bis zu 45 Minuten vorsortiertem Material, eine Kamera. "
                                          "Schnitt, Grundton, Grundfarbe, einfache Titel, eine Korrekturrunde.")]
    R = [("Creator Story", "690 €", True, "Bis zwölf Minuten fertiger Film aus bis zu 90 Minuten Rohmaterial. Redaktionelle Verdichtung, "
                                         "angelieferte B-Roll, Ton, Farblook, einfache Grafiken, zwei Korrekturrunden."),
         ("Creator Story + Shorts", "890 €", True, "Creator Story plus zwei eigenständige Hochkantclips bis 45 Sekunden aus demselben Material."),
         ("Creator Serie", "1.480 €", False, "Vier Creator Edits in einem vereinbarten Monat, nach einem bezahlten Pilotprojekt, "
                                             "ohne automatische Verlängerung.")]
    for col, items in [(14, L), (158, R)]:
        y = 98
        for n, a, frm, d in items:
            y = entry(col, y, 125, n, a, "netto · B2B", d, True, frm=frm, ns=17, ds=7.9)
    P("Große Dateien übergibst du erst nach Annahme der Anfrage über einen vereinbarten Transferweg. "
      "Ein Upload großer Rohdateien in die App ist nicht vorgesehen.", 14, 184, 230, 7.4, MUTE_D, limit=194)
    chrome(11, "Distanz", True)
    c.showPage()


# =====================================================================
# 12 PREISLOGIK
# =====================================================================
def logic():
    begin(); bg(PAPER)
    watermark(178, 40, 200)
    x = 14
    label("Distanz  ·  Preislogik", x, 30, STEELBLUE, 8)
    T("Wovon der Aufwand abhängt.", x-0.7, 48, "Disp", 38, NIGHT)
    fac = [("Rohmaterialdauer", "Jede Minute wird gesichtet, bevor geschnitten wird."),
           ("Kamerazahl", "Mehr Perspektiven heißt mehr Sichtung, Synchronisation und Farbabgleich."),
           ("Tonspuren", "Mehrere Mikrofone oder getrennter Ton werden angelegt und abgemischt."),
           ("Fassungen", "Jedes weitere Format ist ein eigener Schnitt, kein Export-Knopf."),
           ("Untertitel", "Text wird erstellt, geprüft und im Bild gesetzt."),
           ("Kreative Farbe", "Grundfarbe gleicht an, kreatives Grading erzählt mit."),
           ("Korrekturen", "Die Zahl der Runden steht vorher fest.")]
    for i, (t, d) in enumerate(fac):
        xx = x + (i % 3)*90
        yy = 66 + (i//3)*30
        T(f"{i+1:02d}", xx, yy+9, "Disp", 30, ICEBLUE)
        T(t, xx+19, yy+3.5, "Disp", 15, NIGHT)
        P(d, xx+19, yy+6, 62, 8.3, INK2, limit=yy+28)
    T("Kürzer kann richtig sein.", x+90+19, 129.5, "DispI", 15, NIGHT)
    P("Eine Hook statt eines kompletten Videos ist oft die passende Lösung für Release und Social.", x+109, 132.5, 62, 8.3, INK2)
    T("Mehrere Kameras", x, 168, "DispI", 15, NIGHT)
    P("Mehrere Kameras bedeuten nicht nur mehr Geräte: Bevor ein Schnitt entsteht, werden alle Winkel gesichtet, "
      "synchronisiert und farblich angeglichen – deshalb zählt die Kamerazahl im Angebot mit.", x, 171.5, 160, 8.6, INK2, limit=193)
    chrome(0, "Distanz", False, None)
    c.showPage()


# =====================================================================
# 13 GRADING – vier Leinwände
# =====================================================================
def grading():
    begin(); bg(HexColor("#030405"))
    c.bookmarkPage("farbe")
    frames = [("grade-source.jpg", "01", "S-Log3", "Ausgangsbild der Kamera: flach, mit Reserve in Lichtern und Schatten."),
              ("grade-look-0.jpg", "02", "Rec.709", "Technische Wandlung auf normalen Bildschirmkontrast."),
              ("grade-look-2.jpg", "03", "Clean Depth", "Ruhige Tiefe, natürliche Haut, kontrollierte Dunkelheit."),
              ("grade-look-1.jpg", "04", "Impact", "Mehr Kontrast und Dichte für Performance und Social.")]
    g = 1.0
    pw = (W+2*EB-3*g)/4
    for i, (n, no, t, d) in enumerate(frames):
        x = -EB + i*(pw+g)
        img(n, x, -EB, pw, H+2*EB, (.42, .5), shades=(("t", 58, (3, 4, 5), .92, 0), ("b", 62, (3, 4, 5), .95, 0)))
        xt = max(x+6, 14)
        T(no, xt, 166, "CondB", 10, CYAN if i == 3 else ICEBLUE)
        T(t, xt, 177, "Disp", 18, ICE)
        P(d, xt, 180, pw-12, 7.2, HexColor("#C2D3E2"), limit=193)
    label("Farbe", 14, 30, ICEBLUE, 8)
    T("Ein Frame. Vier Fassungen.", 13, 47, "Disp", 38, ICE)
    P("Exakt derselbe echte Frame, derselbe Ausschnitt – umgesetzt mit SKYDOWN-LUTs in DaVinci Resolve.",
      190, 37, 93, 8.4, ICE)
    chrome(13, "Farbe", True, "Echter Frame aus Clip C9315 · vier reale Fassungen, keine Nachbildung")
    c.showPage()


# =====================================================================
# 14 DREH & TECHNIK
# =====================================================================
def craft():
    begin()
    c.bookmarkPage("dreh")
    ambient("bts-2.jpg", (.3, .5), dark=.28, sat=1.1, vignette=.6, blur=55)
    img("bts-2.jpg", W-118, -EB, 118+EB, H+2*EB, (.5, .5), shades=(("l", 26, (10, 12, 16), .8, 0),))
    T("„Jeden Tag“ · am Set", W-6, 188, "Body", 6.3, ICE, "r")
    label("Dreh und Technik", 14, 30, ICEBLUE, 8)
    T("Wie die Bilder", 12, 52, "Disp", 40, ICE)
    T("entstehen.", 13, 68, "DispI", 40, ICE)
    rows = [("Sony FX3 & FX30", "Die Kamera wird nach Motiv und Perspektive gewählt."),
            ("Handkamera", "Der häufigste Ansatz – unmittelbar, nah an der Performance."),
            ("Gimbal", "Für bewusst ruhige, wiederholbare Fahrten."),
            ("Statischer Winkel", "Für Ruhe, die Totale oder eine ergänzende Perspektive."),
            ("Multicam", "Zum Beispiel feste Totale plus aktiv geführte Kamera. Sollen zwei Kameras gleichzeitig aktiv "
                         "geführt werden, wird zusätzliches Personal vorab geklärt."),
            ("DJI Avata 2 · FPV", "Abgestimmte Option, abhängig von Ort, Wetter, Sicherheit und Freigaben. Kein automatischer Paketbestandteil."),
            ("DaVinci Resolve", "Erst Clips korrigieren und angleichen, dann ein gemeinsamer Look für die Timeline. "
                                "Basisfarbe, kreatives Grading oder aufwendiges Detail-Finish nach Sichtung.")]
    y = 82
    for t, d in rows:
        label(t, 14, y+3.3, ICEBLUE, 7.4)
        y += max(P(d, 54, y, 112, 8.3, ICE, limit=172), 4) + 3.6
    T("Kein eigenes Studio.", 14, y+7, "DispI", 14, ICEBLUE)
    P("Gedreht wird bei dir, am Veranstaltungsort oder an einer abgestimmten Wunschlocation. "
      "Die Technik gehört zum vereinbarten Dreh und wird nicht separat vermietet.", 14, y+10, 150, 8.3, ICE, limit=193)
    chrome(14, "Dreh", True)
    c.showPage()


# =====================================================================
# 15 ABLAUF – als Timeline
# =====================================================================
def process():
    begin(); bg(PAPER)
    watermark(175, 95, 170)
    label("Ablauf", 14, 30, STEELBLUE, 8)
    T("Vom Briefing zur fertigen Datei.", 13, 46, "Disp", 32, NIGHT)
    x0, x1 = 26, 283
    # Zeitlineal
    line(x0, 62, x1, 62, RULE_L, 0.5)
    for k in range(0, 52):
        xx = x0 + k*(x1-x0)/51
        line(xx, 62, xx, 60.4 if k % 5 else 58.6, MUTE_L, 0.4)
    clips = [("01", "Anfrage & Briefing", "Projekt, Fassungen, Termin.", 42, HexColor("#2F5068"), ICE),
             ("02", "Planung oder Prüfung", "Drehplanung – oder Prüfung deines Materials.", 50, STEELBLUE, ICE),
             ("03", "Dreh und / oder Schnitt", "Aufnahme vor Ort, Schnitt, Ton, Farbe.", 72, NIGHT, ICE),
             ("04", "Korrekturen", "Die vereinbarten Runden.", 42, HexColor("#4F7590"), ICE),
             ("05", "Prüfung & Export", "Fertige Dateien in den vereinbarten Formaten.", 51, ICEBLUE, NIGHT)]
    tot = sum(cl[3] for cl in clips)
    x = x0
    T("V1", 14, 74, "CondB", 9, NIGHT)
    T("A1", 14, 88, "CondB", 9, NIGHT)
    rng = np.random.default_rng(11)
    for no, t, d, wv, col, tc in clips:
        cw = (x1-x0)*wv/tot
        rect(x+0.3, 65, cw-0.6, 13, col)
        T(no, x+3, 70.2, "CondB", 8, tc)
        T(t.upper(), x+3, 75.4, "CondB", 8, tc, track=0.3)
        P(d, x+1, 97, cw-4, 7.8, INK2, limit=118)
        # Tonspur
        for k in range(int(cw/0.9)):
            hh = 0.8 + 5*abs(np.sin((x+k)*0.5))*rng.random()
            rect(x+0.6+k*0.9, 86 - hh/2, 0.45, hh, HexColor("#9DB4C8"))
        x += cw
    # Playhead
    line(x1-1, 57, x1-1, 92, CYAN, 1.2)
    T("Du bekommst", 14, 136, "Disp", 20, NIGHT)
    P("Die vereinbarten fertigen Dateien – in den vereinbarten Formaten und Fassungen, nach Prüfung exportiert.",
      14, 140, 120, 9, INK2)
    T("Nicht im Standardumfang", 157, 136, "Disp", 20, NIGHT)
    P("Rohaufnahmen und Projektdateien. Mietlocation, Anreise außerhalb des vereinbarten Bereichs und nötige "
      "Drehfreigaben werden vor der Bestätigung geklärt.", 157, 140, 126, 9, INK2)
    T("Anfrage statt Sofortkauf.", 14, 172, "DispI", 22, NIGHT)
    P("Du nennst dein Projekt. SKYDOWN bestätigt Umfang, Termin und Endpreis – erst danach nimmst du verbindlich an.",
      14, 176, 200, 9.2, INK2, limit=194)
    chrome(15, "Ablauf", False)
    c.showPage()


# =====================================================================
# 16 ANFRAGE
# =====================================================================
def contact():
    begin(); bg(NIGHT)
    c.bookmarkPage("anfrage")
    # riesiges Script-Logo, Ton in Ton, angeschnitten
    lw = 300
    c.drawImage(str(SRC/"wm-script-dark.png"), 60*mm, Y(-12+lw/LOGO_AR), lw*mm, (lw/LOGO_AR)*mm, mask="auto")
    label("Anfrage", 14, 30, ICEBLUE, 8)
    T("Dein Projekt.", 12, 60, "Disp", 60, ICE)
    T("Deine Anfrage.", 13, 84, "DispI", 60, ICEBLUE)
    cols = [("Immer", "Was soll entstehen, welche fertigen Fassungen brauchst du, welcher Termin?"),
            ("Beim Dreh", "Ort und Beteiligte."),
            ("Bei Schnitt auf Distanz", "Rohminuten und Kamerazahl.")]
    for i, (t, d) in enumerate(cols):
        xx = 14 + i*62
        label(t, xx, 99, ICEBLUE, 7.4)
        P(d, xx, 102, 56, 8.8, ICE, limit=122)
    P("Deine Anfrage ist unverbindlich. SKYDOWN bestätigt Umfang, Termin und Endpreis, bevor du verbindlich annimmst.", 14, 121, 200, 9.4, ICEBLUE)
    mail = "skydownent@gmail.com"
    s = fit_size(mail, "Disp", 52, 200)
    T(mail, 12.5, 152, "Disp", s, ICE)
    wd = width(mail, "Disp", s)
    c.linkURL("mailto:skydownent@gmail.com", (13*mm, Y(156), (13+wd)*mm, Y(136)), relative=0, thickness=0)
    yt = "youtube.com/@Skydown-1337"
    label("Arbeiten ansehen", 14, 165, ICEBLUE, 7.4)
    wd2 = T(yt, 14, 173, "Cond", 15, ICE)
    c.linkURL("https://www.youtube.com/@Skydown-1337", (14*mm, Y(175), (14+wd2)*mm, Y(167)), relative=0, thickness=0)
    P("Alle Preise sind Entwurfs- und Orientierungspreise, kein verbindliches Angebot. Nettopreise: Geschäftskunden (B2B); "
      "Bruttopreise wie angegeben. Zusatzleistungen nur nach Abstimmung im konkreten Angebot. Geliefert werden die vereinbarten "
      "fertigen Dateien; Rohaufnahmen und Projektdateien gehören nicht zum Standardumfang.", 14, 180, 200, 6.6, MUTE_D, limit=195)
    chrome(0, "Anfrage", True)
    c.showPage()


# =====================================================================
# WERK: DOPPELTES KALIBER – Key Art, zwei Grading-Welten
# =====================================================================
def kaliber():
    begin()
    s = 176
    fr = (W-14-s, 17, s, s)
    ambient("silver.png", (.5, .5), dark=.38, sat=0, frame=fr, key="silver", blur=60)
    img("silver.png", *fr, (.5, .5), grain_amt=0)
    T("Original-Artwork „Doppeltes Kaliber“ · Fassung Silver Contrast", W-14-s, 197.5, "Body", 6.3, ICE)
    label("Werkbeispiel  ·  Key Art", 14, 30, ICEBLUE, 8)
    T("Doppeltes", 12, 66, "Disp", 44, ICE)
    T("Kaliber.", 13, 86, "DispI", 44, ICE)
    T("MAVE040  ·  TANGAJOE007", 14, 99, "CondB", 9.5, HexColor("#D9DEE3"), track=2)
    P("Ein Motiv, zwei Welten: Auf dem Buchcover steht die Fassung <i>Petrol Cinema</i>, hier dasselbe "
      "Artwork als <i>Silver Contrast</i>. Gleiches Bild, anderes Grading – und plötzlich eine andere Geschichte.",
      14, 106, 82, 9, HexColor("#E4E7EA"), lead=1.5, limit=170)
    chrome(0, "Werk", True, None)
    c.showPage()


# =====================================================================
# FARBE: VORHER / NACHHER – echte Wipes
# =====================================================================
def wipe_prep(a, b, w, h, split, key):
    out = CACHE/f"wipe-{key}.jpg"
    if not out.exists():
        A = Image.open(SRC/a).convert("RGB"); Bm = Image.open(SRC/b).convert("RGB")
        ar = w/h
        iw, ih = A.size
        cw, ch = (ih*ar, ih) if iw/ih > ar else (iw, iw/ar)
        box = (round((iw-cw)/2), round((ih-ch)/2), round((iw+cw)/2), round((ih+ch)/2))
        A, Bm = A.crop(box), Bm.crop(box)
        sx = round(A.width*split)
        comp = Bm.copy(); comp.paste(A.crop((0, 0, sx, A.height)), (0, 0))
        d = ImageDraw.Draw(comp)
        lw = max(2, round(A.width*0.004))
        d.rectangle([sx-lw//2, 0, sx+lw//2, A.height], fill=(94, 235, 255))
        r = round(A.width*0.035); cy = round(A.height*0.5)
        d.ellipse([sx-r, cy-r, sx+r, cy+r], outline=(94, 235, 255), width=lw)
        comp = grain(comp, 3)
        comp.save(out, quality=92, dpi=(300, 300))
    return out


def before_after():
    begin()
    fw, fh = 101, 180
    x0 = W-14-fw-20
    ambient("C9332-look-2.jpg", (.5, .5), dark=.36, sat=1.3, frame=(x0, 12, fw, fh), key="ba2", blur=60)
    path = wipe_prep("C9332-source.jpg", "C9332-look-2.jpg", fw, fh, .5, "C9332-single")
    c.drawImage(str(path), x0*mm, Y(12+fh), fw*mm, fh*mm)
    DPI_LOG.append((c.getPageNumber(), "C9332", round(1080/(fw/25.4))))
    label("S-Log3", x0+3, 18.5, ICE, 7.2)
    label("SKYDOWN  ·  Clean Depth", x0+fw-3, 18.5, ICE, 7.2, "r")
    T("Echter Frame · Clip C9332 · links Kamera-Original, rechts gegradet", x0, 197, "Body", 6.3, ICE)
    label("Farbe  ·  Vorher / Nachher", 14, 30, ICEBLUE, 8)
    T("Vorher.", 12, 70, "Disp", 62, HexColor("#8E9FB0"))
    T("Nachher.", 12, 96, "DispI", 62, ICE)
    P("Links vom Strich das flache S-Log3-Bild direkt aus der Kamera, rechts derselbe Frame mit SKYDOWN-Look. "
      "Kein Filter-Preset, sondern Korrektur, Angleichung und ein Look für die ganze Timeline.",
      14, 108, 112, 9.4, ICE, lead=1.5, limit=170)
    for i, t in enumerate(["Basisfarbe.", "Kreatives Grading.", "Detail-Finish."]):
        T(t, 14, 150 + i*8, "DispI", 15, ICEBLUE)
    P("Was dein Projekt braucht, entscheiden wir nach der Sichtung.", 14, 171, 112, 8.4, MUTE_D, limit=190)
    chrome(0, "Farbe", True, None)
    c.showPage()


# =====================================================================
# RÜCKSEITE – Emblem
# =====================================================================
def back():
    begin()
    out = CACHE/"back-glow.jpg"
    k = 150/25.4
    CW, CH = W+2*EB, H+2*EB
    if not out.exists():
        tw, th = round(CW*k), round(CH*k)
        yy, xx = np.mgrid[0:th, 0:tw]
        cx, cy = tw/2, th*0.40
        r = np.sqrt(((xx-cx)/(tw*0.42))**2 + ((yy-cy)/(th*0.55))**2)
        g = np.clip(1 - r, 0, 1)**1.8
        base = np.array([5, 12, 20], np.float32); glow = np.array([40, 78, 108], np.float32)
        a = base + (glow-base)*g[..., None]
        grain(Image.fromarray(a.astype(np.uint8)), 3).save(out, quality=92)
    c.drawImage(str(out), -EB*mm, Y(H+EB), CW*mm, CH*mm)
    eh = 205
    ew = eh*2160/3840
    ex = (W-ew)/2
    c.drawImage(str(SRC/"emblem3d.png"), ex*mm, Y(-22+eh), ew*mm, eh*mm, mask="auto")
    DPI_LOG.append((c.getPageNumber(), "emblem3d.png", round(2160/(ew/25.4))))
    T("Filmproduktion & Postproduktion  ·  Hamburg", W/2, 172, "DispI", 14, ICEBLUE, "c")
    mail = "skydownent@gmail.com"
    wd = T(mail, W/2, 184, "Cond", 14, ICE, "c")
    c.linkURL("mailto:skydownent@gmail.com", ((W/2-wd/2)*mm, Y(186), (W/2+wd/2)*mm, Y(179)), relative=0, thickness=0)
    yt = "youtube.com/@Skydown-1337"
    wd2 = T(yt, W/2, 192, "CondM", 9.5, MUTE_D, "c")
    c.linkURL("https://www.youtube.com/@Skydown-1337", ((W/2-wd2/2)*mm, Y(194), (W/2+wd2/2)*mm, Y(188.5)), relative=0, thickness=0)
    c.showPage()


# =====================================================================
# MARKE – Fata Morgana
# =====================================================================
def manifest():
    begin()
    out = CACHE/"manifest-v1.jpg"
    dpi = 183
    k = dpi/25.4
    CW, CH = W+2*EB, H+2*EB
    s = 150
    fx, fy = 140, 24                      # Position der Grafik (Trim-Koordinaten)
    if not out.exists():
        tw, th = round(CW*k), round(CH*k)
        art = Image.open(SRC/"fata.png").convert("RGB").resize((round(s*k), round(s*k)), Image.LANCZOS)
        base = art.resize((tw, th), Image.LANCZOS).filter(ImageFilter.GaussianBlur(80))
        base = ImageEnhance.Brightness(base).enhance(.35)
        bg_col = Image.new("RGB", (tw, th), (6, 8, 12))
        base = Image.blend(base, bg_col, .55)
        m = Image.new("L", art.size, 0)
        d = ImageDraw.Draw(m)
        f = round(18*k)
        for i in range(f):
            v = round(255*(i/f)**1.5)
            d.rectangle([i, i, art.width-1-i, art.height-1-i], outline=v)
        d.rectangle([f, f, art.width-1-f, art.height-1-f], fill=255)
        base.paste(art, (round((fx+EB)*k), round((fy+EB)*k)), m)
        vx = np.linspace(-1, 1, tw)[None, :]; vy = np.linspace(-1, 1, th)[:, None]
        v = 1 - .55*np.clip(vx**2*.8 + vy**2, 0, 1)
        base = Image.fromarray(np.clip(np.asarray(base).astype(np.float32)*v[..., None], 0, 255).astype(np.uint8))
        grain(base, 3).save(out, quality=93, dpi=(dpi, dpi))
    c.drawImage(str(out), -EB*mm, Y(H+EB), CW*mm, CH*mm)
    DPI_LOG.append((c.getPageNumber(), "fata.png", round(1080/(s/25.4))))
    label("SKYDOWN  ·  Hamburg", 14, 30, ICEBLUE, 8)
    for i, wd in enumerate(["Film.", "Schnitt.", "Farbe."]):
        T(wd, 12, 74 + i*28, "Disp" if i != 1 else "DispI", 64, ICE)
    P("Filmproduktion und Postproduktion aus Hamburg. Vor Ort gedreht – oder aus deinem Material "
      "geschnitten und gegradet.", 14, 150, 110, 10, HexColor("#C9D6E2"), lead=1.5)
    chrome(0, "Marke", True)
    c.showPage()


# =====================================================================
# WERKSTATT – Logo und Titel im Bild (Motion-System)
# =====================================================================
def motion():
    begin()
    fw, fh = 84, 149
    xs = [W-14-2*fw-6, W-14-fw]
    ambient("motion-intro.png", (.5, .55), dark=.32, sat=1.1, frame=(xs[0], 24, 2*fw+6, fh), key="mo2", blur=60)
    for x, n, cap in [(xs[0], "motion-intro.png", "Intro"), (xs[1], "motion-eck.png", "Ecklogo")]:
        img(n, x, 24, fw, fh, (.5, .5))
        label(cap, x, 180, ICE, 7.2)
    T("SKYDOWN Motion System · Vorschau-Frames", xs[0], 197, "Body", 6.3, ICE)
    label("Werkstatt  ·  Titel & Grafik", 14, 30, ICEBLUE, 8)
    T("Dein Logo.", 12, 70, "Disp", 44, ICE)
    T("Im Takt.", 12, 89, "DispI", 44, ICEBLUE)
    P("Intro, Ecklogo und Titelkarten werden im Schnitt mitgedacht: Sie kommen auf einen Beat, "
      "sitzen im sicheren Bildbereich und kämpfen nicht mit dem Gesicht um Aufmerksamkeit.",
      14, 104, 76, 9.2, ICE, lead=1.5, limit=170)
    P("Welche Einblendungen dein Film bekommt, steht im konkreten Angebot.", 14, 172, 76, 8.2, MUTE_D, limit=190)
    chrome(0, "Werkstatt", True)
    c.showPage()


# =====================================================================
# EINE QUELLE FÜR BUCH UND APP: alle Pakete strukturiert
# =====================================================================
DASH = "–"
CATALOG = [
  {"bereich": "Vor Ort", "gruppe": "Musikvideo", "pakete": [
    {"id": "mv-essentials", "name": "Essentials", "ab": False, "preis": 990, "steuer": "brutto",
     "umfang": "1 Drehort, bis 3 Std. am Set inkl. Auf- und Abbau",
     "lieferung": "1 fertige Hauptfassung: Hook, einzelner Part, mehrere vereinbarte Parts in einem Clip oder komplettes Musikvideo "
                  "mit kompaktem Performance-Konzept · 9:16 oder 16:9 · Beat-Schnitt · abgestimmte Farbe",
     "korrekturen": "1",
     "hinweis": "Alle vorab bestätigten Artists teilen sich den Drehblock. Eigenständige Exporte je Artist, weitere Formate, "
                "neue Drehorte und eigene Settings separat."},
    {"id": "mv-social", "name": "Musikvideo + Social", "ab": True, "preis": 1690, "steuer": "brutto",
     "umfang": "1 Drehort, bis 6 Std.",
     "lieferung": "1 Musikvideo + 2 eigenständige Reels · kreatives Grading", "korrekturen": "2", "hinweis": ""},
    {"id": "mv-konzept", "name": "Konzept", "ab": True, "preis": 2490, "steuer": "brutto",
     "umfang": "1 Drehort, bis 8 Std. · Bildidee und Shotlist",
     "lieferung": "1 Musikvideo + 2 Reels · kreatives Grading", "korrekturen": "2", "hinweis": ""}]},
  {"bereich": "Vor Ort", "gruppe": "Marken & Unternehmen", "pakete": [
    {"id": "brand-produkt", "name": "Produkt-Clip", "ab": True, "preis": 990, "steuer": "netto · B2B",
     "umfang": "1 Ort, 1 Produkt, bis 3 Std.", "lieferung": "1 Spot bis 30 Sek. in 1 Format", "korrekturen": "1", "hinweis": ""},
    {"id": "brand-socialads", "name": "Social Ads", "ab": True, "preis": 1790, "steuer": "netto · B2B",
     "umfang": "1 Ort, 1 Produkt, bis 5 Std.", "lieferung": "3 Varianten in 9:16, je bis 30 Sek.", "korrekturen": "2", "hinweis": ""},
    {"id": "corp-recruiting", "name": "Recruiting kompakt", "ab": True, "preis": 1990, "steuer": "netto · B2B",
     "umfang": "1 Standort, bis 4 Std. · 1 Interview + ergänzende Aufnahmen",
     "lieferung": "1 Film bis 120 Sek. · deutsche Untertitel", "korrekturen": "1", "hinweis": ""},
    {"id": "corp-recruiting-social", "name": "Recruiting + Social", "ab": True, "preis": 2990, "steuer": "netto · B2B",
     "umfang": "1 Standort, bis 8 Std. · bis zu 2 Interviews",
     "lieferung": "1 Film bis 120 Sek. + 3 Hochkantclips · deutsche Untertitel", "korrekturen": "2", "hinweis": ""}]},
  {"bereich": "Vor Ort", "gruppe": "Events & Foto", "pakete": [
    {"id": "wedding-highlight", "name": "Hochzeit: Highlightfilm", "ab": True, "preis": 1990, "steuer": "brutto",
     "umfang": "bis 6 Std. Solo-Videoreportage", "lieferung": "1 Highlightfilm, 3–5 Min.", "korrekturen": DASH,
     "hinweis": "Keine vollständige Aufzeichnung der Zeremonie, kein gleichzeitig zugesagtes Solo-Foto-und-Video-Paket."},
    {"id": "foto-artist", "name": "Artist-Porträt", "ab": True, "preis": 249, "steuer": "brutto",
     "umfang": "1 Ort, bis 60 Min.", "lieferung": "5 bearbeitete Bilder", "korrekturen": DASH, "hinweis": ""},
    {"id": "foto-standesamt", "name": "Standesamt", "ab": True, "preis": 490, "steuer": "brutto",
     "umfang": "1 Ort, bis 2 Std.", "lieferung": "40 bearbeitete Bilder", "korrekturen": DASH, "hinweis": ""},
    {"id": "foto-team", "name": "Team / Brand", "ab": True, "preis": 490, "steuer": "netto · B2B",
     "umfang": "1 Ort, bis 2 Std. · Teilnehmerzahl vorab abstimmen", "lieferung": "10 bearbeitete Bilder", "korrekturen": DASH, "hinweis": ""},
    {"id": "event-individuell", "name": "Event-Highlights & weitere Varianten", "ab": False, "preis": None, "steuer": "",
     "umfang": "individuell", "lieferung": "individuell", "korrekturen": DASH, "hinweis": "Preis nach Abstimmung."}]},
  {"bereich": "Auf Distanz", "gruppe": "Schnitt & Grading", "pakete": [
    {"id": "remote-reel", "name": "Reel", "ab": True, "preis": 190, "steuer": "netto · B2B",
     "umfang": "aus vorsortiertem Material", "lieferung": "1 Reel · Laufzeit und Materialmenge vorab festgelegt",
     "korrekturen": "vorab festgelegt", "hinweis": ""},
    {"id": "remote-3reels", "name": "Drei Reels", "ab": True, "preis": 490, "steuer": "netto · B2B",
     "umfang": "aus vorsortiertem Material", "lieferung": "3 Reels · Laufzeit und Materialmenge vorab festgelegt",
     "korrekturen": "vorab festgelegt", "hinweis": ""},
    {"id": "remote-interview", "name": "Interviewfilm", "ab": True, "preis": 790, "steuer": "netto · B2B",
     "umfang": "Materialmenge, Ton und Untertitel vorher abgestimmt", "lieferung": "1 fertiger Film bis 120 Sek.",
     "korrekturen": DASH, "hinweis": ""},
    {"id": "creator-edit", "name": "Creator Edit", "ab": False, "preis": 390, "steuer": "netto · B2B",
     "umfang": "bis 45 Min. vorsortiertes Material, 1 Kamera",
     "lieferung": "Film bis 12 Min. · Schnitt, Grundton, Grundfarbe, einfache Titel", "korrekturen": "1", "hinweis": ""},
    {"id": "creator-story", "name": "Creator Story", "ab": True, "preis": 690, "steuer": "netto · B2B",
     "umfang": "bis 90 Min. Rohmaterial",
     "lieferung": "Film bis 12 Min. · redaktionelle Verdichtung, angelieferte B-Roll, Ton, Farblook, einfache Grafiken",
     "korrekturen": "2", "hinweis": ""},
    {"id": "creator-story-shorts", "name": "Creator Story + Shorts", "ab": True, "preis": 890, "steuer": "netto · B2B",
     "umfang": "wie Creator Story", "lieferung": "Creator Story + 2 eigenständige Hochkantclips bis 45 Sek. aus demselben Material",
     "korrekturen": "2", "hinweis": ""},
    {"id": "creator-serie", "name": "Creator Serie", "ab": False, "preis": 1480, "steuer": "netto · B2B",
     "umfang": "4 Creator Edits in einem vereinbarten Monat",
     "lieferung": "4 Filme im Umfang des Creator Edit", "korrekturen": "je 1",
     "hinweis": "Nach einem bezahlten Pilotprojekt, ohne automatische Verlängerung."}]},
]

IMMER = [
    ("Fertige Dateien", "Geliefert werden die vereinbarten fertigen Exporte – keine Rohaufnahmen, keine Projektdateien."),
    ("Technik", "Die eigene Technik gehört zum vereinbarten Dreh. Kein separater Geräteverleih."),
    ("Drehort", "Bei dir, am Veranstaltungsort oder an einer abgestimmten Wunschlocation. Kein eigenes Studio. Mietlocation, "
                "Anreise außerhalb des vereinbarten Bereichs und Drehfreigaben werden vor der Bestätigung geklärt."),
    ("Extras", "Weitere Fassungen oder Formate, zusätzliche Drehzeit oder Drehorte, weitere Korrekturrunden oder FPV "
               "nur nach Abstimmung im konkreten Angebot."),
    ("Auf Distanz", "Rohmaterialdauer zählt über alle Kameras. Große Dateien erst nach Annahme der Anfrage über einen "
                    "vereinbarten Transferweg."),
    ("Preise", "Entwurfs- und Orientierungspreise. Netto = Geschäftskunden (B2B), brutto wie angegeben. "
               "Den Endpreis bestätigt SKYDOWN vor deiner Zusage."),
]


def eur(n):
    return f"{n:,.0f} €".replace(",", ".")


def spec_page(title_a, title_b, groups, notes=False):
    begin(); bg(PAPER)
    watermark(190, 105, 150)
    label("Alle Pakete auf einen Blick", 14, 26, STEELBLUE, 8)
    T(title_a, 13, 41, "Disp", 30, NIGHT)
    if title_b:
        T(title_b, 13 + width(title_a + " ", "Disp", 30), 41, "DispI", 30, STEELBLUE)
    cols = [("Paket", 14), ("Umfang", 66), ("Du bekommst", 128), ("Korrekturen", 224)]
    y = 52
    for t, x in cols:
        label(t, x, y, MUTE_L, 6.6)
    label("Preis", 283, y, MUTE_L, 6.6, "r")
    y += 3
    for g in groups:
        y += 4.5
        T(g["gruppe"], 14, y, "DispI", 12.5, STEELBLUE)
        y += 2.6
        for pk in g["pakete"]:
            line(14, y, 283, y, RULE_L, 0.4)
            y0 = y + 2.4
            h0 = P(pk["name"], 14, y0-0.6, 50, 10.5, NIGHT, font="DispT", lead=1.15, limit=196)
            h1 = P(pk["umfang"], 66, y0, 56, 7.3, INK2, lead=1.32, limit=196)
            txt = pk["lieferung"] + (f"<br/><font color='#6C8093'>{pk['hinweis']}</font>" if pk["hinweis"] else "")
            h2 = P(txt, 128, y0, 90, 7.3, NIGHT, lead=1.32, limit=196)
            T(pk["korrekturen"], 224, y0+3.0, "Body", 7.4, NIGHT)
            if pk["preis"] is None:
                T("auf Anfrage", 283, y0+3.4, "DispI", 10.5, NIGHT, "r")
            else:
                money(283, y0+3.4, eur(pk["preis"]), 10.5, NIGHT, pk["ab"], "r", pk["steuer"], STEELBLUE)
            y = y0 + max(h0-0.6, h1, h2, 6.4) + 2.2
    line(14, y, 283, y, RULE_L, 0.4)
    T("„–“ = wird im konkreten Angebot festgelegt.", 14, y+5, "Body", 6.6, MUTE_L)
    assert y < 192, f"Tabelle zu lang: {y}"
    return y


def notes_block(y):
    T("In jedem Paket", 14, y, "DispI", 14, NIGHT)
    y += 3
    colw, gap = 84, 8.5
    yy = [y, y, y]
    for i, (t, d) in enumerate(IMMER):
        col = i % 3
        x = 14 + col*(colw+gap)
        label(t, x, yy[col]+3.5, STEELBLUE, 6.8)
        yy[col] += 5 + P(d, x, yy[col]+5, colw, 7.4, INK2, lead=1.35, limit=195) + 2.5


def specs_vor_ort():
    spec_page("Was du buchst.", "Vor Ort.", CATALOG[:2])
    c.bookmarkPage("pakete-alle")
    chrome(0, "Pakete", False)
    c.showPage()


def specs_foto():
    y = spec_page("Was du buchst.", "Events & Foto.", CATALOG[2:3])
    notes_block(max(y + 16, 128))
    chrome(0, "Pakete", False)
    c.showPage()


def specs_distanz():
    y = spec_page("Was du buchst.", "Auf Distanz.", CATALOG[3:])
    y = max(y + 16, 146)
    T("So kommt dein Material zu uns", 14, y, "DispI", 14, NIGHT)
    steps = [("01  Anfrage", "Projekt, gewünschte Fassungen, Termin – dazu Rohminuten und Kamerazahl. Optional ein Sichtungslink."),
             ("02  Bestätigung", "SKYDOWN legt fest: nur Schnitt, nur Grading oder beides, Formate, Korrekturrunden und Endpreis."),
             ("03  Übergabe", "Erst nach Annahme: Dateien über einen vereinbarten Transferweg. Kein Upload großer Rohdateien in die App."),
             ("04  Lieferung", "Die vereinbarten fertigen Exporte. Die Lieferfrist wird ab vollständigem, verwendbarem Material vereinbart.")]
    for i, (t, d) in enumerate(steps):
        x = 14 + i*68
        label(t, x, y+8, STEELBLUE, 6.8)
        P(d, x, y+10, 62, 7.4, INK2, lead=1.35, limit=195)
    chrome(0, "Pakete", False)
    c.showPage()


def export_catalog(path):
    import json
    data = {"stand": "2026-12-02", "hinweis": "Entwurfs- und Orientierungspreise. Endpreis wird vor der Zusage bestätigt. "
            "Netto = B2B. Keine Buchungs- oder Zahlungsfunktion damit verbunden.",
            "bereiche": CATALOG, "inJedemPaket": [{"titel": t, "text": d} for t, d in IMMER],
            "anfrage": {"immer": ["Projekt / was entstehen soll", "gewünschte fertige Fassungen", "Termin"],
                        "vorOrt": ["Ort", "Beteiligte"], "aufDistanz": ["Rohminuten", "Kamerazahl"],
                        "kontakt": "skydownent@gmail.com", "portfolio": "https://www.youtube.com/@Skydown-1337"}}
    Path(path).write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")


for fn in [cover, manifest, opener, overview, music_open, music_packages, formats, jeden_tag, zwei_finger,
           motion, geschichten, kaliber, brands, remote, logic, grading, before_after, craft, process,
           specs_vor_ort, specs_foto, specs_distanz, contact, back]:
    fn()
c.save()
if "--catalog" in sys.argv:
    export_catalog(sys.argv[sys.argv.index("--catalog")+1])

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

print("Seiten:", len(pdf.pages), "→", OUT)
low = [d for d in DPI_LOG if d[2] < 200]
print("Effektive Auflösung < 200 dpi:", low if low else "keine")
print("Alle:", sorted(set(DPI_LOG)))
