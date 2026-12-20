#!/usr/bin/env python3
"""Generate grouped recitation seeds from the 2025 DOCX reference files.

The source documents use red text for fill-in answers. This generator:
- preserves document order, including tables;
- merges adjacent red runs into one answer marker;
- groups a numbered heading with its following sub-items;
- assigns meaningful chapter labels;
- validates the generated data before writing SQL.
"""

from __future__ import annotations

import argparse
import re
from dataclasses import dataclass, field
from pathlib import Path
from typing import Iterable, Iterator, Literal

from docx import Document
from docx.document import Document as DocumentType
from docx.table import Table, _Cell
from docx.text.paragraph import Paragraph

ROOT = Path(__file__).resolve().parents[1]
REFERENCE = ROOT / "reference"
DATABASE = ROOT / "database"

BIOLOGY_DOC = REFERENCE / "\u751f\u7269\u8d44\u6599" / "\u521d\u4e2d\u751f\u7269\u5b66\u6838\u5fc3\u77e5\u8bc6\u70b92025 B\u7ad9\u5206\u4eab\u7248(1).docx"
GEOGRAPHY_DOC = REFERENCE / "\u5730\u7406\u8d44\u6599" / "\u65e7\u7248\uff0824\u5e74\u524d\uff09\u4eba\u6559\u5730\u74062025 \u6700\u7ec8\u6574\u5408(3).docx"
POLITICS_DOC = REFERENCE / "\u653f\u6cbb\u8d44\u6599" / "\u4e2d\u8003\u9053\u6cd5\u6700\u6700\u6700\u91cd\u70b9\u77e5\u8bc6\u68b3\u74062025 B\u7ad9\u5206\u4eab\u7248.docx"

CN_NUM = "\u4e00\u4e8c\u4e09\u56db\u4e94\u516d\u4e03\u516b\u4e5d\u5341\u767e"
RED_RGB = "FF0000"
ANSWER_RE = re.compile(r"\{([^{}]+)\}")
NUMBERED_RE = re.compile(r"^\s*\d+\s*[.\u3001\uff0e]\s*")

Subject = Literal["biology", "geography", "politics"]


@dataclass
class Point:
    chapter: str
    title: str
    lines: list[str] = field(default_factory=list)
    is_table: bool = False

    @property
    def content(self) -> str:
        return "\n".join(line for line in self.lines if line.strip()).strip()

    @property
    def blank_count(self) -> int:
        return len(ANSWER_RE.findall(self.content))


@dataclass
class ParseStats:
    paragraphs: int = 0
    tables: int = 0
    table_rows: int = 0
    skipped_before_content: int = 0


def normalize_space(text: str) -> str:
    text = text.replace("\u00a0", " ").replace("\u3000", " ")
    return re.sub(r"[ \t]+", " ", text).strip()


def is_red(run) -> bool:
    try:
        color = run.font.color
        return color is not None and color.rgb is not None and str(color.rgb).upper() == RED_RGB
    except (AttributeError, TypeError, ValueError):
        return False


def marked_paragraph(paragraph: Paragraph) -> str:
    """Wrap adjacent red runs as one {answer}, instead of one marker per run."""
    groups: list[tuple[bool, str]] = []
    for run in paragraph.runs:
        text = run.text
        if not text:
            continue
        red = is_red(run)
        if groups and groups[-1][0] == red:
            prev_red, prev_text = groups[-1]
            groups[-1] = (prev_red, prev_text + text)
        else:
            groups.append((red, text))

    parts: list[str] = []
    for red, text in groups:
        text = normalize_space(text)
        if not text:
            continue
        if red:
            # Do not produce nested/empty markers from accidental braces.
            text = text.replace("{", "").replace("}", "")
            if parts and parts[-1].endswith("}"):
                # Formatting-only run boundaries can create adjacent red groups.
                parts[-1] = parts[-1][:-1] + text + "}"
            else:
                parts.append("{" + text + "}")
        else:
            parts.append(text)
    return normalize_space("".join(parts))


def plain(text: str) -> str:
    return ANSWER_RE.sub(lambda match: match.group(1), text)


def clean_title(text: str, max_length: int = 80) -> str:
    value = plain(text).strip()
    value = NUMBERED_RE.sub("", value)
    value = value.strip(" -\u2014\u2013\uff1a:|\uff0c\u3002\uff1b;")
    if "\uff1a" in value:
        prefix = value.split("\uff1a", 1)[0].strip()
        if 2 <= len(prefix) <= max_length:
            value = prefix
    elif ":" in value:
        prefix = value.split(":", 1)[0].strip()
        if 2 <= len(prefix) <= max_length:
            value = prefix
    if len(value) > max_length:
        value = value[: max_length - 1].rstrip() + "\u2026"
    return value or "\u77e5\u8bc6\u70b9"


def iter_blocks(document: DocumentType) -> Iterator[Paragraph | Table]:
    # python-docx >= 1.1 supports document-order iteration directly.
    yield from document.iter_inner_content()


def marked_cell(cell: _Cell) -> str:
    pieces = [marked_paragraph(p) for p in cell.paragraphs]
    return " / ".join(piece for piece in pieces if piece)


def marked_table_rows(table: Table) -> list[str]:
    rows: list[str] = []
    for row in table.rows:
        values: list[str] = []
        previous_tc = None
        for cell in row.cells:
            # A horizontally merged cell is repeated by python-docx; keep it once.
            if cell._tc is previous_tc:
                continue
            previous_tc = cell._tc
            values.append(marked_cell(cell))
        while values and not values[-1]:
            values.pop()
        if any(values):
            rows.append("|".join(values))
    return rows


def is_decorative(text: str) -> bool:
    value = plain(text).strip()
    if not value:
        return True
    if re.fullmatch(r"[-\u2014\u2013_=\s]+", value):
        return True
    if re.fullmatch(r"\d+", value):
        return True
    return False


def geography_heading_kind(text: str) -> str | None:
    value = plain(text).strip()
    compact = re.sub(r"\s+", "", value).strip("\u2014-")
    if re.fullmatch(r"[\u4e03\u516b\u4e5d]\u5e74\u7ea7", compact):
        return "grade"
    if re.match(rf"^\u7b2c[{CN_NUM}\d]+\u7ae0", value):
        return "chapter"
    if re.match(rf"^\u7b2c[{CN_NUM}\d]+\u8282", value):
        return "section"
    return None


def biology_heading(text: str) -> bool:
    return bool(re.match(rf"^\u7b2c[{CN_NUM}\d]+\u90e8\u5206", plain(text).strip()))


def politics_volume(text: str) -> str | None:
    value = re.sub(r"\s+", "", plain(text)).strip("\u2014-")
    mapping = {
        "\u4e03\u4e0a": "\u4e03\u5e74\u7ea7\u4e0a\u518c",
        "\u4e03\u4e0b": "\u4e03\u5e74\u7ea7\u4e0b\u518c",
        "\u516b\u4e0a": "\u516b\u5e74\u7ea7\u4e0a\u518c",
        "\u516b\u4e0b": "\u516b\u5e74\u7ea7\u4e0b\u518c",
        "\u4e5d\u4e0a": "\u4e5d\u5e74\u7ea7\u4e0a\u518c",
        "\u4e5d\u4e0b": "\u4e5d\u5e74\u7ea7\u4e0b\u518c",
    }
    return mapping.get(value)


def chapter_label(*parts: str) -> str:
    value = " | ".join(part.strip() for part in parts if part.strip())
    return value[:64]


def parse_biology(document: DocumentType) -> tuple[list[Point], ParseStats]:
    points: list[Point] = []
    stats = ParseStats()
    current_chapter = ""
    current: Point | None = None

    def flush() -> None:
        nonlocal current
        if current is not None and current.content:
            current.title = clean_title(current.lines[0])
            points.append(current)
        current = None

    for block in iter_blocks(document):
        if isinstance(block, Paragraph):
            stats.paragraphs += 1
            text = marked_paragraph(block)
            if not text or is_decorative(text):
                continue
            if biology_heading(text):
                flush()
                current_chapter = plain(text).strip()
                continue
            if NUMBERED_RE.match(plain(text)):
                flush()
                current = Point(current_chapter or "\u751f\u7269\u6838\u5fc3\u77e5\u8bc6", "", [text])
            elif current is not None:
                current.lines.append(text)
            else:
                stats.skipped_before_content += 1
        else:
            stats.tables += 1
            rows = marked_table_rows(block)
            stats.table_rows += len(rows)
            if not rows:
                continue
            if current is None:
                current = Point(current_chapter or "\u751f\u7269\u6838\u5fc3\u77e5\u8bc6", clean_title(rows[0]), [])
            current.lines.extend(rows)
            current.is_table = True
    flush()
    return points, stats


def parse_geography(document: DocumentType) -> tuple[list[Point], ParseStats]:
    points: list[Point] = []
    stats = ParseStats()
    grade = ""
    chapter = ""
    section = ""
    current: Point | None = None

    def label() -> str:
        return chapter_label(grade, chapter, section) or "\u5730\u7406\u6838\u5fc3\u77e5\u8bc6"

    def flush() -> None:
        nonlocal current
        if current is not None and current.content:
            current.title = clean_title(current.lines[0])
            points.append(current)
        current = None

    for block in iter_blocks(document):
        if isinstance(block, Paragraph):
            stats.paragraphs += 1
            text = marked_paragraph(block)
            if not text or is_decorative(text):
                continue
            kind = geography_heading_kind(text)
            if kind:
                flush()
                value = plain(text).strip().strip("\u2014- ")
                if kind == "grade":
                    grade = re.sub(r"\s+", "", value)
                    chapter = ""
                    section = ""
                elif kind == "chapter":
                    chapter = value
                    section = ""
                else:
                    section = value
                continue
            if NUMBERED_RE.match(plain(text)):
                flush()
                current = Point(label(), "", [text])
            elif current is not None:
                current.lines.append(text)
            else:
                stats.skipped_before_content += 1
        else:
            stats.tables += 1
            rows = marked_table_rows(block)
            stats.table_rows += len(rows)
            if not rows:
                continue
            if current is None:
                current = Point(label(), clean_title(rows[0]), [])
            current.lines.extend(rows)
            current.is_table = True
    flush()
    return points, stats


def parse_politics(document: DocumentType) -> tuple[list[Point], ParseStats]:
    points: list[Point] = []
    stats = ParseStats()
    current_chapter = ""
    current: Point | None = None

    def flush() -> None:
        nonlocal current
        if current is not None and current.content:
            current.title = clean_title(current.lines[0])
            points.append(current)
        current = None

    for block in iter_blocks(document):
        if isinstance(block, Paragraph):
            stats.paragraphs += 1
            text = marked_paragraph(block)
            if not text or is_decorative(text):
                continue
            volume = politics_volume(text)
            if volume:
                flush()
                current_chapter = volume
                continue
            if not current_chapter:
                stats.skipped_before_content += 1
                continue
            if NUMBERED_RE.match(plain(text)):
                flush()
                current = Point(current_chapter, "", [text])
            elif current is not None:
                current.lines.append(text)
            else:
                stats.skipped_before_content += 1
        else:
            stats.tables += 1
            rows = marked_table_rows(block)
            stats.table_rows += len(rows)
            if not rows or not current_chapter:
                continue
            if current is None:
                current = Point(current_chapter, clean_title(rows[0]), [])
            current.lines.extend(rows)
            current.is_table = True
    flush()
    return points, stats


def validate(points: list[Point], subject: Subject) -> dict[str, int]:
    if not points:
        raise ValueError(f"{subject}: no points generated")
    errors: list[str] = []
    no_blank = 0
    table_points = 0
    duplicate_contents = 0
    seen: set[str] = set()
    blank_count = 0

    for seq, point in enumerate(points, 1):
        content = point.content
        if content.count("{") != content.count("}"):
            errors.append(f"{subject} #{seq}: unbalanced answer markers")
        if "}{" in content:
            errors.append(f"{subject} #{seq}: adjacent answer markers should be merged")
        if not point.chapter or point.chapter == "\u672a\u5206\u7c7b":
            errors.append(f"{subject} #{seq}: missing chapter")
        if not point.title:
            errors.append(f"{subject} #{seq}: missing title")
        if len(point.title) > 255:
            errors.append(f"{subject} #{seq}: title too long")
        if len(point.chapter) > 64:
            errors.append(f"{subject} #{seq}: chapter too long")
        if content in seen:
            duplicate_contents += 1
            errors.append(f"{subject} #{seq}: duplicate content")
        seen.add(content)
        if point.blank_count == 0:
            no_blank += 1
        blank_count += point.blank_count
        if point.is_table:
            table_points += 1

    if errors:
        raise ValueError("\n".join(errors[:20]))
    return {
        "points": len(points),
        "blanks": blank_count,
        "no_blank": no_blank,
        "table_points": table_points,
        "duplicates": duplicate_contents,
        "chapters": len({point.chapter for point in points}),
    }


def sql_quote(value: str) -> str:
    return value.replace("\\", "\\\\").replace("'", "''").replace("\r", "")


def generate_sql(subject: Subject, points: list[Point]) -> str:
    table = f"{subject}_recite_points"
    records = f"{subject}_recite_records"
    subject_names = {
        "biology": "\u751f\u7269",
        "geography": "\u5730\u7406",
        "politics": "\u653f\u6cbb",
    }
    lines = [
        f"-- {subject_names[subject]} recitation seed generated from the 2025 DOCX reference.",
        "-- The point grouping changed, so progress records are reset to avoid mapping old progress to different content.",
        "SET NAMES utf8mb4;",
        "START TRANSACTION;",
        f"DELETE FROM {records};",
        f"DELETE FROM {table};",
        f"ALTER TABLE {table} AUTO_INCREMENT = 1;",
        "",
    ]
    for seq, point in enumerate(points, 1):
        values = (
            seq,
            sql_quote(point.chapter),
            sql_quote(point.title),
            sql_quote(point.content),
            1 if point.is_table else 0,
        )
        lines.append(
            f"INSERT INTO {table} (seq, chapter, title, content, is_table) VALUES "
            f"({values[0]}, '{values[1]}', '{values[2]}', '{values[3]}', {values[4]});"
        )
    lines.extend(["", "COMMIT;", ""])
    return "\n".join(lines)


def load_and_parse(subject: Subject) -> tuple[list[Point], ParseStats]:
    source = {
        "biology": BIOLOGY_DOC,
        "geography": GEOGRAPHY_DOC,
        "politics": POLITICS_DOC,
    }[subject]
    if not source.exists():
        raise FileNotFoundError(source)
    document = Document(source)
    parser = {
        "biology": parse_biology,
        "geography": parse_geography,
        "politics": parse_politics,
    }[subject]
    return parser(document)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--check",
        action="store_true",
        help="validate and print statistics without writing SQL files",
    )
    parser.add_argument(
        "--show-no-blanks",
        action="store_true",
        help="print points whose source text contains no red answer markers",
    )
    args = parser.parse_args()

    DATABASE.mkdir(parents=True, exist_ok=True)
    for subject in ("biology", "geography", "politics"):
        points, parse_stats = load_and_parse(subject)
        stats = validate(points, subject)
        print(
            f"{subject}: {stats['points']} points, {stats['blanks']} blanks, "
            f"{stats['no_blank']} without blanks, {stats['table_points']} table points, "
            f"{stats['duplicates']} duplicates, {stats['chapters']} chapters; "
            f"read {parse_stats.paragraphs} paragraphs, "
            f"{parse_stats.tables} tables/{parse_stats.table_rows} rows"
        )
        if args.show_no_blanks:
            for seq, point in enumerate(points, 1):
                if point.blank_count == 0:
                    preview = plain(point.content).replace("\n", " / ")[:160]
                    print(f"  no-blank #{seq} [{point.chapter}] {preview}")
        if not args.check:
            sql = generate_sql(subject, points)
            outputs = (
                DATABASE / f"{subject}_recite_seed_2025.sql",
                DATABASE / f"{subject}_recite_red.sql",
            )
            for output in outputs:
                output.write_text(sql, encoding="utf-8", newline="\n")
                print(f"  wrote {output.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

