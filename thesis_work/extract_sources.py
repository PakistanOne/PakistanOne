from __future__ import annotations

import re
import sys
import zipfile
from pathlib import Path

from lxml import etree
from pypdf import PdfReader


W = {"w": "http://schemas.openxmlformats.org/wordprocessingml/2006/main"}
A = {"a": "http://schemas.openxmlformats.org/drawingml/2006/main"}


def natural_key(value: str):
    return [int(part) if part.isdigit() else part.lower() for part in re.split(r"(\d+)", value)]


def extract_docx(path: Path) -> str:
    with zipfile.ZipFile(path) as archive:
        root = etree.fromstring(archive.read("word/document.xml"))
    blocks: list[str] = []
    body = root.find("w:body", W)
    if body is None:
        return ""
    for child in body:
        tag = etree.QName(child).localname
        if tag == "p":
            text = "".join(child.xpath(".//w:t/text()", namespaces=W)).strip()
            if text:
                style = child.find("w:pPr/w:pStyle", W)
                style_name = style.get(f"{{{W['w']}}}val") if style is not None else ""
                blocks.append(f"[{style_name}] {text}" if style_name else text)
        elif tag == "tbl":
            rows = []
            for row in child.findall("w:tr", W):
                cells = []
                for cell in row.findall("w:tc", W):
                    value = " ".join(t.strip() for t in cell.xpath(".//w:t/text()", namespaces=W) if t.strip())
                    cells.append(value)
                rows.append(" | ".join(cells))
            if rows:
                blocks.append("\n".join(rows))
    return "\n\n".join(blocks)


def extract_pptx(path: Path) -> str:
    with zipfile.ZipFile(path) as archive:
        names = archive.namelist()
        slides = sorted(
            [name for name in names if re.fullmatch(r"ppt/slides/slide\d+\.xml", name)],
            key=natural_key,
        )
        sections = []
        for index, slide_name in enumerate(slides, start=1):
            root = etree.fromstring(archive.read(slide_name))
            texts = [t.strip() for t in root.xpath(".//a:t/text()", namespaces=A) if t.strip()]
            note_name = f"ppt/notesSlides/notesSlide{index}.xml"
            notes = []
            if note_name in names:
                note_root = etree.fromstring(archive.read(note_name))
                notes = [t.strip() for t in note_root.xpath(".//a:t/text()", namespaces=A) if t.strip()]
            section = [f"## Slide {index}", *texts]
            if notes:
                section.extend(["### Notes", *notes])
            sections.append("\n".join(section))
    return "\n\n".join(sections)


def extract_pdf(path: Path) -> str:
    reader = PdfReader(str(path))
    sections = []
    for index, page in enumerate(reader.pages, start=1):
        sections.append(f"## Page {index}\n{page.extract_text() or ''}")
    return "\n\n".join(sections)


def main() -> None:
    if len(sys.argv) != 3:
        raise SystemExit("usage: extract_sources.py INPUT OUTPUT")
    source = Path(sys.argv[1])
    output = Path(sys.argv[2])
    output.parent.mkdir(parents=True, exist_ok=True)
    suffix = source.suffix.lower()
    if suffix == ".docx":
        text = extract_docx(source)
    elif suffix == ".pptx":
        text = extract_pptx(source)
    elif suffix == ".pdf":
        text = extract_pdf(source)
    else:
        raise SystemExit(f"unsupported format: {suffix}")
    output.write_text(text, encoding="utf-8")


if __name__ == "__main__":
    main()
