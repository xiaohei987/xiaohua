# -*- coding: utf-8 -*-
import fitz
import re
import sys
sys.stdout.reconfigure(encoding='utf-8')

pdf_path = "reference/试卷/数学/七年级上册/七年级上册数学PPT题目答案汇总_完整版.pdf"
doc = fitz.open(pdf_path)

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

# 扫描所有页面，找包含数学符号的行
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
        if not line:
            continue
        # 找包含数学符号的行
        if re.search(r'[\(\)\[\]\{\]\+\-\*\/\=\^\d]', line):
            # 排除纯数字、页码等
            if re.match(r'^\s*\d+\s*$', line):
                continue
            if re.match(r'^\s*第\s*\d+\s*页\s*$', line):
                continue
            if len(line) < 3:
                continue
            math_lines_found.append((page_num + 1, line))

doc.close()

print(f"Found {len(math_lines_found)} lines with math symbols:")
for page, line in math_lines_found[:100]:
    print(f"  Page {page}: {line}")
