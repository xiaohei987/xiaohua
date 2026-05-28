# -*- coding: utf-8 -*-
import fitz
import re
import sys
sys.stdout.reconfigure(encoding='utf-8')

pdf_path = "reference/试卷/数学/七年级上册/七年级上册数学PPT题目答案汇总_完整版.pdf"
doc = fitz.open(pdf_path)

def has_image_reference(text):
    patterns = [
        r"如图[\d一二三四五六七八九十]*", r"图[\d一二三四五六七八九十]+[\.、]",
        r"图\s*[\d一二三四五六七八九十]+", r"[（(]图[\d一二三四五六七八九十]+[)）]",
        r"所示图形", r"观察图形", r"图形[中里]",
        r"根据图形", r"看图", r"下图", r"上图",
    ]
    for p in patterns:
        if re.search(p, text):
            return True
    return False

# 找包含实际数学表达式（运算符+数字+括号组合）的行
math_lines_found = []

for page_num in range(doc.page_count):
    page = doc[page_num]
    images = page.get_images()
    if len(images) > 0:
        continue

    text = page.get_text()
    if has_image_reference(text):
        continue

    lines = text.split('\n')
    for line in lines:
        line = line.strip()
        if not line or len(line) < 5:
            continue
        # 排除目录页、标题页
        if re.match(r'^\s*\d+\.\s*\d+\.\d+', line) and len(line) > 30:
            continue
        if '课时' in line and len(line) > 30:
            continue
        if re.match(r'^\s*第\s*\d+\s*页\s*$', line):
            continue
        if re.match(r'^\s*\d+\s*$', line):
            continue
        # 找包含运算符的行
        if re.search(r'[\+\-\*\/\=]', line):
            # 排除纯中文文本（如"方法指导"、"思路点拨"等）
            if not re.search(r'\d', line):
                continue
            # 排除选择题选项描述
            if re.match(r'^\s*[A-D]\.', line):
                continue
            math_lines_found.append((page_num + 1, line))

doc.close()

print(f"Found {len(math_lines_found)} potential math expression lines:")
for page, line in math_lines_found[:150]:
    print(f"  Page {page}: {line}")
