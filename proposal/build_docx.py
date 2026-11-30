"""Bangkitkan proposal Bab I-III dalam DOCX sesuai pedoman fakultas.

Sumber teks: proposal-bab1-3.md
Keluaran: proposal-bab1-3.docx, figure/data_flow.png
"""

from __future__ import annotations

import re
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont
from docx import Document
from docx.enum.section import WD_SECTION_START
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_LINE_SPACING
from docx.enum.style import WD_STYLE_TYPE
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor

ROOT = Path(__file__).resolve().parent
SOURCE = ROOT / "proposal-bab1-3.md"
OUTPUT = ROOT / "proposal-bab1-3.docx"
FIGURE_DIR = ROOT / "figure"
FIGURE = FIGURE_DIR / "data_flow.png"
LOGO = ROOT.parent / "logo uin.png"

TITLE = "PENGEMBANGAN APLIKASI ANDROID OFFLINE-FIRST SIMEULUE JEJAK UNTUK REKOMENDASI DESTINASI DAN PENYUSUNAN ITINERARY WISATA"
STUDENT = "[Nama Mahasiswa]"
NIM = "[NIM]"
ADVISER_1 = "[Pembimbing I]"
ADVISER_2 = "[Pembimbing II]"
MONTH_YEAR = "Oktober 2026"

BOOKMARK_ID = 1000
TABLE_CAPTIONS: list[tuple[str, str]] = []
FIGURE_CAPTIONS: list[tuple[str, str]] = []
ABBREVIATION_BOOKMARKS: list[tuple[str, str]] = []
ABBREVIATIONS = [
    ("ADR", "Architecture Decision Record / catatan keputusan arsitektur"),
    ("API", "Application Programming Interface"),
    ("APK", "Android Package Kit"),
    ("FR", "Functional Requirement / kebutuhan fungsional"),
    ("GPS", "Global Positioning System"),
    ("NFR", "Nonfunctional Requirement / kebutuhan nonfungsional"),
    ("RLS", "Row-Level Security"),
    ("SDK", "Software Development Kit"),
    ("SRS", "Software Requirement Specification"),
    ("SUS", "System Usability Scale"),
    ("UI", "User Interface"),
]


def next_bookmark_id() -> int:
    global BOOKMARK_ID
    BOOKMARK_ID += 1
    return BOOKMARK_ID


def appendix_bookmark(label: str) -> str:
    return "APP_" + label.split()[1]


def make_figure() -> None:
    FIGURE_DIR.mkdir(parents=True, exist_ok=True)
    width, height = 1500, 620
    image = Image.new("RGB", (width, height), "white")
    draw = ImageDraw.Draw(image)
    font_path = Path(r"C:\Windows\Fonts\times.ttf")
    font = ImageFont.truetype(str(font_path), 24)
    small = ImageFont.truetype(str(font_path), 20)

    labels = [
        "Identifikasi kandidat",
        "Verifikasi koordinat",
        "Verifikasi metadata",
        "Uji edge perjalanan",
        "Review kelengkapan sumber",
        "Impor ke skema data",
    ]
    box_w, box_h = 400, 130
    xs = [55, 550, 1045]
    ys = [70, 390]
    positions = [
        (xs[0], ys[0]),
        (xs[1], ys[0]),
        (xs[2], ys[0]),
        (xs[2], ys[1]),
        (xs[1], ys[1]),
        (xs[0], ys[1]),
    ]

    def arrow(start: tuple[int, int], end: tuple[int, int]) -> None:
        draw.line([start, end], fill="#102A3B", width=3)
        angle = __import__("math").atan2(end[1] - start[1], end[0] - start[0])
        length, spread = 16, 0.45
        for delta in (angle + spread, angle - spread):
            draw.line(
                [
                    end,
                    (
                        int(end[0] - length * __import__("math").cos(delta)),
                        int(end[1] - length * __import__("math").sin(delta)),
                    ),
                ],
                fill="#102A3B",
                width=3,
            )

    for index, ((x, y), label) in enumerate(zip(positions, labels), start=1):
        draw.rectangle(
            [x, y, x + box_w, y + box_h],
            fill="#FBF7EF",
            outline="#102A3B",
            width=3,
        )
        draw.text((x + 18, y + 18), f"{index}.", font=small, fill="#A83B20")
        draw.text((x + 58, y + 46), label, font=font, fill="#102A3B")
        if index < len(positions):
            nx, ny = positions[index]
            if ny == y:
                arrow((x + box_w + 12, y + box_h // 2), (nx - 12, ny + box_h // 2))
            else:
                arrow((x + box_w // 2, y + box_h + 12), (nx + box_w // 2, ny - 12))

    draw.text(
        (55, height - 70),
        "Sumber: pedoman internal pengumpulan data Simeulue Jejak (diolah penulis).",
        font=small,
        fill="#1B1B1B",
    )
    image.save(FIGURE)


def set_cell_font(cell, size: float = 10.5, bold: bool = False,
                  spacing: float = 1.15) -> None:
    for paragraph in cell.paragraphs:
        paragraph.paragraph_format.space_after = Pt(0)
        paragraph.paragraph_format.line_spacing = spacing
        for run in paragraph.runs:
            run.font.name = "Times New Roman"
            run.font.size = Pt(size)
            run.font.bold = bold
            run._element.rPr.rFonts.set(qn("w:eastAsia"), "Times New Roman")


def set_repeat_table_header(row) -> None:
    tr_pr = row._tr.get_or_add_trPr()
    tbl_header = OxmlElement("w:tblHeader")
    tbl_header.set(qn("w:val"), "true")
    tr_pr.append(tbl_header)


def set_table_borders(table) -> None:
    tbl_pr = table._tbl.tblPr
    borders = OxmlElement("w:tblBorders")
    for edge in ("top", "left", "bottom", "right", "insideH", "insideV"):
        element = OxmlElement(f"w:{edge}")
        element.set(qn("w:val"), "single")
        element.set(qn("w:sz"), "4")
        element.set(qn("w:color"), "666666")
        borders.append(element)
    tbl_pr.append(borders)


def apply_run_font(run, *, name: str = "Times New Roman"):
    run.font.name = name
    run._element.get_or_add_rPr().rFonts.set(qn("w:eastAsia"), name)
    return run


def add_bookmark(paragraph, name: str) -> None:
    bookmark_id = str(next_bookmark_id())
    start = OxmlElement("w:bookmarkStart")
    start.set(qn("w:id"), bookmark_id)
    start.set(qn("w:name"), name)
    end = OxmlElement("w:bookmarkEnd")
    end.set(qn("w:id"), bookmark_id)
    element = paragraph._p
    ppr = element.find(qn("w:pPr"))
    element.insert(1 if ppr is not None else 0, start)
    element.append(end)


def add_field(paragraph, instruction: str, placeholder: str = "1") -> None:
    run = paragraph.add_run()
    begin = OxmlElement("w:fldChar")
    begin.set(qn("w:fldCharType"), "begin")
    instr = OxmlElement("w:instrText")
    instr.set("{http://www.w3.org/XML/1998/namespace}space", "preserve")
    instr.text = instruction
    separate = OxmlElement("w:fldChar")
    separate.set(qn("w:fldCharType"), "separate")
    text = OxmlElement("w:t")
    text.text = placeholder
    end = OxmlElement("w:fldChar")
    end.set(qn("w:fldCharType"), "end")
    for node in (begin, instr, separate, text, end):
        run._r.append(node)


def set_page_numbering(section, fmt: str | None, start: int | None) -> None:
    sect_pr = section._sectPr
    page_type = sect_pr.find(qn("w:pgNumType"))
    if page_type is None:
        page_type = OxmlElement("w:pgNumType")
        reference = sect_pr.find(qn("w:type"))
        if reference is not None:
            reference.addnext(page_type)
        else:
            sect_pr.append(page_type)
    if fmt:
        page_type.set(qn("w:fmt"), fmt)
    if start is not None:
        page_type.set(qn("w:start"), str(start))
    elif page_type.get(qn("w:start")) is not None:
        del page_type.attrib[qn("w:start")]


def configure_section(section, start_type: WD_SECTION_START) -> None:
    section.start_type = start_type
    section.page_width = Cm(21)
    section.page_height = Cm(29.7)
    section.left_margin = Cm(4)
    section.right_margin = Cm(3)
    section.top_margin = Cm(3)
    section.bottom_margin = Cm(3)
    section.header_distance = Cm(1.5)
    section.footer_distance = Cm(1.5)


def setup_styles(doc: Document) -> None:
    normal = doc.styles["Normal"]
    normal.font.name = "Times New Roman"
    normal.font.size = Pt(12)
    normal._element.rPr.rFonts.set(qn("w:eastAsia"), "Times New Roman")
    fmt = normal.paragraph_format
    fmt.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    fmt.line_spacing_rule = WD_LINE_SPACING.MULTIPLE
    fmt.line_spacing = 1.3
    fmt.space_after = Pt(6)

    def style(name: str, *, bold: bool = False, italic: bool = False,
              align=WD_ALIGN_PARAGRAPH.LEFT, before: int = 12, after: int = 6,
              keep: bool = True):
        item = doc.styles[name] if name in doc.styles else doc.styles.add_style(name, WD_STYLE_TYPE.PARAGRAPH)
        item.font.name = "Times New Roman"
        item.font.size = Pt(12)
        item.font.bold = bold
        item.font.italic = italic
        item.font.color.rgb = RGBColor(0, 0, 0)
        item._element.rPr.rFonts.set(qn("w:eastAsia"), "Times New Roman")
        pf = item.paragraph_format
        pf.alignment = align
        pf.line_spacing_rule = WD_LINE_SPACING.MULTIPLE
        pf.line_spacing = 1.3
        pf.space_before = Pt(before)
        pf.space_after = Pt(after)
        pf.keep_with_next = keep
        return item

    style("Heading 1", bold=True, align=WD_ALIGN_PARAGRAPH.CENTER, before=12, after=18)
    style("Heading 2", bold=True, before=12, after=6)
    style("Heading 3", bold=True, before=10, after=4)
    style("List Number", before=0, after=4, keep=False)
    style("List Bullet", before=0, after=4, keep=False)
    numbered = doc.styles.add_style("Numbered Paragraph", WD_STYLE_TYPE.PARAGRAPH)
    numbered.base_style = normal
    numbered.paragraph_format.left_indent = Cm(0.8)
    numbered.paragraph_format.first_line_indent = Cm(-0.8)
    numbered.paragraph_format.space_after = Pt(4)
    numbered.paragraph_format.line_spacing_rule = WD_LINE_SPACING.MULTIPLE
    numbered.paragraph_format.line_spacing = 1.3
    style("Caption", align=WD_ALIGN_PARAGRAPH.CENTER, before=4, after=10, keep=False)
    style("Front Heading", bold=True, align=WD_ALIGN_PARAGRAPH.CENTER, before=12, after=18)

    references = doc.styles.add_style("Reference Entry", WD_STYLE_TYPE.PARAGRAPH)
    references.base_style = normal
    references.paragraph_format.left_indent = Cm(1.27)
    references.paragraph_format.first_line_indent = Cm(-1.27)
    references.paragraph_format.space_after = Pt(0)
    references.paragraph_format.line_spacing_rule = WD_LINE_SPACING.SINGLE
    references.paragraph_format.line_spacing = 1.0


def add_rich_text(paragraph, text: str, *, bold: bool = False, italic: bool = False) -> None:
    for token in re.split(r"(\*\*[^*]+\*\*|\*[^*]+\*)", text):
        if not token:
            continue
        is_bold, is_italic = bold, italic
        content = token
        if token.startswith("**") and token.endswith("**"):
            is_bold, content = True, token[2:-2]
        elif token.startswith("*") and token.endswith("*"):
            is_italic, content = True, token[1:-1]
        run = paragraph.add_run(content)
        apply_run_font(run)
        run.font.bold = is_bold
        run.font.italic = is_italic


def add_body_paragraph(doc: Document, text: str, *, style: str | None = None):
    paragraph = doc.add_paragraph(style=style)
    add_rich_text(paragraph, text)
    return paragraph


def add_cover(doc: Document, note: str) -> None:
    if not LOGO.is_file():
        raise FileNotFoundError(f"Logo UIN tidak ditemukan: {LOGO}")
    section = doc.sections[0]
    configure_section(section, WD_SECTION_START.NEW_PAGE)
    section.footer.is_linked_to_previous = False
    for _ in range(3):
        doc.add_paragraph()

    logo = doc.add_paragraph()
    logo.alignment = WD_ALIGN_PARAGRAPH.CENTER
    logo.paragraph_format.line_spacing = 1.0
    logo.paragraph_format.space_after = Pt(0)
    logo.add_run().add_picture(str(LOGO), height=Cm(2.6))

    bar = doc.add_table(rows=1, cols=1)
    bar.alignment = WD_TABLE_ALIGNMENT.CENTER
    cell = bar.cell(0, 0)
    shading = OxmlElement("w:shd")
    shading.set(qn("w:fill"), "68F3F8")
    cell._tc.get_or_add_tcPr().append(shading)
    cell.height = Cm(0.4)

    paragraph = doc.add_paragraph()
    paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    paragraph.paragraph_format.line_spacing = 1.0
    paragraph.paragraph_format.space_before = Pt(24)
    run = paragraph.add_run(TITLE)
    run.font.name = "Times New Roman"
    run.font.size = Pt(14)
    run.font.bold = True

    for text, size, bold, before in [
        ("TUGAS AKHIR", 12, True, 24),
        (f"Diajukan oleh: {STUDENT}", 12, False, 36),
        (f"NIM: {NIM}", 12, False, 0),
        ("Mahasiswa Fakultas Sains dan Teknologi", 12, False, 36),
        ("Program Studi Teknologi Informasi", 12, False, 0),
        ("Universitas Islam Negeri Ar-Raniry Banda Aceh", 12, False, 0),
        (MONTH_YEAR, 12, False, 0),
    ]:
        item = doc.add_paragraph()
        item.alignment = WD_ALIGN_PARAGRAPH.CENTER
        item.paragraph_format.line_spacing = 1.0
        item.paragraph_format.space_before = Pt(before)
        run = item.add_run(text)
        apply_run_font(run)
        run.font.size = Pt(size)
        run.font.bold = bold

    if note:
        item = doc.add_paragraph()
        item.alignment = WD_ALIGN_PARAGRAPH.CENTER
        item.paragraph_format.space_before = Pt(40)
        run = item.add_run(note)
        run.font.size = Pt(9)
        run.font.italic = True


def add_centered(doc: Document, text: str, *, bold: bool = False,
                 before: int = 0, after: int = 6, size: int = 12):
    paragraph = doc.add_paragraph()
    paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    paragraph.paragraph_format.line_spacing = 1.0
    paragraph.paragraph_format.space_before = Pt(before)
    paragraph.paragraph_format.space_after = Pt(after)
    run = paragraph.add_run(text)
    run.font.name = "Times New Roman"
    run.font.size = Pt(size)
    run.font.bold = bold
    return paragraph


def add_title_page(doc: Document, note: str) -> None:
    add_centered(doc, TITLE, bold=True, size=14, before=24, after=36)
    add_centered(doc, "TUGAS AKHIR", bold=True, after=36)
    for text in (f"Diajukan oleh: {STUDENT}", f"NIM: {NIM}"):
        add_centered(doc, text, after=6)
    for text in (
        "Mahasiswa Fakultas Sains dan Teknologi",
        "Program Studi Teknologi Informasi",
        "Universitas Islam Negeri Ar-Raniry Banda Aceh",
        f"{MONTH_YEAR} / [Tahun Hijriah]",
    ):
        add_centered(doc, text, before=18 if "Mahasiswa" in text else 0, after=6)
    if note:
        add_centered(doc, note, after=0)


def add_approval_page(doc: Document) -> None:
    doc.add_page_break()
    add_centered(doc, TITLE, bold=True, size=12, before=12, after=24)
    add_centered(doc, "TUGAS AKHIR", bold=True, after=24)
    for text in (
        "Diajukan Kepada Fakultas Sains dan Teknologi",
        "Universitas Islam Negeri Ar-Raniry Banda Aceh",
        "Sebagai Salah Satu Beban Studi Program Sarjana",
        "dalam Ilmu Teknologi Informasi",
    ):
        add_centered(doc, text, after=6)
    add_centered(doc, "Oleh:", before=24, after=6)
    add_centered(doc, STUDENT, after=3)
    add_centered(doc, NIM, after=18)
    add_centered(doc, "Disetujui untuk Diseminarkan oleh:", before=18, after=24)
    table = doc.add_table(rows=4, cols=2)
    table.autofit = True
    values = [
        ("Pembimbing I,", "Pembimbing II,"),
        ("", ""),
        (ADVISER_1, ADVISER_2),
        ("NIP. [NIP Pembimbing I]", "NIP. [NIP Pembimbing II]"),
    ]
    for row, pair in zip(table.rows, values):
        for cell, value in zip(row.cells, pair):
            cell.text = value
            set_cell_font(cell, 11)
    add_centered(doc, "Mengetahui,", before=24, after=6)
    add_centered(doc, "Ketua Program Studi Teknologi Informasi", after=30)
    add_centered(doc, "[Ketua Program Studi]")
    add_centered(doc, "NIP. [NIP Ketua Program Studi]", after=0)


def add_board_page(doc: Document) -> None:
    doc.add_page_break()
    add_centered(doc, TITLE, bold=True, size=12, before=12, after=24)
    add_centered(doc, "TUGAS AKHIR", bold=True, after=24)
    for text in (
        "Telah Diuji Oleh Dewan Penguji Seminar Tugas Akhir",
        "Fakultas Sains dan Teknologi UIN Ar-Raniry Banda Aceh",
        "dan Dinyatakan Lulus",
        "Serta Diterima Sebagai Salah Satu Beban Studi Program Sarjana (S-1)",
        "Dalam Ilmu Teknologi Informasi",
    ):
        add_centered(doc, text, after=6)
    add_centered(doc, "Hari/Tanggal: [Hari, Tanggal Seminar]", before=24, after=6)
    add_centered(doc, "Dewan Penguji Tugas Akhir:", before=18, after=24)
    for role in (
        "Ketua: [Nama Penguji 1]",
        "Anggota I: [Nama Penguji 2]",
        "Anggota II: [Nama Penguji 3]",
    ):
        paragraph = doc.add_paragraph()
        paragraph.paragraph_format.left_indent = Cm(3)
        paragraph.add_run(role)
    add_centered(doc, "Mengetahui:", before=24, after=6)
    add_centered(doc, "Dekan Fakultas Sains dan Teknologi", after=30)
    add_centered(doc, "[Nama Dekan]")
    add_centered(doc, "NIP. [NIP Dekan]", after=0)


def add_originality_page(doc: Document) -> None:
    doc.add_page_break()
    add_centered(doc, "LEMBAR PERNYATAAN KEASLIAN TUGAS AKHIR", bold=True, before=12, after=24)
    paragraph = doc.add_paragraph()
    paragraph.add_run("Yang bertanda tangan di bawah ini:")
    fields = [
        ("Nama", STUDENT),
        ("NIM", NIM),
        ("Program Studi", "Teknologi Informasi"),
        ("Fakultas", "Sains dan Teknologi"),
        ("Judul", TITLE),
    ]
    for label, value in fields:
        item = doc.add_paragraph()
        item.paragraph_format.left_indent = Cm(1)
        item.add_run(f"{label}: {value}")
    add_body_paragraph(doc, "Dengan ini menyatakan bahwa dalam penulisan tugas akhir ini, saya:")
    statements = [
        "Tidak menggunakan ide orang lain tanpa mampu mengembangkan dan mempertanggungjawabkan;",
        "Tidak melakukan plagiasi terhadap naskah karya orang lain;",
        "Tidak menggunakan karya orang lain tanpa menyebutkan sumber asli atau tanpa izin pemilik karya;",
        "Tidak memanipulasi dan memalsukan data;",
        "Mengerjakan sendiri karya ini dan mampu bertanggungjawab atas karya ini.",
    ]
    for statement in statements:
        add_body_paragraph(doc, statement, style="List Number")
    add_body_paragraph(
        doc,
        "Bila dikemudian hari ada tuntutan dari pihak lain atas karya saya, dan telah melalui "
        "pembuktian yang dapat dipertanggungjawabkan serta ternyata ditemukan bukti pelanggaran "
        "terhadap pernyataan ini, maka saya siap dikenai sanksi sesuai aturan yang berlaku di "
        "Fakultas Sains dan Teknologi UIN Ar-Raniry Banda Aceh.",
    )
    add_body_paragraph(doc, "Demikian pernyataan ini saya buat dengan sesungguhnya dan tanpa paksaan dari pihak manapun.")
    add_centered(doc, "Banda Aceh, [Tanggal]", before=24, after=24)
    add_centered(doc, "Yang Menyatakan")
    add_centered(doc, f"({STUDENT})", before=36, after=0)


def add_toc_page(doc: Document) -> None:
    doc.add_page_break()
    add_centered(doc, "DAFTAR ISI", bold=True, before=12, after=24)
    heading = doc.add_paragraph()
    heading.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    apply_run_font(heading.add_run("Halaman")).italic = True
    paragraph = doc.add_paragraph()
    add_field(paragraph, ' TOC \\o "1-2" \\h \\z \\u ', "Daftar isi diperbarui saat berkas dibuka.")


def add_list_page(doc: Document, title: str, entries: list[tuple[str, str]],
                  bookmarked: bool = True, *, page_break: bool = True) -> None:
    if not entries:
        return
    if page_break:
        doc.add_page_break()
    add_centered(doc, title, bold=True, before=12 if page_break else 18, after=24)
    heading = doc.add_paragraph()
    heading.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    apply_run_font(heading.add_run("Halaman")).italic = True
    for label, bookmark in entries:
        paragraph = doc.add_paragraph()
        paragraph.paragraph_format.space_after = Pt(12)
        paragraph.paragraph_format.line_spacing = 1.0
        apply_run_font(paragraph.add_run(label))
        apply_run_font(paragraph.add_run("\t"))
        if bookmarked:
            add_field(paragraph, f" PAGEREF {bookmark} \\h ")
        else:
            apply_run_font(paragraph.add_run("—"))


def add_abbreviation_page(doc: Document, source_text: str) -> None:
    doc.add_page_break()
    add_centered(doc, "DAFTAR SINGKATAN DAN LAMBANG", bold=True, before=12, after=24)
    table = doc.add_table(rows=1, cols=3)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.style = "Table Grid"
    headers = ("Singkatan", "Istilah", "Halaman")
    for cell, text in zip(table.rows[0].cells, headers):
        cell.text = text
        set_cell_font(cell, 10.5, bold=True)
    set_repeat_table_header(table.rows[0])
    used = []
    for abbr, meaning in ABBREVIATIONS:
        if re.search(rf"\b{re.escape(abbr)}\b", source_text):
            used.append((abbr, meaning))
    for abbr, meaning in used:
        cells = table.add_row().cells
        cells[0].text = abbr
        cells[1].text = meaning
        set_cell_font(cells[0], 10.5)
        set_cell_font(cells[1], 10.5)
        paragraph = cells[2].paragraphs[0]
        bookmark = f"ABBR_{re.sub(r'[^A-Za-z0-9]', '_', abbr)}"
        add_field(paragraph, f" PAGEREF {bookmark} \\h ")
        set_cell_font(cells[2], 10.5)
        ABBREVIATION_BOOKMARKS.append((abbr, bookmark))
    set_table_borders(table)


def mark_abbreviation(doc: Document, abbr: str, bookmark: str,
                      min_index: int = 0) -> None:
    pattern = re.compile(rf"\b{re.escape(abbr)}\b")
    for index, paragraph in enumerate(doc.paragraphs):
        if index < min_index:
            continue
        if paragraph.text.startswith(("DAFTAR SINGKATAN", "Singkatan")):
            continue
        if not pattern.search(paragraph.text):
            continue
        add_bookmark(paragraph, bookmark)
        return
    for table in doc.tables[3:]:
        for row in table.rows:
            for cell in row.cells:
                for paragraph in cell.paragraphs:
                    if pattern.search(paragraph.text):
                        add_bookmark(paragraph, bookmark)
                        return


def parse_markdown(text: str) -> tuple[list[tuple], str, str]:
    lines = text.splitlines()
    note = ""
    blocks: list[tuple] = []
    index = 0
    seen_section = False
    skip_appendix_list = False
    while index < len(lines):
        raw = lines[index]
        line = raw.strip()
        if not line or line == "---":
            index += 1
            continue
        if not seen_section:
            if line.startswith("## "):
                seen_section = True
            else:
                index += 1
                continue
        if line.startswith("> Catatan penyusunan:"):
            note = line.lstrip("> ").replace("**", "")
            index += 1
            continue
        if line.startswith("# "):
            index += 1
            continue
        if line.startswith("## "):
            heading = line[3:].strip()
            skip_appendix_list = heading == "DAFTAR LAMPIRAN"
            if heading in {"BAB I. PENDAHULUAN", "BAB II. TINJAUAN PUSTAKA",
                           "BAB III. METODE PENGEMBANGAN PRODUK", "BAB IV. JADWAL KEGIATAN",
                           "BAB V. KELEBIHAN DAN KEKURANGAN PRODUK",
                           "DAFTAR PUSTAKA", "LAMPIRAN"}:
                blocks.append(("chapter", heading))
            elif heading == "Uraian Singkat Produk":
                blocks.append(("front-heading", heading))
            else:
                blocks.append(("skip-heading", heading))
            index += 1
            continue
        if skip_appendix_list:
            index += 1
            continue
        if line.startswith("#### "):
            blocks.append(("heading3", line[5:].strip()))
            index += 1
            continue
        if line.startswith("### "):
            blocks.append(("heading2", line[4:].strip()))
            index += 1
            continue
        if line.startswith("**Tabel ") and line.endswith("**"):
            caption = line[2:-2].strip()
            bookmark = "TBL_" + re.sub(r"[^0-9A-Za-z]", "_", caption.split(" ")[1])
            blocks.append(("table-caption", caption, bookmark))
            index += 1
            while index < len(lines) and not lines[index].strip():
                index += 1
            rows: list[list[str]] = []
            while index < len(lines) and lines[index].strip().startswith("|"):
                cells = [cell.strip() for cell in lines[index].strip().strip("|").split("|")]
                if not all(re.fullmatch(r":?-{3,}:?", cell or "") for cell in cells):
                    rows.append(cells)
                index += 1
            blocks.append(("table", rows))
            continue
        if line.startswith("**Gambar ") and line.endswith("**"):
            caption = line[2:-2].strip()
            bookmark = "FIG_" + re.sub(r"[^0-9A-Za-z]", "_", caption.split(" ")[1])
            blocks.append(("figure-caption", caption, bookmark))
            index += 1
            continue
        if line.startswith("!["):
            blocks.append(("figure", ""))
            index += 1
            continue
        if re.match(r"^\d+\. ", line):
            blocks.append(("number", re.sub(r"^\d+\. ", "", line)))
            index += 1
            continue
        if line.startswith("- "):
            blocks.append(("bullet", line[2:]))
            index += 1
            continue
        if line.startswith("*"):
            blocks.append(("reference", line))
            index += 1
            continue
        blocks.append(("paragraph", line))
        index += 1
    return blocks, note, ""


def render_blocks(doc: Document, blocks: list[tuple], *, reference_mode: bool = False) -> None:
    number_counter = 0
    for block in blocks:
        kind = block[0]
        if kind != "number":
            number_counter = 0
        if kind in {"skip-heading"}:
            continue
        if kind == "front-heading":
            doc.add_page_break()
            add_centered(doc, block[1].upper(), bold=True, before=12, after=18)
        elif kind == "chapter":
            paragraph = doc.add_paragraph(style="Heading 1")
            apply_run_font(paragraph.add_run(block[1]))
        elif kind == "heading2":
            paragraph = doc.add_paragraph(block[1], style="Heading 2")
            if re.match(r"^Lampiran \d+\b", block[1]):
                add_bookmark(paragraph, appendix_bookmark(block[1]))
        elif kind == "heading3":
            doc.add_paragraph(block[1], style="Heading 3")
        elif kind == "paragraph":
            if reference_mode:
                paragraph = doc.add_paragraph(style="Reference Entry")
                add_rich_text(paragraph, block[1])
            else:
                add_body_paragraph(doc, block[1])
        elif kind == "number":
            number_counter += 1
            paragraph = doc.add_paragraph(style="Numbered Paragraph")
            add_rich_text(paragraph, f"{number_counter}. {block[1]}")
        elif kind == "bullet":
            add_body_paragraph(doc, block[1], style="List Bullet")
        elif kind == "reference":
            paragraph = doc.add_paragraph(style="Reference Entry")
            add_rich_text(paragraph, block[1])
        elif kind == "table-caption":
            paragraph = doc.add_paragraph(style="Normal")
            paragraph.paragraph_format.space_before = Pt(6)
            paragraph.paragraph_format.space_after = Pt(4)
            paragraph.paragraph_format.keep_with_next = True
            paragraph.add_run(block[1])
            add_bookmark(paragraph, block[2])
        elif kind == "figure-caption":
            pass
        elif kind == "figure":
            paragraph = doc.add_paragraph()
            paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
            paragraph.paragraph_format.space_before = Pt(6)
            paragraph.add_run().add_picture(str(FIGURE), width=Cm(14))
            caption = doc.add_paragraph(style="Caption")
            label, bookmark = FIGURE_CAPTIONS[-1]
            caption.add_run(label)
            add_bookmark(caption, bookmark)
        elif kind == "table":
            rows = block[1]
            if not rows:
                continue
            table = doc.add_table(rows=len(rows), cols=len(rows[0]))
            table.alignment = WD_TABLE_ALIGNMENT.CENTER
            table.style = "Table Grid"
            wide = len(rows[0]) >= 7
            for row_index, values in enumerate(rows):
                for col_index, value in enumerate(values):
                    cell = table.cell(row_index, col_index)
                    cell.text = ""
                    paragraph = cell.paragraphs[0]
                    add_rich_text(paragraph, value)
                    set_cell_font(
                        cell,
                        9 if wide else 10,
                        bold=row_index == 0,
                        spacing=1.0 if wide else 1.15,
                    )
            set_repeat_table_header(table.rows[0])
            set_table_borders(table)


def add_footer(section, *, roman: bool, restart: int | None) -> None:
    section.footer.is_linked_to_previous = False
    paragraph = section.footer.paragraphs[0]
    paragraph.text = ""
    paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    paragraph.paragraph_format.space_before = Pt(0)
    paragraph.paragraph_format.space_after = Pt(0)
    add_field(paragraph, " PAGE ")
    set_page_numbering(section, "lowerRoman" if roman else "decimal", restart)


def main() -> None:
    make_figure()
    source_text = SOURCE.read_text(encoding="utf-8")
    blocks, note, _ = parse_markdown(source_text)

    TABLE_CAPTIONS.clear()
    FIGURE_CAPTIONS.clear()
    ABBREVIATION_BOOKMARKS.clear()
    for block in blocks:
        if block[0] == "table-caption":
            TABLE_CAPTIONS.append((block[1], block[2]))
        elif block[0] == "figure-caption":
            FIGURE_CAPTIONS.append((block[1], block[2]))

    appendix_entries = [
        (block[1], appendix_bookmark(block[1]))
        for block in blocks
        if block[0] == "heading2" and re.match(r"^Lampiran \d+\b", block[1])
    ]
    listed_match = re.search(
        r"^## DAFTAR LAMPIRAN\s*$(.*?)^## BAB I\.", source_text, re.M | re.S
    )
    listed_appendices = [
        line.strip()
        for line in (listed_match.group(1) if listed_match else "").splitlines()
        if line.strip() and line.strip() != "---"
    ]
    if listed_appendices != [label for label, _ in appendix_entries]:
        raise ValueError("DAFTAR LAMPIRAN tidak cocok dengan judul lampiran")

    doc = Document()
    setup_styles(doc)
    doc.core_properties.title = TITLE
    doc.core_properties.author = STUDENT

    add_cover(doc, note)

    front = doc.add_section(WD_SECTION_START.NEW_PAGE)
    configure_section(front, WD_SECTION_START.NEW_PAGE)
    add_footer(front, roman=True, restart=1)
    add_title_page(doc, note)
    add_approval_page(doc)
    add_board_page(doc)
    add_originality_page(doc)

    front_blocks: list[tuple] = []
    chapters: list[tuple[str, list[tuple]]] = []
    current_name: str | None = None
    current_blocks: list[tuple] = []
    for block in blocks:
        if block[0] == "chapter":
            if current_name is None:
                front_blocks = current_blocks
            else:
                chapters.append((current_name, current_blocks))
            current_name = block[1]
            current_blocks = [block]
        else:
            current_blocks.append(block)
    if current_name is None:
        front_blocks = current_blocks
    else:
        chapters.append((current_name, current_blocks))

    render_blocks(doc, front_blocks)
    add_toc_page(doc)
    add_list_page(doc, "DAFTAR TABEL", TABLE_CAPTIONS)
    add_list_page(doc, "DAFTAR GAMBAR", FIGURE_CAPTIONS, page_break=False)
    add_abbreviation_page(doc, source_text)
    add_list_page(doc, "DAFTAR LAMPIRAN", appendix_entries, page_break=False)

    for index, (name, chapter_blocks) in enumerate(chapters):
        start_type = (
            WD_SECTION_START.NEW_PAGE
            if name in {"BAB I. PENDAHULUAN", "DAFTAR PUSTAKA", "LAMPIRAN"}
            else WD_SECTION_START.ODD_PAGE
        )
        section = doc.add_section(start_type)
        configure_section(section, start_type)
        if index == 0:
            add_footer(section, roman=False, restart=1)
        else:
            section.footer.is_linked_to_previous = True
            set_page_numbering(section, "decimal", None)
        render_blocks(doc, chapter_blocks, reference_mode=(name == "DAFTAR PUSTAKA"))

    body_start = next(
        (i for i, p in enumerate(doc.paragraphs) if p.text.startswith("BAB I.")),
        0,
    )
    for abbr, bookmark in ABBREVIATION_BOOKMARKS:
        mark_abbreviation(doc, abbr, bookmark, body_start)

    doc.save(OUTPUT)
    print(f"DOCX: {OUTPUT}")
    print(f"FIGURE: {FIGURE}")
    print(f"Tables: {len(TABLE_CAPTIONS)}, Figures: {len(FIGURE_CAPTIONS)}, Chapters: {len(chapters)}")


if __name__ == "__main__":
    main()
