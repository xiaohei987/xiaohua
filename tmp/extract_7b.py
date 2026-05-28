import fitz
import json
import os
import re

# PDF files to process
pdf_dir = "C:/Users/xiaohei/Desktop/xiaohua/reference/试卷/数学/七年级下册/"
pdf_files = [
    "2026春季七年级数学期中试卷 .pdf",
    "七年级数学期中考试试卷 .pdf",
    "平面直角坐标系_全章素养达标训练A.pdf",
    "数学七年级下册_习题集_含图_最终版.pdf",
    "相交线与平行线_全章素养达标训练B.pdf",
]

# Keywords for image-related filtering
image_keywords = ["如图", "图1", "图2", "图3", "（图", "所示图形", "观察图形", "图4", "图5", "图6", "图7", "图8", "图9", "图10"]

# Keywords for computation problems
compute_patterns = [
    r"计算[：:]",
    r"计算下列各题[：:]",
    r"^计算\s*$",
    r"解方程[：:]",
    r"解方程组[：:]",
    r"^解方程\s*$",
    r"化简[：:]",
    r"化简下列各式[：:]",
    r"^化简\s*$",
    r"求值[：:]",
    r"当.+时[，,].*求.*值",
    r"^求值\s*$",
    r"解不等式[：:]",
    r"解不等式组[：:]",
    r"^解不等式\s*$",
]

# Keywords to skip (multiple choice / fill-in-blank indicators)
skip_keywords = [
    "下列说法正确的是",
    "下列选项",
    "下列结论",
    "下列判断",
    "选择",
    "填空",
    "____",
    "＿＿",
    "___",
]

def has_image_keyword(text):
    for kw in image_keywords:
        if kw in text:
            return True
    return False

def is_computation_problem(text):
    for pat in compute_patterns:
        if re.search(pat, text, re.MULTILINE):
            return True
    return False

def should_skip(text):
    for kw in skip_keywords:
        if kw in text:
            return True
    return False

def detect_chapter(text, source_name):
    text_lower = text.lower()
    # Direct chapter mentions
    if "实数" in text or "平方根" in text or "立方根" in text or "算术平方根" in text:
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
    # Source-based fallback
    if "平面直角坐标系" in source_name:
        return "平面直角坐标系"
    if "相交线与平行线" in source_name:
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
        # Try to split by problem blocks
        # Look for numbered items or computation keywords
        lines = text.split('\n')
        current_block = []
        in_problem = False
        for line in lines:
            line = line.strip()
            if not line:
                if in_problem and current_block:
                    prob_text = '\n'.join(current_block).strip()
                    if len(prob_text) > 5 and not should_skip(prob_text):
                        chapter = detect_chapter(prob_text, source_name)
                        problems.append({
                            "content": prob_text,
                            "chapter": chapter,
                            "page": page_num + 1,
                            "source": source_name,
                            "answer": ""
                        })
                    current_block = []
                    in_problem = False
                continue
            # Check if line starts a computation problem
            if is_computation_problem(line) or re.match(r"^\d+[\.．、]", line) or re.match(r"^[（(]\d+[)）]", line):
                if in_problem and current_block:
                    prob_text = '\n'.join(current_block).strip()
                    if len(prob_text) > 5 and not should_skip(prob_text) and is_computation_problem(prob_text):
                        chapter = detect_chapter(prob_text, source_name)
                        problems.append({
                            "content": prob_text,
                            "chapter": chapter,
                            "page": page_num + 1,
                            "source": source_name,
                            "answer": ""
                        })
                current_block = [line]
                in_problem = is_computation_problem(line) or (re.match(r"^\d+[\.．、]", line) and is_computation_problem(text))
            else:
                if in_problem:
                    current_block.append(line)
        # End of page: flush remaining block
        if in_problem and current_block:
            prob_text = '\n'.join(current_block).strip()
            if len(prob_text) > 5 and not should_skip(prob_text) and is_computation_problem(prob_text):
                chapter = detect_chapter(prob_text, source_name)
                problems.append({
                    "content": prob_text,
                    "chapter": chapter,
                    "page": page_num + 1,
                    "source": source_name,
                    "answer": ""
                })
    doc.close()
    return problems

def extract_exercise_book_problems(pdf_path, source_name):
    """Special handling for the large exercise book with answer key section."""
    doc = fitz.open(pdf_path)
    # First pass: identify answer section
    answer_start_page = None
    for page_num in range(len(doc)):
        page = doc.load_page(page_num)
        text = page.get_text()
        if "参考答案" in text or "答案" in text and page_num > 50:
            # Check if this looks like the start of answer section
            if "参考答案" in text or ("答案" in text and "解析" in text):
                answer_start_page = page_num
                break
    if answer_start_page is None:
        answer_start_page = len(doc) // 2  # rough estimate
    print(f"  Answer section starts around page {answer_start_page + 1}")

    # Extract problems from first half
    problems = []
    for page_num in range(0, min(answer_start_page, len(doc))):
        page = doc.load_page(page_num)
        if len(page.get_images()) > 0:
            continue
        text = page.get_text()
        if has_image_keyword(text):
            continue
        lines = text.split('\n')
        current_block = []
        in_problem = False
        for line in lines:
            line = line.strip()
            if not line:
                if in_problem and current_block:
                    prob_text = '\n'.join(current_block).strip()
                    if len(prob_text) > 5 and not should_skip(prob_text) and is_computation_problem(prob_text):
                        chapter = detect_chapter(prob_text, source_name)
                        problems.append({
                            "content": prob_text,
                            "chapter": chapter,
                            "page": page_num + 1,
                            "source": source_name,
                            "answer": ""
                        })
                    current_block = []
                    in_problem = False
                continue
            if is_computation_problem(line) or re.match(r"^\d+[\.．、]", line) or re.match(r"^[（(]\d+[)）]", line):
                if in_problem and current_block:
                    prob_text = '\n'.join(current_block).strip()
                    if len(prob_text) > 5 and not should_skip(prob_text) and is_computation_problem(prob_text):
                        chapter = detect_chapter(prob_text, source_name)
                        problems.append({
                            "content": prob_text,
                            "chapter": chapter,
                            "page": page_num + 1,
                            "source": source_name,
                            "answer": ""
                        })
                current_block = [line]
                in_problem = True
            else:
                if in_problem:
                    current_block.append(line)
        if in_problem and current_block:
            prob_text = '\n'.join(current_block).strip()
            if len(prob_text) > 5 and not should_skip(prob_text) and is_computation_problem(prob_text):
                chapter = detect_chapter(prob_text, source_name)
                problems.append({
                    "content": prob_text,
                    "chapter": chapter,
                    "page": page_num + 1,
                    "source": source_name,
                    "answer": ""
                })
    doc.close()
    return problems

all_problems = []

for pdf_file in pdf_files:
    pdf_path = os.path.join(pdf_dir, pdf_file)
    source_name = pdf_file.replace('.pdf', '')
    print(f"Processing: {pdf_file}")
    if "习题集" in pdf_file:
        probs = extract_exercise_book_problems(pdf_path, source_name)
    else:
        probs = extract_problems_from_pdf(pdf_path, source_name)
    print(f"  Extracted {len(probs)} problems")
    all_problems.extend(probs)

# Deduplicate by content similarity
seen = set()
unique_problems = []
for p in all_problems:
    key = p["content"][:80]
    if key not in seen:
        seen.add(key)
        unique_problems.append(p)

print(f"\nTotal unique problems: {len(unique_problems)}")

# Output stats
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
