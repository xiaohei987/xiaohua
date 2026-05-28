# -*- coding: utf-8 -*-
import fitz
import json
import re
import sys

sys.stdout.reconfigure(encoding='utf-8')

pdf_path = "reference/试卷/数学/七年级上册/七年级上册数学PPT题目答案汇总_完整版.pdf"
output_path = "tmp/extracted_7a.json"

doc = fitz.open(pdf_path)
print(f"Total pages: {doc.page_count}")

chapter_keywords = {
    "有理数": ["有理数", "正数和负数", "数轴", "相反数", "绝对值", "加减法", "乘除法", "乘方"],
    "代数式": ["代数式", "用字母表示数", "代数式的值"],
    "整式": ["整式", "单项式", "多项式", "合并同类项", "去括号", "整式的加减"],
    "一元一次方程": ["一元一次方程", "等式", "方程", "解方程", "移项", "去分母"],
    "几何图形初步": ["几何图形", "立体图形", "平面图形", "点线面", "直线", "射线", "线段", "角", "相交线", "平行线"]
}

def detect_chapter(text):
    for chapter, keywords in chapter_keywords.items():
        for kw in keywords:
            if kw in text:
                return chapter
    return "其他"

def has_image_reference(text):
    patterns = [
        r"如图[\d一二三四五六七八九十]*",
        r"图[\d一二三四五六七八九十]+[\.、]",
        r"图\s*[\d一二三四五六七八九十]+",
        r"[（(]图[\d一二三四五六七八九十]+[)）]",
        r"所示图形", r"观察图形", r"图形[中里]",
        r"根据图形", r"看图", r"下图", r"上图",
        r"[\d一二三四五六七八九十]+[\.、]\s*如图",
        r"图\s*[\d一二三四五六七八九十]+\s*所示",
    ]
    for p in patterns:
        if re.search(p, text):
            return True
    return False

def is_noise_line(line):
    """过滤掉PPT中的噪声行"""
    noise_patterns = [
        r"^\s*\d+\s*$",
        r"^\s*第\s*\d+\s*页\s*$",
        r"^\s*第\s*[一二三四五六七八九十]+\s*页\s*$",
        r"^\s*方法指导\s*$",
        r"^\s*思路点拨\s*$",
        r"^\s*重点直击\s*$",
        r"^\s*知识点[一二三四五六七八九十]+\s*$",
        r"^\s*针对训练\s*$",
        r"^\s*能力提升\s*$",
        r"^\s*基础巩固\s*$",
        r"^\s*拓展延伸\s*$",
        r"^\s*课堂练习\s*$",
        r"^\s*课后作业\s*$",
        r"^\s*素养达标\s*$",
        r"^\s*导练\s*$",
        r"^\s*导析\s*$",
        r"^\s*课前自测\s*$",
        r"^\s*例\d+[\.、]?\s*$",
        r"^\s*变式\d*[\.、]?\s*$",
        r"^\s*教材第\d+页.*$",
        r"^\s*\d+\.\d+\.\d+.*$",
        r"^\s*第[一二三四五六七八九十]+课时\s*$",
        r"^\s*第一课时\s*$", r"^\s*第二课时\s*$",
        r"^\s*综合拓展\s*$",
        r"^\s*【.*】\s*$",  # 【特例分析】等
        r"^\s*[A-D]\s*$",  # 单独选项字母
        r"^\s*答案[：:]\s*[A-D]\s*$",
    ]
    for p in noise_patterns:
        if re.match(p, line):
            return True
    # PPT标题行（很长且包含章节名+课时信息）
    if len(line) > 40 and re.search(r"有理数|整式|方程|几何|代数式", line) and re.search(r"课时|第\d+页|导练|导析", line):
        return True
    return False

def is_computation_keyword(line):
    """检测行是否包含计算题关键词"""
    patterns = [
        r"计算[：:]",
        r"计算下列各题[：:]",
        r"解方程[：:]",
        r"解方程组[：:]",
        r"化简[：:]",
        r"化简下列各式[：:]",
        r"求值[：:]",
        r"解不等式[：:]",
        r"解不等式组[：:]",
        r"计算或化简[：:]",
        r"先化简[，,]\s*再求值",
        r"先化简[，,]\s*然后求值",
    ]
    for p in patterns:
        if re.search(p, line):
            return True
    return False

def is_choice_text(text):
    """判断是否是选择题文本"""
    patterns = [
        r"下列.*正确的是",
        r"下列.*错误的是",
        r"下列.*的是",
        r"[A-D][\.、].*[A-D][\.、]",
    ]
    for p in patterns:
        if re.search(p, text):
            return True
    return False

def is_fill_blank(text):
    patterns = [r"_{3,}", r"…{2,}", r"填空"]
    for p in patterns:
        if re.search(p, text):
            return True
    return False

def looks_like_math(text):
    return bool(re.search(r"[\d\+\-\×\*\/\=\(\)\[\]\{\}\^]", text))

def is_answer_line(line):
    """判断是否是答案行"""
    answer_patterns = [
        r"^\s*答案[：:]\s*",
        r"^\s*解[：:]\s*",
        r"^\s*解析[：:]\s*",
        r"^\s*答[：:]\s*",
    ]
    for p in answer_patterns:
        if re.match(p, line):
            return True
    return False

# 提取所有页面文本
pages_data = []
for page_num in range(doc.page_count):
    page = doc[page_num]
    images = page.get_images()
    text = page.get_text()
    pages_data.append({
        "page": page_num + 1,
        "text": text,
        "has_images": len(images) > 0
    })
doc.close()

# 建立章节映射
page_chapters = {}
current_chapter = "其他"
for pd in pages_data:
    chapter = detect_chapter(pd["text"])
    if chapter != "其他":
        current_chapter = chapter
    page_chapters[pd["page"]] = current_chapter

# 处理页面 - 先收集所有行并标记类型
all_lines = []
for i, pd in enumerate(pages_data):
    page_num = pd["page"]
    text = pd["text"]

    if pd["has_images"] or has_image_reference(text):
        continue

    chapter = page_chapters[page_num]

    lines = text.split('\n')
    for line in lines:
        line = line.strip()
        if not line:
            continue
        if is_noise_line(line):
            continue
        all_lines.append({
            "text": line,
            "page": page_num,
            "chapter": chapter
        })

# 从所有行中提取计算题
questions = []
current_q = None

for i, item in enumerate(all_lines):
    line = item["text"]
    page = item["page"]
    chapter = item["chapter"]

    # 检测是否是计算题关键词行
    if is_computation_keyword(line):
        # 保存之前的题目
        if current_q and len(current_q["content"]) > 5:
            questions.append(current_q)

        # 开始新题目
        current_q = {
            "content": line,
            "chapter": chapter,
            "page": page,
            "source": "七年级上册数学PPT题目答案汇总"
        }
    elif current_q:
        # 检查是否是新题号开头（非计算题）
        if re.match(r"^\s*\d+[\.、]\s*", line) and not is_computation_keyword(line):
            # 可能是新题，保存当前
            if len(current_q["content"]) > 5:
                questions.append(current_q)
            current_q = None
        # 检查是否是答案行
        elif is_answer_line(line):
            if len(current_q["content"]) > 5:
                questions.append(current_q)
            current_q = None
        # 检查是否是明显的非题目内容（如选项）
        elif re.match(r"^\s*[A-D][\.、]", line):
            # 跳过选项行，但继续累积题目
            pass
        else:
            # 继续累积当前题目
            current_q["content"] += " " + line
            current_q["chapter"] = chapter

# 保存最后一题
if current_q and len(current_q["content"]) > 5:
    questions.append(current_q)

# 后处理
filtered_questions = []
for q in questions:
    content = q["content"]

    # 清理
    content = re.sub(r"第\s*\d+\s*页", "", content)
    content = re.sub(r"例\d+\s*[（(]教材.*变式[)）]\s*", "", content)
    content = re.sub(r"\s+", " ", content).strip()

    if len(content) < 8:
        continue
    if is_choice_text(content):
        continue
    if is_fill_blank(content):
        continue
    if not looks_like_math(content):
        continue

    q["content"] = content
    filtered_questions.append(q)

# 去重
seen = set()
unique_questions = []
for q in filtered_questions:
    key = q["content"][:50].strip()
    if key not in seen:
        seen.add(key)
        unique_questions.append(q)

# 保存
with open(output_path, 'w', encoding='utf-8') as f:
    json.dump(unique_questions, f, ensure_ascii=False, indent=2)

print(f"\nExtraction complete!")
print(f"Total questions extracted: {len(unique_questions)}")

chapter_counts = {}
for q in unique_questions:
    ch = q["chapter"]
    chapter_counts[ch] = chapter_counts.get(ch, 0) + 1

print("\nChapter distribution:")
for ch, count in sorted(chapter_counts.items(), key=lambda x: -x[1]):
    print(f"  {ch}: {count}")

print("\nAll questions:")
for q in unique_questions:
    content = q["content"][:150] + "..." if len(q["content"]) > 150 else q["content"]
    print(f"  Page {q['page']} [{q['chapter']}]: {content}")
