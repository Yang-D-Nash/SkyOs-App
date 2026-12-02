"""Read-only checks for the offline handbooks. No app tests, SDKs or network."""
import hashlib
import json
import re
from pathlib import Path
import pdfplumber
from pypdf import PdfReader

ROOT = Path(__file__).resolve().parent.parent


def normalized(value):
    return re.sub(r"\s+", "", value.replace("—", "-").replace("–", "-").replace("‑", "-"))


def main():
    source_dir = ROOT / "docs/handbooks"
    manifest = json.loads((source_dir / "manifest.json").read_text())
    published = json.loads((ROOT / "output/pdf/handbook-build.json").read_text())
    assert manifest["edition"] == published["edition"]
    records = {record["id"]: record for record in published["books"]}
    assert set(records) == {book["id"] for book in manifest["books"]}
    total = 0
    for book in manifest["books"]:
        record = records[book["id"]]
        source = (source_dir / book["source"]).read_text()
        path = ROOT / "output/pdf" / book["output"]
        assert record["source"] == book["source"] and record["output"] == book["output"]
        assert hashlib.sha256(source.encode()).hexdigest() == record["sourceSha256"], "Stale source/PDF"
        assert hashlib.sha256(path.read_bytes()).hexdigest() == record["pdfSha256"], "Changed output"
        reader = PdfReader(path)
        headings = re.findall(r"^## (.+)$", source, re.M)
        assert len(reader.outline) == len(headings), "Missing chapter bookmarks"
        content_pages = reader.pages[2:]
        full_text = "\n".join(page.extract_text() or "" for page in content_pages)
        flat = normalized(full_text)
        # Verify every body paragraph/list row, not only keywords or heading presence.
        source_body = source[source.index("## "):]
        for block in re.split(r"\n\s*\n", source_body):
            if block.startswith("```"):
                commands = "\n".join(block.splitlines()[1:-1])
                assert normalized(commands) in flat, f"Command missing in {book['id']}"
                continue
            text = re.sub(r"^#{1,3} ", "", block, flags=re.M)
            text = re.sub(r"\*\*|`", "", text)
            assert normalized(text) in flat, f"Text missing in {book['id']}: {text[:65]}"
        assert "\ufffd" not in full_text and "\u25a0" not in full_text, "Missing glyph"
        with pdfplumber.open(path) as pdf:
            for i, page in enumerate(pdf.pages):
                words = page.extract_words()
                assert len(words) >= 10, f"Empty/suspicious page: {book['id']}:{i+1}"
                for word in words:
                    assert word["x0"] >= 45 and word["x1"] <= page.width-45, f"Horizontal overflow: {book['id']}:{i+1}"
                    assert 15 <= word["top"] <= word["bottom"] <= page.height-15, f"Vertical overflow: {book['id']}:{i+1}"
        total += len(reader.pages)
        print(f"{book['id']}: {len(reader.pages)} pages, {len(headings)} chapters, hashes/text/geometry OK")
    print(f"Handbooks OK: {len(records)} PDFs / {total} pages. Visual review remains separate.")


if __name__ == "__main__":
    main()
