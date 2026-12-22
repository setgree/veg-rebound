"""Restyles the knitted manuscript as an APA-looking preprint PDF.

Only styling changes: the text, numbers, tables and figures are those of
Lawrence-Green-rebound-effects.docx. Adds a title page, an "Abstract" heading,
a running title and page numbers, and drops the section numbers.

Run from the project root after ./run.sh:  python3 scripts/make-preprint.py
Needs python-docx and LibreOffice (soffice). Writes to results/preprint/.
"""
import copy
import os
import re
import subprocess

from docx import Document
from docx.enum.text import WD_ALIGN_PARAGRAPH as ALIGN, WD_TAB_ALIGNMENT as TAB
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt, RGBColor

SOURCE = "Lawrence-Green-rebound-effects.docx"
OUT_DIR = "results/preprint"
OUT_NAME = "Lawrence-et-al-rebound-reactance-preprint.docx"
RUNNING_TITLE = "NO EVIDENCE OF REBOUND EFFECTS OR REACTANCE"
FONT = "Times New Roman"
BLACK = RGBColor(0, 0, 0)
CAPTION = re.compile(r"^(Figure|Table) S?\d+[.:]")

# The knitted figures in document order after the three static images, replaced by
# the 300-dpi versions the Rmd saves (same plots, more room for the axis labels).
SAVED_FIGURES = ["meat-intake-figure", "meat-incidence-figure", "figure-6-catering-attitudes",
                 "ffq-ai-validation-figure", "figure-s3-catering-attitudes-full-sample"]
FIGURE_WIDTHS = [4.6, 5.8, 5.8] + [5.0, 5.0, 5.4, 5.4, 5.4]  # inches

doc = Document(SOURCE)


def set_font(style, size=None, bold=None, italic=None):
    rpr = style.element.get_or_add_rPr()
    for old in rpr.findall(qn("w:rFonts")):
        rpr.remove(old)
    fonts = OxmlElement("w:rFonts")
    for slot in ("ascii", "hAnsi", "cs", "eastAsia"):
        fonts.set(qn("w:" + slot), FONT)
    rpr.insert(0, fonts)
    style.font.color.rgb = BLACK
    if size:
        style.font.size = Pt(size)
    if bold is not None:
        style.font.bold = bold
    if italic is not None:
        style.font.italic = italic


def set_spacing(fmt, before=0, after=0, line=1.15):
    fmt.space_before, fmt.space_after, fmt.line_spacing = Pt(before), Pt(after), line


# --- Styles --------------------------------------------------------------------
for style in doc.styles:
    if style.type in (1, 2):  # paragraph and character styles
        set_font(style)

for name, size in (("Normal", 12), ("Body Text", 12), ("First Paragraph", 12),
                   ("Bibliography", 12), ("Compact", 10), ("Block Text", 10),
                   ("Footnote Text", 10)):
    if name in [s.name for s in doc.styles]:
        set_font(doc.styles[name], size)
        set_spacing(doc.styles[name].paragraph_format,
                    line=1.0 if size == 10 else 1.15)

bib = doc.styles["Bibliography"].paragraph_format
bib.left_indent, bib.first_line_indent = Inches(0.5), Inches(-0.5)
bib.space_after = Pt(4)

headings = {"Heading 1": (14, ALIGN.CENTER, False), "Heading 2": (12, ALIGN.LEFT, False),
            "Heading 3": (12, ALIGN.LEFT, True), "Heading 4": (12, ALIGN.LEFT, True)}
for name, (size, align, italic) in headings.items():
    set_font(doc.styles[name], size, bold=True, italic=italic)
    fmt = doc.styles[name].paragraph_format
    set_spacing(fmt, before=14, after=4)
    fmt.alignment, fmt.keep_with_next = align, True

set_font(doc.styles["Title"], 16, bold=True)
set_spacing(doc.styles["Title"].paragraph_format, before=150, after=24)
doc.styles["Title"].paragraph_format.left_indent = Inches(0.6)
doc.styles["Title"].paragraph_format.right_indent = Inches(0.6)
for name in ("Author", "Date"):
    set_font(doc.styles[name], 12, bold=False)
    doc.styles[name].paragraph_format.left_indent = Inches(0)
    doc.styles[name].paragraph_format.right_indent = Inches(0)
    set_spacing(doc.styles[name].paragraph_format, after=12)

# --- Section numbers -------------------------------------------------------------
for par in doc.paragraphs:
    if par.style.name.startswith("Heading"):
        runs = par.runs
        for i, run in enumerate(runs):
            if run.style is not None and run.style.name in ("Section Number", "SectionNumber"):
                run._r.getparent().remove(run._r)
                if i + 1 < len(runs) and not runs[i + 1].text.strip():
                    runs[i + 1]._r.getparent().remove(runs[i + 1]._r)

# --- Body paragraphs ---------------------------------------------------------------
pars = doc.paragraphs
abstract = next(p for p in pars if p.text.startswith("Increasing the availability"))
keywords = next(p for p in pars if p.text.startswith("Keywords:"))
intro = next(p for p in pars if p.text.strip() == "Introduction")
index = {id(p._p): i for i, p in enumerate(pars)}
first_body = index[id(abstract._p)]

for i, par in enumerate(pars):
    if par.style.name not in ("Body Text", "First Paragraph"):
        continue
    fmt = par.paragraph_format
    has_image = bool(par._p.findall(".//" + qn("w:drawing")))
    if i < first_body:  # affiliations and corresponding author
        fmt.alignment, fmt.space_after = ALIGN.CENTER, Pt(6)
    elif CAPTION.match(par.text):
        set_spacing(fmt, before=12, after=4)
        # Titles above a figure or table stay with it; captions below do not.
        nxt = par._p.getnext()
        fmt.keep_with_next = nxt is not None and (
            nxt.tag == qn("w:tbl") or bool(nxt.findall(".//" + qn("w:drawing"))))
    elif has_image:
        fmt.alignment, fmt.keep_with_next = ALIGN.CENTER, True
    elif par.text.startswith("Note."):
        set_spacing(fmt, before=4, after=12, line=1.0)
        fmt.keep_together = True
        for run in par.runs:
            run.font.size = Pt(10)
    elif par is not abstract:
        fmt.first_line_indent = Inches(0.5)

abstract_heading = copy.deepcopy(abstract._p)
abstract._p.addprevious(abstract_heading)
heading = next(p for p in doc.paragraphs if p._p is abstract_heading)
for child in list(heading._p):
    if child.tag != qn("w:pPr"):
        heading._p.remove(child)
heading.add_run("Abstract").bold = True
heading.paragraph_format.alignment = ALIGN.CENTER
heading.paragraph_format.space_after = Pt(6)
heading.paragraph_format.page_break_before = True
keywords.paragraph_format.space_before = Pt(8)
intro.paragraph_format.page_break_before = True

# Reference entries carry double spacing on each paragraph; hypotheses are quoted.
for par in doc.paragraphs:
    if par.style.name == "Bibliography":
        set_spacing(par.paragraph_format, after=4, line=1.0)
    elif par.style.name == "Block Text":
        set_spacing(par.paragraph_format, before=4, after=8, line=1.0)
        for run in par.runs:
            run.font.size = Pt(11)

# --- Tables --------------------------------------------------------------------------
for table in doc.tables:
    grid = table._tbl.tblGrid.findall(qn("w:gridCol"))
    widths = [int(g.get(qn("w:w"))) for g in grid]
    if widths[-1] < 700 and len(widths) == 6:  # room for p and n in Tables 3, 4 and S1
        short = 700
        spare = sum(widths) - 2 * short
        scale = spare / sum(widths[:-2])
        widths = [int(w * scale) for w in widths[:-2]] + [short, short]
        for g, w in zip(grid, widths):
            g.set(qn("w:w"), str(w))
    data_table = len(widths) > 2
    for r, row in enumerate(table.rows):
        if data_table:
            no_split = OxmlElement("w:cantSplit")
            row._tr.get_or_add_trPr().append(no_split)
        if data_table and len(table.rows) <= 15 and r < len(table.rows) - 1:
            for cell in row.cells:
                for par in cell.paragraphs:
                    par.paragraph_format.keep_with_next = True

# --- Figures -------------------------------------------------------------------------
shapes = list(doc.inline_shapes)
assert len(shapes) == len(FIGURE_WIDTHS), "unexpected number of figures"
for i, shape in enumerate(shapes):
    if i >= 3:
        path = os.path.join("results", SAVED_FIGURES[i - 3] + ".png")
        rid, image = doc.part.get_or_add_image(path)
        shape._inline.graphic.graphicData.pic.blipFill.blip.embed = rid
        ratio = image.px_height / image.px_width
    else:
        ratio = shape.height / shape.width
    shape.width = Inches(FIGURE_WIDTHS[i])
    shape.height = int(shape.width * ratio)

# --- Running title and page number ---------------------------------------------------
section = doc.sections[0]
section.page_width, section.page_height = Inches(8.5), Inches(11)
section.left_margin = section.right_margin = Inches(1)
section.top_margin = section.bottom_margin = Inches(1)
section.header_distance = Inches(0.5)
if "Header" in [s.name for s in doc.styles]:
    set_font(doc.styles["Header"], 10, italic=False)
header = section.header.paragraphs[0]
header.paragraph_format.tab_stops.add_tab_stop(Inches(6.5), TAB.RIGHT)
header.add_run(RUNNING_TITLE + "\t").font.size = Pt(10)
for kind, text in (("begin", None), (None, "PAGE"), ("separate", None), ("shown", "1"), ("end", None)):
    run = header.add_run()
    run.font.size, run.font.italic = Pt(10), False
    if kind == "shown":
        run.text = text
        continue
    node = OxmlElement("w:fldChar" if kind else "w:instrText")
    if kind:
        node.set(qn("w:fldCharType"), kind)
    else:
        node.text = text
    run._r.append(node)

os.makedirs(OUT_DIR, exist_ok=True)
out = os.path.join(OUT_DIR, OUT_NAME)
doc.save(out)
subprocess.run(["soffice", "--headless", "--convert-to", "pdf", "--outdir", OUT_DIR, out],
               check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
print("Wrote", out.replace(".docx", ".pdf"))
