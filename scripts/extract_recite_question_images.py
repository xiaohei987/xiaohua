#!/usr/bin/env python3
"""Extract meaningful DOCX figures and map them to recitation point sequences.

The 2025 geography source is parsed with the same point-boundary rules as
``generate_recite_seeds_2025.py``. Decorative banners, tiny placeholders and
blank images are rejected before assets and the Dart lookup table are written.
History has two legacy VML figures whose point sequences are stable in the
existing history seed, so those are mapped explicitly.
"""

from __future__ import annotations

import hashlib
import importlib.util
import io
import shutil
import sys
from collections import defaultdict
from pathlib import Path
from zipfile import ZipFile

from docx import Document
from docx.table import Table
from docx.text.paragraph import Paragraph
from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
GENERATOR_PATH = ROOT / "scripts" / "generate_recite_seeds_2025.py"
OUTPUT_ROOT = (
    ROOT
    / "backend"
    / "src"
    / "main"
    / "resources"
    / "static"
    / "recite_question_images"
)
HISTORY_REFERENCE_OUTPUT = (
    ROOT
    / "backend"
    / "src"
    / "main"
    / "resources"
    / "static"
    / "history_reference_pages"
)
DART_OUTPUT = ROOT / "frontend" / "lib" / "data" / "recite" / "recite_question_images.dart"


def load_generator():
    spec = importlib.util.spec_from_file_location("recite_seed_generator", GENERATOR_PATH)
    if spec is None or spec.loader is None:
        raise RuntimeError(f"Unable to load {GENERATOR_PATH}")
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


GEN = load_generator()


def image_relationship_ids(paragraph: Paragraph) -> list[str]:
    """Return DrawingML and legacy VML image relationship ids in document order."""
    return paragraph._p.xpath(
        ".//*[local-name()='blip']/@*[local-name()='embed'] | "
        ".//*[local-name()='imagedata']/@*[local-name()='id']"
    )


def table_paragraphs(table: Table):
    seen_cells: set[int] = set()
    for row in table.rows:
        for cell in row.cells:
            marker = id(cell._tc)
            if marker in seen_cells:
                continue
            seen_cells.add(marker)
            yield from cell.paragraphs


def cyan_ratio(image: Image.Image) -> float:
    rgb = image.convert("RGB")
    pixels = list(rgb.get_flattened_data())
    if not pixels:
        return 0.0
    cyan = sum(1 for red, green, blue in pixels if blue > 150 and green > 100 and blue > red * 1.35)
    return cyan / len(pixels)


def validate_image(data: bytes) -> tuple[bool, str, str]:
    """Return accepted, extension and rejection reason."""
    if len(data) < 1_000:
        return False, "", "tiny payload / blank placeholder"
    try:
        image = Image.open(io.BytesIO(data))
        image.load()
    except Exception:
        return False, "", "unsupported image"

    width, height = image.size
    if width < 48 or height < 40 or width * height < 5_000:
        return False, "", "tiny placeholder"

    rgba = image.convert("RGBA")
    meaningful = 0
    for red, green, blue, alpha in rgba.get_flattened_data():
        if alpha > 24 and min(red, green, blue) < 246:
            meaningful += 1
    if meaningful / (width * height) < 0.006:
        return False, "", "blank image"

    # The source files share a 300x134 cyan Bilibili promotional footer.
    if width == 300 and height == 134 and cyan_ratio(image) > 0.08:
        return False, "", "Bilibili promotional banner"

    image_format = (image.format or "PNG").lower()
    extension = "jpg" if image_format in {"jpeg", "jpg"} else "png"
    return True, extension, ""


def geography_relationship_map(document) -> dict[int, list[str]]:
    """Associate image relationship ids with 2025 geography point sequences."""
    mapping: dict[int, list[str]] = defaultdict(list)
    current_sequence: int | None = None
    pending_relationships: list[str] = []
    point_count = 0

    for block in GEN.iter_blocks(document):
        if isinstance(block, Paragraph):
            relationship_ids = image_relationship_ids(block)
            text = GEN.marked_paragraph(block)
            if text and not GEN.is_decorative(text):
                heading_kind = GEN.geography_heading_kind(text)
                if heading_kind:
                    current_sequence = None
                elif GEN.NUMBERED_RE.match(GEN.plain(text)):
                    point_count += 1
                    current_sequence = point_count
                    mapping[current_sequence].extend(pending_relationships)
                    pending_relationships.clear()

            if current_sequence is not None:
                mapping[current_sequence].extend(relationship_ids)
            else:
                pending_relationships.extend(relationship_ids)
        else:
            if current_sequence is None:
                point_count += 1
                current_sequence = point_count
                mapping[current_sequence].extend(pending_relationships)
                pending_relationships.clear()
            for paragraph in table_paragraphs(block):
                mapping[current_sequence].extend(image_relationship_ids(paragraph))

    expected_points, _ = GEN.parse_geography(document)
    if point_count != len(expected_points):
        raise RuntimeError(
            f"Geography point boundary mismatch: mapped {point_count}, parsed {len(expected_points)}"
        )
    return mapping


def write_asset(subject: str, sequence: int, index: int, data: bytes, extension: str) -> str:
    subject_dir = OUTPUT_ROOT / subject
    subject_dir.mkdir(parents=True, exist_ok=True)
    filename = f"{sequence:03d}_{index}.{extension}"
    (subject_dir / filename).write_bytes(data)
    return f"recite_question_images/{subject}/{filename}"


def extract_geography() -> tuple[dict[int, list[str]], list[str]]:
    document = Document(GEN.GEOGRAPHY_DOC)
    relationship_map = geography_relationship_map(document)
    output: dict[int, list[str]] = defaultdict(list)
    rejected: list[str] = []
    seen_hashes: set[tuple[int, str]] = set()

    for sequence, relationship_ids in relationship_map.items():
        for relationship_id in relationship_ids:
            part = document.part.related_parts.get(relationship_id)
            if part is None:
                rejected.append(f"geography #{sequence}: missing relationship {relationship_id}")
                continue
            data = part.blob
            accepted, extension, reason = validate_image(data)
            digest = hashlib.sha256(data).hexdigest()
            marker = (sequence, digest)
            if marker in seen_hashes:
                continue
            seen_hashes.add(marker)
            if not accepted:
                rejected.append(f"geography #{sequence}: {reason}")
                continue
            output[sequence].append(
                write_asset("geography", sequence, len(output[sequence]) + 1, data, extension)
            )
    return dict(output), rejected


def extract_history() -> tuple[dict[int, list[str]], list[str]]:
    source = (
        ROOT
        / "reference"
        / "历史资料"
        / "中考历史最最最核心2024+B站分享版(1).docx"
    )
    # image2: 战国七雄关系图 -> point 25
    # image3: 辽/北宋/西夏及金/南宋政权演变图 -> point 95
    selected = {25: "word/media/image2.png", 95: "word/media/image3.png"}
    output: dict[int, list[str]] = {}
    rejected: list[str] = []
    with ZipFile(source) as archive:
        for sequence, member in selected.items():
            data = archive.read(member)
            accepted, extension, reason = validate_image(data)
            if not accepted:
                rejected.append(f"history #{sequence}: {reason}")
                continue
            output[sequence] = [write_asset("history", sequence, 1, data, extension)]
    return output, rejected


def write_dart(mapping: dict[str, dict[int, list[str]]]) -> None:
    DART_OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    lines = [
        "// Generated by scripts/extract_recite_question_images.py.",
        "// Only meaningful learning figures are included; promotional and blank images are filtered.",
        "const Map<String, Map<int, List<String>>> reciteQuestionImagePaths = {",
    ]
    for subject in ("history", "politics", "biology", "geography"):
        lines.append(f"  '{subject}': {{")
        for sequence in sorted(mapping.get(subject, {})):
            paths = ", ".join(f"'{path}'" for path in mapping[subject][sequence])
            lines.append(f"    {sequence}: [{paths}],")
        lines.append("  },")
    lines.extend(["};", ""])
    DART_OUTPUT.write_text("\n".join(lines), encoding="utf-8", newline="\n")


def copy_history_reference_pages() -> int:
    """Publish the complete history answer pages for the reference gallery."""
    source_dir = (
        ROOT
        / "reference"
        / "历史资料"
        / "images"
        / "中考历史最最最核心2024+B站分享版(1)"
    )
    pages = sorted(source_dir.glob("*_p*.png"))
    if not pages:
        raise FileNotFoundError(f"No rendered history pages found in {source_dir}")
    if HISTORY_REFERENCE_OUTPUT.exists():
        shutil.rmtree(HISTORY_REFERENCE_OUTPUT)
    HISTORY_REFERENCE_OUTPUT.mkdir(parents=True, exist_ok=True)
    for index, page in enumerate(pages, 1):
        shutil.copy2(page, HISTORY_REFERENCE_OUTPUT / f"page_{index:03d}.png")
    return len(pages)


def main() -> int:
    if OUTPUT_ROOT.exists():
        shutil.rmtree(OUTPUT_ROOT)
    OUTPUT_ROOT.mkdir(parents=True, exist_ok=True)

    geography, geography_rejected = extract_geography()
    history, history_rejected = extract_history()
    mapping = {
        "history": history,
        "politics": {},
        "biology": {},
        "geography": geography,
    }
    write_dart(mapping)
    history_page_count = copy_history_reference_pages()

    asset_count = sum(len(paths) for subject in mapping.values() for paths in subject.values())
    point_count = sum(len(subject) for subject in mapping.values())
    print(f"Wrote {asset_count} learning images for {point_count} recitation points")
    print(f"Published {history_page_count} history reference pages")
    print(f"Dart map: {DART_OUTPUT.relative_to(ROOT)}")
    for message in geography_rejected + history_rejected:
        print(f"FILTERED: {message}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
