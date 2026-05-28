# -*- coding: utf-8 -*-
import fitz
import sys
sys.stdout.reconfigure(encoding='utf-8')

pdf_path = "reference/试卷/数学/七年级上册/七年级上册数学PPT题目答案汇总_完整版.pdf"
doc = fitz.open(pdf_path)

# 查看几个计算题页面的完整文本
pages_to_check = [55, 64, 74, 79, 86, 103, 191, 243]

for p in pages_to_check:
    if p >= doc.page_count:
        continue
    page = doc[p]
    text = page.get_text()
    images = page.get_images()
    print(f"\n{'='*60}")
    print(f"Page {p+1} (images: {len(images)})")
    print(f"{'='*60}")
    # 找到"计算"附近的内容
    lines = text.split('\n')
    for i, line in enumerate(lines):
        if '计算' in line or '化简' in line or '解方程' in line:
            # 打印前后5行
            start = max(0, i-2)
            end = min(len(lines), i+6)
            print(f"\n--- Line {i}: '{line}' ---")
            for j in range(start, end):
                marker = ">>> " if j == i else "    "
                print(f"{marker}{j}: {lines[j]}")

doc.close()
