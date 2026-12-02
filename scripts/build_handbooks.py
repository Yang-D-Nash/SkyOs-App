"""Offline handbook publisher. Markdown is canonical; no SDK, upload or dependency install."""
import argparse
import hashlib
import json
import re
from pathlib import Path
from xml.sax.saxutils import escape

from reportlab.lib import colors
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import (
    BaseDocTemplate, CondPageBreak, Frame, NextPageTemplate, PageBreak,
    PageTemplate, Paragraph, Preformatted, Spacer,
)
from reportlab.platypus.tableofcontents import TableOfContents

ROOT = Path(__file__).resolve().parent.parent
SOURCES = ROOT / "docs/handbooks"
MANIFEST = SOURCES / "manifest.json"
OUT = ROOT / "output/pdf"
INK, MUTED, ACCENT = "#15202A", "#51616E", "#416E80"


def register_fonts(directory=None):
    candidates = [Path(directory)] if directory else [
        Path("/System/Library/Fonts/Supplemental"),
        Path("/usr/share/fonts/truetype/dejavu"),
    ]
    for folder in candidates:
        for regular, bold in [("Arial.ttf", "Arial Bold.ttf"), ("DejaVuSans.ttf", "DejaVuSans-Bold.ttf")]:
            if (folder / regular).is_file() and (folder / bold).is_file():
                pdfmetrics.registerFont(TTFont("SkySans", str(folder / regular)))
                pdfmetrics.registerFont(TTFont("SkySans-Bold", str(folder / bold)))
                pdfmetrics.registerFontFamily("SkySans", normal="SkySans", bold="SkySans-Bold", italic="SkySans", boldItalic="SkySans-Bold")
                return
    raise RuntimeError("Unicode fonts missing: supply --font-dir with Arial or DejaVuSans regular/bold. No download attempted.")


def styles():
    def make(name, **values):
        base = dict(fontName="SkySans", fontSize=10.1, leading=15.4, textColor=colors.HexColor(INK),
                    spaceAfter=8, splitLongWords=True)
        base.update(values)
        return ParagraphStyle(name, **base)
    return {
        "body": make("body"),
        "chapter": make("chapter", fontName="SkySans-Bold", fontSize=22, leading=28, spaceAfter=18, keepWithNext=True),
        "heading": make("heading", fontName="SkySans-Bold", fontSize=12, leading=17, spaceBefore=10, spaceAfter=7, keepWithNext=True),
        "bullet": make("bullet", leftIndent=15, firstLineIndent=-11, spaceAfter=5),
        "code": make("code", fontName="Courier", fontSize=7.2, leading=11, backColor=colors.HexColor("#F0F3F5"),
                     borderPadding=9, spaceBefore=6, spaceAfter=13),
        "cover_title": make("cover_title", fontName="SkySans-Bold", fontSize=38, leading=45, textColor=colors.white, spaceAfter=22),
        "cover_text": make("cover_text", fontSize=11, leading=18, textColor=colors.HexColor("#CAD7DD"), spaceAfter=18),
        "cover_label": make("cover_label", fontName="SkySans-Bold", fontSize=9, leading=14, textColor=colors.HexColor("#ADBEC9"), spaceAfter=20),
        "small": make("small", fontSize=8.3, leading=12.5, textColor=colors.HexColor(MUTED)),
    }


def plain(value):
    return value.replace("—", "-").replace("–", "-").replace("‑", "-").replace("\u00a0", " ")


def inline(value):
    """Restricted Markdown: escape first, enable only documented text/link constructs."""
    value = escape(plain(value))
    def link(match):
        label, target = match.groups()
        return f'<link href="{target}" color="{ACCENT}">{label}</link>' if target.startswith("https://") else f"{label} ({target})"
    value = re.sub(r"\[([^\]]+)\]\(([^)]+)\)", link, value)
    value = re.sub(r"\*\*([^*]+)\*\*", r"<b>\1</b>", value)
    value = re.sub(r"`([^`]+)`", r'<font name="Courier">\1</font>', value)
    return value


class Handbook(BaseDocTemplate):
    def __init__(self, path, book, edition):
        super().__init__(str(path), pagesize=A4, leftMargin=49, rightMargin=49, topMargin=70, bottomMargin=54,
                         title=book["title"], author="Skydown / 22kydwn", subject=book["audience"],
                         lang="de-DE" if book["language"] == "de" else "en-GB")
        self.book, self.edition = book, edition
        frame = lambda name: Frame(self.leftMargin, self.bottomMargin, self.width, self.height, id=name,
                                   leftPadding=0, rightPadding=0, topPadding=0, bottomPadding=0)
        self.addPageTemplates([PageTemplate(id="cover", frames=frame("cover"), onPage=self.cover),
                               PageTemplate(id="body", frames=frame("body"), onPage=self.furniture)])

    def cover(self, canvas, _doc):
        w, h = A4
        for i in range(72):
            t = i / 71
            canvas.setFillColor(colors.Color(.035 + .025*t, .05 + .045*t, .07 + .055*t))
            canvas.rect(0, i*h/72, w, h/72+1, fill=1, stroke=0)
        canvas.setStrokeColor(colors.HexColor("#365666")); canvas.setLineWidth(.6)
        canvas.line(49, 153, w-49, 153)
        canvas.setFillColor(colors.HexColor("#F0F4F6")); canvas.setFont("SkySans-Bold", 14)
        canvas.drawString(49, h-41, "22KYDWN / SKYDOWN")
        canvas.setFillColor(colors.HexColor("#ADBEC9")); canvas.setFont("SkySans", 8)
        canvas.drawString(49, 126, self.edition["edition"] + "  /  " + self.book["language"].upper())
        footer = "Dokumentierter Quellstand. Keine Store-/Serverfreigabe." if self.book["language"] == "de" else "Documented source. Not Store or server approval."
        canvas.drawString(49, 108, footer)

    def furniture(self, canvas, doc):
        w, h = A4
        canvas.setStrokeColor(colors.HexColor("#CDD6DC")); canvas.setLineWidth(.5)
        canvas.line(49, h-45, w-49, h-45)
        canvas.setFillColor(colors.HexColor(INK)); canvas.setFont("SkySans-Bold", 8)
        canvas.drawString(49, h-33, "SKYDOWN / " + plain(self.book["audience"]).upper())
        canvas.setFont("SkySans", 7); canvas.setFillColor(colors.HexColor(MUTED))
        canvas.drawString(49, 29, self.edition["edition"] + " | " + self.edition["date"])
        canvas.drawRightString(w-49, 29, str(doc.page-1))

    def afterFlowable(self, flowable):
        key = getattr(flowable, "chapter_key", None)
        if key:
            self.canv.bookmarkPage(key)
            title = flowable.getPlainText()
            self.canv.addOutlineEntry(title, key, level=0)
            self.notify("TOCEntry", (0, title, self.page-1, key))


def markdown_story(source, sheet):
    story, paragraph, code, fenced, chapter = [], [], [], False, 0
    def flush():
        if paragraph:
            story.append(Paragraph(inline(" ".join(paragraph)), sheet["body"]))
            paragraph.clear()
    for line in source.splitlines():
        if line.startswith("```"):
            flush()
            if fenced:
                story.append(Preformatted(plain("\n".join(code)), sheet["code"])); code.clear()
            fenced = not fenced
        elif fenced:
            code.append(line)
        elif line.startswith("# "):
            flush()
        elif line.startswith("## "):
            flush(); story.append(PageBreak()); chapter += 1
            heading = Paragraph(inline(line[3:]), sheet["chapter"])
            heading.chapter_key = f"chapter-{chapter}"
            story.append(heading)
        elif line.startswith("### "):
            flush(); story.append(CondPageBreak(95))
            story.append(Paragraph(inline(line[4:]), sheet["heading"]))
        elif line.startswith("- ") or re.match(r"^\d+\. ", line):
            flush()
            prefix, content = ("-", line[2:]) if line.startswith("- ") else line.split(" ", 1)
            story.append(Paragraph(inline(prefix + " " + content), sheet["bullet"]))
        elif not line.strip():
            flush()
        else:
            if line.startswith(("|", ">", "####")):
                raise ValueError(f"Unsupported handbook Markdown: {line[:70]}")
            paragraph.append(line.strip())
    if fenced: raise ValueError("Unclosed code fence")
    flush()
    return story


def publish(book, edition, output, sheet):
    source = (SOURCES / book["source"]).read_text()
    story = [Spacer(1, 100), Paragraph(inline(book["audience"].upper()), sheet["cover_label"]),
             Paragraph(inline(book["title"]), sheet["cover_title"]), Paragraph(inline(book["subtitle"]), sheet["cover_text"])]
    status = "Öffentliche Anleitung" if book["visibility"] == "public" else "Interne Arbeitsanleitung - nicht für Kundenweitergabe"
    if book["language"] == "en": status = "Public guide"
    story.extend([Paragraph(inline(status), sheet["cover_label"]), NextPageTemplate("body"), PageBreak()])
    story.append(Paragraph("Inhalt" if book["language"] == "de" else "Contents", sheet["chapter"]))
    toc = TableOfContents()
    toc.levelStyles = [ParagraphStyle("TOC", fontName="SkySans", fontSize=10.1, leading=17,
                                     textColor=colors.HexColor(INK), spaceBefore=9, rightIndent=25)]
    story.extend([toc, Spacer(1, 23)])
    story.append(Paragraph("So nutzt du dieses Buch" if book["language"] == "de" else "How to use this guide", sheet["chapter"]))
    intro = ("Beginne mit deinem konkreten Ziel und nutze das Inhaltsverzeichnis oder die PDF-Lesezeichen. "
             "Die Anleitung beschreibt den lokalen Quellenstand am 06.11.2026. Verfügbarkeit und tatsächliche "
             "Freigaben können davon abweichen. Preise, Rechte und Bedingungen stets im aktuellen Produkt prüfen.")
    if book["language"] == "en":
        intro = ("Start with your goal and use the contents or PDF bookmarks. This guide describes documented local source "
                 "on 6 November 2026. Actual availability and approvals may differ. Check current prices, permissions "
                 "and terms in the product itself.")
    story.extend([Paragraph(inline(intro), sheet["body"]), *markdown_story(source, sheet)])
    path = output / book["output"]
    Handbook(path, book, edition).multiBuild(story)
    return {"id": book["id"], "output": book["output"], "source": book["source"],
            "sourceSha256": hashlib.sha256(source.encode()).hexdigest(),
            "pdfSha256": hashlib.sha256(path.read_bytes()).hexdigest()}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUT)
    parser.add_argument("--font-dir", type=Path)
    args = parser.parse_args()
    edition = json.loads(MANIFEST.read_text())
    names = [book["output"] for book in edition["books"]]
    if len(set(names)) != len(names): raise ValueError("Duplicate output filename")
    register_fonts(args.font_dir)
    args.output.mkdir(parents=True, exist_ok=True)
    records = [publish(book, edition, args.output, styles()) for book in edition["books"]]
    (args.output / "handbook-build.json").write_text(json.dumps({"edition": edition["edition"], "books": records}, indent=2) + "\n")
    for record in records: print(record["output"])


if __name__ == "__main__":
    main()
