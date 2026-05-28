# -*- coding: utf-8 -*-
import fitz
import sys
sys.stdout.reconfigure(encoding='utf-8')

pdf_path = "reference/试卷/数学/七年级上册/七年级上册数学PPT题目答案汇总_完整版.pdf"
doc = fitz.open(pdf_path)

# 查看后面章节的页面（整式、方程等）
pages_to_check = list(range(146, 160)) + list(range(190, 210)) + list(range(240, 260)) + list(range(290, 310))

for p in pages_to_check:
    if p >= doc.page_count:
        continue
    page = doc[p]
    text = page.get_text()
    images = page.get_images()
    if len(images) > 0:
        continue

    # 只看包含计算/化简/解方程的行
    lines = text.split('\n')
    has_math = False
    for line in lines:
        if any(k in line for k in ['计算', '化简', '解方程', '求值']):
            has_math = True
            break

    if has_math:
        print(f"\n{'='*60}")
        print(f"Page {p+1} (images: {len(images)})")
        print(f"{'='*60}")
        for line in lines:
            line = line.strip()
            if line:
                print(line)

doc.close()
