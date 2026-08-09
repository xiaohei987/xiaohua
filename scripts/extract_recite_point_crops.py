#!/usr/bin/env python3
"""Crop the original illustrated source region for every recitation point.

Each recitation seed was generated from the same answer-version DOCX/PDF. This
script matches point starts against PDF text lines, then crops from that start
to the next point. Page headers (including the Bilibili attribution banner),
footers and empty margins are excluded. Multi-page points produce multiple
WebP assets. The generated Dart table is consumed directly by Flutter.
"""

from __future__ import annotations

import importlib.util
import re
import shutil
import sys
from dataclasses import dataclass
from difflib import SequenceMatcher
from pathlib import Path

import pdfplumber
from PIL import Image, ImageChops


ROOT = Path(__file__).resolve().parents[1]
GENERATOR_PATH = ROOT / "scripts" / "generate_recite_seeds_2025.py"
STATIC_ROOT = ROOT / "backend" / "src" / "main" / "resources" / "static"
OUTPUT_ROOT = STATIC_ROOT / "recite_point_images"
DART_OUTPUT = (
    ROOT / "frontend" / "lib" / "data" / "recite" / "recite_point_source_images.dart"
)


@dataclass(frozen=True)
class SourceSpec:
    subject: str
    pdf: Path
    page_images: Path


@dataclass(frozen=True)
class SourcePoint:
    sequence: int
    title: str
    content: str


@dataclass(frozen=True)
class PdfLine:
    page: int
    top: float
    bottom: float
    text: str
    normalized: str


@dataclass(frozen=True)
class Match:
    point: SourcePoint
    line_index: int
    page: int
    top: float
    confidence: float


def load_generator():
    spec = importlib.util.spec_from_file_location("recite_seed_generator_for_crops", GENERATOR_PATH)
    if spec is None or spec.loader is None:
        raise RuntimeError(f"Unable to load {GENERATOR_PATH}")
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


GEN = load_generator()


def source_specs() -> dict[str, SourceSpec]:
    reference = ROOT / "reference"
    values = {
        "history": reference / "历史资料" / "images" / "中考历史最最最核心2024+B站分享版(1)",
        "geography": reference / "地理资料" / "images" / "旧版（24年前）人教地理2025 最终整合(3)",
        "biology": reference / "生物资料" / "images" / "初中生物学核心知识点2025 B站分享版(1)",
        "politics": reference / "政治资料" / "images" / "中考道法最最最重点知识梳理2025 B站分享版",
    }
    result: dict[str, SourceSpec] = {}
    for subject, directory in values.items():
        pdfs = list(directory.glob("*.pdf"))
        if len(pdfs) != 1:
            raise RuntimeError(f"Expected one PDF in {directory}, found {len(pdfs)}")
        result[subject] = SourceSpec(subject, pdfs[0], directory)
    return result


def normalize(text: str) -> str:
    text = re.sub(r"\{([^{}]*)\}", r"\1", text)
    text = text.replace("□", "")
    return "".join(char for char in text if char.isalnum())


def history_points() -> list[SourcePoint]:
    sql = (ROOT / "history_recite_seed.sql").read_text(encoding="utf-8")
    pattern = re.compile(
        r"\((\d+),\s*'((?:''|[^'])*)',\s*'((?:''|[^'])*)',\s*'((?:''|[^'])*)',\s*[01]\)(?:,|;)",
        re.DOTALL,
    )
    points = [
        SourcePoint(
            int(sequence),
            title.replace("''", "'"),
            content.replace("''", "'"),
        )
        for sequence, _chapter, title, content in pattern.findall(sql)
    ]
    if len(points) != 320:
        raise RuntimeError(f"Expected 320 history points, parsed {len(points)}")
    return points


def generated_points(subject: str) -> list[SourcePoint]:
    points, _ = GEN.load_and_parse(subject)
    return [
        SourcePoint(sequence, point.title, GEN.plain(point.content))
        for sequence, point in enumerate(points, 1)
    ]


def subject_points(subject: str) -> list[SourcePoint]:
    return history_points() if subject == "history" else generated_points(subject)


def pdf_lines(pdf: pdfplumber.PDF) -> list[PdfLine]:
    lines: list[PdfLine] = []
    for page_index, page in enumerate(pdf.pages):
        extracted = page.extract_text_lines(return_chars=False) or []
        for raw in extracted:
            text = raw["text"].strip()
            # The first two lines on every page are Bilibili attribution/header text.
            if not text or raw["bottom"] <= 35.0:
                continue
            normalized = normalize(text)
            if normalized:
                lines.append(
                    PdfLine(
                        page_index,
                        float(raw["top"]),
                        float(raw["bottom"]),
                        text,
                        normalized,
                    )
                )
    return lines


def point_anchor(point: SourcePoint) -> str:
    first_line = next((line.strip() for line in point.content.splitlines() if line.strip()), point.title)
    value = normalize(first_line)
    return value or normalize(point.title)


def candidate_text(lines: list[PdfLine], start: int, count: int = 4) -> str:
    page = lines[start].page
    return "".join(
        lines[index].normalized
        for index in range(start, min(len(lines), start + count))
        if lines[index].page == page
    )


def match_score(anchor: str, candidate: str) -> float:
    if not anchor or not candidate:
        return 0.0
    prefix_length = min(len(anchor), 24)
    prefix = anchor[:prefix_length]
    if prefix in candidate:
        return 1.0
    short_length = min(len(anchor), 12)
    if short_length >= 5 and anchor[:short_length] in candidate:
        return 0.94
    compare_length = min(max(len(anchor), 18), 72)
    return SequenceMatcher(None, anchor[:compare_length], candidate[:compare_length]).ratio()


def locate_points(points: list[SourcePoint], lines: list[PdfLine], subject: str) -> list[Match]:
    matches: list[Match] = []
    cursor = 0
    for point in points:
        anchor = point_anchor(point)
        best_index = -1
        best_score = -1.0

        # Points are strictly ordered. A local window avoids matching repeated phrases later.
        for window in (90, 260, len(lines)):
            end = min(len(lines), cursor + window)
            for index in range(max(0, cursor - 1), end):
                score = match_score(anchor, lines[index].normalized)
                if score > best_score:
                    best_score = score
                    best_index = index
                if score >= 1.0:
                    break
            if best_score >= 0.78:
                break

        if best_index < 0 or best_score < 0.58:
            raise RuntimeError(
                f"{subject} #{point.sequence} could not be matched: {point.title!r} (score={best_score:.3f})"
            )
        line = lines[best_index]
        matches.append(Match(point, best_index, line.page, line.top, best_score))
        cursor = best_index + 1

    non_monotonic = [
        (left.point.sequence, right.point.sequence)
        for left, right in zip(matches, matches[1:])
        if (right.page, right.top) < (left.page, left.top)
    ]
    if non_monotonic:
        raise RuntimeError(f"{subject}: non-monotonic matches {non_monotonic[:5]}")
    return matches


def trim_white(image: Image.Image) -> Image.Image:
    rgb = image.convert("RGB")
    background = Image.new("RGB", rgb.size, "white")
    difference = ImageChops.difference(rgb, background).convert("L")
    # Ignore near-white antialiasing when finding the content box.
    mask = difference.point(lambda value: 255 if value > 10 else 0)
    box = mask.getbbox()
    if box is None:
        return rgb
    left, top, right, bottom = box
    padding = 10
    return rgb.crop(
        (
            max(0, left - padding),
            max(0, top - padding),
            min(rgb.width, right + padding),
            min(rgb.height, bottom + padding),
        )
    )


def save_crop(
    subject: str,
    sequence: int,
    segment: int,
    page_image: Path,
    pdf_width: float,
    pdf_height: float,
    top: float,
    bottom: float,
) -> str | None:
    image = Image.open(page_image).convert("RGB")
    scale_x = image.width / pdf_width
    scale_y = image.height / pdf_height
    left_px = int(30.0 * scale_x)
    right_px = int((pdf_width - 30.0) * scale_x)
    top_px = max(0, int(top * scale_y))
    bottom_px = min(image.height, int(bottom * scale_y))
    if bottom_px - top_px < 10:
        return None
    cropped = trim_white(image.crop((left_px, top_px, right_px, bottom_px)))
    if cropped.width < 80 or cropped.height < 12:
        return None
    output_dir = OUTPUT_ROOT / subject
    output_dir.mkdir(parents=True, exist_ok=True)
    filename = f"{sequence:04d}_{segment}.webp"
    cropped.save(output_dir / filename, "WEBP", quality=80, method=6)
    return f"recite_point_images/{subject}/{filename}"


def crop_subject(spec: SourceSpec, points: list[SourcePoint]) -> tuple[dict[int, list[str]], dict[str, float]]:
    result: dict[int, list[str]] = {}
    page_images = sorted(spec.page_images.glob("*_p*.png"))
    with pdfplumber.open(spec.pdf) as pdf:
        if len(page_images) != len(pdf.pages):
            raise RuntimeError(
                f"{spec.subject}: {len(page_images)} page images != {len(pdf.pages)} PDF pages"
            )
        lines = pdf_lines(pdf)
        matches = locate_points(points, lines, spec.subject)

        for index, match in enumerate(matches):
            next_match = matches[index + 1] if index + 1 < len(matches) else None
            end_page = next_match.page if next_match is not None else len(pdf.pages) - 1
            paths: list[str] = []
            segment = 1
            for page_index in range(match.page, end_page + 1):
                page = pdf.pages[page_index]
                top = max(38.0, match.top - 3.0) if page_index == match.page else 38.0
                if next_match is not None and page_index == next_match.page:
                    bottom = next_match.top - 1.0
                else:
                    bottom = page.height - 28.0
                path = save_crop(
                    spec.subject,
                    match.point.sequence,
                    segment,
                    page_images[page_index],
                    page.width,
                    page.height,
                    top,
                    bottom,
                )
                if path is not None:
                    paths.append(path)
                    segment += 1
            if not paths:
                raise RuntimeError(f"{spec.subject} #{match.point.sequence}: empty crop")
            result[match.point.sequence] = paths

    scores = [match.confidence for match in matches]
    stats = {
        "points": float(len(points)),
        "minimum_confidence": min(scores),
        "average_confidence": sum(scores) / len(scores),
        "segments": float(sum(len(paths) for paths in result.values())),
    }
    return result, stats


def write_dart(mapping: dict[str, dict[int, list[str]]]) -> None:
    DART_OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    lines = [
        "// Generated by scripts/extract_recite_point_crops.py.",
        "// Crops exclude source page headers, promotional banners, footers and empty margins.",
        "const Map<String, Map<int, List<String>>> recitePointSourceImagePaths = {",
    ]
    for subject in ("history", "geography", "biology", "politics"):
        lines.append(f"  '{subject}': {{")
        for sequence, paths in sorted(mapping[subject].items()):
            rendered = ", ".join(f"'{path}'" for path in paths)
            lines.append(f"    {sequence}: [{rendered}],")
        lines.append("  },")
    lines.extend(["};", ""])
    DART_OUTPUT.write_text("\n".join(lines), encoding="utf-8", newline="\n")


def main() -> int:
    specs = source_specs()
    if OUTPUT_ROOT.exists():
        shutil.rmtree(OUTPUT_ROOT)
    OUTPUT_ROOT.mkdir(parents=True, exist_ok=True)

    mapping: dict[str, dict[int, list[str]]] = {}
    for subject in ("history", "geography", "biology", "politics"):
        points = subject_points(subject)
        subject_mapping, stats = crop_subject(specs[subject], points)
        mapping[subject] = subject_mapping
        print(
            f"{subject}: {int(stats['points'])} points, {int(stats['segments'])} crops, "
            f"confidence min={stats['minimum_confidence']:.3f} avg={stats['average_confidence']:.3f}"
        )

    write_dart(mapping)
    print(f"Dart map: {DART_OUTPUT.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
