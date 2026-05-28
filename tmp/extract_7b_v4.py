import fitz
import json
import os
import re

pdf_dir = "C:/Users/xiaohei/Desktop/xiaohua/reference/试卷/数学/七年级下册/"

pdf_files = [
    ("2026春季七年级数学期中试卷 .pdf", "期中试卷1"),
    ("七年级数学期中考试试卷 .pdf", "期中试卷2"),
    ("平面直角坐标系_全章素养达标训练A.pdf", "平面直角坐标系A"),
    ("数学七年级下册_习题集_含图_最终版.pdf", "习题集"),
    ("相交线与平行线_全章素养达标训练B.pdf", "相交线平行线B"),
]

image_keywords = ["如图", "图1", "图2", "图3", "（图", "所示图形", "观察图形", "图4", "图5", "图6", "图7", "图8", "图9", "图10", "图11", "图12", "图13", "图14", "图15", "图16", "图17", "图18", "图19", "图20", "图21", "图22", "图23", "图24", "图25"]

# Keywords for computation problems - must be in the content
compute_keywords = ["计算：", "解方程：", "解方程组：", "化简：", "求值：", "解不等式：", "解不等式组：", "计算下列", "解下列方程", "化简下列", "求下列"]

# Also match lines that start with numbered items followed by computation
compute_patterns = [
    r"计算[：:]",
    r"解方程[：:]",
    r"解方程组[：:]",
    r"化简[：:]",
    r"求值[：:]",
    r"解不等式[：:]",
    r"解不等式组[：:]",
    r"计算下列",
    r"解下列",
    r"化简下列",
    r"求下列",
]

skip_keywords = ["下列说法正确的是", "下列选项", "下列结论", "下列判断", "选择", "填空"]

def has_image_keyword(text):
    for kw in image_keywords:
        if kw in text:
            return True
    return False

def is_computation_header(line):
    """Check if a line is a computation problem header."""
    line = line.strip()
    for pat in compute_patterns:
        if re.search(pat, line):
            return True
    return False

def should_skip_block(text):
    # Skip if clearly multiple choice with A/B/C/D options
    option_lines = [l for l in text.split('\n') if re.match(r"^[A-D][\.．、\s]", l.strip())]
    if len(option_lines) >= 2:
        return True
    # Skip fill-in-blank with underscores
    if "____" in text or "＿＿" in text or "___" in text:
        return True
    for kw in skip_keywords:
        if kw in text:
            return True
    # Skip if it's just an explanation without actual math
    if len(text.strip()) < 15:
        return True
    return False

def detect_chapter(text, source_name, page_num=0):
    # For exercise book, use page number to determine chapter
    if source_name == "习题集":
        if page_num <= 30:
            return "相交线与平行线"
        elif page_num <= 55:
            return "实数"
        elif page_num <= 75:
            return "平面直角坐标系"
        elif page_num <= 100:
            return "二元一次方程组"
        elif page_num <= 130:
            return "不等式与不等式组"
        else:
            return "数据的收集、整理与描述"

    if "实数" in text or "平方根" in text or "立方根" in text or "算术平方根" in text or "无理数" in text:
        if "坐标" not in text and "方程" not in text and "不等式" not in text:
            return "实数"
    if "平面直角坐标系" in text or "坐标" in text or "象限" in text:
        if "方程" not in text and "不等式" not in text:
            return "平面直角坐标系"
    if "二元一次方程组" in text or "方程组" in text or ("二元" in text and "方程" in text):
        if "不等式" not in text:
            return "二元一次方程组"
    if "不等式" in text or "不等式组" in text:
        return "不等式与不等式组"
    if "相交线" in text or "平行线" in text:
        return "相交线与平行线"
    if "平面直角坐标系" in source_name:
        return "平面直角坐标系"
    if "相交线" in source_name or "平行线" in source_name:
        return "相交线与平行线"
    return "未知章节"

def extract_problems_from_pdf(pdf_path, source_name):
    doc = fitz.open(pdf_path)
    problems = []
    for page_num in range(len(doc)):
        page = doc.load_page(page_num)
        # Skip pages with images
        if len(page.get_images()) > 0:
            continue
        text = page.get_text()
        if not text.strip():
            continue
        if has_image_keyword(text):
            continue
        lines = text.split('\n')
        i = 0
        while i < len(lines):
            line = lines[i].strip()
            # Look for computation problem headers
            if is_computation_header(line):
                block_lines = [line]
                j = i + 1
                while j < len(lines):
                    next_line = lines[j].strip()
                    # Stop at next problem header, answer starter, or section header
                    if next_line == "":
                        # Look ahead
                        k = j + 1
                        while k < len(lines) and lines[k].strip() == "":
                            k += 1
                        if k < len(lines):
                            lookahead = lines[k].strip()
                            if is_computation_header(lookahead) or lookahead.startswith("解：") or re.match(r"^题\s+\d+", lookahead) or re.match(r"^(针对训练|基础巩固|能力提升|综合拓展|课前自测|例题|知识梳理|练习)", lookahead):
                                break
                        j += 1
                        continue
                    if next_line.startswith("解：") or next_line.startswith("答："):
                        break
                    if is_computation_header(next_line) and (re.match(r"^\d+[\.．、]", next_line) or re.match(r"^[（(]\d+[)）]", next_line) or "计算：" in next_line or "解方程：" in next_line or "化简：" in next_line or "求值：" in next_line or "解不等式：" in next_line):
                        break
                    if re.match(r"^(针对训练|基础巩固|能力提升|综合拓展|课前自测|例题|知识梳理|练习)", next_line):
                        break
                    block_lines.append(next_line)
                    j += 1

                block_text = '\n'.join(block_lines).strip()
                if len(block_text) > 15 and not should_skip_block(block_text):
                    chapter = detect_chapter(block_text, source_name, page_num)
                    problems.append({
                        "content": block_text,
                        "chapter": chapter,
                        "page": page_num + 1,
                        "source": source_name,
                        "answer": ""
                    })
                i = j
            else:
                i += 1
    doc.close()
    return problems

all_problems = []

for pdf_file, source_name in pdf_files:
    pdf_path = os.path.join(pdf_dir, pdf_file)
    print(f"Processing: {pdf_file}")
    probs = extract_problems_from_pdf(pdf_path, source_name)
    print(f"  Extracted {len(probs)} problems")
    all_problems.extend(probs)

# Deduplicate
seen = set()
unique_problems = []
for p in all_problems:
    key = p["content"][:150]
    if key not in seen:
        seen.add(key)
        unique_problems.append(p)

print(f"\nTotal unique problems: {len(unique_problems)}")

# Stats
source_counts = {}
chapter_counts = {}
for p in unique_problems:
    src = p["source"]
    ch = p["chapter"]
    source_counts[src] = source_counts.get(src, 0) + 1
    chapter_counts[ch] = chapter_counts.get(ch, 0) + 1

print("\nBy source:")
for src, cnt in sorted(source_counts.items()):
    print(f"  {src}: {cnt}")

print("\nBy chapter:")
for ch, cnt in sorted(chapter_counts.items()):
    print(f"  {ch}: {cnt}")

# Write JSON
output_path = "C:/Users/xiaohei/Desktop/xiaohua/tmp/extracted_7b.json"
with open(output_path, 'w', encoding='utf-8') as f:
    json.dump(unique_problems, f, ensure_ascii=False, indent=2)

print(f"\nOutput written to {output_path}")

# Print first 15 samples
print("\n=== Sample problems ===")
for i, p in enumerate(unique_problems[:15]):
    print(f"\n[{i+1}] Chapter: {p['chapter']}, Source: {p['source']}, Page: {p['page']}")
    print(p['content'][:400])
    if len(p['content']) > 400:
        print("...")
